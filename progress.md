# Progress

Current build status of the Epochs museum project.

---

## Project Stats

| Metric | Count |
|--------|-------|
| Total files | 40 |
| Lines of code | 9,643 |
| Retro apps | 9 |
| Target platforms | 4 (TI Calculator, PICO-8, TIC-80, WebGPU) |
| WGSL shaders | 5 |
| SVG screenshots | 9 |
| External dependencies | 0 |

---

## Completion Status

### Era I: TI Calculator

| Component | Status | Notes |
|-----------|--------|-------|
| Fractal Explorer source | Done | `fractal.bas` — 229 lines, mirror optimization |
| Mirror Serpent source | Done | `serpent.bas` — 299 lines, mirrored snake AI |
| Spirograph source | Done | `spirograph.bas` — 218 lines, parametric curves |
| App READMEs | Done | Each with math explanations and how-to-run |
| SVG screenshots | Done | Green LCD mockups with calculator bezels |

### Era II: PICO-8

| Component | Status | Notes |
|-----------|--------|-------|
| Crystal Symmetry Engine | Done | `crystal.p8` — 459 lines, N-fold growth with branching |
| Reflecta | Done | `reflecta.p8` — 755 lines, 8 levels, 3 symmetry types |
| Plasma Vortex | Done | `plasma.p8` — 295 lines, half-res rendering trick |
| App READMEs | Done | Each with PICO-8 API explanations |
| SVG screenshots | Done | PICO-8 palette pixel art mockups |

### Era III: TIC-80

| Component | Status | Notes |
|-----------|--------|-------|
| Symmetra Cards | Done | `symmetra.lua` — 790 lines, full card game with poker eval |
| Tessellation Lab | Done | `tessellation.lua` — 608 lines, 4 tiling modes incl. Penrose |
| Waveform Mirror | Done | `waveform.lua` — 465 lines, simulated 4-channel audio vis |
| App READMEs | Done | Each with TIC-80 API explanations |
| SVG screenshots | Done | Sweetie-16 palette mockups |

### Era IV: WebGPU Museum

| Component | Status | Notes |
|-----------|--------|-------|
| HTML structure | Done | 4 era sections, 12 app cards, modal, timeline bar |
| CSS themes | Done | Era-specific palettes, responsive, scroll-snap |
| Main orchestrator | Done | WebGPU init, IntersectionObserver, keyboard nav |
| Timeline controller | Done | Scroll tracking, dot navigation, progress bar |
| Transition pipeline | Done | WGSL shader loading, era transition management |
| Code panel viewer | Done | Syntax highlighting for TI-BASIC, Lua, WGSL |
| Embed controller | Done | Canvas 2D ports of all 9 apps + 2 frontier demos |
| CRT shader | Done | Scanlines, barrel distortion, phosphor glow |
| Fractal shader | Done | Auto-zooming Mandelbrot with smooth coloring |
| Particle shader | Done | N-fold symmetric particle system |
| Geometry shader | Done | Nested polygon morphing with SDF |
| Pixelate shader | Done | Era transition dissolve effect |

---

## Known Issues & Limitations

### Museum Site

- **WebGPU shader pipeline**: Transitions may not fully render on all WebGPU-capable browsers. Chrome 113+ is the primary target. Falls back to CSS gradients gracefully.
- **Code panels**: Show educational placeholder snippets rather than loading the actual `.bas`/`.p8`/`.lua` source files dynamically. This is intentional for Phase 1 — the placeholders are curated excerpts.
- **Empty asset directories**: `museum/assets/fonts/` and `museum/assets/screenshots/` are prepared but unpopulated. The CSS uses system monospace fonts as fallback.
- **No audio**: Waveform Mirror simulates audio visually but doesn't produce sound. The TIC-80 source could play audio in the actual runtime.

### Retro Apps

- **TI-BASIC performance**: The Fractal Explorer renders slowly (~30 seconds for a full frame on real hardware). This is authentic to the TI-84 experience.
- **PICO-8 token budget**: Crystal Symmetry Engine uses ~60% of the 8,192 token limit. There's room for enhancement but not much.
- **TIC-80 Penrose tiling**: The inflate-and-subdivide algorithm is simplified to 2-3 levels. Deeper subdivision would improve visual fidelity but impacts frame rate.
- **Embeds are simulations**: The Canvas 2D embeds in the museum are JavaScript ports that capture the visual essence of each app, not full interactive game ports. The snake game auto-plays, the card game shows a sample hand, the puzzle shows a representative level.

### Screenshots

- All screenshots are hand-crafted SVGs, not runtime captures. They represent the intended output faithfully but may differ slightly from actual rendering.

---

## Verification Checklist

- [x] All `.bas` files follow TI-BASIC syntax
- [x] All `.p8` files have `pico-8 cartridge` header and `__lua__` section
- [x] All `.lua` files have `function TIC()` entry point
- [x] Museum `index.html` serves via local HTTP server
- [x] All module imports resolve (no 404s)
- [x] WebGPU detection and fallback works
- [x] All 9 SVG screenshots are valid
- [x] All 10 README files are present
- [ ] Browser testing across Chrome, Firefox, Safari
- [ ] Actual PICO-8/TIC-80 runtime testing
- [ ] TI calculator emulator testing
