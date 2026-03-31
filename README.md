```
  ______ _____   ____   _____ _    _ _____
 |  ____|  __ \ / __ \ / ____| |  | / ____|
 | |__  | |__) | |  | | |    | |__| \___  \
 |  __| |  ___/| |  | | |    |  __  |___) |
 | |____| |    | |__| | |____| |  | |____/ |
 |______|_|     \____/ \_____|_|  |_|_____/
```

# Epochs — Interactive Computing History Museum

![Demo](demo.gif)


**9 playable retro apps. 4 computing eras. 1 unifying thread: symmetric art.**

> From monochrome fractals on a TI-84 to GPU-rendered geometry in your browser — a journey through 50 years of creative computing, told through code you can run, read, and learn from.

<p>
  <img alt="Apps" src="https://img.shields.io/badge/apps-9-blue">
  <img alt="Platforms" src="https://img.shields.io/badge/platforms-4-green">
  <img alt="Lines of Code" src="https://img.shields.io/badge/lines%20of%20code-9%2C643-orange">
  <img alt="Dependencies" src="https://img.shields.io/badge/dependencies-0-brightgreen">
  <img alt="License" src="https://img.shields.io/badge/license-MIT-lightgrey">
</p>

---

## Table of Contents

- [What Is This?](#what-is-this)
- [Screenshots](#screenshots)
- [Quick Start](#quick-start)
- [The Four Eras](#the-four-eras)
  - [Era I: The Dawn — TI Calculator](#era-i-the-dawn--ti-calculator-19751985)
  - [Era II: Golden Age — PICO-8](#era-ii-golden-age--pico-8-19851995)
  - [Era III: Renaissance — TIC-80](#era-iii-renaissance--tic-80-19952005)
  - [Era IV: The Frontier — WebGPU Museum](#era-iv-the-frontier--webgpu-museum-2025)
- [Running Individual Apps](#running-individual-apps)
- [The Unifying Thread: Symmetric Art](#the-unifying-thread-symmetric-art)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Inspiration](#inspiration)
- [Progress & Roadmap](#progress--roadmap)
- [License](#license)

---

## What Is This?

Epochs is an interactive web museum you scroll through like a timeline. Each room represents a different era of computing — and each era has three playable apps that show what was possible (and beautiful) within that era's constraints.

The twist: every app explores **symmetric art**. Mandelbrot fractals. Mirrored snake games. Kaleidoscopic crystal growth. Penrose tilings. The same mathematical beauty rendered across four decades of hardware — from a 96x64 monochrome calculator LCD to real-time GPU compute shaders.

All code is educational. Every non-obvious line has a comment explaining *what* it does and *why*. If you're new to any of these platforms, reading through the source is the point.

**Zero dependencies. Zero frameworks. Zero build tools.** Just code, math, and pixels.

---

## Screenshots

<table>
  <tr>
    <td align="center"><b>Era I: TI Calculator</b></td>
    <td align="center"><b>Era II: PICO-8</b></td>
    <td align="center"><b>Era III: TIC-80</b></td>
  </tr>
  <tr>
    <td><img src="ti-calculator/fractal-explorer/screenshot.svg" width="250" alt="Fractal Explorer — Mandelbrot set on TI calculator LCD"></td>
    <td><img src="pico-8/crystal-symmetry/screenshot.svg" width="250" alt="Crystal Symmetry Engine — 6-fold crystal growth"></td>
    <td><img src="tic-80/symmetra-cards/screenshot.svg" width="250" alt="Symmetra Cards — card game with symmetric suits"></td>
  </tr>
  <tr>
    <td><img src="ti-calculator/mirror-serpent/screenshot.svg" width="250" alt="Mirror Serpent — two snakes in perfect symmetry"></td>
    <td><img src="pico-8/reflecta/screenshot.svg" width="250" alt="Reflecta — symmetry puzzle game"></td>
    <td><img src="tic-80/tessellation-lab/screenshot.svg" width="250" alt="Tessellation Lab — hexagonal honeycomb tiling"></td>
  </tr>
  <tr>
    <td><img src="ti-calculator/symmetric-spirograph/screenshot.svg" width="250" alt="Symmetric Spirograph — parametric curves"></td>
    <td><img src="pico-8/plasma-vortex/screenshot.svg" width="250" alt="Plasma Vortex — demoscene plasma effect"></td>
    <td><img src="tic-80/waveform-mirror/screenshot.svg" width="250" alt="Waveform Mirror — symmetric audio visualization"></td>
  </tr>
</table>

---

## Quick Start

The museum is a static site. No install, no build, no dependencies:

```bash
git clone https://github.com/stussysenik/pico-8-playground.git
cd pico-8-playground/museum
python3 -m http.server 8080
```

Open **http://localhost:8080** and scroll through computing history.

> WebGPU shader effects need Chrome 113+ or Edge 113+. Everything else works in any modern browser.

---

## The Four Eras

### Era I: The Dawn — TI Calculator (1975-1985)

*96x64 pixels. Monochrome. TI-BASIC. Every pixel earned through math.*

Before home computers were common, millions of students met programming on TI graphing calculators. With a green phosphor LCD and a language that ran at 5 frames per second, every program was a lesson in creative constraint. These three apps prove that beauty doesn't need color.

| App | What It Does | Symmetry |
|-----|-------------|----------|
| [Fractal Explorer](ti-calculator/fractal-explorer/) | Navigate the Mandelbrot set. Mirror optimization renders only the top half. | Bilateral (real axis) |
| [Mirror Serpent](ti-calculator/mirror-serpent/) | Snake game where your twin mirrors every move. Both must survive. | Reflective |
| [Symmetric Spirograph](ti-calculator/symmetric-spirograph/) | Parametric curves drawn in real-time. Gear ratios set the fold count. | N-fold rotational |

<img src="ti-calculator/fractal-explorer/screenshot.svg" width="220" alt="Fractal Explorer"> <img src="ti-calculator/mirror-serpent/screenshot.svg" width="220" alt="Mirror Serpent"> <img src="ti-calculator/symmetric-spirograph/screenshot.svg" width="220" alt="Spirograph">

---

### Era II: Golden Age — PICO-8 (1985-1995)

*128x128 pixels. 16 colors. Lua. The 8-bit renaissance.*

PICO-8 is a fantasy console that recreates the constraints (and joy) of 1980s game development. A fixed 16-color palette. A 128x128 screen. Lua scripting with an 8,192-token limit. Within these walls, some of the most charming games and demos ever made. These three apps range from meditative art tool to brain-bending puzzler to pure demoscene flex.

| App | What It Does | Symmetry |
|-----|-------------|----------|
| [Crystal Symmetry Engine](pico-8/crystal-symmetry/) | Grow crystals with adjustable N-fold symmetry. Each one unique, all perfectly symmetric. | 3-12 fold rotational |
| [Reflecta](pico-8/reflecta/) | Puzzle game: complete the missing half of symmetric patterns. 8 levels, 3 symmetry types. | Reflection, rotation, glide |
| [Plasma Vortex](pico-8/plasma-vortex/) | Demoscene plasma with symmetric tunnel rings. No input needed — just stare. | Radial + translational |

<img src="pico-8/crystal-symmetry/screenshot.svg" width="220" alt="Crystal Symmetry"> <img src="pico-8/reflecta/screenshot.svg" width="220" alt="Reflecta"> <img src="pico-8/plasma-vortex/screenshot.svg" width="220" alt="Plasma Vortex">

---

### Era III: Renaissance — TIC-80 (1995-2005)

*240x136 pixels. 16 colors (Sweetie-16). Lua. More room to breathe.*

TIC-80 is PICO-8's more spacious cousin. A wider screen, a warmer palette, and support for multiple languages. Here the constraints relax just enough to build real games — the kind of games that inspire things like the Balatro demake that started this whole project.

| App | What It Does | Symmetry |
|-----|-------------|----------|
| [Symmetra Cards](tic-80/symmetra-cards/) | Balatro-inspired card game. Symmetric hand patterns unlock multiplier bonuses. | Bilateral (palindrome hands) |
| [Tessellation Lab](tic-80/tessellation-lab/) | 4 tiling modes: hexagonal, Penrose, Islamic star, Escher-style. Pan, color, wireframe. | Multiple symmetry groups |
| [Waveform Mirror](tic-80/waveform-mirror/) | Chiptune visualizer. Waveforms reflected across both axes. Bars grow from center. | Double-axis mirror |

<img src="tic-80/symmetra-cards/screenshot.svg" width="220" alt="Symmetra Cards"> <img src="tic-80/tessellation-lab/screenshot.svg" width="220" alt="Tessellation Lab"> <img src="tic-80/waveform-mirror/screenshot.svg" width="220" alt="Waveform Mirror">

---

### Era IV: The Frontier — WebGPU Museum (2025+)

*The container that holds everything. A timeline walk through computing history, powered by modern GPU shaders.*

The museum itself is the final app. Scroll horizontally through four themed rooms — each styled to its decade, each housing three playable demonstrations. Between rooms, WebGPU shader transitions dissolve green phosphor into colored pixels, pixels into vectors, vectors into smooth anti-aliased geometry.

**Features:**
- Horizontal scroll-snap timeline with era-themed rooms
- WebGPU shader transitions between eras
- Frontier shader gallery: real-time fractal zoom, 6-fold particle symmetry, breathing nested polygons
- Code panels: slide-out annotated source for every app
- Live embeds: all 9 retro apps playable directly in the browser via Canvas 2D ports
- Graceful degradation: works without WebGPU (CSS-only fallback)

---

## Running Individual Apps

### TI Calculator

Run `.bas` files in the [jsTIfied online emulator](https://www.cemetech.net/projects/jstified/) or transfer to a TI-83/84 calculator. Source files are human-readable TI-BASIC.

### PICO-8

Run `.p8` carts in:
- [PICO-8](https://www.lexaloffle.com/pico-8.php) ($15, the real deal)
- [PICO-8 Education Edition](https://www.pico-8-edu.com/) (free, web-based)

### TIC-80

Run `.lua` files in:
- [TIC-80 web player](https://tic80.com/create) (free)
- [TIC-80 desktop](https://tic80.com/) (free/commercial)

---

## The Unifying Thread: Symmetric Art

Every app in Epochs explores a different facet of mathematical symmetry:

| Symmetry Type | Where You'll See It |
|---------------|-------------------|
| **Bilateral** | Mandelbrot set, Mirror Serpent, Reflecta, card suit designs |
| **Rotational (N-fold)** | Crystal Engine, Spirograph gear ratios, Tessellation Lab |
| **Translational** | Plasma Vortex, hexagonal tilings, Islamic star patterns |
| **Reflection + rotation** | Islamic stars (p4m wallpaper group), Waveform Mirror |
| **Fractal self-similarity** | Fractal Explorer, Crystal branching, Mandelbrot zoom |
| **Aperiodic** | Penrose tilings in Tessellation Lab |

Symmetry evolves across eras. What starts as monochrome fractals on a calculator LCD becomes pixel mandalas on fantasy consoles, then real-time GPU-rendered geometry. The math stays the same. The canvas changes.

---

## Tech Stack

| Layer | Technology | Lines |
|-------|-----------|-------|
| TI Calculator | TI-BASIC (`.bas`) | 746 |
| PICO-8 | Lua (`.p8` cartridge) | 1,509 |
| TIC-80 | Lua (`.lua`) | 1,891 |
| Museum Site | HTML + CSS + JS (vanilla) | 4,623 |
| GPU Shaders | WGSL (`.wgsl`) | 874 |
| **Total** | **No frameworks. No build tools.** | **9,643** |

---

## Project Structure

<details>
<summary>Click to expand file tree</summary>

```
pico-8-playground/
  README.md                      You are here
  progress.md                    Build status & known issues
  roadmap.md                     Future plans
  ti-calculator/                 Era I: TI-BASIC apps
    fractal-explorer/              Mandelbrot set renderer
      fractal.bas                    Source code
      README.md                      App documentation
      screenshot.svg                 Visual preview
    mirror-serpent/                 Symmetric snake game
    symmetric-spirograph/          Parametric curve generator
  pico-8/                        Era II: PICO-8 Lua carts
    crystal-symmetry/              N-fold crystal growth
      crystal.p8                     PICO-8 cartridge
      README.md
      screenshot.svg
    reflecta/                      Symmetry puzzle game
    plasma-vortex/                 Demoscene plasma demo
  tic-80/                        Era III: TIC-80 Lua apps
    symmetra-cards/                Card game with symmetry bonuses
      symmetra.lua                   TIC-80 source
      README.md
      screenshot.svg
    tessellation-lab/              Interactive tiling explorer
    waveform-mirror/               Audio waveform visualizer
  museum/                        Era IV: WebGPU museum site
    index.html                     Entry point
    style.css                      Era-themed styles
    src/
      main.js                      App bootstrap
      timeline.js                  Scroll navigation
      transitions.js               Shader transition pipeline
      embeds.js                    Canvas 2D app ports
      code-panels.js               Source code viewer
      shaders/
        crt.wgsl                   CRT scanline effect
        fractal.wgsl               Mandelbrot zoom
        particles.wgsl             Symmetric particle system
        geometry.wgsl              Nested polygon animation
        pixelate.wgsl              Era transition dissolve
  docs/
    superpowers/specs/             Design specifications
```

</details>

---

## Inspiration

This project was sparked by the [Balatro demake for TIC-80](https://tic80.com/play?cart=4496) by kirb0993 — proof that creative depth thrives within constraints. The demoscene tradition of pushing tiny hardware to its visual limits is the spiritual ancestor of everything here.

---

## Progress & Roadmap

See [progress.md](progress.md) for build status and known issues.
See [roadmap.md](roadmap.md) for what's coming next.

---

## License

MIT
