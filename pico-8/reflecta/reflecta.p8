pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
-- =============================================
-- reflecta
-- a symmetry puzzle game
-- =============================================
-- complete mirror patterns by placing the
-- missing blocks on the right side of the grid.
--
-- controls:
--   arrow keys: move cursor
--   x button:   place/cycle block color
--   z button:   undo last placement
--
-- the game teaches symmetry through gameplay:
--   levels 1-3: horizontal reflection (mirror left-right)
--   levels 4-5: more complex horizontal reflection
--   levels 6-7: vertical reflection (mirror top-bottom)
--   level 8:    180-degree rotational symmetry
--
-- educational notes:
--   "symmetry" means a shape looks the same after
--   a transformation (flip, rotate, etc.).
--   - reflection: flip across an axis (like a mirror)
--   - rotation: spin around a center point
--   this game trains your brain to see and predict
--   these transforms!

-- =============================================
-- constants
-- =============================================
-- in lua, there's no "const" keyword, but we
-- use ALL_CAPS names by convention to mean
-- "don't change this variable."

-- grid dimensions
grid_w = 8     -- 8 columns
grid_h = 8     -- 8 rows

-- each cell is 14x14 pixels with a 2px gap
cell_size = 14
cell_gap = 2
-- total grid width: 8 * (14+2) = 128 pixels -- fits perfectly!

-- grid offset (top-left corner of the grid on screen)
grid_ox = 0
grid_oy = 8    -- leave 8px at top for title/info

-- mirror line position (between columns 3 and 4)
mirror_x = 64  -- center of 128px screen

-- available block colors (pico-8 palette indices)
-- we skip 0 (black, used for empty) and 1 (dark navy, bg)
block_colors = {8, 9, 10, 11, 12, 14}
-- 8=red, 9=orange, 10=yellow, 11=green, 12=blue, 14=pink

-- =============================================
-- game state variables
-- =============================================

-- state machine: games often use a "state" variable
-- to track what phase the game is in.
-- this is called the "state machine pattern."
-- states: "title", "play", "win", "level_intro"
state = "title"

-- the grid: a 2d table (array of arrays)
-- grid[row][col] = color index (0 = empty)
grid = {}

-- which cells the player needs to fill
-- targets[row][col] = expected color (0 = not a target)
targets = {}

-- player cursor position (grid coordinates, 1-indexed)
cursor_x = 5  -- start on right side
cursor_y = 1

-- current level (1-8)
level = 1

-- mistake counter for star rating
mistakes = 0

-- undo stack: stores previous placements so z can undo
-- each entry: {x=col, y=row, prev_color=old_value}
undo_stack = {}

-- animation timer
anim_t = 0

-- star rating for current level
stars = 0

-- color selection index (which color is selected)
color_idx = 1

-- =============================================
-- level data
-- =============================================
-- each level defines:
--   pattern: {row, col, color} entries for the left/source side
--   symmetry: "h" (horizontal/left-right), "v" (vertical/up-down), "r" (rotation 180)
--
-- the game computes the "answer" by applying the
-- symmetry transform to each pattern block.

levels = {}

-- level 1: simple horizontal reflection, just 3 blocks
-- "horizontal reflection" means: mirror across the vertical line at x=64
-- if a block is at column c, its mirror is at column (grid_w+1-c)
levels[1] = {
  symmetry = "h",
  pattern = {
    {3, 2, 8},   -- row 3, col 2, red
    {4, 3, 11},  -- row 4, col 3, green
    {5, 2, 12},  -- row 5, col 2, blue
  }
}

-- level 2: horizontal reflection, 4 blocks in an L-shape
levels[2] = {
  symmetry = "h",
  pattern = {
    {2, 1, 10},   -- yellow
    {3, 1, 10},
    {4, 1, 10},
    {4, 2, 9},    -- orange
  }
}

-- level 3: horizontal, a diamond shape
levels[3] = {
  symmetry = "h",
  pattern = {
    {2, 3, 14},   -- pink
    {3, 2, 12},   -- blue
    {3, 4, 12},   -- blue
    {4, 3, 14},   -- pink
    {3, 3, 8},    -- red center
  }
}

-- level 4: horizontal, more complex - cross pattern
levels[4] = {
  symmetry = "h",
  pattern = {
    {1, 2, 11},   -- green
    {2, 1, 11},
    {2, 2, 10},   -- yellow center
    {2, 3, 11},
    {3, 2, 11},
    {4, 2, 8},    -- red
    {4, 3, 9},    -- orange
  }
}

