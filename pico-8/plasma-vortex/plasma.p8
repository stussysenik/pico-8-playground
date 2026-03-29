pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- =============================================
-- plasma vortex
-- a demoscene-style plasma effect
-- with symmetric tunnel overlay
-- =============================================
-- this is a "demo" -- a non-interactive visual
-- program that showcases programming techniques.
-- the demoscene community (1980s-present) creates
-- these to push hardware to its visual limits.
--
-- no controls needed! just sit back and watch.
--
-- how it works:
--   1. a "plasma" effect made by adding sine waves
--   2. concentric circle "tunnel" rings
--   3. radial symmetry lines from center
--
-- educational notes:
--   the plasma effect was invented by demoscene
--   coders in the early 1990s. by adding together
--   several sine waves with different frequencies,
--   you get smooth, flowing color patterns that
--   look like liquid or plasma.
--
--   the key insight: sin(x) + sin(y) creates
--   a 2d wave pattern. add more sin() terms
--   with different frequencies and you get
--   increasingly complex, beautiful results.

-- =============================================
-- constants and globals
-- =============================================

-- time variable: incremented each frame
-- used to animate the plasma by shifting the sine waves
t = 0

-- frequency multipliers for the four plasma terms
-- these control how "tight" the wave patterns are
-- larger values = tighter/more detailed patterns
-- smaller values = broader, smoother patterns
f1 = 0.08   -- horizontal wave frequency
f2 = 0.06   -- vertical wave frequency
f3 = 0.04   -- diagonal wave frequency
f4 = 0.05   -- radial (circular) wave frequency

-- speed multipliers for time-based animation
-- each term animates at a different speed
-- for visual variety
s1 = 1.0    -- horizontal wave speed
s2 = 0.7    -- vertical wave speed
s3 = 0.5    -- diagonal wave speed
s4 = 0.3    -- radial wave speed

-- tunnel ring parameters
ring_spacing = 10  -- pixels between concentric circles
ring_count = 7     -- how many rings to draw

-- number of radial symmetry lines
num_radials = 8

-- =============================================
-- _init() runs once at startup
-- =============================================
-- for this demo, there's very little to initialize.
-- everything is computed fresh each frame.

function _init()
  t = 0
  -- that's it! the plasma is entirely procedural,
  -- meaning it's generated from math formulas
  -- rather than stored data.
end

-- =============================================
-- _update() runs 30 times per second
-- =============================================
-- the only thing we need to update is the time.
-- everything else is drawn procedurally in _draw().

function _update()
  -- increment time by a small amount each frame
  -- 0.016 is approximately 1/60 (for smooth animation)
  -- we use a fixed timestep so the animation speed
  -- doesn't depend on frame rate.
  t += 0.016

  -- slowly drift the frequencies over time
  -- this creates ever-changing patterns so the
  -- demo never looks exactly the same twice
  f1 = 0.08 + sin(t * 0.1) * 0.02
  f2 = 0.06 + cos(t * 0.08) * 0.02
  -- note: we use pico-8's sin/cos which take 0-1 angles
  -- but here we're passing arbitrary values, which wraps
  -- automatically (sin(1.5) = sin(0.5) in pico-8)
end

-- =============================================
-- _draw() renders the entire frame
-- =============================================
-- this is the heart of the demo!
-- we render at HALF RESOLUTION (64x64 pixels)
-- and draw 2x2 pixel blocks. this is essential
-- because computing plasma for all 128x128 = 16384
-- pixels would be too slow for pico-8's cpu.
-- at 64x64 = 4096 pixels, we only do 1/4 the work!

