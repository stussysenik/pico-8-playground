// ============================================================================
// Code Panel — Slide-Out Source Viewer with Syntax Highlighting
// ============================================================================
// Opens a panel from the right side of the screen showing syntax-highlighted
// source code for each app. Each era uses a different language:
//
//   Dawn:        TI-BASIC  (commands like Pt-On(, For(, If, Then, End)
//   Golden Age:  Lua       (PICO-8 dialect)
//   Renaissance: Lua       (TIC-80 dialect)
//   Frontier:    WGSL      (WebGPU Shading Language)
//
// The panel includes:
//   - App title and language badge
//   - Syntax-highlighted source code
//   - Close button and click-outside-to-close behavior
//
// Phase 2 will populate real source code. For now, we show educational
// placeholder code that demonstrates each language's style.
// ============================================================================

/**
 * Placeholder source code for each app.
 * Each entry maps an app ID to its display info and code sample.
 * In Phase 2, these will be replaced with actual app source code.
 */
const APP_CODE = {
    // ---- Era 1: The Dawn (TI-BASIC) ----
    'fractal-explorer': {
        title: 'Fractal Explorer',
        language: 'TI-BASIC',
        code: `:Fractal Explorer — TI-84 Plus
:Mandelbrot set with bilateral symmetry optimization
:Computes top half, mirrors to bottom half

ClrDraw
~2→Xmin:1→Xmax
~1.5→Ymin:1.5→Ymax
20→M

For(P,0,94)
  For(Q,0,31)
    Xmin+P(Xmax-Xmin)/94→C
    Ymin+Q(Ymax-Ymin)/62→D
    0→X:0→Y:0→I
    While I<M and X²+Y²<4
      X²-Y²+C→T
      2XY+D→Y
      T→X
      I+1→I
    End
    If I=M
    Then
      Pt-On(C,D)
      :Mirror across real axis (bilateral symmetry)
      Pt-On(C,~D)
    End
  End
End`,
    },
    'mirror-serpent': {
        title: 'Mirror Serpent',
        language: 'TI-BASIC',
        code: `:Mirror Serpent — Symmetric Snake Game
:You control one snake; its mirror twin moves in reflection
:Both must survive — if either dies, game over

ClrDraw
24→X:32→Y:0→D
24→L:32→R
{X}→∟SX:{Y}→∟SY
5→S:0→P

While 1
  getKey→K
  If K=24:~1→D
  If K=26:1→D
  If K=25:~2→D
  If K=34:2→D

  :Move player snake
  X+D(D<2 and D>~2)→X
  Y+D(D≥2 or D≤~2)/2→Y

  :Mirror coordinates (bilateral symmetry)
  95-X→MX:Y→MY

  Pt-On(X,Y)
  Pt-On(MX,MY)

  :Collision check for both snakes
  If X<0 or X>47 or Y<0 or Y>62
  Then
    Disp "GAME OVER"
    Disp "SCORE:",P
    Stop
  End

  S+1→dim(∟SX)
  X→∟SX(S):Y→∟SY(S)
  P+1→P
End`,
    },
    'symmetric-spirograph': {
        title: 'Symmetric Spirograph',
        language: 'TI-BASIC',
        code: `:Symmetric Spirograph — Parametric Curve Engine
:Adjust gear ratios to explore N-fold rotational symmetry
:Ratio R:r determines the fold count of the curve

ClrDraw
5→R:3→r:2→D
0→θ

:The ratio R/r determines rotational symmetry order
:R=5,r=3 gives a 5-fold symmetric curve

While θ<6.28R/gcd(R,r)
  (R-r)cos(θ)+D*cos((R-r)θ/r)→X
  (R-r)sin(θ)+D*sin((R-r)θ/r)→Y

  :Scale to screen coordinates
  X*4+48→A:Y*4+32→B

  If θ>0
  Then
    Line(C,E,A,B)
  End

  A→C:B→E
  θ+.05→θ
End

:Display symmetry information
Text(0,0,"FOLD:",R/gcd(R,r))`,
    },

    // ---- Era 2: Golden Age (PICO-8 / Lua) ----
    'crystal-symmetry': {
        title: 'Crystal Symmetry Engine',
        language: 'Lua (PICO-8)',
        code: `-- crystal symmetry engine
-- n-fold rotational crystal growth
-- each frame extends branches by one pixel

function _init()
  cls(1) -- deep navy background (#1d2b53)
  branches = {}
  fold = 6  -- symmetry order (6 = snowflake)
  add_branch(0, 0, rnd(1), 3, 7)
end

function add_branch(x, y, angle, speed, color)
  add(branches, {
    x=x, y=y,
    angle=angle,
    speed=speed,
    color=color,
    age=0,
    active=true
  })
end

function _update()
  -- adjust fold count with arrows
  if btnp(0) then fold = max(3, fold-1) end
  if btnp(1) then fold = min(12, fold+1) end
  if btnp(5) then _init() end -- reset

  for b in all(branches) do
    if not b.active then goto continue end

    -- extend branch
    b.x += cos(b.angle) * b.speed
    b.y += sin(b.angle) * b.speed
    b.age += 1

    -- probabilistic forking
    if rnd(100) < 2 and b.age > 10 then
      add_branch(b.x, b.y, b.angle + 0.15, b.speed * 0.8, b.color)
      add_branch(b.x, b.y, b.angle - 0.15, b.speed * 0.8, b.color)
    end

    -- stop if out of bounds
    if abs(b.x) > 60 or abs(b.y) > 60 then
      b.active = false
    end

    ::continue::
  end
end

function _draw()
  -- draw each branch rotated N times for symmetry
  for b in all(branches) do
    for i = 0, fold-1 do
      local a = i * (1/fold)  -- rotation angle
      local rx = b.x * cos(a) - b.y * sin(a)
      local ry = b.x * sin(a) + b.y * cos(a)
      pset(64+rx, 64+ry, b.color)
    end
  end

  -- sparkle at branch tips
  for b in all(branches) do
    if b.active and rnd(10) < 1 then
      for i = 0, fold-1 do
        local a = i * (1/fold)
        local rx = b.x*cos(a) - b.y*sin(a)
        local ry = b.x*sin(a) + b.y*cos(a)
        pset(64+rx, 64+ry, 7) -- white sparkle
      end
    end
  end

  print("fold:"..fold, 2, 2, 7)
end`,
    },
    'reflecta': {
        title: 'Reflecta',
        language: 'Lua (PICO-8)',
        code: `-- reflecta: symmetric pattern puzzle
-- complete the mirror image to solve each level

function _init()
  level = 1
  score = 0
  cursor = {x=0, y=0}
  load_level(level)
end

levels = {
  -- level 1: simple horizontal mirror
  {
    symmetry = "reflect_y",
    size = 8,
    pattern = {
      {0,0,7,7,7,7,0,0},
      {0,7,10,10,10,10,7,0},
      {7,10,8,8,8,8,10,7},
      {7,10,8,12,12,8,10,7},
    },
    -- player fills the mirrored bottom half
  },
}

function validate_placement(x, y, color)
  local lv = levels[level]
  if lv.symmetry == "reflect_y" then
    -- mirror across horizontal axis
    local mirror_y = lv.size - 1 - y
    local expected = lv.pattern[mirror_y+1][x+1]
    return color == expected
  elseif lv.symmetry == "rotate_180" then
    local mx = lv.size - 1 - x
    local my = lv.size - 1 - y
    return color == lv.pattern[my+1][mx+1]
  end
  return false
end

function _update()
  if btnp(0) then cursor.x = max(0, cursor.x-1) end
  if btnp(1) then cursor.x = min(7, cursor.x+1) end
  if btnp(2) then cursor.y = max(0, cursor.y-1) end
  if btnp(3) then cursor.y = min(7, cursor.y+1) end

  if btnp(5) then -- x button: place piece
    sfx(validate_placement(
      cursor.x, cursor.y, selected_color
    ) and 0 or 1)
  end
end

function _draw()
  cls(1)
  -- draw pattern grid
  local ox, oy = 32, 16
  for y=0,7 do
    for x=0,7 do
      local c = grid[y+1][x+1]
      rectfill(ox+x*8, oy+y*8, ox+x*8+7, oy+y*8+7, c)
      rect(ox+x*8, oy+y*8, ox+x*8+7, oy+y*8+7, 0)
    end
  end
  -- cursor highlight
  rect(ox+cursor.x*8-1, oy+cursor.y*8-1,
       ox+cursor.x*8+8, oy+cursor.y*8+8, 7)
  print("level "..level, 2, 2, 7)
end`,
    },
    'plasma-vortex': {
        title: 'Plasma Vortex',
        language: 'Lua (PICO-8)',
        code: `-- plasma vortex: demoscene plasma + tunnel
-- no interaction needed — mesmerizing screensaver
-- uses trig lookup tables for performance

function _init()
  t = 0
  -- pre-compute sin lookup table
  -- (faster than calling sin() per pixel)
  sintab = {}
  for i=0,255 do
    sintab[i] = sin(i/256)
  end
end

function fast_sin(x)
  return sintab[flr(x*256)%256] or 0
end

function _draw()
  t += 0.01
  -- render at half resolution for speed
  for y=0,63 do
    for x=0,63 do
      -- classic plasma formula:
      -- sum of sine waves at different frequencies
      local v = 0
      v += fast_sin(x*0.05 + t)
      v += fast_sin(y*0.07 + t*1.3)
      v += fast_sin((x+y)*0.04 + t*0.7)
      v += fast_sin(sqrt(x*x+y*y)*0.03)

      -- map to palette (0-15)
      local c = flr((v*2+8) % 16)
      -- scale up 2x via symmetric pixel pairs
      rectfill(x*2, y*2, x*2+1, y*2+1, c)
    end
  end

  -- tunnel overlay: concentric circles
  for r=10,60,8 do
    local c = flr((r/8 + t*4) % 16)
    circ(64, 64, r + sin(t)*3, c)
  end
end`,
    },

    // ---- Era 3: Renaissance (TIC-80 / Lua) ----
    'symmetra-cards': {
        title: 'Symmetra Cards',
        language: 'Lua (TIC-80)',
        code: `-- title:  symmetra cards
-- author: epochs museum
-- desc:   balatro-inspired symmetric card game
-- script: lua

SUITS = {"heart","diamond","club","spade"}
RANKS = {"A","2","3","4","5","6","7","8","9","10","J","Q","K"}

function init()
  state = "DEAL"
  round = 1
  score = 0
  target = 100
  deck = build_deck()
  hand = deal(5)
end

function build_deck()
  local d = {}
  for _,suit in pairs(SUITS) do
    for i,rank in pairs(RANKS) do
      table.insert(d, {suit=suit, rank=rank, value=i})
    end
  end
  -- shuffle using Fisher-Yates
  for i=#d,2,-1 do
    local j = math.random(i)
    d[i],d[j] = d[j],d[i]
  end
  return d
end

function check_symmetry_bonus(hand)
  -- check if card arrangement is palindromic
  -- A-B-C-B-A pattern = 2x multiplier
  local n = #hand
  local is_mirror = true
  for i=1,math.floor(n/2) do
    if hand[i].suit ~= hand[n+1-i].suit then
      is_mirror = false
      break
    end
  end
  return is_mirror and 2 or 1
end

function TIC()
  cls(0)
  -- draw cards at bottom of screen
  for i,card in ipairs(hand) do
    local x = 20 + (i-1) * 44
    local y = 90
    draw_card(x, y, card)
  end

  -- score display
  print("Round: "..round.."/8", 4, 4, 12)
  print("Score: "..score.."/"..target, 4, 14, 12)

  local bonus = check_symmetry_bonus(hand)
  if bonus > 1 then
    print("SYMMETRY BONUS x"..bonus, 60, 4, 3)
  end
end

function draw_card(x, y, card)
  -- card background
  rect(x, y, x+36, y+40, 12)
  rectb(x, y, 37, 41, 15)
  -- suit symbol (symmetric design)
  print(card.rank, x+2, y+2, 0)
  print(card.suit:sub(1,1), x+2, y+10, 0)
end

init()`,
    },
    'tessellation-lab': {
        title: 'Tessellation Lab',
        language: 'Lua (TIC-80)',
        code: `-- title:  tessellation lab
-- author: epochs museum
-- desc:   interactive tiling pattern explorer
-- script: lua

MODES = {"hexagon","penrose","islamic","escher"}
mode = 1
cam = {x=0, y=0}
show_wireframe = false

function hex_to_pixel(q, r)
  -- convert hex grid coords to screen pixels
  -- offset coordinates for hexagonal tiling
  local x = 12 * (3/2 * q)
  local y = 12 * (math.sqrt(3)/2 * q + math.sqrt(3) * r)
  return x - cam.x, y - cam.y
end

function draw_hexagon(cx, cy, r, color)
  -- draw regular hexagon using 6 triangles
  -- hexagons have 6-fold rotational symmetry
  for i=0,5 do
    local a1 = math.pi/3 * i
    local a2 = math.pi/3 * (i+1)
    tri(
      cx, cy,
      cx + r*math.cos(a1), cy + r*math.sin(a1),
      cx + r*math.cos(a2), cy + r*math.sin(a2),
      color
    )
  end
end

function draw_hex_grid()
  for q=-8,8 do
    for r=-6,6 do
      local px, py = hex_to_pixel(q, r)
      if px>-20 and px<260 and py>-20 and py<156 then
        local c = ((q+r)%3 + 1) * 4
        if show_wireframe then
          -- wireframe: just the hex outline
          for i=0,5 do
            local a1 = math.pi/3*i
            local a2 = math.pi/3*(i+1)
            line(
              px+10*math.cos(a1), py+10*math.sin(a1),
              px+10*math.cos(a2), py+10*math.sin(a2), 12)
          end
        else
          draw_hexagon(px, py, 10, c)
        end
      end
    end
  end
end

function TIC()
  cls(0)
  -- pan with arrow keys
  if btn(0) then cam.x=cam.x-2 end
  if btn(1) then cam.x=cam.x+2 end
  if btn(2) then cam.y=cam.y-2 end
  if btn(3) then cam.y=cam.y+2 end
  if btnp(4) then mode = mode%4+1 end
  if btnp(5) then show_wireframe = not show_wireframe end

  if MODES[mode]=="hexagon" then
    draw_hex_grid()
  end

  print(MODES[mode], 4, 4, 12)
end`,
    },
    'waveform-mirror': {
        title: 'Waveform Mirror',
        language: 'Lua (TIC-80)',
        code: `-- title:  waveform mirror
-- author: epochs museum
-- desc:   chiptune music visualizer with mirror symmetry
-- script: lua

t = 0
playing = true

function TIC()
  cls(0)
  t = t + 1

  -- draw waveform (mirrored vertically)
  local cy = 68  -- center Y

  for x=0,239 do
    -- sample waveform amplitude
    local amp = math.sin(x*0.05 + t*0.1) * 20
              + math.sin(x*0.12 + t*0.07) * 10
              + math.sin(x*0.03 + t*0.15) * 15

    -- top waveform (warm colors)
    local y_top = cy - amp
    local c_top = 2 + math.floor(math.abs(amp)/10) % 4
    line(x, cy, x, y_top, c_top)

    -- bottom waveform (mirror — cool colors)
    -- bilateral symmetry across the horizontal center
    local y_bot = cy + amp
    local c_bot = 8 + math.floor(math.abs(amp)/10) % 4
    line(x, cy, x, y_bot, c_bot)
  end

  -- frequency spectrum bars (mirrored from center)
  local cx = 120  -- center X
  for i=0,15 do
    local freq = i * 0.3 + 0.1
    local height = math.abs(math.sin(freq*t*0.05)) * 40
    local c = i % 15 + 1

    -- left bar
    local lx = cx - (i+1)*7
    rectfill(lx, cy-height, lx+5, cy+height, c)

    -- right bar (horizontal mirror symmetry)
    local rx = cx + i*7 + 2
    rectfill(rx, cy-height, rx+5, cy+height, c)
  end

  -- center divider glow
  line(0, cy, 239, cy, 12)

  print("WAVEFORM MIRROR", 70, 2, 12)
end`,
    },

    // ---- Era 4: Frontier (WGSL) ----
    'fractal-zoom': {
        title: 'Fractal Zoom',
        language: 'WGSL',
        code: `// Mandelbrot fractal — real-time GPU zoom
// Each pixel runs the iteration independently,
// enabling millions of parallel computations.

struct Uniforms {
    time: f32,
    resolution: vec2f,
    padding: f32,
}

@group(0) @binding(0) var<uniform> u: Uniforms;

// Cosine palette for smooth neon coloring
fn palette(t: f32) -> vec3f {
    let a = vec3f(0.5, 0.5, 0.5);
    let b = vec3f(0.5, 0.5, 0.5);
    let c = vec3f(1.0, 1.0, 1.0);
    let d = vec3f(0.0, 0.33, 0.67);
    return a + b * cos(6.28318 * (c * t + d));
}

@fragment
fn fs_main(@location(0) uv: vec2f) -> @location(0) vec4f {
    // Auto-zoom into Seahorse Valley
    let target = vec2f(-0.7453, 0.1862);
    let zoom = pow(2.0, (u.time % 20.0) * 1.5);

    // Map pixel to complex plane
    let aspect = u.resolution.x / u.resolution.y;
    let c = vec2f(
        (uv.x - 0.5) * 2.0 / zoom * aspect + target.x,
        (uv.y - 0.5) * 2.0 / zoom + target.y
    );

    // z = z^2 + c iteration
    var z = vec2f(0.0);
    var iter = 0;
    for (var i = 0; i < 300; i++) {
        z = vec2f(z.x*z.x - z.y*z.y + c.x,
                  2.0*z.x*z.y + c.y);
        if (dot(z,z) > 4.0) { break; }
        iter = i;
    }

    // Smooth coloring with continuous potential
    let zn = sqrt(dot(z, z));
    let smooth_i = f32(iter) + 1.0 - log(log(zn))/log(2.0);
    let color = palette(smooth_i * 0.02 + u.time * 0.05);

    return vec4f(color, 1.0);
}`,
    },
    'particle-symmetry': {
        title: 'Particle Symmetry',
        language: 'WGSL',
        code: `// GPU particle system — N-fold rotational symmetry
// Compute shader updates 100K particles in parallel.
// Symmetry order oscillates: 4, 6, 8-fold patterns.

struct Particle {
    pos: vec2f,
    vel: vec2f,
    age: f32,
    life: f32,
    seed: f32,
    size: f32,
}

@group(0) @binding(0) var<uniform> sim: SimUniforms;
@group(0) @binding(1) var<storage, read_write> particles: array<Particle>;

// Each GPU thread updates one particle
@compute @workgroup_size(64)
fn cs_update(@builtin(global_invocation_id) gid: vec3u) {
    var p = particles[gid.x];

    // Advance particle age
    p.age += sim.delta_time / p.life;

    // Respawn dead particles near center
    if (p.age >= 1.0) {
        let angle = rand(p.seed + sim.time) * 6.28318;
        p.pos = vec2f(cos(angle), sin(angle)) * 0.05;
        p.vel = vec2f(cos(angle), sin(angle)) * 0.3;
        p.age = 0.0;
    }

    // Spiral force creates symmetric patterns
    let to_center = -p.pos;
    let perp = vec2f(-to_center.y, to_center.x);
    p.vel += (to_center * 0.02 + perp * 0.05) * sim.delta_time;
    p.vel *= 0.99;  // damping
    p.pos += p.vel * sim.delta_time;

    particles[gid.x] = p;
}

// Fragment: soft glowing circles
@fragment
fn fs_render(@location(0) color: vec4f,
             @location(1) uv: vec2f) -> @location(0) vec4f {
    let dist = length(uv);
    let glow = exp(-dist * dist * 3.0);
    return vec4f(color.rgb * glow, glow * color.a);
}`,
    },
    'geometric-pulse': {
        title: 'Geometric Pulse',
        language: 'WGSL',
        code: `// Animated symmetric geometry with SDF rendering
// Nested rotating polygons create a tunnel effect.
// Polygon sides morph: triangle -> square -> ... -> octagon

struct Uniforms {
    time: f32,
    resolution: vec2f,
    padding: f32,
}

@group(0) @binding(0) var<uniform> u: Uniforms;

// Signed Distance Function for regular polygon
// Returns negative inside, positive outside
fn sdf_polygon(p: vec2f, n: f32, r: f32) -> f32 {
    let angle = atan2(p.y, p.x);
    let wedge = 6.28318 / n;
    let half = wedge * 0.5;
    let folded_angle = ((angle % wedge) + wedge) % wedge - half;
    let dist = length(p);
    let folded = vec2f(cos(folded_angle), abs(sin(folded_angle))) * dist;
    let edge = vec2f(cos(half), sin(half));
    return dot(folded, edge) - r * cos(half);
}

@fragment
fn fs_main(@location(0) uv: vec2f) -> @location(0) vec4f {
    let p = (uv - 0.5) * 2.0;
    let sides = 3.0 + (sin(u.time * 0.3) * 0.5 + 0.5) * 5.0;
    let breath = 1.0 + sin(u.time * 0.8) * 0.1;

    var color = vec3f(0.0);
    // 12 nested polygon layers
    for (var i = 0; i < 12; i++) {
        let layer = f32(i) / 12.0;
        let radius = (1.0 - layer) * 0.9 * breath;
        let rotation = u.time * (0.2 + layer * 0.3);
        let rp = rotate2d(p, rotation);
        let d = sdf_polygon(rp, floor(sides), radius);

        // Glow at polygon edges (where d ~ 0)
        let edge = 1.0 - smoothstep(0.0, 0.008, abs(d));
        let glow = exp(-abs(d) * 25.0) * 0.6;
        let hue = layer + u.time * 0.1;
        color += neon_palette(hue) * (edge + glow);
    }

    return vec4f(color / (color + 1.0), 1.0);
}`,
    },
};

