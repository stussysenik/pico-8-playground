# Plasma Vortex

A real-time demoscene plasma effect with symmetric tunnel overlay for PICO-8. No interaction needed -- just watch the mesmerizing colors flow.

![Plasma Vortex Screenshot](screenshot.svg)

## What It Does

This is a **demo** -- a non-interactive program that showcases visual programming techniques. It combines three classic demoscene effects:

1. **Plasma**: Flowing color patterns made by adding sine waves together
2. **Tunnel**: Concentric circles that pulse outward from the center
3. **Radial Lines**: Slowly rotating lines creating 8-fold symmetry

The result is a hypnotic, ever-changing display of color and symmetry.

## How the Plasma Works

### The Formula

The classic plasma formula adds four sine waves together:

```
v = sin(x * f1 + t)              -- horizontal waves
  + sin(y * f2 + t * 0.7)        -- vertical waves
  + sin((x+y) * f3 + t * 0.5)    -- diagonal waves
  + sin(sqrt(x^2 + y^2) * f4 + t * 0.3)  -- radial waves
```

Each `sin()` returns a value from -1 to +1, so the sum ranges from -4 to +4. We map this to a PICO-8 palette color (0-15).

### Why Each Term Matters

| Term | What It Creates |
|------|----------------|
| `sin(x * f1 + t)` | Vertical stripes that scroll horizontally |
| `sin(y * f2 + t)` | Horizontal stripes that scroll vertically |
| `sin((x+y) * f3 + t)` | Diagonal stripes at 45 degrees |
| `sin(sqrt(x^2+y^2) * f4 + t)` | Circular ripples from center |

When these overlap, they create complex **interference patterns** -- the same physics that makes ripples in a pond create beautiful designs when they meet.

### The Half-Resolution Trick

Computing the plasma formula for every pixel on a 128x128 screen means 16,384 sine calculations per frame. That's too much for PICO-8's CPU!

The solution: render at **half resolution** (64x64 = 4,096 calculations) and draw each "pixel" as a 2x2 block:

```lua
for py = 0, 63 do
  for px = 0, 63 do
    local c = compute_plasma(px, py)
    rectfill(px*2, py*2, px*2+1, py*2+1, c)  -- 2x2 block
  end
end
```

This is 4x less work for a barely noticeable quality difference. Demoscene coders have used this trick since the 1980s!

### Color Mapping

The plasma value (-4 to +4) is mapped to PICO-8's 16-color palette:

```lua
local c = flr((v + 4) * 1.875) % 16
```

- `v + 4` shifts the range to 0-8
- `* 1.875` stretches to 0-15
- `flr()` rounds down to an integer
- `% 16` wraps around for safety

### Drifting Frequencies

The frequencies slowly drift over time:

```lua
f1 = 0.08 + sin(t * 0.1) * 0.02
```

This means the plasma pattern never repeats exactly -- it evolves continuously.

## The Demoscene Tradition

The **demoscene** is a computer art subculture that originated in the 1980s. Programmers ("coders") compete to create the most impressive audio-visual presentations ("demos") within strict hardware constraints.

### Key demoscene techniques used in this program:

- **Plasma effect** (early 1990s): Adding sine waves for smooth color patterns
- **Half-resolution rendering**: Trading resolution for speed
- **Palette cycling**: Shifting colors over time for animation
- **Procedural generation**: Creating visuals from math, not stored data
- **Tunnel effect**: Concentric circles creating depth illusion

### Historical context

The plasma effect became famous on the **Amiga** and **Atari ST** computers in the early 1990s. Coders like those in groups such as Future Crew, Fairlight, and Scoopex pushed these machines far beyond their intended capabilities. A plasma that ran smoothly at 50fps on a 7 MHz processor was considered an impressive achievement.

PICO-8's constraints (128x128 screen, limited CPU) create a similar challenge -- making the half-resolution trick just as relevant today as it was in 1992.

## Technical Notes

### Performance

- Renders at 64x64 (half resolution) using 2x2 `rectfill()` blocks
- 4 `sin()` calls per pixel = 16,384 sin() calls per frame
- Tunnel rings and radial lines add minimal overhead
- Frequencies drift slowly to prevent pattern repetition

### PICO-8 Specifics

- `sin()` and `cos()` use 0-1 angle range (not 0-2pi)
- `sin()` returns -1 to +1 (same range as standard math)
- `rectfill()` is used for the 2x2 upscaled pixels
- `circ()` draws circle outlines for tunnel rings
- `line()` draws radial symmetry lines

## Running This Cart

### In PICO-8 (if you own it)
1. Copy `plasma.p8` to your PICO-8 carts folder
2. Launch PICO-8
3. Type `load plasma` and press Enter
4. Type `run` and press Enter

### In the PICO-8 Education Edition (free)
1. Visit [education.pico-8.com](https://www.pico-8.com/p/education)
2. Open the code editor
3. Paste the contents of the `__lua__` section
4. Click Run
