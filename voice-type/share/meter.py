#!/usr/bin/env python3
"""Print microphone loudness (0.000-1.000) once per frame for the voice-type overlay.

Opens its own PipeWire capture of the default source, so the real recording
in voice-type is never touched. Exits when stdout closes (overlay gone).
"""
import math
import signal
import subprocess
import sys

import numpy as np

RATE = 16000
FRAME_SAMPLES = 512          # 32 ms per frame, ~31 updates per second
FLOOR_DB = -60.0             # quieter than this shows as an empty bar
CEIL_DB = -6.0               # louder than this shows as a full bar


def level_of(frame: np.ndarray) -> float:
    """Map a frame of int16 samples to 0..1 on a dB scale."""
    rms = math.sqrt(float(np.mean(frame.astype(np.float32) ** 2))) / 32768.0
    db = 20.0 * math.log10(rms) if rms > 0 else FLOOR_DB
    return min(1.0, max(0.0, (db - FLOOR_DB) / (CEIL_DB - FLOOR_DB)))


def main() -> int:
    recorder = subprocess.Popen(
        ["pw-record", "--raw", "--rate", str(RATE), "--channels", "1",
         "--format", "s16", "-"],
        stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
    )
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    frame_bytes = FRAME_SAMPLES * 2
    try:
        while chunk := recorder.stdout.read(frame_bytes):
            if len(chunk) < frame_bytes:
                break
            level = level_of(np.frombuffer(chunk, dtype="<i2"))
            sys.stdout.write(f"{level:.3f}\n")
            sys.stdout.flush()
    except (BrokenPipeError, KeyboardInterrupt):
        pass
    finally:
        recorder.terminate()
        recorder.wait(timeout=2)
    return 0


if __name__ == "__main__":
    sys.exit(main())