/**
 * CodePanelController manages the slide-out code viewer.
 *
 * Usage:
 *   const panel = new CodePanelController();
 *   panel.open('fractal-explorer');  // Opens panel with app's code
 *   panel.close();                   // Closes the panel
 */
export class CodePanelController {
    constructor() {
        this._createDOM();
        this._bindEvents();
        this.isOpen = false;
        this.currentApp = null;
    }

    /**
     * Creates the code panel DOM structure.
     * The panel is hidden off-screen to the right until opened.
     */
    _createDOM() {
        this.overlay = document.createElement('div');
        this.overlay.className = 'code-panel-overlay';
        this.overlay.style.cssText = `
            position: fixed; inset: 0; z-index: 199;
            background: transparent; display: none;
        `;

        this.panel = document.createElement('aside');
        this.panel.className = 'code-panel';
        this.panel.setAttribute('role', 'dialog');
        this.panel.setAttribute('aria-label', 'Source code viewer');

        // Header: title + language badge + close button
        this.header = document.createElement('div');
        this.header.className = 'code-panel-header';

        this.titleEl = document.createElement('span');
        this.titleEl.className = 'code-panel-title';

        this.langBadge = document.createElement('span');
        this.langBadge.className = 'code-panel-lang';

        this.closeBtn = document.createElement('button');
        this.closeBtn.className = 'code-panel-close';
        this.closeBtn.textContent = '\u00d7'; // multiplication sign as close icon
        this.closeBtn.setAttribute('aria-label', 'Close code panel');

        const headerLeft = document.createElement('div');
        headerLeft.style.cssText = 'display:flex;align-items:center;gap:0.75rem;';
        headerLeft.appendChild(this.titleEl);
        headerLeft.appendChild(this.langBadge);

        this.header.appendChild(headerLeft);
        this.header.appendChild(this.closeBtn);

        // Body: scrollable code container
        this.body = document.createElement('div');
        this.body.className = 'code-panel-body';

        this.codeBlock = document.createElement('pre');
        this.codeBlock.className = 'code-block';

        this.body.appendChild(this.codeBlock);

        this.panel.appendChild(this.header);
        this.panel.appendChild(this.body);

        document.body.appendChild(this.overlay);
        document.body.appendChild(this.panel);
    }