-- level 5: horizontal, larger pattern
levels[5] = {
  symmetry = "h",
  pattern = {
    {1, 1, 12},   -- blue border
    {1, 2, 12},
    {1, 3, 12},
    {2, 1, 12},
    {2, 2, 14},   -- pink inside
    {2, 3, 12},
    {3, 1, 12},
    {3, 2, 12},
    {3, 3, 12},
  }
}

-- level 6: vertical reflection (mirror top-bottom)
-- "vertical reflection" means: if a block is at row r,
-- its mirror is at row (grid_h+1-r)
levels[6] = {
  symmetry = "v",
  pattern = {
    {1, 3, 9},    -- orange, top area
    {1, 4, 9},
    {2, 2, 10},   -- yellow
    {2, 5, 10},
    {1, 6, 9},
    {1, 7, 9},    -- note: spans both halves for vertical
  }
}

-- level 7: vertical, staircase pattern
levels[7] = {
  symmetry = "v",
  pattern = {
    {1, 1, 8},    -- red staircase going right
    {1, 2, 8},
    {2, 3, 11},   -- green
    {2, 4, 11},
    {3, 5, 12},   -- blue
    {3, 6, 12},
  }
}

-- level 8: 180-degree rotation
-- "rotational symmetry" means: rotating the whole grid
-- 180 degrees around its center produces the same image.
-- if a block is at (r,c), its rotated position is
-- (grid_h+1-r, grid_w+1-c)
levels[8] = {
  symmetry = "r",
  pattern = {
    {1, 1, 8},    -- red corner
    {1, 2, 9},    -- orange
    {2, 1, 10},   -- yellow
    {2, 3, 11},   -- green
    {3, 2, 12},   -- blue
    {3, 4, 14},   -- pink
  }
}

-- =============================================
-- helper: apply symmetry transform
-- =============================================
-- given a grid position (row, col), return the
-- position of its symmetric partner.
-- this is the mathematical heart of the game!

function apply_symmetry(row, col, sym_type)
  if sym_type == "h" then
    -- horizontal reflection: mirror across vertical center line
    -- column c maps to (grid_w + 1 - c)
    -- row stays the same
    -- example: col 2 in an 8-wide grid -> col 7
    return row, grid_w + 1 - col

  elseif sym_type == "v" then
    -- vertical reflection: mirror across horizontal center line
    -- row r maps to (grid_h + 1 - r)
    -- column stays the same
    return grid_h + 1 - row, col

  elseif sym_type == "r" then
    -- 180-degree rotation: both row AND column flip
    -- (r,c) maps to (grid_h+1-r, grid_w+1-c)
    -- this is equivalent to reflecting in BOTH axes!
    return grid_h + 1 - row, grid_w + 1 - col
  end

  -- fallback (should never reach here)
  return row, col
end

-- =============================================
-- setup_level(): prepare a level for play
-- =============================================
-- this function:
--   1. clears the grid
--   2. places the pattern blocks (source side)
--   3. computes the target (answer) positions
--   4. places some targets as "hints" to help the player