function _draw()
  -- no cls() needed -- we're filling every pixel anyway

  -- =============================================
  -- part 1: the plasma effect
  -- =============================================
  -- iterate over a 64x64 grid (half resolution)
  -- for each point, compute the plasma value
  -- then map it to a color

  for py = 0, 63 do
    for px = 0, 63 do
      -- ---- the plasma formula ----
      -- this is the classic 4-term plasma:
      --
      --   v = sin(x * f1 + t)           -- horizontal waves
      --     + sin(y * f2 + t * 0.7)     -- vertical waves
      --     + sin((x+y) * f3 + t * 0.5) -- diagonal waves
      --     + sin(sqrt(x^2+y^2) * f4 + t * 0.3) -- radial waves!
      --
      -- each sin() returns a value from -1 to +1.
      -- BUT! pico-8's sin() returns -1 to +1 too,
      -- unlike standard math sin which is also -1 to +1.
      -- so our sum ranges from -4 to +4.
      --
      -- the magic: by adding waves in different directions
      -- (horizontal, vertical, diagonal, radial), we get
      -- complex interference patterns that look organic.

      -- calculate distance from center for the radial term
      -- we offset by 32 since our grid is 64x64
      local dx = px - 32
      local dy = py - 32
      -- sqrt(dx^2 + dy^2) = distance from center
      -- this creates circular patterns
      local dist = sqrt(dx * dx + dy * dy)

      -- compute the four plasma terms
      -- each term is a sin() with position * frequency + time * speed
      local v1 = sin(px * f1 + t * s1)
      local v2 = sin(py * f2 + t * s2)
      local v3 = sin((px + py) * f3 + t * s3)
      local v4 = sin(dist * f4 + t * s4)

      -- sum the terms: total range is -4 to +4
      local v = v1 + v2 + v3 + v4

      -- ---- map plasma value to color ----
      -- we need to convert the -4..+4 range to 0..15
      -- (pico-8 has 16 colors indexed 0-15)
      --
      -- formula: (v + 4) maps -4..+4 to 0..8
      -- multiply by 1.875 to stretch to 0..15
      -- flr() rounds down to get an integer
      -- % 16 wraps around (safety measure)
      local c = flr((v + 4) * 1.875) % 16

      -- ---- draw a 2x2 pixel block ----
      -- since we're at half resolution, each "pixel"
      -- is actually a 2x2 block on screen.
      -- rectfill(x0, y0, x1, y1, color) draws a filled rectangle.
      -- this is the "half-res trick" that makes the
      -- demo fast enough to run on pico-8!
      rectfill(px * 2, py * 2, px * 2 + 1, py * 2 + 1, c)
    end
  end

  -- =============================================
  -- part 2: tunnel overlay (concentric circles)
  -- =============================================
  -- draw concentric circles from the center outward.
  -- their colors shift over time, creating a "tunnel"
  -- that appears to zoom toward you.
  --
  -- circ(cx, cy, radius, color) draws a circle outline.
  -- the center is always (64, 64) -- the screen center.

  for i = 1, ring_count do
    -- calculate ring radius
    -- add a time-based offset so rings appear to "pulse"
    local r = i * ring_spacing + sin(t * 0.5) * 4

    -- calculate ring color: offset by time for cycling
    -- flr() rounds down, % 16 wraps to valid palette range
    local ring_col = flr(i * 2 + t * 5) % 16

    -- skip color 0 (black, invisible on dark backgrounds)
    -- and use the ring color directly
    if ring_col == 0 then ring_col = 1 end

    -- draw the circle ring
    circ(64, 64, r, ring_col)
  end

  -- =============================================
  -- part 3: radial symmetry lines
  -- =============================================
  -- draw lines from the center outward at equal angles.
  -- these create a radial symmetry pattern like
  -- spokes on a wheel.
  --
  -- with 8 lines, we get 8-fold rotational symmetry:
  -- rotate by 45 degrees (1/8 turn) and it looks the same.
  --
  -- we draw them in very dark colors so they're subtle
  -- and don't overwhelm the plasma effect.

  for i = 0, num_radials - 1 do
    -- calculate the angle for this line
    -- pico-8 angles are 0-1, so i/8 gives us
    -- 0, 0.125, 0.25, 0.375, 0.5, 0.625, 0.75, 0.875
    -- (= 0, 45, 90, 135, 180, 225, 270, 315 degrees)
    local angle = i / num_radials + t * 0.02
    -- adding t*0.02 makes the lines slowly rotate,
    -- which looks mesmerizing

    -- calculate endpoint 60 pixels from center
    -- cos(a) gives x component, sin(a) gives y component
    -- this is the polar-to-cartesian conversion:
    --   x = center_x + cos(angle) * radius
    --   y = center_y + sin(angle) * radius
    local ex = 64 + cos(angle) * 60
    local ey = 64 + sin(angle) * 60

    -- draw the line in a subtle dark color
    -- color 1 = dark navy (barely visible over plasma)
    -- color 2 = dark purple (slightly more visible)
    local line_col = 1
    if i % 2 == 0 then line_col = 2 end
    line(64, 64, ex, ey, line_col)
  end

  -- =============================================
  -- part 4: center highlight
  -- =============================================
  -- a small bright dot at the center adds a focal point
  -- circfill draws a filled circle
  local center_col = 7 + flr(sin(t * 2) * 2)
  -- this oscillates between colors 5-9
  center_col = mid(5, center_col, 9)
  circfill(64, 64, 2, center_col)

  -- =============================================
  -- part 5: title overlay
  -- =============================================
  -- draw the title at the top with a dark backing
  -- so it's readable over the plasma
  rectfill(26, 0, 102, 8, 0)
  print("plasma vortex", 32, 2, 7)
end

-- =============================================
-- end of plasma vortex
-- =============================================
-- the demoscene tradition:
--   starting in the 1980s on commodore 64,
--   amiga, and atari st, programmers competed
--   to create the most impressive visual effects
--   within strict hardware limits. these "demos"
--   pushed every trick possible:
--
--   - lookup tables (pre-computed sin/cos)
--   - half-resolution rendering (like we do here!)
--   - palette cycling (shifting colors over time)
--   - unrolled loops (for maximum speed)
--
--   the plasma effect is one of the most iconic
--   demo effects. it works because adding sine
--   waves in different directions creates complex
--   "interference patterns" -- the same physics
--   that makes ripples in a pond create beautiful
--   patterns when they overlap.
--
-- the math breakdown:
--   sin(x * freq + time)
--   - x * freq: higher freq = tighter waves
--   - + time: shifts the wave over time = animation
--   - sin() returns -1 to +1: smooth oscillation
--
--   adding 4 terms with different x/y/diagonal/radial
--   inputs creates a rich 2d pattern that evolves
--   smoothly over time. the sqrt(x^2+y^2) term
--   is special: it creates CIRCULAR waves from the
--   center, which is what gives the effect its
--   characteristic radial symmetry.