    /**
     * Binds close interactions: close button, overlay click, Escape key.
     */
    _bindEvents() {
        this.closeBtn.addEventListener('click', () => this.close());
        this.overlay.addEventListener('click', () => this.close());
        this._onKeyDown = (e) => {
            if (e.key === 'Escape' && this.isOpen) {
                this.close();
            }
        };
        document.addEventListener('keydown', this._onKeyDown);
    }

    /**
     * Opens the code panel for the specified app.
     * @param {string} appId - App identifier (e.g., 'fractal-explorer')
     */
    open(appId) {
        const appData = APP_CODE[appId];
        if (!appData) {
            console.warn(`No code data found for app: ${appId}`);
            return;
        }

        this.currentApp = appId;

        // Populate header
        this.titleEl.textContent = appData.title;
        this.langBadge.textContent = appData.language;

        // Apply syntax highlighting and set code content
        this.codeBlock.innerHTML = this._highlight(appData.code, appData.language);

        // Show panel with animation
        this.overlay.style.display = 'block';
        // Force reflow before adding class (triggers CSS transition)
        void this.panel.offsetHeight;
        this.panel.classList.add('open');
        this.isOpen = true;

        // Trap focus in the panel for accessibility
        this.closeBtn.focus();
    }

    /**
     * Closes the code panel with animation.
     */
    close() {
        this.panel.classList.remove('open');
        this.isOpen = false;
        this.currentApp = null;

        // Wait for CSS transition to finish, then hide overlay
        setTimeout(() => {
            this.overlay.style.display = 'none';
        }, 350);
    }

