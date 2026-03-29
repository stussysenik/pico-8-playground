# Reflecta

A symmetry puzzle game for PICO-8. Complete mirror patterns by placing the missing colored blocks.

![Reflecta Screenshot](screenshot.svg)

## Controls

| Button | Action |
|--------|--------|
| Arrow Keys | Move cursor around the grid |
| X | Place a block (cycles through colors) |
| Z | Undo last placement |

## How to Play

1. Each level shows a pattern of colored blocks on one side of the grid
2. Your job is to place blocks on the other side to complete the **symmetric** pattern
3. Target cells are shown with a dotted outline and a `?` marker
4. Press X to place a block -- the color cycles through available options
5. Press Z to undo if you make a mistake
6. Complete all targets to win the level!

### Star Rating

- 3 Stars: 0 mistakes (perfect!)
- 2 Stars: 1-2 mistakes
- 1 Star: 3+ mistakes

## Levels

The 8 levels progressively introduce different types of symmetry:

### Levels 1-3: Horizontal Reflection (Mirror Left-Right)
Imagine a vertical mirror at the center of the grid. A block at column 2 appears at column 7 (in an 8-wide grid). The row stays the same.

```
Source Side  |  Mirror Side
  [R]       |        [R]
    [G]     |      [G]
  [B]       |        [B]
```

### Levels 4-5: Complex Horizontal Reflection
Same mirror rule, but with larger patterns featuring multiple colors and shapes like crosses and squares.

### Levels 6-7: Vertical Reflection (Mirror Top-Bottom)
Now the mirror line is horizontal, across the middle. A block at row 2 appears at row 7. The column stays the same.

```
   [R][R]
   [Y]  [Y]
- - - - - - -  (mirror line)
   [Y]  [Y]
   [R][R]
```

### Level 8: 180-Degree Rotation
The trickiest type! The pattern is rotated half a turn around the center. A block at (row 2, col 3) appears at (row 7, col 6). This is equivalent to reflecting in **both** axes.

```
[R][O]
[Y]  [G]
        [B][P]
----- center -----
[P][B]
      [G]  [Y]
          [O][R]
```

## How It Works

### The State Machine

The game uses a classic game development pattern called a **state machine**:

```
TITLE --> LEVEL_INTRO --> PLAY --> WIN --> LEVEL_INTRO (next level)
                                    |
                                    +--> TITLE (all levels complete)
```

Each state has its own `update_*()` and `draw_*()` functions. The main `_update()` and `_draw()` dispatch to the current state's functions.

### Grid System

The game uses an 8x8 grid where each cell is 14x14 pixels with a 2px gap:
- Grid total: 8 * (14 + 2) = 128 pixels wide (fills the screen exactly!)
- Two 2D Lua tables: `grid[row][col]` for placed colors, `targets[row][col]` for expected answers

### Symmetry Transform

The core math function applies a symmetry transform to any grid position:

```lua
function apply_symmetry(row, col, type)
  if type == "h" then     -- horizontal reflection
    return row, 9 - col   -- flip column, keep row
  elseif type == "v" then -- vertical reflection
    return 9 - row, col   -- flip row, keep column
  elseif type == "r" then -- 180-degree rotation
    return 9 - row, 9 - col  -- flip BOTH
  end
end
```

### Undo System

The undo feature uses a **stack** data structure -- each placement pushes the previous cell state onto the stack, and Z pops it off. This is the same pattern used in text editors (Ctrl+Z).

## The Math of Symmetry

**Symmetry** means a shape looks the same after a transformation. There are several types:

- **Reflection symmetry**: Flip across an axis. Like looking in a mirror.
- **Rotational symmetry**: Rotate around a center point. A 6-fold rotationally symmetric shape looks the same after 60-degree rotations.
- **Translational symmetry**: Slide in a direction. Wallpaper patterns have this.
- **Glide reflection**: Mirror + translate. Footprints in sand have this!

These symmetry transforms form mathematical structures called **groups**. Group theory is one of the most powerful tools in modern mathematics and physics -- it explains everything from crystal structures to particle physics.

## Running This Cart

### In PICO-8 (if you own it)
1. Copy `reflecta.p8` to your PICO-8 carts folder
2. Launch PICO-8
3. Type `load reflecta` and press Enter
4. Type `run` and press Enter

### In the PICO-8 Education Edition (free)
1. Visit [education.pico-8.com](https://www.pico-8.com/p/education)
2. Open the code editor
3. Paste the contents of the `__lua__` section
4. Click Run
