-- title:  Tessellation Lab
-- author: Epochs Museum
-- desc:   Interactive tessellation explorer with 4 tiling modes
-- script: lua

-- ============================================================
-- TESSELLATION LAB
-- ============================================================
-- Explore four different ways to tile an infinite plane!
-- A "tessellation" is a pattern of shapes that covers a
-- surface with NO gaps and NO overlaps — like floor tiles.
--
-- WHAT YOU'LL LEARN:
--   - Hexagonal grid coordinate systems
--   - Penrose tilings: aperiodic patterns that never repeat
--   - Islamic star geometry: overlapping rotated polygons
--   - Translation tilings: shapes that tile by shifting
--   - Trigonometry for polygon vertices
--   - Camera/viewport systems for panning
--
-- CONTROLS:
--   Arrow keys = pan the camera (scroll around)
--   A button   = cycle through 4 tiling modes
--   B button   = cycle tile fill color
--   X button   = toggle wireframe / filled mode
--
-- TIC-80 BASICS:
--   Screen is 240x136 pixels with 16 colors (Sweetie-16).
--   TIC() is called 60 times per second.
--   BOOT() runs once at startup for initialization.
-- ============================================================

-- ============================================================
-- CONSTANTS
-- ============================================================

-- Camera pan speed in pixels per frame.
-- At 60 FPS, this means the camera moves 120 pixels/second.
PAN_SPEED = 2

-- The four tiling modes.
-- We store them as numbers (1-4) and use a lookup table
-- for display names.
MODE_HEX     = 1   -- hexagonal honeycomb
MODE_PENROSE = 2   -- Penrose P3 rhombus (aperiodic)
MODE_ISLAMIC = 3   -- Islamic 8-pointed star
MODE_LSHAPE  = 4   -- L-shaped translation tiling
NUM_MODES    = 4

MODE_NAMES = {
  "HEXAGONAL HONEYCOMB",
  "PENROSE TILING (P3)",
  "ISLAMIC 8-STAR",
  "L-SHAPE TILING"
}

-- Short descriptions for each mode shown at top
MODE_DESCS = {
  "6-fold rotational + translational symmetry",
  "5-fold local symmetry, NEVER repeats!",
  "8-fold rotational symmetry (p4m group)",
  "Translation symmetry only"
}

-- ============================================================
-- STATE VARIABLES
-- ============================================================

mode       = MODE_HEX  -- current tiling mode (1-4)
cam_x      = 0         -- camera offset in x (for panning)
cam_y      = 0         -- camera offset in y (for panning)
fill_color = 6         -- current fill color (Sweetie-16 index)
wireframe  = false     -- true = outlines only, false = filled
penrose_tris = {}      -- pre-computed Penrose triangles (generated in BOOT)

-- The Sweetie-16 palette colors that work well for fills.
-- We skip very dark and very light colors for better visibility.
FILL_COLORS = {2, 3, 4, 5, 6, 7, 8, 9, 10, 11}
fill_index  = 5  -- index into FILL_COLORS

-- ============================================================
-- BOOT() — Initialization
-- ============================================================
-- Pre-compute the Penrose tiling at startup because the
-- subdivision algorithm is too expensive to run every frame.
-- The other tiling modes are simple enough to compute on-the-fly.

function BOOT()
  math.randomseed(time())
  generate_penrose()
end

-- ============================================================
-- PENROSE TILING GENERATION
-- ============================================================
-- The Penrose P3 tiling uses "inflate-and-subdivide":
--   1. Start with a ring of triangles forming a decagon
--   2. Subdivide each triangle into smaller triangles
--   3. Repeat 2-3 times for detail
--
-- The result is a pattern with 5-fold symmetry that NEVER
-- repeats — no matter how far you extend it! This is called
-- an "aperiodic tiling." Penrose tiles are connected to
-- quasicrystals, which won Dan Shechtman the Nobel Prize
-- in Chemistry (2011).
--
-- We use two types of triangles:
--   Type 0: "thin" (acute) Robinson triangle
--   Type 1: "thick" (obtuse) Robinson triangle
-- The golden ratio (phi ≈ 1.618) controls the proportions.

PHI = (1 + math.sqrt(5)) / 2  -- the Golden Ratio ≈ 1.618

