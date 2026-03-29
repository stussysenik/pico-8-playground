# Epochs — Interactive Computing History Museum

> A journey through computing history, told through playable retro apps and symmetric art.

Epochs is an interactive web museum that showcases the evolution of personal computing through 9 playable applications spanning four decades. Each app runs on a different retro platform — from TI graphing calculators to fantasy consoles to modern WebGPU shaders — connected by a single artistic thread: **symmetric shapes**.

The museum itself is a horizontal timeline you scroll through, powered by WebGPU, where each era has its own visual identity and playable demonstrations.

---

## The Four Eras

### Era I: The Dawn (1975-1985) — TI Calculator

96x64 pixels. Monochrome. TI-BASIC. Every pixel earned through math.

| App | Description |
|-----|-------------|
| [Fractal Explorer](ti-calculator/fractal-explorer/) | Navigate the Mandelbrot set on a graphing calculator. Mirror optimization computes only the top half. |
| [Mirror Serpent](ti-calculator/mirror-serpent/) | Snake game where your mirror twin moves in perfect symmetry. Both must survive. |
| [Symmetric Spirograph](ti-calculator/symmetric-spirograph/) | Parametric curve generator. Gear ratios determine N-fold rotational symmetry. |

![Fractal Explorer](ti-calculator/fractal-explorer/screenshot.svg)
![Mirror Serpent](ti-calculator/mirror-serpent/screenshot.svg)
![Spirograph](ti-calculator/symmetric-spirograph/screenshot.svg)

### Era II: Golden Age (1985-1995) — PICO-8

128x128 pixels. 16 colors. Lua. The 8-bit renaissance.

| App | Description |
|-----|-------------|
| [Crystal Symmetry Engine](pico-8/crystal-symmetry/) | Grow N-fold symmetric crystals interactively. Recursive branching with sparkle effects. |
| [Reflecta](pico-8/reflecta/) | Puzzle game: complete symmetric patterns by placing missing mirror pieces. |
| [Plasma Vortex](pico-8/plasma-vortex/) | Demoscene plasma effect with symmetric tunnel overlay. Pure visual hypnosis. |

![Crystal Symmetry](pico-8/crystal-symmetry/screenshot.svg)
![Reflecta](pico-8/reflecta/screenshot.svg)
![Plasma Vortex](pico-8/plasma-vortex/screenshot.svg)

### Era III: Renaissance (1995-2005) — TIC-80

240x136 pixels. 16 colors (Sweetie-16). Lua. More room to breathe.

| App | Description |
|-----|-------------|
| [Symmetra Cards](tic-80/symmetra-cards/) | Balatro-inspired card game. Symmetric hand arrangements unlock multiplier bonuses. |
| [Tessellation Lab](tic-80/tessellation-lab/) | Interactive tiling explorer: hex, Penrose, Islamic star, and Escher-style patterns. |
| [Waveform Mirror](tic-80/waveform-mirror/) | Chiptune visualizer with double-axis mirror symmetry. Audio waveforms reflected across both axes. |

![Symmetra Cards](tic-80/symmetra-cards/screenshot.svg)
![Tessellation Lab](tic-80/tessellation-lab/screenshot.svg)
![Waveform Mirror](tic-80/waveform-mirror/screenshot.svg)

### Era IV: The Frontier (2025+) — WebGPU Museum

The container that holds everything. A timeline walk through computing history, powered by modern GPU shaders.

- **Shader Transitions** between eras: green phosphor dissolves into colored pixels, pixels refine into vectors
- **Frontier Shader Gallery**: real-time Mandelbrot zoom, 6-fold particle symmetry, breathing nested polygons
- **Code Panels**: slide-out annotated source code for every app
- **Live Embeds**: all 9 retro apps playable directly in the browser

---

## Running the Museum

The museum is a static site — no build tools, no dependencies. Just serve the files:

```bash
cd museum
python3 -m http.server 8080
# Open http://localhost:8080
```

Or with Node:
```bash
npx serve museum
```

WebGPU features require Chrome 113+ or Edge 113+. The museum gracefully degrades in other browsers — you still get the full timeline, embeds, and code panels, just without shader transitions.

---

## Running Individual Apps

### TI Calculator Apps

Run in the [jsTIfied online emulator](https://www.cemetech.net/projects/jstified/) or transfer `.bas` files to a TI-83/84 calculator. Source files are human-readable TI-BASIC.

### PICO-8 Apps

Run `.p8` carts in:
- [PICO-8](https://www.lexaloffle.com/pico-8.php) (commercial, $15)
- [PICO-8 Education Edition](https://www.pico-8-edu.com/) (free, web-based)

### TIC-80 Apps

Run `.lua` files in:
- [TIC-80 web player](https://tic80.com/create) (free)
- [TIC-80 desktop](https://tic80.com/) (free/commercial)

---

## The Unifying Thread: Symmetric Art

Every app in Epochs explores a different facet of symmetry:

- **Bilateral symmetry**: Mandelbrot set, Mirror Serpent, Reflecta
- **Rotational symmetry**: Crystal Engine (N-fold), Spirograph (gear ratios), Tessellation Lab
- **Translational symmetry**: Plasma Vortex, hexagonal tilings
- **Reflection + rotation**: Islamic star patterns, Waveform Mirror
- **Fractal self-similarity**: Fractal Explorer, Crystal branching

Symmetry evolves across eras — from monochrome fractals on a calculator LCD, through pixel mandalas on fantasy consoles, to real-time GPU-rendered geometry.

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| TI Calculator | TI-BASIC (`.bas` source files) |
| PICO-8 | Lua (`.p8` cartridge format) |
| TIC-80 | Lua (`.lua` source files) |
| Museum Site | Vanilla HTML/CSS/JS + WebGPU (WGSL shaders) |
| Embeds | Canvas 2D JavaScript ports of all 9 apps |
| Screenshots | Hand-crafted SVG mockups |

No frameworks. No build tools. No dependencies.

---

## Project Structure

```
pico-8-playground/
  ti-calculator/          Era I: TI-BASIC apps
    fractal-explorer/       Mandelbrot set renderer
    mirror-serpent/          Symmetric snake game
    symmetric-spirograph/   Parametric curve generator
  pico-8/                 Era II: PICO-8 Lua carts
    crystal-symmetry/       N-fold crystal growth
    reflecta/               Symmetry puzzle game
    plasma-vortex/          Demoscene plasma demo
  tic-80/                 Era III: TIC-80 Lua apps
    symmetra-cards/         Card game with symmetry bonuses
    tessellation-lab/       Interactive tiling explorer
    waveform-mirror/        Audio waveform visualizer
  museum/                 Era IV: WebGPU museum site
    index.html              Entry point
    style.css               Era-themed styles
    src/                    JS modules + WGSL shaders
  docs/                   Design specs
```

---

## Inspiration

This project was inspired by the [Balatro demake for TIC-80](https://tic80.com/play?cart=4496) by kirb0993, which demonstrated how much creative depth is possible within the constraints of a fantasy console.

---

## License

MIT
