use anyhow::{Result, ensure};
use scope::{
    display::{DisplayMode, GraphConfig, oscilloscope::Oscilloscope},
    input::Matrix,
};
use std::collections::VecDeque;

/// Owns the recent audio window and scope-tui's trigger state.
pub struct Scope {
    history: VecDeque<f64>,
    window: usize,
    width: usize,
    gain: f64,
    oscilloscope: Oscilloscope,
    config: GraphConfig,
}

impl Scope {
    pub fn new(sample_rate: f64, window_ms: f64, width: usize, gain: f64) -> Result<Self> {
        let window = (sample_rate * window_ms / 1000.0).round() as usize;
        ensure!(
            window >= 2 && window <= u32::MAX as usize,
            "time window must contain 2..={} samples",
            u32::MAX
        );
        ensure!(width >= 2, "graph width must be at least 2");
        ensure!(
            gain.is_finite() && gain > 0.0,
            "gain must be finite and positive"
        );
        Ok(Self {
            history: VecDeque::with_capacity(window * 2),
            window,
            width,
            gain,
            oscilloscope: Oscilloscope {
                triggering: true,
                falling_edge: false,
                threshold: 0.0,
                depth: 2,
                peaks: false,
            },
            config: GraphConfig {
                samples: window as u32,
                scale: 1.0 / gain,
                palette: vec![Default::default()],
                ..GraphConfig::default()
            },
        })
    }

    pub fn push(&mut self, sample: f32) {
        if self.history.len() == self.window * 2 {
            self.history.pop_front();
        }
        self.history.push_back(if sample.is_finite() {
            f64::from(sample)
        } else {
            0.0
        });
    }

    pub fn clear(&mut self) {
        self.history.clear();
    }

    pub fn trace(&mut self) -> Vec<f64> {
        // An empty or silent window is a centered line. Otherwise upstream owns
        // trigger detection and selects the aligned waveform, just as in scope-tui.
        let channels: Matrix<f64> = vec![self.history.iter().copied().collect()];
        self.oscilloscope
            .process(&self.config, &channels)
            .last()
            .map(|dataset| graph_points(dataset.points(), self.window, self.width, self.gain))
            .unwrap_or_else(|| vec![0.5; self.width])
    }
}

/// Resample the displayed time interval, preserving scope-tui's x coordinates.
/// A whole graph-width batch replaces the previous SketchyBar circular buffer.
fn graph_points(points: &[(f64, f64)], window: usize, width: usize, gain: f64) -> Vec<f64> {
    if points.is_empty() {
        return vec![0.5; width];
    }
    (0..width)
        .map(|pixel| {
            let x = pixel as f64 * (window - 1) as f64 / (width - 1) as f64;
            let left = x.floor() as usize;
            let fraction = x.fract();
            let a = points.get(left).map_or(0.0, |p| p.1);
            let b = points.get(left + 1).map_or(a, |p| p.1);
            (0.5 + (a + (b - a) * fraction) * gain * 0.45).clamp(0.05, 0.95)
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn silence_is_centered_and_frames_replace_the_entire_graph() {
        let mut scope = Scope::new(48_000.0, 20.0, 160, 2.0).unwrap();
        for _ in 0..2_000 {
            scope.push(0.0);
        }
        assert_eq!(scope.trace(), vec![0.5; 160]);
    }

    #[test]
    fn rising_trigger_stabilizes_sine_waves_with_different_input_phases() {
        let traces: Vec<_> = [0, 17, 43]
            .into_iter()
            .map(|offset| {
                let mut scope = Scope::new(48_000.0, 10.0, 160, 1.0).unwrap();
                for sample in 0..960 {
                    scope.push(
                        ((sample + offset) as f64 * std::f64::consts::TAU / 96.0).sin() as f32,
                    );
                }
                scope.trace()
            })
            .collect();
        for trace in &traces {
            assert_eq!(trace.len(), 160);
            assert!(trace.iter().all(|value| (0.05..=0.95).contains(value)));
            assert!(trace.iter().copied().fold(0.0, f64::max) > 0.9);
            assert!(trace.iter().copied().fold(1.0, f64::min) < 0.1);
        }
        for trace in &traces[1..] {
            assert!(
                trace
                    .iter()
                    .zip(&traces[0])
                    .all(|(a, b)| (a - b).abs() < 0.04)
            );
        }
    }

    #[test]
    fn old_audio_and_non_finite_samples_cannot_leave_a_stale_trace() {
        let mut scope = Scope::new(48_000.0, 10.0, 160, 2.0).unwrap();
        for _ in 0..960 {
            scope.push(0.5);
        }
        for _ in 0..960 {
            scope.push(f32::NAN);
        }
        assert_eq!(scope.trace(), vec![0.5; 160]);
    }
}
