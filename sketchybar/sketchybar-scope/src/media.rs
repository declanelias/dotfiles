use anyhow::{Context, Result, anyhow, ensure};
use serde::Deserialize;
use std::{
    io::{BufRead, BufReader},
    os::unix::process::CommandExt,
    process::{Child, Command, Stdio},
    sync::mpsc::{self, Receiver},
};

/// Visibility follows the media session, never the volume of captured samples.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Session {
    Absent,
    Paused,
    Playing,
}

/// Owns the Now Playing subprocess. Its reader delivers full session snapshots;
/// the bounded channel applies backpressure only to this metadata reader, never
/// to Core Audio's real-time callback.
pub struct Monitor {
    child: Child,
    updates: Receiver<Result<Session>>,
    current: Option<Session>,
}

impl Monitor {
    pub fn open() -> Result<Self> {
        let child = Command::new("/opt/homebrew/bin/media-control")
            .args(["stream", "--no-diff", "--no-artwork"])
            .stdin(Stdio::null())
            .stdout(Stdio::piped())
            .stderr(Stdio::inherit())
            .process_group(0)
            .spawn()
            .context("starting media-control; install it with brew install media-control")?;
        let (send, updates) = mpsc::sync_channel(1);
        // Own the child before any later fallible step, so startup errors also
        // terminate its process group rather than leaving a detached listener.
        let mut monitor = Self {
            child,
            updates,
            current: None,
        };
        let output = monitor
            .child
            .stdout
            .take()
            .context("opening media-control output")?;
        std::thread::Builder::new()
            .name("media-session".into())
            .spawn(move || {
                for line in BufReader::new(output).lines() {
                    let update = line
                        .context("reading a media session update")
                        .and_then(|line| session(&line));
                    let failed = update.is_err();
                    if send.send(update).is_err() || failed {
                        return;
                    }
                }
                let _ = send.send(Err(anyhow!("media-control stream ended")));
            })
            .context("starting the media-session reader")?;
        Ok(monitor)
    }

    pub fn session(&mut self) -> Result<Option<Session>> {
        for update in self.updates.try_iter() {
            self.current = Some(update?);
        }
        Ok(self.current)
    }
}

impl Drop for Monitor {
    fn drop(&mut self) {
        // SAFETY: this child was placed in its own process group. Stop its shell
        // and Perl adapter together; no media-player process belongs to this group.
        unsafe {
            libc::kill(-(self.child.id() as i32), libc::SIGKILL);
        }
        let _ = self.child.wait();
        // Dropping the receiver disconnects a reader waiting to send a final event.
    }
}

#[derive(Deserialize)]
struct Update {
    diff: bool,
    payload: Payload,
}

#[derive(Deserialize)]
#[serde(rename_all = "camelCase")]
struct Payload {
    process_identifier: Option<u32>,
    bundle_identifier: Option<String>,
    playing: Option<bool>,
}

fn session(line: &str) -> Result<Session> {
    let update: Update = serde_json::from_str(line).context("parsing a media session snapshot")?;
    ensure!(!update.diff, "media-control sent a diff despite --no-diff");
    let owner = update.payload.process_identifier.is_some()
        || update
            .payload
            .bundle_identifier
            .as_ref()
            .is_some_and(|id| !id.is_empty());
    if !owner {
        return Ok(Session::Absent);
    }
    match update.payload.playing {
        Some(true) => Ok(Session::Playing),
        Some(false) => Ok(Session::Paused),
        None => Err(anyhow!("media session has an owner but no playback state")),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn pause_keeps_a_session_visible_and_only_session_removal_hides_it() {
        for (payload, expected) in [
            (
                r#"{"processIdentifier":123,"playing":true}"#,
                Session::Playing,
            ),
            (
                r#"{"processIdentifier":123,"playing":false}"#,
                Session::Paused,
            ),
            (r#"{}"#, Session::Absent),
        ] {
            assert_eq!(
                session(&format!(r#"{{"diff":false,"payload":{payload}}}"#)).unwrap(),
                expected
            );
        }
    }

    #[test]
    fn paused_browser_session_does_not_need_a_pid_or_a_title() {
        assert_eq!(
            session(r#"{"diff":false,"payload":{"bundleIdentifier":"browser","playing":false}}"#)
                .unwrap(),
            Session::Paused
        );
    }

    #[test]
    fn missing_playback_state_and_unexpected_diffs_are_errors_not_absence() {
        assert!(session(r#"{"diff":false,"payload":{"processIdentifier":123}}"#).is_err());
        assert!(session(r#"{"diff":true,"payload":{"playing":false}}"#).is_err());
    }
}
