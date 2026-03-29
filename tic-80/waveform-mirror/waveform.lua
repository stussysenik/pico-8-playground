-- title:  Waveform Mirror
-- author: Epochs Museum
-- desc:   Chiptune waveform visualizer with double-axis mirror symmetry
-- script: lua

-- ============================================================
-- WAVEFORM MIRROR
-- ============================================================
-- A mesmerizing audio waveform visualizer that demonstrates
-- DOUBLE-AXIS MIRROR SYMMETRY. Everything on the left is
-- mirrored on the right; everything on top is mirrored below.
--
-- WHAT YOU'LL LEARN:
--   - How audio waveforms work (amplitude over time)
--   - What stereo means (separate left & right channels)
--   - Sine wave superposition: complex sounds from simple waves
--   - Mirror symmetry in data visualization
--   - How chiptune music uses simple waveforms
--   - Animating with time-based math (no user input needed!)
--
-- NO CONTROLS NEEDED — everything auto-animates!
-- Just sit back and watch the symmetry unfold.
--
-- HOW IT WORKS:
--   The screen is divided into 4 quadrants by two axes:
--     - Vertical axis at x=120 (left/right mirror)
--     - Horizontal axis at y=68 (top/bottom mirror)
--
--   Left channels (1-2) use WARM colors (red, orange)
--   Right channels (3-4) use COOL colors (blue, cyan)
--   Upper waveforms are mirrored below the horizontal axis.
--   Frequency bars grow symmetrically outward from center.
--
-- TIC-80 BASICS:
--   Screen is 240x136 pixels, 16 colors (Sweetie-16).
--   time() returns milliseconds since program start.
--   No input is needed — this is a pure visual demo.
-- ============================================================

-- ============================================================
-- CONSTANTS
-- ============================================================

-- Screen center coordinates — the axes of symmetry.
-- Everything mirrors around these two lines.
CENTER_X = 120   -- vertical mirror axis
CENTER_Y = 68    -- horizontal mirror axis

-- Number of sample points per waveform.
-- More points = smoother curves, but more computation.
-- 120 points covers half the screen width (one channel per side).
NUM_SAMPLES = 120

-- Frequency spectrum: number of bars on each side of center.
-- Total bars = NUM_BARS * 2 (mirrored left and right).
NUM_BARS = 8

-- Bar width and spacing (in pixels)
BAR_WIDTH   = 5
BAR_SPACING = 7   -- distance between bar centers

-- Colors from the Sweetie-16 palette:
-- WARM colors for the left (L) channel
L_COLOR_BRIGHT = 2   -- red
L_COLOR_DIM    = 3   -- orange

-- COOL colors for the right (R) channel
R_COLOR_BRIGHT = 9   -- blue
R_COLOR_DIM    = 10  -- light blue

-- ============================================================
-- WAVEFORM GENERATION
-- ============================================================
-- In real chiptune music, sounds are made by combining simple
-- waveforms: sine waves, square waves, triangle waves, etc.
--
-- Here we SIMULATE this by adding (superposing) multiple
-- sine waves with different frequencies. This is called
-- "additive synthesis" — the same principle behind Fourier
-- analysis, which says ANY sound can be broken into sine waves!
--
-- The formula: wave(x, t) = A1*sin(f1*x + p1*t)
--                          + A2*sin(f2*x + p2*t)
--                          + A3*sin(f3*x + p3*t)
-- Where:
--   A = amplitude (how tall the wave is)
--   f = frequency (how many cycles per unit distance)
--   p = phase speed (how fast the wave moves over time)
--   t = time (makes the wave animate)

function generate_left_channel(t)
  -- Generate waveform data for the LEFT stereo channel.
  -- Uses WARM frequencies — think bass guitar and melody.
  --
  -- We return a table of 120 amplitude values, each between
  -- roughly -30 and +30 pixels (centered on zero).

  local samples = {}
  for i = 1, NUM_SAMPLES do
    -- Layer 1: Slow, large sine wave (the "bass")
    -- Frequency 0.05 = very few cycles across the screen
    -- Amplitude 15 = moderate height
    local bass = math.sin(i * 0.05 + t * 2.0) * 15

    -- Layer 2: Medium sine wave (the "melody")
    -- Frequency 0.12 = more cycles, higher pitch feel
    -- Amplitude 8 = quieter than bass
    local melody = math.sin(i * 0.12 + t * 3.5) * 8

    -- Layer 3: Fast, small sine wave (the "shimmer")
    -- Frequency 0.25 = many cycles, adds texture/detail
    -- Amplitude 4 = subtle
    local shimmer = math.sin(i * 0.25 + t * 5.0) * 4

    -- SUPERPOSITION: add all layers together!
    -- This is how real synthesizers create complex timbres.
    samples[i] = bass + melody + shimmer
  end

  return samples
