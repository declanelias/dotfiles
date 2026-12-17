mod audio;
mod bar;
mod media;
mod waveform;

use anyhow::{Context, Result};
use clap::Parser;
use std::{
    fs::{self, OpenOptions},
    sync::{
        Arc,
        atomic::{AtomicBool, Ordering},
    },
    time::{Duration, Instant},
};

/// A scope-tui oscilloscope rendered in a SketchyBar graph.
#[derive(Parser)]
struct Options {
    #[arg(long, default_value = "music_scope")]
    item: String,
    #[arg(long, default_value_t = 160)]
    width: usize,
    #[arg(long, default_value_t = 20.0)]
    window_ms: f64,
    #[arg(long, default_value_t = 2.0)]
    gain: f64,
    #[arg(long, default_value_t = 30)]
    fps: u32,
    /// Exit when this SketchyBar process exits; do not enable login startup.
    #[arg(long)]
    bar_pid: Option<i32>,
}

fn main() -> Result<()> {
    run(Options::parse())
}

fn run(options: Options) -> Result<()> {
    anyhow::ensure!(options.width >= 2, "width must be at least 2");
    anyhow::ensure!(options.fps > 0, "fps must be positive");
    anyhow::ensure!(
        options.window_ms.is_finite() && options.window_ms > 0.0,
        "window-ms must be positive"
    );
    anyhow::ensure!(
        options.gain.is_finite() && options.gain > 0.0,
        "gain must be positive"
    );

    let cache =
        std::path::PathBuf::from(std::env::var("HOME")?).join("Library/Caches/sketchybar-scope");
    fs::create_dir_all(&cache)?;
    let lock = OpenOptions::new()
        .create(true)
        .truncate(false)
        .write(true)
        .open(cache.join("instance.lock"))?;
    match fs2::FileExt::try_lock_exclusive(&lock) {
        Ok(()) => {}
        Err(error) if error.kind() == std::io::ErrorKind::WouldBlock => return Ok(()),
        Err(error) => return Err(error).context("locking the scope instance"),
    }

    let running = Arc::new(AtomicBool::new(true));
    let shutdown = running.clone();
    ctrlc::set_handler(move || shutdown.store(false, Ordering::Relaxed))?;

    let mut capture = audio::Capture::open().context("opening system audio capture")?;
    let mut scope = waveform::Scope::new(
        capture.sample_rate(),
        options.window_ms,
        options.width,
        options.gain,
    )?;
    let bar = bar::SketchyBar::new(options.item, options.width);
    let mut media = media::Monitor::open()?;
    eprintln!(
        "Scope running: {} Hz, {} ms, {} points, gain {}, {} fps",
        capture.sample_rate(),
        options.window_ms,
        options.width,
        options.gain,
        options.fps
    );
    let cadence = Duration::from_secs_f64(1.0 / f64::from(options.fps));
    let mut last_audio = Instant::now();
    let silence = vec![0.5; options.width];
    let mut last_session = None;
    let mut idle_refresh = Instant::now();

    while running.load(Ordering::Relaxed) && bar_process_exists(options.bar_pid) {
        let started = Instant::now();
        if capture.drain_into(&mut scope) > 0 {
            last_audio = Instant::now();
        } else if last_audio.elapsed() > Duration::from_millis(150) {
            scope.clear();
        }
        let session = media.session()?;
        // Playback gets full-rate frames. Paused/absent sessions need updates
        // only on a state change or to restore visibility after a bar reload.
        if session == Some(media::Session::Playing)
            || session != last_session
            || started >= idle_refresh
        {
            match session {
                Some(media::Session::Playing) => bar.publish(&scope.trace()),
                Some(media::Session::Paused) => bar.publish(&silence),
                Some(media::Session::Absent) | None => bar.hide(),
            }
            .context("updating the scope presentation")?;
            last_session = session;
            idle_refresh = started + Duration::from_secs(1);
        }
        std::thread::sleep(cadence.saturating_sub(started.elapsed()));
    }
    eprintln!("Scope stopped; releasing the audio tap");
    Ok(())
}

fn bar_process_exists(pid: Option<i32>) -> bool {
    pid.is_none_or(|pid| {
        // Signal zero tests existence without sending a signal or modifying the process.
        unsafe { libc::kill(pid, 0) == 0 }
    })
}
