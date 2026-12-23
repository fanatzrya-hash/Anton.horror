#!/usr/bin/env python3
"""Generate the game's original, loopable house-horror ambience (stdlib only)."""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
SECONDS = 32
COUNT = RATE * SECONDS
OUT = Path(__file__).resolve().parents[1] / "Anton-Horror" / "audio" / "house_ambience.wav"
OUT.parent.mkdir(parents=True, exist_ok=True)
rng = random.Random(231223)

# A designed sound bed: filtered air/noise, low room resonance, dissonant bell-like
# tones and slow movement. This is intentionally not a single oscillator tone.
low_state = 0.0
air_state = 0.0
samples = []
for i in range(COUNT):
    t = i / RATE
    noise = rng.uniform(-1.0, 1.0)
    low_state += 0.0028 * (noise - low_state)
    air_state += 0.045 * (noise - air_state)
    filtered_air = air_state - low_state
    swell = 0.56 + 0.22 * math.sin(2 * math.pi * t / 17.0) + 0.12 * math.sin(2 * math.pi * t / 7.3)
    room = 0.14 * math.sin(2 * math.pi * 41.2 * t) + 0.075 * math.sin(2 * math.pi * 55.0 * t + 0.18 * math.sin(t * 0.31))
    room += 0.025 * math.sin(2 * math.pi * 82.4 * t + math.sin(t * 0.17))
    music_box = 0.0
    for start, freq, amp in ((2,392.0,.052),(8,311.13,.052),(14,261.63,.058),(21,349.23,.05),(27,293.66,.048)):
        age = t - start
        if 0.0 <= age < 4.5:
            env = math.exp(-age * 0.88) * min(age * 5.0, 1.0)
            music_box += amp * env * (math.sin(2*math.pi*freq*age) + .28*math.sin(2*math.pi*freq*2.71*age))
    metallic = 0.0
    for start, freq in ((11,620.0),(24,510.0)):
        age = t - start
        if 0.0 <= age < 3.8:
            env = math.sin(math.pi * age / 3.8) ** 2
            metallic += .018 * env * math.sin(2*math.pi*(freq*age + 18*math.sin(age*1.1)))
    value = 0.17 * swell * filtered_air + 0.095 * low_state + room + music_box + metallic
    # Short edge fades make looping safe; the sound itself remains atmospheric.
    fade = min(1.0, t / 0.7, (SECONDS - t) / 0.7)
    value = math.tanh(value * 1.8) * max(0.0, fade) * 0.78
    samples.append(max(-32767, min(32767, int(value * 32767))))

with wave.open(str(OUT), "wb") as wav:
    wav.setnchannels(1)
    wav.setsampwidth(2)
    wav.setframerate(RATE)
    wav.writeframes(b"".join(struct.pack("<h", sample) for sample in samples))
print(f"Generated {OUT} ({OUT.stat().st_size} bytes)")
