# Waveform Mirror

A **chiptune waveform visualizer** for TIC-80 with double-axis mirror symmetry. No interaction needed — just watch the mesmerizing animated display.

![Screenshot](screenshot.svg)

## What You're Seeing

The screen is divided into **4 quadrants** by two mirror axes:

```
         L CHANNEL    |    R CHANNEL
    ─────────────────────────────────
         Upper Left   |   Upper Right
    (warm waveform)   |  (cool waveform)
    ...................|...................
         Lower Left   |   Lower Right
    (warm reflection) | (cool reflection)
```

- **Vertical axis** (x=120): separates Left and Right stereo channels
- **Horizontal axis** (y=68): each waveform is reflected below

### Waveforms (the wavy lines)
Simulated chiptune audio rendered as polylines. Left channels use warm colors (red, orange); right channels use cool colors (blue, light blue). The lower half mirrors the upper half vertically.

### Spectrum Bars (the rectangles)
Frequency spectrum bars grow symmetrically outward from the center in all 4 directions. Each bar represents a different frequency band — like a graphic equalizer on a stereo system.

### Center Point
A pulsing circle marks the origin of symmetry — where both axes cross. This is the single point that all four quadrants mirror around.

## How Audio Waveforms Work

A **waveform** graphs **amplitude** (loudness) over **time** (position). When you see a speaker cone vibrate, it pushes air back and forth — that's the waveform in physical form.

### Sine Waves — The Building Blocks of Sound
Any sound, no matter how complex, can be broken down into a sum of **sine waves** at different frequencies. This is called **Fourier analysis**, and it's one of the most important ideas in signal processing.

In this visualizer:
- Each channel sums 3 sine waves (bass + melody + shimmer)
- Different frequencies create different "pitches"
- Different amplitudes create different "volumes"
- Adding them together creates a complex, evolving pattern

### Stereo Audio
**Stereo** means two separate audio channels — Left and Right. When you wear headphones, each ear gets a different signal. The difference between L and R creates the sensation of sound coming from specific positions in space (this is called the **stereo image**).

In this visualizer, the left and right channels have phase offsets that make their patterns complementary but different — simulating a real stereo mix.

### Chiptune Connection
Early game consoles (NES, Game Boy, Commodore 64) had sound chips with just 3-5 channels, each producing simple waveforms:
- **Square wave** — that classic "beepy" 8-bit sound
- **Triangle wave** — softer, used for bass
- **Noise** — for percussion and sound effects
- **Sine wave** — the purest tone (used here for visualization)

TIC-80 continues this tradition with a 4-channel sound engine and waveform editor.

## Controls

No controls needed! The visualization runs automatically. Everything is driven by time-based sine wave calculations.

## Technical Details

- **4 simulated channels**: 2 left (warm) + 2 right (cool)
- **Additive synthesis**: each channel = 3 superposed sine waves
- **Double-axis mirror symmetry**: vertical (L/R) + horizontal (up/down)
- **8 frequency bars** mirrored in all 4 quadrants (32 total rectangles)
- **60 FPS** animation driven by `time()` — no input required
- **All rendering** with line(), rect(), circb(), pix() — no sprites

## Running

Load `waveform.lua` in TIC-80 (desktop app or [tic80.com](https://tic80.com)):
1. Open TIC-80
2. Type `load waveform.lua` in the console
3. Type `run` to watch

## What You'll Learn

- **Waveform representation** — amplitude over time
- **Sine wave superposition** — complex signals from simple waves
- **Stereo audio** — why two channels create spatial sound
- **Mirror symmetry** — reflecting data across one or two axes
- **Time-based animation** — using a clock to drive all motion
- **Rendering order** — drawing back-to-front layers
- **Chiptune history** — how early hardware shaped music