end

function generate_right_channel(t)
  -- Generate waveform data for the RIGHT stereo channel.
  -- Uses COOL frequencies — think hi-hat and harmony.
  --
  -- The phase offsets (+ math.pi, + 1.57) create a different
  -- pattern from the left channel, simulating stereo width.
  -- In real stereo audio, left and right are different signals
  -- that create a sense of spatial positioning.

  local samples = {}
  for i = 1, NUM_SAMPLES do
    -- Similar structure to left, but with different phases.
    -- The phase offset (+ math.pi) shifts the wave by half a cycle,
    -- creating a complementary (mirror-like) pattern.
    local bass    = math.sin(i * 0.05 + t * 2.0 + math.pi) * 15
    local melody  = math.sin(i * 0.12 + t * 3.5 + 1.57) * 8
    local shimmer = math.sin(i * 0.25 + t * 5.0 + math.pi) * 4

    samples[i] = bass + melody + shimmer
  end

  return samples
end

-- ============================================================
-- FREQUENCY SPECTRUM GENERATION
-- ============================================================
-- In audio analysis, a "frequency spectrum" shows how much
-- energy is at each pitch (frequency band). Low bars = bass,
-- high bars = treble.
--
-- Real spectrum analyzers use the FFT (Fast Fourier Transform).
-- We simulate this with simple sine functions that vary over
-- time, giving a convincing "dancing bars" effect.

function generate_spectrum(t)
  -- Generate amplitude values for NUM_BARS frequency bands.
  -- Each bar has a different "frequency" it responds to,
  -- so they animate at different rates.

  local bars = {}
  for i = 1, NUM_BARS do
    -- Each bar oscillates at a different rate.
    -- math.abs() ensures the value is always positive
    -- (bars only grow outward, never negative).
    -- The (i * 0.7) term makes each bar peak at a different time.
    local amplitude = math.abs(math.sin(i * 0.7 + t * 4.0)) * 28
    -- Add a smaller secondary oscillation for visual interest
    amplitude = amplitude + math.abs(math.sin(i * 1.3 + t * 2.5)) * 8
    bars[i] = amplitude
  end

  return bars
end

-- ============================================================
-- DRAWING: CENTER CROSSHAIRS
-- ============================================================
-- The crosshairs show the two axes of symmetry.
-- Using dashed lines makes them subtle and stylish.

function draw_crosshairs()
  -- VERTICAL AXIS (x = CENTER_X)
  -- A dashed line: draw short segments with gaps between them.
  -- "Dash" = draw 3 pixels, skip 3 pixels, repeat.
  for y = 0, 136, 6 do
    line(CENTER_X, y, CENTER_X, math.min(y + 3, 136), 1)
  end

  -- HORIZONTAL AXIS (y = CENTER_Y)
  for x = 0, 240, 6 do
    line(x, CENTER_Y, math.min(x + 3, 240), CENTER_Y, 1)
  end

  -- Small diamond at the intersection point (the origin of symmetry)
  -- This marks where all four quadrants meet.
  pix(CENTER_X, CENTER_Y - 2, 12)
  pix(CENTER_X - 1, CENTER_Y - 1, 12)
  pix(CENTER_X + 1, CENTER_Y - 1, 12)
  pix(CENTER_X - 2, CENTER_Y, 12)
  pix(CENTER_X + 2, CENTER_Y, 12)
  pix(CENTER_X - 1, CENTER_Y + 1, 12)
  pix(CENTER_X + 1, CENTER_Y + 1, 12)
  pix(CENTER_X, CENTER_Y + 2, 12)
end

-- ============================================================
-- DRAWING: WAVEFORMS
-- ============================================================
-- Each waveform is drawn as a POLYLINE: a series of connected
-- line segments from point to point. We draw:
--   1. The original waveform in the upper half
--   2. A vertically INVERTED copy in the lower half
--
-- The inversion creates the horizontal mirror symmetry.
-- If the original wave goes UP by 10 pixels at some point,
-- the mirrored copy goes DOWN by 10 pixels at the same x.