    /**
     * Basic syntax highlighting for multiple languages.
     * Wraps recognized tokens in <span class="..."> for CSS styling.
     *
     * This is a simple regex-based highlighter — not a full parser.
     * It handles the most important tokens for readability:
     *   - Comments (line comments)
     *   - Strings (double and single quoted)
     *   - Numbers
     *   - Keywords (language-specific)
     *   - Built-in functions
     *
     * @param {string} code - Raw source code
     * @param {string} language - Language identifier
     * @returns {string} HTML with syntax highlighting spans
     */
    _highlight(code, language) {
        // First, escape HTML entities to prevent XSS and rendering issues
        let html = code
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;');

        // Determine which tokens to highlight based on language
        const lang = language.toLowerCase();

        if (lang.includes('ti-basic')) {
            html = this._highlightTIBASIC(html);
        } else if (lang.includes('lua')) {
            html = this._highlightLua(html);
        } else if (lang.includes('wgsl')) {
            html = this._highlightWGSL(html);
        }

        return html;
    }

    /**
     * TI-BASIC syntax highlighting.
     * TI-BASIC uses : for line starts and has unique commands.
     */
    _highlightTIBASIC(html) {
        // Comments (lines starting with : that look like comments)
        html = html.replace(/(:[A-Z][a-zA-Z ]+[—\-].+)/g,
            '<span class="comment">$1</span>');

        // TI-BASIC commands and keywords
        const keywords = [
            'For', 'End', 'While', 'If', 'Then', 'Else', 'Stop', 'Return',
            'Goto', 'Lbl', 'Repeat', 'Pause', 'Disp', 'Input', 'Prompt',
            'ClrDraw', 'ClrHome',
        ];
        const builtins = [
            'Pt-On', 'Pt-Off', 'Line', 'Circle', 'Text',
            'sin', 'cos', 'tan', 'sqrt', 'abs', 'int', 'frac',
            'gcd', 'getKey', 'dim',
        ];

        // Highlight keywords (whole word match)
        for (const kw of keywords) {
            const re = new RegExp(`\\b(${kw})\\b`, 'g');
            html = html.replace(re, '<span class="keyword">$1</span>');
        }

        // Highlight built-in functions
        for (const fn of builtins) {
            // Escape special regex chars in function names
            const escaped = fn.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
            const re = new RegExp(`(${escaped})`, 'g');
            html = html.replace(re, '<span class="builtin">$1</span>');
        }

        // Numbers
        html = html.replace(/\b(\d+\.?\d*)\b/g, '<span class="number">$1</span>');

        // Strings (in quotes)
        html = html.replace(/(".*?")/g, '<span class="string">$1</span>');

        return html;
    }