function generate_penrose()
  -- STEP 1: Create the initial decagon from 10 triangles.
  -- A decagon has 10 sides, so we create 10 "thick" triangles
  -- radiating from the center, each spanning 36 degrees (360/10).
  penrose_tris = {}
  local cx, cy = 120, 68  -- center of screen
  local r = 100  -- radius of the initial decagon

  for i = 0, 9 do
    -- Each triangle has vertices A (center), B and C (on the circle).
    -- The angle offset of pi/10 aligns the decagon nicely.
    local angle1 = (2*i - 1) * math.pi / 10
    local angle2 = (2*i + 1) * math.pi / 10

    local ax = cx
    local ay = cy
    local bx = cx + r * math.cos(angle1)
    local by = cy + r * math.sin(angle1)
    local ccx = cx + r * math.cos(angle2)
    local ccy = cy + r * math.sin(angle2)

    -- Type 0 = thick triangle. We alternate orientation.
    -- The 'type' field (0 or 1) tells the subdivider which
    -- rules to apply when splitting this triangle.
    table.insert(penrose_tris, {
      type = 0,
      ax=ax, ay=ay, bx=bx, by=by, cx=ccx, cy=ccy
    })
  end

  -- STEP 2: Subdivide 3 times.
  -- Each subdivision replaces every triangle with 2-3 smaller ones
  -- following specific geometric rules. More subdivisions = more detail.
  for level = 1, 3 do
    penrose_tris = subdivide_penrose(penrose_tris)
  end
end

function subdivide_penrose(triangles)
  -- INFLATE-AND-SUBDIVIDE: the core Penrose algorithm.
  -- Each triangle type has its own subdivision rule:
  --
  -- Type 0 (thick): split into 2 thick + 1 thin triangle
  -- Type 1 (thin):  split into 1 thick + 1 thin triangle
  --
  -- The split points are determined by the golden ratio!
  -- A point P divides a line segment A-B in the golden ratio
  -- when: AP/PB = phi (the golden ratio).

  local result = {}

  for _, t in ipairs(triangles) do
    if t.type == 0 then
      -- THICK triangle subdivision:
      -- Point P splits A-B in the golden ratio
      -- Point Q splits A-C in the golden ratio
      local px = t.ax + (t.bx - t.ax) / PHI
      local py = t.ay + (t.by - t.ay) / PHI
      local qx = t.ax + (t.cx - t.ax) / PHI
      local qy = t.ay + (t.cy - t.ay) / PHI

      -- Create 3 smaller triangles
      table.insert(result, {type=0, ax=px, ay=py, bx=t.cx, by=t.cy, cx=t.bx, cy=t.by})
      table.insert(result, {type=1, ax=px, ay=py, bx=qx, by=qy, cx=t.cx, cy=t.cy})
      table.insert(result, {type=0, ax=qx, ay=qy, bx=px, by=py, cx=t.ax, cy=t.ay})
    else
      -- THIN triangle subdivision:
      -- Point P splits B-A in the golden ratio
      local px = t.bx + (t.ax - t.bx) / PHI
      local py = t.by + (t.ay - t.by) / PHI

      -- Create 2 smaller triangles
      table.insert(result, {type=1, ax=t.cx, ay=t.cy, bx=px, by=py, cx=t.bx, cy=t.by})
      table.insert(result, {type=0, ax=px, ay=py, bx=t.cx, by=t.cy, cx=t.ax, cy=t.ay})
    end
  end

  return result
end

-- ============================================================
-- HEXAGON DRAWING
-- ============================================================
-- A regular hexagon has 6 equal sides and 6 vertices equally
-- spaced around a circle. We compute vertex positions using
-- trigonometry: x = center_x + radius * cos(angle)
--               y = center_y + radius * sin(angle)
--
-- This is the fundamental technique for drawing ANY regular
-- polygon — just change the number of vertices!

function draw_hexagon(cx, cy, r, color)
  -- Calculate all 6 vertices
  -- A hexagon's vertices are at 60-degree intervals (360/6)
  local vx = {}
  local vy = {}
  for i = 0, 5 do
    local angle = i / 6 * math.pi * 2  -- convert to radians
    vx[i] = cx + math.cos(angle) * r
    vy[i] = cy + math.sin(angle) * r
  end

  if wireframe then
    -- WIREFRAME MODE: draw 6 line segments connecting vertices
    for i = 0, 5 do
      local next = (i + 1) % 6
      line(vx[i], vy[i], vx[next], vy[next], color)
    end
  else
    -- FILLED MODE: draw 4 triangles from center to fill the hex.
    -- We need 4 triangles to fill a hexagon (6 would also work,
    -- but we can cover it with fewer since tri() fills any shape).
    for i = 0, 5 do
      local next = (i + 1) % 6
      tri(cx, cy, vx[i], vy[i], vx[next], vy[next], color)
    end
  end
end

