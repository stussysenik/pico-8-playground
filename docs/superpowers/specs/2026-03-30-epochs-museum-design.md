# Epochs — Interactive Computing History Museum

## Context

This project creates an interactive web museum that showcases the evolution of personal computing through playable retro applications. Visitors scroll through a timeline from 1970s TI calculators through 1980s–90s fantasy consoles to modern WebGPU shader art. Each era features 3 unique apps that play to the platform's strengths, built with educational code comments that teach both the platform and the historical context. The unifying thread is **symmetric art** — from monochrome fractals to GPU-rendered geometry.

```mermaid
mindmap
  root((Epochs Museum))
    Era 1: The Dawn
      TI Calculator
        Fractal Explorer
        Mirror Serpent
        Symmetric Spirograph
    Era 2: Golden Age
      PICO-8
        Crystal Symmetry Engine
        Reflecta
        Plasma Vortex
    Era 3: Renaissance
      TIC-80
        Symmetra Cards
        Tessellation Lab
        Waveform Mirror
    Era 4: Frontier
      WebGPU Museum
        Timeline Shell
        Shader Gallery
        Live Embeds
        Code Panels
```

---

## Architecture

### Repository Structure

```
pico-8-playground/
├── README.md                    # Project overview with screenshots
├── ti-calculator/               # Era 1: TI-BASIC apps
│   ├── fractal-explorer/
│   │   ├── fractal.8xp          # Compiled TI-BASIC program
│   │   ├── fractal.bas          # Source code (readable text)
│   │   ├── README.md            # App docs + screenshot
│   │   └── screenshot.png
│   ├── mirror-serpent/
│   │   ├── serpent.bas
│   │   ├── README.md
│   │   └── screenshot.png
│   └── symmetric-spirograph/
│       ├── spirograph.bas
│       ├── README.md
│       └── screenshot.png
├── pico-8/                      # Era 2: PICO-8 carts
│   ├── crystal-symmetry/
│   │   ├── crystal.p8           # PICO-8 cart (Lua + sprites + SFX)
│   │   ├── README.md
│   │   └── screenshot.png
│   ├── reflecta/
│   │   ├── reflecta.p8
│   │   ├── README.md
│   │   └── screenshot.png
│   └── plasma-vortex/
│       ├── plasma.p8
│       ├── README.md
│       └── screenshot.png
├── tic-80/                      # Era 3: TIC-80 carts
│   ├── symmetra-cards/
│   │   ├── symmetra.tic         # TIC-80 cart
│   │   ├── symmetra.lua         # Source (readable)
│   │   ├── README.md
│   │   └── screenshot.png
│   ├── tessellation-lab/
│   │   ├── tessellation.tic
│   │   ├── tessellation.lua
│   │   ├── README.md
│   │   └── screenshot.png
│   └── waveform-mirror/
│       ├── waveform.tic
│       ├── waveform.lua
│       ├── README.md
│       └── screenshot.png
├── museum/                      # Era 4: WebGPU museum site
│   ├── index.html               # Entry point
│   ├── src/
│   │   ├── main.js              # App bootstrap, timeline controller
│   │   ├── timeline.js          # Scroll-based timeline navigation
│   │   ├── transitions.js       # WebGPU shader transitions between eras
│   │   ├── embeds.js            # PICO-8/TIC-80/TI embed loaders
│   │   ├── code-panels.js       # Slide-out annotated source viewer
│   │   └── shaders/
│   │       ├── crt.wgsl         # CRT scanline effect
│   │       ├── pixelate.wgsl    # Pixel dissolution transition
│   │       ├── fractal.wgsl     # Real-time Mandelbrot zoom
│   │       ├── particles.wgsl   # Symmetric GPU particle system
│   │       └── geometry.wgsl    # Symmetric geometry shader art
│   ├── assets/
│   │   ├── fonts/               # Monospace fonts per era
│   │   └── screenshots/         # App screenshots for loading states
│   └── style.css                # Era-specific themes
└── docs/
    └── superpowers/
        └── specs/
            └── this file
```

---

## Era 1: The Dawn — TI Calculator (1975–1985)

### Platform Constraints
- **Resolution:** 96×64 pixels (TI-83/84), monochrome
- **Language:** TI-BASIC
- **Input:** Keypad (arrow keys, ENTER, 2ND, numbers)
- **No sprites, no sound** — pure math and text rendering

### App 1: Fractal Explorer

**What it does:** Renders the Mandelbrot set on the graphing screen. Arrow keys pan, +/- zoom. Escape iterations determine whether a pixel is plotted (in-set) or left blank (escaped), creating the classic fractal silhouette.