    /**
     * Lua syntax highlighting (covers both PICO-8 and TIC-80 dialects).
     */
    _highlightLua(html) {
        // Line comments: -- to end of line
        html = html.replace(/(--.*)/g, '<span class="comment">$1</span>');

        // Strings
        html = html.replace(/("(?:[^"\\]|\\.)*")/g, '<span class="string">$1</span>');
        html = html.replace(/('(?:[^'\\]|\\.)*')/g, '<span class="string">$1</span>');

        // Lua keywords
        const keywords = [
            'function', 'end', 'if', 'then', 'else', 'elseif',
            'for', 'while', 'do', 'repeat', 'until',
            'local', 'return', 'break', 'in', 'not', 'and', 'or',
            'true', 'false', 'nil', 'goto',
        ];

        // PICO-8 / TIC-80 built-in functions
        const builtins = [
            'print', 'cls', 'pset', 'pget', 'line', 'rect', 'rectfill',
            'circ', 'circfill', 'tri', 'trifill', 'spr', 'sspr',
            'btn', 'btnp', 'sfx', 'music', 'rnd', 'flr', 'ceil',
            'abs', 'min', 'max', 'add', 'del', 'all', 'pairs', 'ipairs',
            'TIC', '_init', '_update', '_draw',
            'math%.sin', 'math%.cos', 'math%.sqrt', 'math%.floor',
            'math%.random', 'math%.abs', 'math%.pi',
            'table%.insert', 'table%.remove',
        ];

        for (const kw of keywords) {
            const re = new RegExp(`\\b(${kw})\\b`, 'g');
            html = html.replace(re, '<span class="keyword">$1</span>');
        }

        for (const fn of builtins) {
            const escaped = fn.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
            const re = new RegExp(`\\b(${escaped})\\b`, 'g');
            html = html.replace(re, '<span class="builtin">$1</span>');
        }

        // Numbers
        html = html.replace(/\b(\d+\.?\d*)\b/g, '<span class="number">$1</span>');

        return html;
    }