-- ============================================================
-- HEXAGONAL GRID
-- ============================================================
-- The honeycomb is nature's most efficient 2D tiling.
-- Bees use it because hexagons pack circles most efficiently!
--
-- We use "offset coordinates": every other column is shifted
-- down by half a hex height. This is the simplest hex grid
-- system (alternatives: axial, cube coordinates).

function draw_hex_grid()
  local size = 12  -- hex radius in pixels
  -- Hex geometry: width = 2*size, height = sqrt(3)*size
  local w = size * 2
  local h = size * 1.732  -- sqrt(3) ≈ 1.732

  -- We draw extra tiles beyond the screen edges so panning
  -- doesn't reveal gaps. The camera offset is applied by
  -- shifting all tile positions.
  for row = -3, 12 do
    for col = -3, 22 do
      -- Convert grid position to pixel position
      local x = col * w * 0.75 - cam_x
      local y = row * h - cam_y

      -- OFFSET: odd columns shift down by half a hex height.
      -- This is what makes hexagons interlock!
      if col % 2 == 1 then
        y = y + h / 2
      end

      -- Only draw if the hex is visible on screen (optimization).
      -- Without this check, we'd waste time drawing off-screen hexes.
      if x > -size*2 and x < 240+size*2 and
         y > -size*2 and y < 136+size*2 then
        -- Alternate colors for a checkerboard-like pattern
        local c = fill_color
        if (row + col) % 3 == 0 then c = fill_color + 1 end
        if c > 15 then c = 1 end
        draw_hexagon(x, y, size, c)
      end
    end
  end
end

-- ============================================================
-- PENROSE TILING DRAWING
-- ============================================================
-- We draw the pre-computed Penrose triangles, applying the
-- camera offset. Thick and thin triangles get different colors
-- to make the pattern structure visible.

function draw_penrose_tiling()
  for _, t in ipairs(penrose_tris) do
    -- Apply camera offset to all vertices
    local ax = t.ax - cam_x
    local ay = t.ay - cam_y
    local bx = t.bx - cam_x
    local by = t.by - cam_y
    local ccx = t.cx - cam_x
    local ccy = t.cy - cam_y

    -- Skip triangles that are entirely off-screen (optimization)
    local min_x = math.min(ax, bx, ccx)
    local max_x = math.max(ax, bx, ccx)
    local min_y = math.min(ay, by, ccy)
    local max_y = math.max(ay, by, ccy)
    if max_x < -10 or min_x > 250 or max_y < -10 or min_y > 146 then
      goto continue
    end

    -- Color based on triangle type:
    -- Type 0 (thick) = primary fill color
    -- Type 1 (thin)  = lighter shade
    local c = fill_color
    if t.type == 1 then
      c = fill_color + 2
      if c > 15 then c = c - 14 end
    end

    if wireframe then
      -- Draw the outline of each triangle
      line(ax, ay, bx, by, c)
      line(bx, by, ccx, ccy, c)
      line(ccx, ccy, ax, ay, c)
    else
      -- Fill the triangle
      tri(ax, ay, bx, by, ccx, ccy, c)
      -- Draw a subtle border on top for visibility
      line(ax, ay, bx, by, 15)
    end

    ::continue::
  end
end

-- ============================================================
-- ISLAMIC STAR PATTERN
-- ============================================================
-- Islamic geometric art creates stunning patterns by
-- overlapping simple shapes. The 8-pointed star (octagram)
-- is made from TWO squares — one axis-aligned and one
-- rotated 45 degrees. Where they overlap, an 8-pointed
-- star appears!
--
-- Mathematically, this pattern has the symmetry group "p4m",
-- which means it has 4-fold rotational symmetry PLUS mirror
-- symmetry in 4 directions. You can see these patterns in
-- the Alhambra palace in Spain and mosques worldwide.

