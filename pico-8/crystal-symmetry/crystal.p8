pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- =============================================
-- crystal symmetry engine
-- an interactive n-fold crystal growth generator
-- =============================================
-- this program grows fractal crystal structures
-- with adjustable rotational symmetry (3-12 fold).
-- think snowflakes (6-fold), starfish (5-fold),
-- or flowers (8-fold). each crystal is unique!
--
-- controls:
--   left/right arrows: change fold count (3-12)
--   up/down arrows:    change growth speed
--   x button:          force a new branch
--   z button:          reset the crystal
--
-- educational notes:
--   this is related to "l-systems" -- a way to
--   model plant/crystal growth using simple rules.
--   each branch can spawn child branches, creating
--   fractal-like recursive structures. we then
--   draw each branch n times, rotated evenly
--   around a center point, to create n-fold
--   rotational symmetry.

-- =============================================
-- global variables
-- =============================================
-- in lua, variables declared outside functions
-- are "global" -- accessible from anywhere.
-- in pico-8, we keep them at the top for clarity.

-- n_fold: how many times we rotate the pattern
-- (6 = snowflake, 5 = starfish, etc.)
n_fold = 6

-- growth_speed: how fast branches extend (pixels/frame)
growth_speed = 0.5

-- max_gen: maximum branching depth (generation)
-- higher = more complex crystals, but slower
max_gen = 5

-- branches: a lua table (array) holding all branches
-- each branch is itself a table (like a dictionary/object)
branches = {}

-- particles: sparkle effects at branch tips
particles = {}

-- t: a time counter for animations
t = 0

-- =============================================
-- _init() runs once when the cart starts
-- =============================================
-- pico-8 calls three special functions:
--   _init() : setup (runs once)
--   _update(): game logic (runs 30 times/sec)
--   _draw()  : rendering (runs 30 times/sec)

function _init()
  -- reset everything for a fresh crystal
  branches = {}
  particles = {}
  t = 0

  -- seed the crystal with one branch pointing up
  -- a branch is a lua table with these fields:
  --   angle   : direction in pico-8 units (0-1, not 0-360!)
  --   len     : current length in pixels
  --   max_len : how long this branch will grow
  --   gen     : generation (1=trunk, 2=first fork, etc.)
  --   color   : pico-8 palette color (0-15)
  --   px, py  : parent endpoint (where this branch starts)
  --   children: table of child branch indices
  --   active  : is this branch still growing?
  --   forked  : has this branch already spawned children?

  -- the first branch starts at the screen center (64,64)
  -- and points upward. in pico-8, angle 0.25 = up
  -- because sin/cos use 0-1 where 0=right, 0.25=up,
  -- 0.5=left, 0.75=down (it goes clockwise!)
  add(branches, {
    angle=0.25,      -- pointing upward
    len=0,           -- starts at zero length
    max_len=18+rnd(8), -- will grow 18-26 pixels
    gen=1,           -- first generation (trunk)
    color=12,        -- blue (pico-8 color 12)
    px=64,           -- parent x = screen center
    py=64,           -- parent y = screen center
    children={},     -- no children yet
    active=true,     -- still growing
    forked=false     -- hasn't branched yet
  })
end

-- =============================================
-- grow_branches(): extend all active branches
-- =============================================
-- called every frame from _update().
-- each active branch gets a little longer.
-- when a branch reaches max_len, it can fork
-- into child branches.

function grow_branches()
  for b in all(branches) do
    -- "all()" iterates over every item in a table
    -- it's a pico-8 convenience function

    if b.active then
      -- extend this branch by growth_speed pixels
      b.len = min(b.len + growth_speed, b.max_len)

      -- check if branch has fully grown
      if b.len >= b.max_len then
        b.active = false  -- stop growing

        -- try to fork into children (if not too deep)
        if not b.forked and b.gen < max_gen then
          try_fork(b)
        end
      end
    end
  end
end

-- =============================================
-- try_fork(): probabilistically create child branches
-- =============================================
-- when a branch finishes growing, it may spawn
-- 1-3 child branches at slight angle offsets.
-- this creates the fractal tree structure.
--
-- the probability and count decrease with each
-- generation, so the crystal doesn't explode
-- into too many branches.