**Symmetry angle:** The Mandelbrot set has perfect bilateral symmetry along the real axis. Exploiting this by only computing the top half and mirroring with `Pt-On(` cuts render time in half.

**Technical approach:**
- Use `Pt-On(` for pixel-by-pixel rendering on the graphing screen
- Complex number iteration: `z = z² + c`
- Escape-time algorithm with 20 max iterations
- Threshold rendering: plot pixel if iteration count = max (in set), skip otherwise
- Mirror optimization: compute y ≥ 0, copy to y < 0 via symmetric `Pt-On(` calls

**Educational value:** Complex numbers, iteration, computational limits of early hardware, why fractals are infinitely detailed.

### App 2: Mirror Serpent

**What it does:** A snake game where you control one snake on the left half; its mirror twin moves in perfect horizontal reflection on the right. Food spawns symmetrically. Your twin must survive too — if either snake hits a wall or itself, game over.

**Symmetry angle:** Every move you make is reflected. Strategy emerges from thinking about both snakes simultaneously.

**Technical approach:**
- 48×64 playable half-screen (mirrored to full 96×64)
- Linked list snake body using TI-BASIC lists
- `getKey` for input polling
- Real-time game loop (as fast as TI-BASIC allows ~5 FPS)
- Score based on food eaten, displayed on home screen after game over

**Educational value:** Game loops, coordinate mirroring, data structures in constrained languages, why early games were slow.

### App 3: Symmetric Spirograph

**What it does:** Parametric spirograph engine. Adjust two gear ratios (R, r) and pen offset (d) with arrow keys. Draws Lissajous-family curves in real-time, line by line.

**Symmetry angle:** Spirograph curves have N-fold rotational symmetry determined by the gear ratio. The app teaches this relationship: ratio 3:1 = 3-fold, 5:2 = 5-fold, etc.

**Technical approach:**
- Parametric equations: `x = (R-r)cos(t) + d*cos((R-r)t/r)`, `y = (R-r)sin(t) + d*sin((R-r)t/r)`
- `Line(` command for smooth drawing
- Parameters displayed in top-left corner
- Adjustable with number keys
- Clear and redraw on parameter change

**Educational value:** Parametric equations, trigonometry, gear ratios, how physical Spirograph toys encode math.

---

## Era 2: Golden Age — PICO-8 (1985–1995)

### Platform Constraints
- **Resolution:** 128×128 pixels
- **Colors:** 16 fixed palette
- **Language:** Lua (with 8192 token limit)
- **Sprites:** 128 8×8 sprites
- **Sound:** 4 channels, 64 SFX slots
- **Input:** D-pad + 2 buttons (O/X)

### App 4: Crystal Symmetry Engine

**What it does:** Interactive crystal growth generator. Start with a seed point at center. Crystals branch outward with N-fold rotational symmetry (adjustable 3–12 fold). Each frame extends branches by one pixel. Branches can fork probabilistically. Arrow keys control fold count and growth speed. X creates a manual branch point. Z resets with new random seed.

**Symmetry angle:** N-fold rotational symmetry. Visually resembles snowflakes (6-fold), starfish (5-fold), or flowers (8-fold). Each crystal is unique but perfectly symmetric.