function draw_star8(cx, cy, r, color)
  -- Draw two overlapping squares, one rotated 45 degrees.
  -- A square has 4 vertices at 90-degree intervals.

  -- SQUARE 1: axis-aligned (0, 90, 180, 270 degrees)
  local s1 = {}
  for i = 0, 3 do
    local angle = i * math.pi / 2 + math.pi / 4
    s1[i] = {
      x = cx + math.cos(angle) * r,
      y = cy + math.sin(angle) * r
    }
  end

  -- SQUARE 2: rotated 45 degrees (45, 135, 225, 315 degrees)
  local s2 = {}
  for i = 0, 3 do
    local angle = i * math.pi / 2  -- no offset = 45deg from square 1
    s2[i] = {
      x = cx + math.cos(angle) * r,
      y = cy + math.sin(angle) * r
    }
  end

  if wireframe then
    -- Draw both square outlines
    for i = 0, 3 do
      local next = (i + 1) % 4
      line(s1[i].x, s1[i].y, s1[next].x, s1[next].y, color)
      line(s2[i].x, s2[i].y, s2[next].x, s2[next].y, color)
    end
  else
    -- Fill both squares using triangles.
    -- Each square is filled with 2 triangles (splitting the quad).
    tri(s1[0].x,s1[0].y, s1[1].x,s1[1].y, s1[2].x,s1[2].y, color)
    tri(s1[0].x,s1[0].y, s1[2].x,s1[2].y, s1[3].x,s1[3].y, color)

    local c2 = color + 1
    if c2 > 15 then c2 = 1 end
    tri(s2[0].x,s2[0].y, s2[1].x,s2[1].y, s2[2].x,s2[2].y, c2)
    tri(s2[0].x,s2[0].y, s2[2].x,s2[2].y, s2[3].x,s2[3].y, c2)

    -- Draw outlines for definition
    for i = 0, 3 do
      local next = (i + 1) % 4
      line(s1[i].x, s1[i].y, s1[next].x, s1[next].y, 15)
      line(s2[i].x, s2[i].y, s2[next].x, s2[next].y, 15)
    end
  end
end

function draw_islamic_grid()
  -- Tile the 8-pointed stars in a grid pattern.
  -- The spacing between star centers determines how they interlock.
  local spacing = 30  -- distance between star centers
  local r = 14        -- star radius

  for row = -2, 6 do
    for col = -2, 10 do
      local x = col * spacing - cam_x
      local y = row * spacing - cam_y

      -- Only draw visible stars
      if x > -r*2 and x < 240+r*2 and
         y > -r*2 and y < 136+r*2 then
        draw_star8(x, y, r, fill_color)
      end
    end
  end
end

-- ============================================================
-- L-SHAPE TILING
-- ============================================================
-- An L-shaped tile (like an "L" Tetris piece) can tile the
-- plane using ONLY translations — no rotations or reflections
-- needed! This is the simplest type of symmetry: just slide
-- copies of the shape in a grid.
--
-- The L-shape is made of 3 unit squares arranged like:
--   [X]
--   [X][X]
--
-- Four L-shapes together form a 2x2 square, which then
-- tiles trivially. This is a "rep-tile": a shape that can
-- be divided into smaller copies of itself.

function draw_lshape(x, y, size, color)
  -- Draw an L-shape made of 3 squares
  -- Layout:
  --   [top]
  --   [bot][right]
  local s = size

  if wireframe then
    -- Draw the L-shape outline
    -- Trace the outer boundary of the L shape
    line(x, y, x+s, y, color)           -- top of upper square
    line(x+s, y, x+s, y+s, color)       -- right of upper square
    line(x+s, y+s, x+2*s, y+s, color)   -- top of right square
    line(x+2*s, y+s, x+2*s, y+2*s, color) -- right of right square
    line(x+2*s, y+2*s, x, y+2*s, color) -- bottom
    line(x, y+2*s, x, y, color)         -- left side
  else
    -- Fill with rectangles
    rect(x, y, s, s, color)              -- top square
    rect(x, y+s, s, s, color)            -- bottom-left square
    rect(x+s, y+s, s, s, color)          -- bottom-right square
    -- Draw grid lines for visibility
    rectb(x, y, s+1, s+1, 15)
    rectb(x, y+s, s+1, s+1, 15)
    rectb(x+s, y+s, s+1, s+1, 15)
  end
end

function draw_lshape_grid()
  -- Tile L-shapes across the screen.
  -- Four L-shapes pack together to form a 2x2 block:
  --   [A ][B B]      Where A, B, C, D are four different
  --   [A A][D ]      L-shapes, each rotated 90 degrees.
  --   [C C][D ]
  --   [C ][D D]... (not exact but gives the idea)
  --
  -- For simplicity, we'll tile using a modular approach:
  -- alternate orientations in a 2x2 super-cell.

  local s = 10  -- unit square size

  for row = -2, 10 do
    for col = -2, 16 do
      local base_x = col * s * 2 - cam_x
      local base_y = row * s * 2 - cam_y

      -- Only draw visible tiles
      if base_x > -s*4 and base_x < 240+s*4 and
         base_y > -s*4 and base_y < 136+s*4 then

        -- Alternate colors based on position for visual clarity
        local c1 = fill_color
        local c2 = fill_color + 2
        if c2 > 15 then c2 = c2 - 14 end

        -- Orientation 1: standard L
        if (row + col) % 2 == 0 then
          draw_lshape(base_x, base_y, s, c1)
        else
          -- Orientation 2: mirror L (draw flipped)
          -- We flip by offsetting the "extra" square to the left
          if wireframe then
            line(base_x+s, base_y, base_x+2*s, base_y, c2)
            line(base_x+2*s, base_y, base_x+2*s, base_y+2*s, c2)
            line(base_x+2*s, base_y+2*s, base_x, base_y+2*s, c2)
            line(base_x, base_y+2*s, base_x, base_y+s, c2)
            line(base_x, base_y+s, base_x+s, base_y+s, c2)
            line(base_x+s, base_y+s, base_x+s, base_y, c2)
          else
            rect(base_x+s, base_y, s, s, c2)
            rect(base_x, base_y+s, s, s, c2)
            rect(base_x+s, base_y+s, s, s, c2)
            rectb(base_x+s, base_y, s+1, s+1, 15)
            rectb(base_x, base_y+s, s+1, s+1, 15)
            rectb(base_x+s, base_y+s, s+1, s+1, 15)
          end
        end
      end
    end
  end