function try_fork(parent)
  -- rnd(1) returns a random number 0-1
  -- higher generations are less likely to fork
  local fork_chance = 0.9 - (parent.gen * 0.12)

  if rnd(1) < fork_chance then
    parent.forked = true

    -- how many children? 2-3 for early gens, 1-2 for later
    local num_children = 2
    if parent.gen <= 2 and rnd(1) > 0.4 then
      num_children = 3
    end
    if parent.gen >= 4 then
      num_children = 1 + flr(rnd(2))
    end

    -- calculate the tip position of the parent
    -- (where children will start from)
    local tip_x = parent.px + cos(parent.angle) * parent.len
    local tip_y = parent.py + sin(parent.angle) * parent.len

    -- spawn children at slight angle offsets
    for i = 1, num_children do
      -- spread children evenly around parent angle
      -- the offset ranges from -0.08 to +0.08 (about +-30 degrees)
      local angle_offset = (i - (num_children + 1) / 2) * 0.06

      -- child branches are shorter than parents
      -- and get progressively shorter each generation
      local child_len = parent.max_len * (0.6 + rnd(0.2))

      -- colors fade through the palette as generations increase:
      -- gen 1: blue(12), gen 2: lavender(13), gen 3: light_gray(6),
      -- gen 4: pink(14), gen 5: peach(15)
      local gen_colors = {12, 13, 6, 14, 15}
      local child_color = gen_colors[min(parent.gen + 1, #gen_colors)]

      -- add() appends an item to a lua table (like push in js)
      add(branches, {
        angle = parent.angle + angle_offset,
        len = 0,
        max_len = child_len,
        gen = parent.gen + 1,
        color = child_color,
        px = tip_x,
        py = tip_y,
        children = {},
        active = true,
        forked = false
      })
    end

    -- spawn a sparkle particle at the fork point
    spawn_sparkle(tip_x, tip_y)
  end
end

-- =============================================
-- force_branch(): manually trigger branching
-- =============================================
-- called when the player presses X.
-- forces all fully-grown, un-forked branches
-- to create children immediately.

function force_branch()
  -- we iterate over a copy of the indices
  -- because we're adding to the table while iterating
  local to_fork = {}
  for i = 1, #branches do
    local b = branches[i]
    if not b.active and not b.forked and b.gen < max_gen then
      add(to_fork, b)
    end
  end
  for b in all(to_fork) do
    try_fork(b)
  end
end

-- =============================================
-- particle system: sparkle effects
-- =============================================
-- particles are tiny white dots that appear at
-- branch tips and fork points, then fade out.
-- each particle has x, y, lifetime, and velocity.

function spawn_sparkle(x, y)
  -- spawn 2-4 sparkle particles
  for i = 1, 2 + flr(rnd(3)) do
    add(particles, {
      x = x + rnd(4) - 2,    -- random offset +-2 pixels
      y = y + rnd(4) - 2,
      vx = rnd(0.6) - 0.3,   -- slow random velocity
      vy = rnd(0.6) - 0.3,
      life = 15 + flr(rnd(20)), -- frames until death
      max_life = 30
    })
  end
end

function update_particles()
  for p in all(particles) do
    -- move the particle
    p.x += p.vx
    p.y += p.vy
    -- count down its life
    p.life -= 1
    -- remove dead particles
    -- del() removes an item from a lua table
    if p.life <= 0 then
      del(particles, p)
    end
  end
end

-- =============================================
-- _update() runs 30 times per second
-- =============================================
-- this is where all game logic happens.
-- pico-8 calls this automatically every frame.

function _update()
  t += 1  -- increment frame counter

  -- ---- input handling ----
  -- btnp(n) returns true the frame a button is pressed
  -- (not held -- just the moment of pressing)
  -- btn(n) returns true while a button is held

  -- left arrow (button 0): decrease fold count
  if btnp(0) then
    n_fold = max(3, n_fold - 1)
    -- max() ensures we don't go below 3
  end

  -- right arrow (button 1): increase fold count
  if btnp(1) then
    n_fold = min(12, n_fold + 1)
    -- min() ensures we don't go above 12
  end

  -- up arrow (button 2): increase growth speed
  if btnp(2) then
    growth_speed = min(2, growth_speed + 0.2)
  end

  -- down arrow (button 3): decrease growth speed
  if btnp(3) then
    growth_speed = max(0.1, growth_speed - 0.2)
  end

  -- z button (button 4): reset crystal
  if btnp(4) then
    _init()
  end

  -- x button (button 5): force branch at all tips
  if btnp(5) then
    force_branch()
  end

  -- ---- simulation ----
  grow_branches()
  update_particles()
end

-- =============================================
-- draw_branch_rotated(): draw one branch n times
-- =============================================
-- this is the core of n-fold symmetry!
-- for each branch, we draw it n_fold times,
-- each rotated by (i / n_fold) turns.
--
-- how it works:
--   pico-8 angles go from 0 to 1 (a full circle).
--   to divide a circle into n equal parts,
--   we rotate by i/n for i=0,1,...,n-1.
--   for example, 6-fold: 0/6, 1/6, 2/6, 3/6, 4/6, 5/6

function draw_branch_rotated(b)
  for i = 0, n_fold - 1 do
    -- calculate the rotation offset for this copy
    -- i/n_fold gives us evenly spaced angles around the circle
    local rot = i / n_fold

    -- calculate start point:
    -- rotate the parent-to-start vector around center (64,64)
    local sx, sy = rotate_point(b.px, b.py, 64, 64, rot)

    -- calculate end point:
    -- the branch tip = start + (cos(angle), sin(angle)) * length
    local tip_x = b.px + cos(b.angle) * b.len
    local tip_y = b.py + sin(b.angle) * b.len
    local ex, ey = rotate_point(tip_x, tip_y, 64, 64, rot)

    -- draw the branch line
    -- line(x0, y0, x1, y1, color)
    line(sx, sy, ex, ey, b.color)

    -- draw a sparkle (white pixel) at tips of active branches
    if b.active and b.len > 2 then
      -- make sparkle blink by checking frame counter
      if t % 4 < 2 then
        pset(ex, ey, 7)  -- color 7 = white
      end
    end
  end
end

-- =============================================
-- rotate_point(): rotate (x,y) around (cx,cy)
-- =============================================
-- this is 2d rotation using polar coordinates!
-- formula:
--   dx = x - cx, dy = y - cy  (translate to origin)
--   new_x = dx*cos(a) - dy*sin(a) + cx
--   new_y = dx*sin(a) + dy*cos(a) + cy
--
-- remember: pico-8 sin/cos use 0-1 angles!
-- and pico-8 sin is INVERTED (sin(0.25)=-1, not +1)
-- so we negate sin to get standard math rotation.

function rotate_point(x, y, cx, cy, angle)
  local dx = x - cx
  local dy = y - cy
  -- pico-8's cos and sin with 0-1 angle range
  local c = cos(angle)
  local s = -sin(angle) -- negate because pico-8 sin is inverted
  local nx = dx * c - dy * s + cx
  local ny = dx * s + dy * c + cy
  return nx, ny
end

-- =============================================
-- _draw() runs 30 times per second (after _update)
-- =============================================
-- this is where all rendering happens.
-- always call cls() first to clear the screen!

function _draw()
  -- cls(color) clears the entire 128x128 screen
  -- color 1 = dark navy (#1d2b53) -- great dark background
  cls(1)

  -- ---- draw the crystal ----
  -- iterate through all branches and draw each one
  -- rotated n_fold times around the center
  for b in all(branches) do
    draw_branch_rotated(b)
  end

  -- ---- draw particles (sparkles) ----
  -- particles also get drawn n_fold times for symmetry!
  for p in all(particles) do
    -- particle brightness fades as life decreases
    local brightness = 7  -- white
    if p.life < 10 then
      brightness = 6      -- light gray when fading
    end
    if p.life < 5 then
      brightness = 5      -- dark gray near death
    end

    for i = 0, n_fold - 1 do
      local rot = i / n_fold
      local rx, ry = rotate_point(p.x, p.y, 64, 64, rot)
      pset(rx, ry, brightness)
    end
  end

  -- ---- draw a subtle center dot ----
  circfill(64, 64, 1, 7)  -- white dot at center

  -- ---- draw the hud (heads-up display) ----
  -- print(text, x, y, color)
  -- the hud shows current settings at the top

  -- dark background strip for readability
  rectfill(0, 0, 127, 8, 0)

  -- title and fold count
  print("crystal \x97"..n_fold.."-fold", 2, 2, 12)
  -- \x97 is a pico-8 special char (dot separator)

  -- speed indicator
  local speed_str = "spd:"..tostring(flr(growth_speed*10))
  print(speed_str, 90, 2, 6)

  -- branch count (shows how complex the crystal is)
  local branch_str = "#"..tostring(#branches)
  print(branch_str, 108, 2, 5)

  -- ---- draw control hints at bottom ----
  rectfill(0, 120, 127, 127, 0)
  print("\x8b\x91 fold \x94\x83 spd", 2, 121, 5)
  -- \x8b=left \x91=right \x94=up \x83=down (pico-8 button glyphs)
  print("\x97x:branch \x97z:reset", 2, 121+5, 5)
  -- \x97 is a bullet point character
end

-- =============================================
-- end of crystal symmetry engine
-- =============================================
-- things to try:
--   - set n_fold to 6 for snowflakes
--   - set n_fold to 5 for starfish shapes
--   - set n_fold to 8 for flower patterns
--   - press x repeatedly for dense crystals
--   - watch how colors change by generation
--
-- how this relates to real crystals:
--   real snowflakes have 6-fold symmetry because
--   water molecules bond at 60-degree angles.
--   this program simulates that by drawing each
--   branch 6 times, rotated by 60 degrees each.
--   the branching rules are like an "l-system" --
--   a set of growth rules that produce fractal
--   patterns found throughout nature.