function setup_level(lvl_num)
  -- clamp level number to valid range
  lvl_num = mid(1, lvl_num, #levels)

  local lvl = levels[lvl_num]

  -- clear grid and targets (fill with zeros)
  -- in lua, we create 2d arrays as "table of tables"
  grid = {}
  targets = {}
  for r = 1, grid_h do
    grid[r] = {}
    targets[r] = {}
    for c = 1, grid_w do
      grid[r][c] = 0
      targets[r][c] = 0
    end
  end

  -- place pattern blocks on the grid
  for entry in all(lvl.pattern) do
    local r = entry[1]  -- row
    local c = entry[2]  -- column
    local clr = entry[3]  -- color
    grid[r][c] = clr
  end

  -- compute targets: apply symmetry to each pattern block
  for entry in all(lvl.pattern) do
    local r = entry[1]
    local c = entry[2]
    local clr = entry[3]

    -- find the symmetric position
    local tr, tc = apply_symmetry(r, c, lvl.symmetry)

    -- make sure it's in bounds
    if tr >= 1 and tr <= grid_h and tc >= 1 and tc <= grid_w then
      -- set the target (what the player must place)
      targets[tr][tc] = clr

      -- if this target overlaps with a pattern block,
      -- it's already filled in (no action needed by player)
      -- otherwise the player must fill it
    end
  end

  -- pre-fill pattern blocks that ARE on the target side
  -- (some levels have the source blocks spanning both sides)
  for entry in all(lvl.pattern) do
    local r = entry[1]
    local c = entry[2]
    -- if a pattern block happens to be in a target position,
    -- mark it as pre-filled so the player doesn't need to place it
  end

  -- reset play state
  mistakes = 0
  undo_stack = {}
  color_idx = 1

  -- position cursor on the first empty target cell
  cursor_x = 5
  cursor_y = 1
  find_first_target()
end

-- =============================================
-- find_first_target(): move cursor to first empty target
-- =============================================
function find_first_target()
  for r = 1, grid_h do
    for c = 1, grid_w do
      if targets[r][c] > 0 and grid[r][c] == 0 then
        cursor_x = c
        cursor_y = r
        return
      end
    end
  end
end

-- =============================================
-- check_win(): are all targets filled correctly?
-- =============================================
function check_win()
  for r = 1, grid_h do
    for c = 1, grid_w do
      if targets[r][c] > 0 then
        -- this cell needs to match the target color
        if grid[r][c] != targets[r][c] then
          return false
        end
      end
    end
  end
  return true
end

-- =============================================
-- count_remaining(): how many targets are empty?
-- =============================================
function count_remaining()
  local count = 0
  for r = 1, grid_h do
    for c = 1, grid_w do
      if targets[r][c] > 0 and grid[r][c] == 0 then
        count += 1
      end
    end
  end
  return count
end

-- =============================================
-- _init(): pico-8 initialization
-- =============================================
function _init()
  state = "title"
  level = 1
  anim_t = 0
end

-- =============================================
-- _update(): pico-8 game logic (30fps)
-- =============================================
function _update()
  anim_t += 1

  -- dispatch to the appropriate state handler
  -- this is a common game pattern: each state
  -- has its own update and draw functions.
  if state == "title" then
    update_title()
  elseif state == "level_intro" then
    update_level_intro()
  elseif state == "play" then
    update_play()
  elseif state == "win" then
    update_win()
  end
end

-- =============================================
-- title screen logic
-- =============================================
function update_title()
  -- x or z to start
  if btnp(4) or btnp(5) then
    setup_level(level)
    state = "level_intro"
    anim_t = 0
  end
end

function draw_title()
  cls(1)  -- dark navy background

  -- title text with color cycling
  -- pico-8's print returns the x position after printing,
  -- which is useful for centering text.
  local title_col = 8 + (anim_t \ 8) % 4
  -- the \ operator is integer division (like // in python)
  -- this cycles through colors 8,9,10,11 every 8 frames
  print("reflecta", 38, 30, title_col)
  print("a symmetry puzzle", 24, 42, 6)

  -- instructions
  print("complete the mirror pattern", 6, 62, 7)
  print("by placing colored blocks", 10, 72, 7)

  -- animated prompt
  if anim_t % 40 < 25 then
    print("press any button to start", 8, 96, 10)
  end

  -- decorative mirror line
  for y = 20, 110, 4 do
    -- dashed line: draw a pixel every 4 pixels
    pset(64, y, 10)  -- yellow dots down the center
  end

  -- level indicator
  print("level "..level, 48, 116, 5)
end

-- =============================================
-- level intro logic
-- =============================================
function update_level_intro()
  -- show level info for a moment, then start
  if anim_t > 45 or btnp(4) or btnp(5) then
    state = "play"
    anim_t = 0
  end
end

function draw_level_intro()
  cls(1)

  local lvl = levels[level]
  local sym_name = "horizontal mirror"
  if lvl.symmetry == "v" then
    sym_name = "vertical mirror"
  elseif lvl.symmetry == "r" then
    sym_name = "180\xb0 rotation"
    -- \xb0 is the degree symbol in pico-8
  end

  print("level "..level, 46, 40, 7)
  print(sym_name, 64 - #sym_name * 2, 54, 10)

  -- brief explanation of the symmetry type
  if lvl.symmetry == "h" then
    print("mirror left \x97 right", 20, 72, 6)
  elseif lvl.symmetry == "v" then
    print("mirror top \x97 bottom", 20, 72, 6)
  elseif lvl.symmetry == "r" then
    print("rotate 180 degrees", 18, 72, 6)
  end

  if anim_t > 20 then
    print("ready!", 50, 96, 11)
  end
end

-- =============================================
-- play state logic (main gameplay)
-- =============================================
function update_play()
  -- ---- cursor movement ----
  -- btnp() detects a single press (not held)
  -- this prevents the cursor from flying across the grid
  if btnp(0) then cursor_x = max(1, cursor_x - 1) end  -- left
  if btnp(1) then cursor_x = min(grid_w, cursor_x + 1) end  -- right
  if btnp(2) then cursor_y = max(1, cursor_y - 1) end  -- up
  if btnp(3) then cursor_y = min(grid_h, cursor_y + 1) end  -- down

  -- ---- x button: place or cycle block ----
  if btnp(5) then
    -- only allow placement on target cells that are empty
    -- or on cells where the player already placed (to change color)
    if targets[cursor_y][cursor_x] > 0 then
      -- save current state for undo
      add(undo_stack, {
        x = cursor_x,
        y = cursor_y,
        prev = grid[cursor_y][cursor_x]
      })

      -- place the currently selected color
      local new_color = block_colors[color_idx]
      grid[cursor_y][cursor_x] = new_color

      -- check if placement is correct
      if new_color == targets[cursor_y][cursor_x] then
        -- correct! play a happy beep (simulated)
        -- in a real pico-8 cart, we'd use sfx()
      else
        -- wrong! count as a mistake
        mistakes += 1
      end

      -- cycle to next color for convenience
      color_idx = color_idx % #block_colors + 1

      -- check win condition
      if check_win() then
        -- calculate star rating
        if mistakes == 0 then
          stars = 3
        elseif mistakes <= 2 then
          stars = 2
        else
          stars = 1
        end
        state = "win"
        anim_t = 0
      end

    elseif grid[cursor_y][cursor_x] == 0 and targets[cursor_y][cursor_x] == 0 then
      -- not a target cell -- just cycle the color indicator
      color_idx = color_idx % #block_colors + 1
    end
  end

  -- ---- z button: undo last placement ----
  if btnp(4) then
    if #undo_stack > 0 then
      -- pop the last entry from the undo stack
      local entry = undo_stack[#undo_stack]
      -- restore the previous color (0 = empty)
      grid[entry.y][entry.x] = entry.prev
      -- remove the entry from the stack
      -- (lua tables don't have a built-in pop,
      --  so we delete the last element by setting to nil)
      undo_stack[#undo_stack] = nil
    end
  end
end

-- =============================================
-- draw_play(): render the puzzle grid
-- =============================================
function draw_play()
  cls(1)  -- dark navy background

  -- ---- draw level info bar ----
  rectfill(0, 0, 127, 7, 0)  -- black bar at top
  print("level "..level, 2, 1, 7)

  -- show remaining blocks to place
  local remaining = count_remaining()
  print("left:"..remaining, 48, 1, 10)

  -- show current selected color
  rectfill(100, 1, 106, 6, block_colors[color_idx])
  print("x", 110, 1, 6)

  -- ---- draw the grid ----
  for r = 1, grid_h do
    for c = 1, grid_w do
      -- calculate pixel position of this cell
      -- each cell = cell_size px + cell_gap px border
      local px = grid_ox + (c - 1) * (cell_size + cell_gap)
      local py = grid_oy + (r - 1) * (cell_size + cell_gap)

      -- draw cell background
      if grid[r][c] > 0 then
        -- filled cell: draw in its color
        rectfill(px, py, px + cell_size - 1, py + cell_size - 1, grid[r][c])
      elseif targets[r][c] > 0 then
        -- empty target cell: draw a subtle dotted outline
        -- this shows the player where blocks need to go
        rect(px, py, px + cell_size - 1, py + cell_size - 1, 5)
        -- draw a small "?" in the center
        print("?", px + 5, py + 4, 5)
      else
        -- non-target empty cell: very subtle background
        rectfill(px, py, px + cell_size - 1, py + cell_size - 1, 0)
      end
    end
  end

  -- ---- draw the mirror/symmetry line ----
  local lvl = levels[level]
  if lvl.symmetry == "h" then
    -- vertical dashed line at x=64 (horizontal mirror)
    for y = grid_oy, grid_oy + grid_h * (cell_size + cell_gap), 4 do
      line(mirror_x - 1, y, mirror_x - 1, y + 2, 10)  -- yellow dashes
    end
  elseif lvl.symmetry == "v" then
    -- horizontal dashed line at center row
    local mid_y = grid_oy + 4 * (cell_size + cell_gap) - 1
    for x = grid_ox, grid_ox + grid_w * (cell_size + cell_gap), 4 do
      line(x, mid_y, x + 2, mid_y, 10)
    end
  elseif lvl.symmetry == "r" then
    -- rotation: draw a small rotation indicator at center
    local cx = grid_ox + 4 * (cell_size + cell_gap) - cell_gap / 2
    local cy = grid_oy + 4 * (cell_size + cell_gap) - cell_gap / 2
    circ(cx, cy, 3, 10)
    -- small arrow to suggest rotation
    pset(cx + 3, cy - 1, 10)
    pset(cx + 2, cy - 2, 10)
  end

  -- ---- draw the cursor ----
  local cx = grid_ox + (cursor_x - 1) * (cell_size + cell_gap)
  local cy = grid_oy + (cursor_y - 1) * (cell_size + cell_gap)

  -- animated blinking border (toggles every 8 frames)
  local cursor_col = 7  -- white
  if anim_t % 16 < 8 then
    cursor_col = 10  -- yellow
  end
  rect(cx - 1, cy - 1, cx + cell_size, cy + cell_size, cursor_col)

  -- ---- draw mistakes counter ----
  rectfill(0, 120, 127, 127, 0)
  print("mistakes: "..mistakes, 2, 121, 8)
  print("z:undo x:place", 60, 121, 5)
end

-- =============================================
-- win state logic
-- =============================================
function update_win()
  -- wait, then advance to next level
  if anim_t > 60 then
    if btnp(4) or btnp(5) then
      if level < #levels then
        level += 1
        setup_level(level)
        state = "level_intro"
        anim_t = 0
      else
        -- completed all levels! return to title
        state = "title"
        level = 1
        anim_t = 0
      end
    end
  end
end

function draw_win()
  -- keep showing the completed grid
  draw_play()

  -- overlay a victory panel
  rectfill(20, 40, 108, 90, 0)
  rect(20, 40, 108, 90, 10)

  print("level complete!", 28, 46, 11)

  -- draw star rating
  -- stars are drawn as asterisks (no sprite sheet)
  local star_str = ""
  for i = 1, 3 do
    if i <= stars then
      star_str = star_str .. "\x97 "  -- filled star (bullet)
    else
      star_str = star_str .. "- "     -- empty star
    end
  end
  print(star_str, 44, 58, 10)

  -- star rating explanation
  if stars == 3 then
    print("perfect!", 44, 68, 11)
  elseif stars == 2 then
    print("great job!", 40, 68, 12)
  else
    print("completed!", 40, 68, 6)
  end

  -- prompt
  if anim_t > 60 and anim_t % 30 < 20 then
    if level < #levels then
      print("press to continue", 18, 82, 7)
    else
      print("all levels done!", 22, 82, 7)
    end
  end
end

-- =============================================
-- _draw(): pico-8 rendering dispatch
-- =============================================
-- we call different draw functions based on the
-- current game state. this keeps the code organized
-- and is a very common pattern in game development.

function _draw()
  if state == "title" then
    draw_title()
  elseif state == "level_intro" then
    draw_level_intro()
  elseif state == "play" then
    draw_play()
  elseif state == "win" then
    draw_win()
  end
end

-- =============================================
-- end of reflecta
-- =============================================
-- symmetry types explained:
--
-- HORIZONTAL REFLECTION (mirror left/right):
--   imagine a vertical mirror at x=64.
--   a block at column 2 appears at column 7.
--   formula: new_col = grid_w + 1 - col
--   the row stays the same.
--
-- VERTICAL REFLECTION (mirror top/bottom):
--   imagine a horizontal mirror across the middle.
--   a block at row 2 appears at row 7.
--   formula: new_row = grid_h + 1 - row
--   the column stays the same.
--
-- 180-DEGREE ROTATION:
--   spin the whole grid half a turn around its center.
--   a block at (row 2, col 3) appears at (row 7, col 6).
--   formula: new_row = grid_h + 1 - row
--             new_col = grid_w + 1 - col
--   this is actually BOTH reflections combined!
--
-- fun fact: these symmetry transforms form a
-- mathematical structure called a "group."
-- groups are one of the most important concepts
-- in abstract algebra and physics!