    /**
     * WGSL (WebGPU Shading Language) syntax highlighting.
     */
    _highlightWGSL(html) {
        // Line comments
        html = html.replace(/(\/\/.*)/g, '<span class="comment">$1</span>');

        // Strings (rarely used in WGSL, but handle for completeness)
        html = html.replace(/("(?:[^"\\]|\\.)*")/g, '<span class="string">$1</span>');

        // WGSL keywords
        const keywords = [
            'fn', 'var', 'let', 'const', 'struct', 'return', 'if', 'else',
            'for', 'while', 'loop', 'break', 'continue', 'discard',
            'switch', 'case', 'default', 'true', 'false',
        ];

        // WGSL types and built-in functions
        const builtins = [
            'vec2f', 'vec3f', 'vec4f', 'vec2i', 'vec3i', 'vec4i',
            'vec2u', 'vec3u', 'vec4u', 'mat2x2f', 'mat3x3f', 'mat4x4f',
            'f32', 'i32', 'u32', 'bool', 'array',
            'sin', 'cos', 'tan', 'sqrt', 'pow', 'exp', 'log', 'log2',
            'abs', 'min', 'max', 'clamp', 'mix', 'step', 'smoothstep',
            'length', 'distance', 'normalize', 'dot', 'cross',
            'floor', 'ceil', 'fract', 'round',
            'atan2', 'asin', 'acos',
        ];

        // WGSL decorators (@vertex, @fragment, @compute, @group, @binding, @builtin, @location)
        html = html.replace(/(@\w+)/g, '<span class="decorator">$1</span>');

        for (const kw of keywords) {
            const re = new RegExp(`\\b(${kw})\\b`, 'g');
            html = html.replace(re, '<span class="keyword">$1</span>');
        }

        for (const fn of builtins) {
            const re = new RegExp(`\\b(${fn})\\b`, 'g');
            html = html.replace(re, '<span class="builtin">$1</span>');
        }

        // Numbers
        html = html.replace(/\b(\d+\.?\d*)\b/g, '<span class="number">$1</span>');

        return html;
    }

    /**
     * Clean up event listeners.
     */
    destroy() {
        document.removeEventListener('keydown', this._onKeyDown);
        this.overlay.remove();
        this.panel.remove();
    }
}
