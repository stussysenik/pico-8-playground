# Crystal Symmetry Engine

An interactive N-fold crystal growth generator for PICO-8. Watch fractal crystals grow with perfect rotational symmetry -- like snowflakes, starfish, or flowers.

![Crystal Symmetry Screenshot](screenshot.svg)

## Controls

| Button | Action |
|--------|--------|
| Left/Right Arrows | Change fold count (3-12) |
| Up/Down Arrows | Adjust growth speed |
| X | Force new branches at all tips |
| Z | Reset and grow a new crystal |

## What It Does

Starting from a single seed point at the center of the screen, crystal branches grow outward one pixel at a time. Each branch can probabilistically fork into child branches, creating an ever-more-complex fractal tree. The magic happens when every branch is drawn **N times**, each rotated evenly around the center -- this creates N-fold rotational symmetry.

- **6-fold** (default): Snowflake-like patterns. Real snowflakes have 6-fold symmetry because water molecules bond at 60-degree angles!
- **5-fold**: Starfish and sea urchin patterns.
- **3-fold**: Triangular, like some crystal lattices.
- **8-fold or higher**: Flower-like mandala patterns.

## How It Works

### The Branch Data Structure

Each branch is stored as a Lua table:

```lua
{
  angle = 0.25,    -- direction (PICO-8 uses 0-1, not 0-360!)
  len = 15,        -- current length in pixels
  max_len = 22,    -- target length
  gen = 2,         -- generation (1=trunk, 2=first fork, ...)
  color = 12,      -- PICO-8 palette color (0-15)
  px = 64, py = 64,-- parent position (branch starts here)
  children = {},   -- child branches (recursive structure)
  active = true,   -- still growing?
  forked = false   -- has it spawned children?
}
```

### N-Fold Symmetry

To draw a branch with N-fold symmetry, we draw it N times, each rotated by `i/N` turns:

```lua
for i = 0, n_fold - 1 do
  local rotation = i / n_fold  -- evenly spaced: 0/6, 1/6, 2/6, ...
  -- rotate the branch start and end points around center
  -- then draw the rotated line
end
```

### PICO-8 Angle System

PICO-8 uses angles from 0 to 1 (a full circle), **not** 0 to 360 degrees or 0 to 2pi radians. This is actually elegant:
- `0` = right
- `0.25` = up
- `0.5` = left
- `0.75` = down

So `i/n_fold` gives perfectly spaced angles around the circle.

### L-Systems and Crystal Growth

This program is inspired by **L-systems** (Lindenmayer systems), a formal grammar used to model plant growth. The basic idea:

1. Start with an initial branch (the "axiom")
2. Each branch grows to its maximum length
3. At the tip, branches may fork into children (the "production rule")
4. Children grow and may fork again (recursion!)
5. Repeat until maximum depth is reached

Real crystals grow similarly: atoms attach to existing crystal faces at specific angles determined by the crystal's molecular structure. The branching angles and symmetry order in this program are analogous to those molecular constraints.

### Color Fading

Branches change color by generation:
- Generation 1: Blue (color 12)
- Generation 2: Lavender (color 13)
- Generation 3: Light gray (color 6)
- Generation 4: Pink (color 14)
- Generation 5: Peach (color 15)

This creates a natural "fading from center" effect that makes the crystal structure visible.

## Running This Cart

### In PICO-8 (if you own it)
1. Copy `crystal.p8` to your PICO-8 carts folder
2. Launch PICO-8
3. Type `load crystal` and press Enter
4. Type `run` and press Enter

### In the PICO-8 Education Edition (free)
1. Visit [education.pico-8.com](https://www.pico-8.com/p/education)
2. Open the code editor
3. Paste the contents of the `__lua__` section
4. Click Run

## PICO-8 Color Palette Reference

| # | Color | Hex |
|---|-------|-----|
| 0 | Black | #000000 |
| 1 | Dark Navy | #1d2b53 |
| 2 | Dark Purple | #7e2553 |
| 3 | Dark Green | #008751 |
| 4 | Brown | #ab5236 |
| 5 | Dark Gray | #5f574f |
| 6 | Light Gray | #c2c3c7 |
| 7 | White | #fff1e8 |
| 8 | Red | #ff004d |
| 9 | Orange | #ffa300 |
| 10 | Yellow | #ffec27 |
| 11 | Green | #00e436 |
| 12 | Blue | #29adff |
| 13 | Lavender | #83769c |
| 14 | Pink | #ff77a8 |
| 15 | Peach | #ffccaa |
