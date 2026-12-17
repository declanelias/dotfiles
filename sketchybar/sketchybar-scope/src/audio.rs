use anyhow::{Context, Result, ensure};
use coreaudio::{
    AppTapAggregateDevice, AudioObject, IOProc, SampleFormat, Scope as AudioScope, TAP_FORMAT,
    TAP_UID, Tap,
};
use objc2::AllocAnyThread;
use objc2_core_audio::{
    AudioHardwareCreateProcessTap, AudioHardwareDestroyProcessTap, CATapDescription,
    CATapMuteBehavior,
};
use objc2_foundation::{NSArray, NSNumber, NSString};
use ringbuf::{
    HeapCons, HeapRb,
    traits::{Consumer, Producer, Split},
};

use crate::waveform::Scope;

/// Fields drop in this order: stop callbacks, destroy the aggregate, then the tap.
pub struct Capture {
    _io: IOProc,
    _aggregate: AppTapAggregateDevice,
    _tap: GlobalTap,
    samples: HeapCons<f32>,
    sample_rate: f64,
}

impl Capture {
    pub fn open() -> Result<Self> {
        let tap = GlobalTap::open()?;
        let format = tap.object.get_property(TAP_FORMAT)?;
        ensure!(
            format.sample_format() == Some(SampleFormat::F32),
            "system tap returned unsupported sample format {:?}",
            format.sample_format()
        );
        let sample_rate = format.sample_rate();
        ensure!(
            sample_rate.is_finite() && sample_rate > 0.0,
            "invalid tap sample rate"
        );
        let aggregate = AppTapAggregateDevice::with_tap(
            "SketchyBar Scope",
            &format!("local.declan.sketchybar-scope.{}", std::process::id()),
            &tap.object.get_property(TAP_UID)?,
        )
        .context("creating the private audio capture device")?;

        // One second bounds callback/render scheduling differences. The audio callback
        // never blocks on SketchyBar, allocates, or touches the filesystem.
        let (mut producer, samples) = HeapRb::<f32>::new(sample_rate.ceil() as usize).split();
        let mut io = aggregate
            .device()
            .add_io_proc(AudioScope::Input, move |buffers| {
                let frames = buffers
                    .iter()
                    .map(|b| b.get_frame_count() as usize)
                    .min()
                    .unwrap_or(0);
                let channels: usize = buffers.iter().map(|b| b.get_channels() as usize).sum();
                if channels == 0 {
                    return;
                }
                for frame in 0..frames {
                    let sum: f32 = buffers
                        .iter()
                        .map(|buffer| {
                            let count = buffer.get_channels() as usize;
                            buffer.data[frame * count..(frame + 1) * count]
                                .iter()
                                .sum::<f32>()
                        })
                        .sum();
                    // Full ring: discard instead of blocking the real-time callback.
                    let _ = producer.try_push(sum / channels as f32);
                }
            })?;
        io.play()
            .context("starting system audio capture; allow System Audio Recording if prompted")?;
        Ok(Self {
            _io: io,
            _aggregate: aggregate,
            _tap: tap,
            samples,
            sample_rate,
        })
    }

    pub fn sample_rate(&self) -> f64 {
        self.sample_rate
    }

    pub fn drain_into(&mut self, scope: &mut Scope) -> usize {
        let mut count = 0;
        while let Some(sample) = self.samples.try_pop() {
            scope.push(sample);
            count += 1;
        }
        count
    }
}

/// The library's safe ProcessTap constructor selects named processes. This small
/// native boundary selects the global mix, including players launched later.
struct GlobalTap {
    object: AudioObject<Tap>,
}

impl GlobalTap {
    fn open() -> Result<Self> {
        let excluded = NSArray::<NSNumber>::new();
        // SAFETY: objc2 owns the description and array. Core Audio creates a tap
        // whose ID is kept alive here until Capture has stopped and dropped IO.
        let description = unsafe {
            CATapDescription::initStereoGlobalTapButExcludeProcesses(
                CATapDescription::alloc(),
                &excluded,
            )
        };
        let mut id = 0;
        let status = unsafe {
            description.setName(&NSString::from_str("SketchyBar Scope"));
            description.setPrivate(true);
            description.setMuteBehavior(CATapMuteBehavior::Unmuted);
            AudioHardwareCreateProcessTap(Some(&description), &mut id)
        };
        ensure!(
            status == 0,
            "creating system audio tap failed: OSStatus {status}"
        );
        Ok(Self {
            object: AudioObject::from(id),
        })
    }
}

impl Drop for GlobalTap {
    fn drop(&mut self) {
        // SAFETY: we own the ID; callbacks and the aggregate are dropped first.
        unsafe {
            AudioHardwareDestroyProcessTap(self.object.id());
        }
    }
}