function draw_waveforms(left, right)
  -- LEFT CHANNEL: draws on the left side of the screen (x: 0 to 120)
  -- Upper half: centered at y = CENTER_Y/2 = 34
  -- Lower half: centered at y = CENTER_Y + CENTER_Y/2 = 102 (mirrored)
  local upper_center = CENTER_Y / 2
  local lower_center = CENTER_Y + CENTER_Y / 2

  for i = 2, NUM_SAMPLES do
    -- UPPER LEFT waveform (original)
    -- x goes from 0 to 119 (left half of screen)
    -- y = upper_center + sample value (wave oscillates around center)
    line(
      i - 2, upper_center + left[i-1],
      i - 1, upper_center + left[i],
      L_COLOR_BRIGHT  -- red
    )

    -- LOWER LEFT waveform (VERTICAL MIRROR)
    -- Same x positions, but y is INVERTED: subtract instead of add.
    -- This is mirror symmetry: reflect across the horizontal axis.
    line(
      i - 2, lower_center - left[i-1],
      i - 1, lower_center - left[i],
      L_COLOR_DIM  -- orange (dimmer color for the reflection)
    )
  end

  -- RIGHT CHANNEL: draws on the right side (x: 120 to 240)
  for i = 2, NUM_SAMPLES do
    -- UPPER RIGHT waveform (original)
    -- x starts at CENTER_X (120) and goes right
    line(
      CENTER_X + i - 2, upper_center + right[i-1],
      CENTER_X + i - 1, upper_center + right[i],
      R_COLOR_BRIGHT  -- blue
    )

    -- LOWER RIGHT waveform (VERTICAL MIRROR)
    line(
      CENTER_X + i - 2, lower_center - right[i-1],
      CENTER_X + i - 1, lower_center - right[i],
      R_COLOR_DIM  -- light blue (dimmer for reflection)
    )
  end
end

-- ============================================================
-- DRAWING: FREQUENCY SPECTRUM BARS
-- ============================================================
-- The spectrum bars demonstrate BOTH axes of symmetry:
--   - Horizontal mirror: left bars grow LEFT from center,
--     right bars grow RIGHT from center
--   - Vertical mirror: upper bars grow UP from center,
--     lower bars grow DOWN from center
--
-- This creates a "butterfly" pattern spreading outward
-- from the center point in all four directions.

function draw_spectrum_bars(bars)
  for i = 1, NUM_BARS do
    local amp = bars[i]  -- amplitude (height of this bar)

    -- Calculate the x offset from center.
    -- Bar 1 is closest to center, bar NUM_BARS is farthest.
    local offset = (i - 1) * BAR_SPACING + 4

    -- Choose color based on bar index for a rainbow effect.
    -- Bars closer to center = warmer, farther = cooler.
    local color_warm = 2 + (i % 3)   -- cycles through red/orange/yellow
    local color_cool = 8 + (i % 3)   -- cycles through dark blue/blue/light blue

    -- UPPER-LEFT quadrant: bar grows UPWARD and sits LEFT of center
    rect(
      CENTER_X - offset - BAR_WIDTH,  -- x (left of center)
      CENTER_Y - amp,                  -- y (grows upward)
      BAR_WIDTH,                       -- width
      amp,                             -- height
      color_warm
    )

    -- UPPER-RIGHT quadrant: bar grows UPWARD and sits RIGHT of center
    -- This is the HORIZONTAL MIRROR of the upper-left bar.
    rect(
      CENTER_X + offset,
      CENTER_Y - amp,
      BAR_WIDTH,
      amp,
      color_cool
    )

    -- LOWER-LEFT quadrant: bar grows DOWNWARD from center
    -- This is the VERTICAL MIRROR of the upper-left bar.
    rect(
      CENTER_X - offset - BAR_WIDTH,
      CENTER_Y,
      BAR_WIDTH,
      amp,
      color_warm
    )

    -- LOWER-RIGHT quadrant: bar grows DOWNWARD, RIGHT of center
    -- This is mirrored on BOTH axes (the diagonal opposite).
    rect(
      CENTER_X + offset,
      CENTER_Y,
      BAR_WIDTH,
      amp,
      color_cool
    )
  end
end

-- ============================================================
-- DRAWING: HUD (Heads-Up Display)
-- ============================================================
-- Labels help the viewer understand what they're seeing.
-- We keep the HUD minimal so it doesn't distract from
-- the visualization.

function draw_hud()
  -- Title at the very top center
  print("WAVEFORM MIRROR", 72, 2, 12)

  -- Channel labels
  -- L CHANNEL on the left side (warm colors)
  print("L CHANNEL", 16, 10, L_COLOR_BRIGHT)
  -- R CHANNEL on the right side (cool colors)
  print("R CHANNEL", 174, 10, R_COLOR_BRIGHT)

  -- Symmetry type labels (very small, at the edges)
  print("upper", 4, 30, 15)
  print("lower", 4, 108, 15)
end

