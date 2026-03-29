# Tessellation Lab

An **interactive tessellation explorer** for TIC-80 with 4 different tiling modes, each demonstrating a unique type of mathematical symmetry.

![Screenshot](screenshot.svg)

## What Is a Tessellation?

A tessellation (or tiling) is a pattern of shapes that covers a flat surface with **no gaps and no overlaps**. Think of floor tiles, honeycomb, or the intricate patterns in Islamic architecture. Mathematicians classify tilings by their **symmetry groups** — the set of transformations (rotations, reflections, translations) that map the pattern onto itself.

## The Four Tiling Modes

### 1. Hexagonal Honeycomb
The classic honeycomb pattern used by bees. Regular hexagons tile the plane with **6-fold rotational symmetry** plus translational symmetry. This is the most efficient way to partition a plane into equal areas with minimum perimeter — which is why bees use it! (This was conjectured by ancient Greeks and proven mathematically in 1999.)

Uses **offset coordinates**: every other column is shifted down by half a hex height to make the hexagons interlock.

### 2. Penrose Tiling (P3)
The most mathematically fascinating mode! Penrose tiles have **5-fold local symmetry** but **never repeat** — no matter how far you extend the pattern, you will never find a translating copy of itself. This is called an **aperiodic tiling**.

Generated using the **inflate-and-subdivide** algorithm:
1. Start with 10 triangles forming a decagon
2. Split each triangle into smaller triangles using golden-ratio proportions
3. Repeat 3 times for detail

Penrose tiles are connected to **quasicrystals** — a form of matter that has ordered but non-periodic atomic structure. Dan Shechtman won the 2011 Nobel Prize in Chemistry for discovering quasicrystals, and Penrose tilings are their 2D analog.

### 3. Islamic 8-Star
Islamic geometric art creates stunning patterns from simple construction rules. The 8-pointed star (octagram) is made from **two overlapping squares**, one rotated 45 degrees relative to the other. These stars tile by translation, creating patterns with the **p4m symmetry group** (4-fold rotation + 4 mirror axes).

You can see this pattern in:
- The Alhambra palace in Granada, Spain
- The Great Mosque of Cordoba
- Countless mosques and palaces across the Islamic world

### 4. L-Shape Translation Tiling
The simplest tiling mode: an L-shaped piece (like the Tetris L-block) tiles the plane using **only translations** — no rotations or reflections needed. This demonstrates that even asymmetric shapes can tile if arranged cleverly. The L-shape is also a **rep-tile**: four copies can form a larger version of the same shape.

## Controls

| Button | Action |
|--------|--------|
| Arrow Keys | Pan the camera (scroll around) |
| A | Cycle through 4 tiling modes |
| B | Cycle tile fill color |
| X | Toggle wireframe / filled mode |

## Technical Details

- **Penrose tiles** are pre-computed at startup (3 levels of subdivision = ~750 triangles)
- **Camera system** offsets all tile positions for smooth panning
- **Culling optimization** skips tiles that are off-screen
- **All graphics** drawn with code primitives (tri, line, rect) — no sprites

## Running

Load `tessellation.lua` in TIC-80 (desktop app or [tic80.com](https://tic80.com)):
1. Open TIC-80
2. Type `load tessellation.lua` in the console
3. Type `run` to explore

## What You'll Learn

- **Trigonometry for graphics** — sin/cos compute polygon vertices
- **Hexagonal grids** — offset coordinate systems
- **Subdivision algorithms** — inflate-and-subdivide for Penrose tiles
- **The Golden Ratio** — appears naturally in Penrose tile proportions
- **Symmetry groups** — how mathematicians classify repeating patterns
- **Camera/viewport systems** — panning an infinite world on a finite screen
