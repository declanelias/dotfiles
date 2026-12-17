use anyhow::{Context, Result, ensure};
use std::process::Command;

pub struct SketchyBar {
    item: String,
    width: usize,
}

impl SketchyBar {
    pub fn new(item: String, width: usize) -> Self {
        Self { item, width }
    }

    pub fn publish(&self, trace: &[f64]) -> Result<()> {
        ensure!(
            trace.len() == self.width,
            "trace length must match the graph width"
        );
        self.send(
            Command::new("/opt/homebrew/bin/sketchybar")
                .args(["--set", &self.item, "drawing=on", "--push", &self.item])
                .args(trace.iter().map(|value| format!("{value:.5}"))),
        )
    }

    pub fn hide(&self) -> Result<()> {
        self.send(Command::new("/opt/homebrew/bin/sketchybar").args([
            "--set",
            &self.item,
            "drawing=off",
        ]))
    }

    fn send(&self, command: &mut Command) -> Result<()> {
        let result = command
            .output()
            .context("sending graph points to SketchyBar")?;
        // A config reload briefly removes the graph before recreating it. Keep
        // capture alive so the singleton resumes on the next display frame.
        let stderr = String::from_utf8_lossy(&result.stderr);
        let missing = [
            format!("[!] Set: Item not found '{}'", self.item),
            format!("[!] Push: Item '{}' not found", self.item),
        ];
        if result.status.code() == Some(1)
            && result.stdout.is_empty()
            && !stderr.is_empty()
            && stderr
                .lines()
                .all(|line| missing.iter().any(|message| line == message))
        {
            return Ok(());
        }
        ensure!(
            result.status.success() && result.stdout.is_empty() && result.stderr.is_empty(),
            "SketchyBar rejected the trace: {}{}",
            String::from_utf8_lossy(&result.stdout),
            String::from_utf8_lossy(&result.stderr)
        );
        Ok(())
    }
}