-- ============================================================
-- DRAWING: DECORATIVE ELEMENTS
-- ============================================================
-- Small visual touches that make the visualizer feel polished.

function draw_decorations(t)
  -- Pulsing circles at the center point.
  -- The radius oscillates with time, creating a "heartbeat."
  local pulse = math.abs(math.sin(t * 3)) * 4 + 2
  circb(CENTER_X, CENTER_Y, pulse, 12)       -- white circle
  circb(CENTER_X, CENTER_Y, pulse + 3, 15)   -- outer gray circle

  -- Corner brackets to frame the visualization
  -- Top-left corner
  line(2, 18, 10, 18, 15)
  line(2, 18, 2, 26, 15)
  -- Top-right corner
  line(230, 18, 238, 18, 15)
  line(238, 18, 238, 26, 15)
  -- Bottom-left corner
  line(2, 118, 10, 118, 15)
  line(2, 110, 2, 118, 15)
  -- Bottom-right corner
  line(230, 118, 238, 118, 15)
  line(238, 110, 238, 118, 15)
end

-- ============================================================
-- BOOT() — Initialization
-- ============================================================
-- For this visualizer, no special setup is needed.
-- Everything is computed fresh each frame using time().

function BOOT()
  -- Nothing to initialize! All data is generated per-frame.
  -- BOOT() is still defined as good practice — TIC-80 expects it.
end

-- ============================================================
-- TIC() — Main Loop (called 60 times per second)
-- ============================================================
-- This is the heart of the visualizer. Every frame:
--   1. Get the current time
--   2. Generate waveform and spectrum data
--   3. Clear the screen
--   4. Draw everything in layers (back to front)
--
-- The "time" variable drives all animation. Since TIC() runs
-- at 60 FPS, dividing time() by 1000 gives us seconds, which
-- makes the math intuitive (e.g., t * 2 = 2 cycles/second).
--
-- RENDERING ORDER matters! Things drawn later appear ON TOP
-- of things drawn earlier. We draw in this order:
--   1. Background (cls)
--   2. Crosshairs (subtle grid)
--   3. Spectrum bars (behind waveforms)
--   4. Waveforms (main visual)
--   5. Decorations (accents)
--   6. HUD text (always on top)

function TIC()
  -- STEP 1: Calculate time in seconds.
  -- time() returns milliseconds, so divide by 1000.
  local t = time() / 1000

  -- STEP 2: Generate all data for this frame.
  -- These functions use sine waves + time to create
  -- smoothly animated values.
  local left_data  = generate_left_channel(t)
  local right_data = generate_right_channel(t)
  local spectrum   = generate_spectrum(t)

  -- STEP 3: Clear the screen to dark navy (color 0).
  -- This erases everything from the previous frame.
  -- In TIC-80, you MUST clear every frame because there's
  -- no automatic clearing — stale pixels would persist.
  cls(0)

  -- STEP 4: Draw everything in order (back to front).

  -- Layer 1: Crosshairs (dashed lines showing symmetry axes)
  draw_crosshairs()

  -- Layer 2: Spectrum bars (the "equalizer" display)
  draw_spectrum_bars(spectrum)

  -- Layer 3: Waveforms (the main animated curves)
  draw_waveforms(left_data, right_data)

  -- Layer 4: Decorative elements (pulsing center, corner brackets)
  draw_decorations(t)

  -- Layer 5: HUD labels (always on top of everything)
  draw_hud()
end

-- ============================================================
-- END OF WAVEFORM MIRROR
-- ============================================================
-- KEY TAKEAWAYS:
--   1. WAVEFORMS show amplitude (loudness) over time (position).
--      The vertical axis = loud/quiet, horizontal = time.
--   2. STEREO audio uses two channels (left and right) to
--      create spatial sound. Headphones deliver L to left ear,
--      R to right ear.
--   3. SINE WAVE SUPERPOSITION: adding sine waves of different
--      frequencies creates complex sounds. This is the basis
--      of Fourier analysis — ANY sound is a sum of sine waves!
--   4. MIRROR SYMMETRY: reflecting data across an axis. Here
--      we use TWO axes (vertical + horizontal) for 4-fold
--      symmetry. Every pixel in one quadrant has 3 mirrors.
--   5. CHIPTUNE MUSIC uses very simple waveforms (sine, square,
--      triangle, noise) because early sound chips had limited
--      memory. TIC-80 and similar fantasy consoles preserve
--      this aesthetic.
--   6. TIME-BASED ANIMATION: using time() to drive all motion
--      ensures smooth, consistent animation regardless of
--      frame rate fluctuations.
-- ============================================================