end

-- ============================================================
-- INPUT HANDLING
-- ============================================================
-- We check for button presses every frame.
-- btn(id) returns true if the button is HELD (good for movement).
-- btnp(id) returns true only on the first frame (good for toggles).

function handle_input()
  -- ARROW KEYS: pan the camera.
  -- Using btn() (not btnp()) so holding the key scrolls smoothly.
  if btn(0) then cam_y = cam_y - PAN_SPEED end  -- up
  if btn(1) then cam_y = cam_y + PAN_SPEED end  -- down
  if btn(2) then cam_x = cam_x - PAN_SPEED end  -- left
  if btn(3) then cam_x = cam_x + PAN_SPEED end  -- right

  -- A BUTTON: cycle tiling mode (1 -> 2 -> 3 -> 4 -> 1)
  if btnp(4) then
    mode = mode + 1
    if mode > NUM_MODES then mode = 1 end
    -- Reset camera when switching modes so each starts centered
    cam_x = 0
    cam_y = 0
  end

  -- B BUTTON: cycle fill color through our curated palette
  if btnp(5) then
    fill_index = fill_index + 1
    if fill_index > #FILL_COLORS then fill_index = 1 end
    fill_color = FILL_COLORS[fill_index]
  end

  -- X BUTTON: toggle wireframe/filled mode
  if btnp(6) then
    wireframe = not wireframe
  end
end

-- ============================================================
-- HUD DRAWING
-- ============================================================
-- The HUD shows the current mode, a brief description,
-- and a controls legend. Good UI always tells the user
-- what mode they're in and how to change it.

function draw_hud()
  -- Semi-transparent background bar at top
  -- (We draw a dark rectangle to make text readable over the tiling)
  rect(0, 0, 240, 18, 0)

  -- Mode name and description
  print(MODE_NAMES[mode], 4, 2, 12, true)
  print(MODE_DESCS[mode], 4, 10, 14, true)

  -- Controls legend at bottom
  rect(0, 126, 240, 10, 0)
  print("ARROWS:pan  A:mode  B:color  X:wireframe", 4, 128, 13, true)
end

-- ============================================================
-- TIC() — Main Loop
-- ============================================================
-- Every frame: handle input, clear screen, draw the tiling,
-- then draw the HUD on top.

function TIC()
  -- Process input first (before drawing)
  handle_input()

  -- Clear the screen to dark navy
  cls(0)

  -- Draw the current tiling mode.
  -- This is a DISPATCH pattern: based on the mode variable,
  -- we call the appropriate drawing function.
  if mode == MODE_HEX then
    draw_hex_grid()
  elseif mode == MODE_PENROSE then
    draw_penrose_tiling()
  elseif mode == MODE_ISLAMIC then
    draw_islamic_grid()
  elseif mode == MODE_LSHAPE then
    draw_lshape_grid()
  end

  -- Draw the HUD on top of everything
  draw_hud()
end

-- ============================================================
-- END OF TESSELLATION LAB
-- ============================================================
-- KEY TAKEAWAYS:
--   1. Regular hexagons tile with 6-fold rotational symmetry.
--      Bees and nature use this pattern for efficiency.
--   2. Penrose tiles have 5-fold LOCAL symmetry but NEVER
--      repeat globally — they are "aperiodic." Connected to
--      quasicrystals (Nobel Prize 2011).
--   3. Islamic star patterns use overlapping regular polygons.
--      Two squares rotated 45 degrees create an 8-pointed star.
--   4. L-shapes tile by pure translation — the simplest symmetry.
--   5. Trigonometry (sin/cos) computes polygon vertex positions.
--   6. A camera system lets users explore infinite patterns.
-- ============================================================
