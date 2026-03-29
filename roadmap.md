# Roadmap

What's coming next for Epochs.

---

## Phase 1: Core Apps — DONE

The foundation. 9 retro apps across 3 platforms + WebGPU museum shell.

- [x] 3 TI Calculator apps (TI-BASIC)
- [x] 3 PICO-8 apps (Lua)
- [x] 3 TIC-80 apps (Lua)
- [x] WebGPU museum site with timeline navigation
- [x] Canvas 2D embeds for all 9 apps
- [x] Code panel viewer with syntax highlighting
- [x] 5 WGSL shaders (CRT, fractal, particles, geometry, pixelate)
- [x] SVG screenshots for all apps
- [x] Educational comments throughout all source code
- [x] README documentation per app + project-level

---

## Phase 2: Interactive Museum Polish

Make the museum feel alive. Replace simulations with real interactivity.

- [ ] **Live PICO-8 embeds**: Use the official PICO-8 HTML export player to run `.p8` carts directly in the museum
- [ ] **Live TIC-80 embeds**: Use the official TIC-80 HTML export to run `.lua` apps in-browser
- [ ] **TI-BASIC interpreter**: Build or integrate a JavaScript TI-BASIC interpreter for live calculator simulation
- [ ] **Real source in code panels**: Load actual `.bas`/`.p8`/`.lua` files via fetch() instead of placeholder excerpts
- [ ] **Audio support**: Add chiptune audio to Waveform Mirror, SFX to Reflecta and Symmetra Cards
- [ ] **Keyboard controls for embeds**: Arrow keys, button mapping for each platform
- [ ] **WebGPU shader polish**: Test and fix transition pipeline across Chrome, Edge, and future Firefox WebGPU support
- [ ] **Mobile layout**: Vertical scroll fallback with touch-friendly card interactions
- [ ] **Loading states**: Skeleton screens while embeds initialize

---

## Phase 3: Deployment & Hosting

Get it live on the internet.

- [ ] **Deploy to GitHub Pages**: The museum is static — perfect for Pages
- [ ] **Or deploy to Vercel/Netlify**: For preview URLs and automatic deploys
- [ ] **Custom domain**: `epochs.dev` or similar
- [ ] **Open Graph / social cards**: Rich previews when sharing links
- [ ] **Performance audit**: Lighthouse score, image optimization, lazy loading
- [ ] **Analytics**: Privacy-respecting visitor tracking (Plausible or similar)

---

## Phase 4: New Eras

Expand the timeline with more computing history.

- [ ] **Era 0: The Origin (1960s-1970s)** — Mainframe era. BASIC on a teletype. Conway's Game of Life. ASCII art.
- [ ] **Era 1.5: Home Computers (1980s)** — Commodore 64, ZX Spectrum, Apple II. BASIC and 6502 assembly. SID chip music.
- [ ] **Era 2.5: Handhelds (1990s)** — Game Boy, Arduboy. 4 shades of green. Tile-based games.
- [ ] **Era 3.5: Flash & Early Web (2000s)** — ActionScript, pixel art games, Newgrounds era.
- [ ] **Modern retro**: WASM-4, Playdate, Uxn/Varvara.

---

## Phase 5: Community & Educational

Make it a teaching resource and community project.

- [ ] **Tutorials**: Step-by-step guides for building each app from scratch
- [ ] **Contributing guide**: How to add a new app or era
- [ ] **Symmetry curriculum**: Lesson plans connecting the apps to math education
- [ ] **Challenge modes**: Time trials, score attacks, puzzle speed runs
- [ ] **User gallery**: Submit your own symmetric art made with these tools
- [ ] **Translations**: Museum text and READMEs in multiple languages

---

## Ideas (Unplanned)

Things that might be cool but aren't committed to:

- VR/AR mode for the museum (WebXR)
- Collaborative drawing in Crystal Symmetry Engine (WebSocket)
- Procedural music that evolves across eras
- "Making of" documentary video
- Physical calculator art prints from the SVG screenshots
- Port the museum to Tauri for a desktop app
