"""Render original seamless street and rooftop ambience for OnlyJump."""

import math
import random
import struct
import sys
import wave
from pathlib import Path

RATE = 22050
DURATION = 14
COUNT = RATE * DURATION


def noise_bands(seed, cutoffs):
    rng = random.Random(seed)
    noise = [rng.uniform(-1, 1) for _ in range(COUNT)]
    bands = []
    for cutoff in cutoffs:
        state = 0.0
        gain = 1.0 - math.exp(-math.tau * cutoff / RATE)
        # Prime the filter with one period so it wraps with the noise.
        for sample in noise:
            state += gain * (sample - state)
        band = []
        for sample in noise:
            state += gain * (sample - state)
            band.append(state)
        bands.append(band)
    return bands


def street_loop():
    bass, road, wheels = noise_bands(37, [38, 180, 760])
    for i in range(COUNT):
        t = i / RATE
        blend = math.tau * t / DURATION
        rumble = .75 + .10 * math.sin(2 * blend) + .15 * math.sin(3 * blend + .7)
        sample = (.54 * bass[i] + .57 * road[i]) * rumble
        for centre, width, engine in [(3.4, 1.28, 54), (9.5, 1.85, 42)]:
            distance = (t - centre) / width
            envelope = math.exp(-distance * distance * 1.7)
            phase = math.tau * (engine * t - 7 * width * math.log(math.cosh(distance)))
            motor = math.sin(phase) + .29 * math.sin(2 * phase + .5)
            tyres = wheels[i] - road[i]
            sample += envelope * (.14 * motor + .52 * tyres)
        yield sample


def wind_loop():
    deep, low, air = noise_bands(93, [73, 320, 1750])
    for i in range(COUNT):
        loop = math.tau * i / COUNT
        gust = .69 + .19 * math.sin(2 * loop + .2) + .10 * math.sin(3 * loop + 1.7)
        flutter = 1 + .09 * math.sin(31 * loop) * math.sin(7 * loop + .7)
        yield (1.1 * deep[i] + .83 * (low[i] - deep[i]) + .63 * (air[i] - low[i])) * gust * flutter


def render(samples, destination):
    samples = list(samples)
    rms = math.sqrt(sum(value * value for value in samples) / len(samples))
    gain = min(.105 / rms, .48 / max(map(abs, samples)))
    with wave.open(str(destination), "wb") as out:
        out.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        out.writeframes(struct.pack(f"<{len(samples)}h", *(round(value * gain * 32767) for value in samples)))


if __name__ == "__main__":
    output = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parents[1] / "audio"
    output.mkdir(parents=True, exist_ok=True)
    render(street_loop(), output / "ambience-street.wav")
    render(wind_loop(), output / "ambience-wind.wav")