**Technical approach:**
- Store branches as angle/length pairs in a Lua table
- Each frame: extend active branches, check fork probability
- Draw using `line()` in polar coordinates, rotated N times
- Particle sparkle effect at branch tips using `pset()`
- Color cycling: branches start bright, fade as they age
- Background: deep navy (#1d2b53) for contrast

**Educational value:** L-systems, polar coordinates, recursive data structures, how nature builds crystals and snowflakes.

### App 5: Reflecta

**What it does:** A puzzle game about completing symmetric patterns. Left side shows a pattern of colored blocks. Right side is partially filled — you must place the missing blocks to complete the mirror image. 20+ levels progressing through symmetry types:
- Levels 1–7: Horizontal reflection (mirror across Y axis)
- Levels 8–14: Vertical reflection (mirror across X axis)
- Levels 15–18: Rotational symmetry (180°)
- Levels 19–20: Glide reflection (mirror + translate)

**Symmetry angle:** The core mechanic IS symmetry. Players develop intuition for symmetry transforms through gameplay.

**Technical approach:**
- Levels stored as Lua tables: `{pattern={...}, missing={...}, symmetry_type="reflect_y"}`
- Cursor controlled by d-pad, piece placement with X
- Validation function per symmetry type
- Star rating: 3 stars = no mistakes, 2 = 1 mistake, 1 = completed
- Minimal UI: pattern fills most of the 128×128 screen
- Sound effects for correct/incorrect placement

**Educational value:** Game state management, tile maps, symmetry transforms as functions, level design as data.

### App 6: Plasma Vortex

**What it does:** A real-time demoscene plasma effect with concentric symmetric tunnel rings overlaid. Colors cycle continuously through the full PICO-8 palette. No interaction needed — it's a mesmerizing screensaver/demo. Parameters drift over time for infinite variation.

**Symmetry angle:** Radial symmetry from the tunnel rings. Plasma patterns have translational symmetry. Combined: a hypnotic symmetric light show.

**Technical approach:**
- Plasma: `color = sin(x*freq1 + t) + sin(y*freq2 + t) + sin((x+y)*freq3 + t)`
- Map float result to palette index (0–15)
- Tunnel overlay: concentric circles drawn with `circ()`, colors offset by time
- Render at half-res (64×64) and scale up via `sspr()` for performance
- Sin lookup table pre-computed for speed
- Frame counter for time-based animation

**Educational value:** Trigonometric functions for graphics, palette cycling, lookup tables for performance, how 90s demos created "impossible" effects.

---

## Era 3: Renaissance — TIC-80 (1995–2005)

### Platform Constraints
- **Resolution:** 240×136 pixels
- **Colors:** 16 (Sweetie-16 palette)
- **Language:** Lua (or JS, Fennel, etc.)
- **Sprites:** 256 8×8 sprites + 256 8×8 tiles
- **Sound:** 4 channels with waveform editor
- **Input:** D-pad + 4 buttons (A/B/X/Y)

### App 7: Symmetra Cards

**What it does:** A Balatro-inspired card game where the twist is symmetric art scoring. You draw 5 cards from a 52-card deck. Each card has a symmetric pixel art suit design. Score poker hands normally, BUT: if your card arrangement forms a visual symmetry pattern (mirror pair, rotational set, full palindrome), you get a multiplier bonus.

**Symmetry angle:** Card suit designs are themselves symmetric (hearts, diamonds have bilateral symmetry). Bonus scoring rewards symmetric hand arrangements.

**Technical approach:**
- 52-card deck: 4 suits × 13 ranks, stored as `{suit, rank}` pairs
- Card sprites: 16×24 pixels each, drawn with symmetric suit art
- Hand evaluation: standard poker + symmetry bonus checker
- Symmetry bonus: check if card arrangement mirrors (A-B-C-B-A pattern)
- UI: cards at bottom, score at right, round counter top
- 8 rounds per game, target score increases each round
- Simple state machine: DEAL → SELECT → SCORE → next round

**Educational value:** State machines, sprite design, scoring algorithms, UI layout, how card games work computationally.

### App 8: Tessellation Lab

**What it does:** Interactive tessellation explorer. Switch between tiling types with Z:
1. **Regular hexagons** — classic honeycomb
2. **Penrose tiles** (P3 rhombus) — aperiodic, never-repeating
3. **Islamic star pattern** — 8-pointed stars with interlocking geometry
4. **Escher-style** — simple shape that tiles by translation

Arrow keys pan the view. X cycles tile colors. Y toggles wireframe/filled. C exports current view as a sprite sheet to TIC-80's sprite memory.

**Symmetry angle:** Each tiling type demonstrates a different symmetry group. Hexagons: 6-fold rotational + translational. Penrose: 5-fold local symmetry, no translational. Islamic stars: 8-fold rotational + reflection.

**Technical approach:**
- Hex grid: offset coordinates, `hex_to_pixel()` conversion
- Penrose: subdivision algorithm (inflate-and-subdivide)
- Islamic star: construct from overlapping regular polygons
- Render using `tri()` and `line()` primitives
- Pan offset stored as camera position
- Color palette cycling through Sweetie-16

**Educational value:** Coordinate systems, procedural generation, wallpaper groups, why Islamic architecture uses these patterns, aperiodic tilings.

### App 9: Waveform Mirror

**What it does:** A chiptune music visualizer. Plays a built-in 4-channel melody using TIC-80's sound engine. Waveforms are visualized in real-time, mirrored across both the horizontal (left/right channels) and vertical (waveform reflection) axes. Frequency spectrum bars mirror from center outward.

**Symmetry angle:** Double-axis mirror symmetry. Audio waveforms reflected vertically. Stereo channels mirrored horizontally. Spectrum bars grow symmetrically from center.

**Technical approach:**
- Use TIC-80's `sfx()` and `music()` APIs for playback
- Read waveform data from sound registers
- Draw waveform as polyline, then draw inverted copy below
- Split screen at center for L/R channel display
- Frequency bars: sample amplitude at different frequency bands
- Color-code: warm colors (left), cool colors (right)
- Built-in melody: compose a short symmetric loop (melody mirrors at midpoint)

**Educational value:** Sound APIs, waveform visualization, stereo audio concepts, how chiptune music is structured.

---

## Era 4: The Frontier — WebGPU Museum (2025+)

### Technology Stack
- **Rendering:** WebGPU (WGSL shaders)
- **Framework:** Vanilla JS (no framework — keep it lean)
- **Embeds:** PICO-8 HTML export, TIC-80 HTML export, custom TI-BASIC interpreter
- **Layout:** CSS Grid + scroll-snap for timeline sections

### Museum Shell

**Timeline navigation:** Horizontal scroll with scroll-snap. Each era is a full-viewport section styled to its decade. Scroll indicator shows current position on the timeline. Era dots glow as you approach them.

**Era room styling:**
- **The Dawn (TI):** Dark background, green-on-dark-green text, calculator button aesthetic, CRT scanline overlay
- **Golden Age (PICO-8):** Deep navy background (#1d2b53), neon pink accents (#ff77a8), chunky pixel borders
- **Renaissance (TIC-80):** Dark charcoal (#1a1c2c), warm amber accents (#ffcd75), slightly more refined pixel art
- **Frontier (WebGPU):** Near-black (#0a0a1a), neon green (#00ffaa) accents, smooth anti-aliased geometry, shader backgrounds

### Shader Transitions

Between each era, a WebGPU compute shader runs a visual transition:
1. **Dawn → Golden Age:** Green phosphor dots dissolve into PICO-8 color pixels
2. **Golden Age → Renaissance:** Pixel grid refines, resolution visually increases
3. **Renaissance → Frontier:** Pixels smooth into vectors, anti-aliasing appears, glow effects emerge

### Live Embeds

Each app card in its era room can be clicked to expand into a playable embed:
- **PICO-8:** Uses the official HTML export player (128×128 canvas, scaled up)
- **TIC-80:** Uses the official HTML export player (240×136 canvas, scaled up)
- **TI Calculator:** A custom JavaScript TI-BASIC interpreter rendering to a `<canvas>` with the green LCD aesthetic

### WebGPU Shader Gallery (Frontier Room)

The Frontier room is its own showcase with 3 real-time shader demos:
1. **Fractal Zoom** — Infinite Mandelbrot zoom rendered on GPU, symmetric and smooth
2. **Particle Symmetry** — 100K+ GPU particles forming symmetric patterns (snowflakes, stars)
3. **Geometric Pulse** — Animated symmetric geometry (rotating polygons, breathing shapes) with bloom

### Code & Learn Panels

Every app has a "View Code" button that opens a slide-out panel with:
- Syntax-highlighted source code
- Inline annotations explaining key techniques
- "Why this matters" context about the historical era
- Links to learn more (PICO-8 wiki, TI-BASIC docs, etc.)

---

## GitHub Deliverables

### README.md
- Hero image: composite screenshot of all four eras side by side
- Project description: what Epochs is and why
- Screenshot gallery: one per app (12 total)
- "Try it live" link to deployed museum
- Per-era sections with app descriptions
- Technical stack summary
- How to run locally
- Credits and inspiration (including the TIC-80 Balatro demake)

### Screenshots
- Each app gets a carefully composed screenshot showing symmetric art
- Museum gets 3 screenshots: overview, era room, expanded app
- Total: ~15 screenshots

---

## Code Style

All code across all platforms follows these principles:
- **Educational comments:** Every non-obvious line gets a comment explaining what AND why
- **Beginner-friendly:** Variables have descriptive names, not single letters
- **Symmetric code structure:** Where possible, code itself mirrors its symmetric output (e.g., drawing the left half, then reflecting)
- **Progressive complexity:** Within each app, simpler functions come first

---

## Verification Plan

1. **TI Calculator apps:** Test in jsTIfied (online TI-84 emulator) or CEmu
2. **PICO-8 apps:** Test in PICO-8 runtime or Education Edition (free web version)
3. **TIC-80 apps:** Test in TIC-80 web player at tic80.com
4. **Museum site:** Test in Chrome/Edge (WebGPU support), verify all embeds load, verify shader transitions render, verify timeline scroll-snap works
5. **Screenshots:** Capture from running apps, not mockups
6. **Cross-browser:** Museum gracefully degrades in non-WebGPU browsers (shows static screenshots instead of shader effects)
