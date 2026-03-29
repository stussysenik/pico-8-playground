# Mirror Serpent

**Era 1: The Dawn** -- TI Calculator (1975-1985)
Part of the [Epochs Interactive Computing History Museum](../../README.md)

![Mirror Serpent Screenshot](screenshot.svg)

## What Is This?

A snake game with a symmetry twist! You control one snake on the **left half** of the screen. A mirror twin moves in perfect horizontal reflection on the **right half**. Food spawns symmetrically on both sides. Both snakes must survive -- if either hits a wall or itself, it's game over.

This turns the classic Snake into a puzzle: every move you make affects two snakes simultaneously. You have to think about both sides of the screen at once.

## Controls

| Key | Action |
|-----|--------|
| Up Arrow (26) | Move up |
| Down Arrow (34) | Move down |
| Left Arrow (24) | Move left |
| Right Arrow (25) | Move right |
| CLEAR (45) | Quit |

**Note:** The numbers in parentheses are the TI `getKey` codes. When you press a key on the calculator, `getKey` returns these numbers so the program knows which key was pressed.

## How to Run

### Option 1: jsTIfied Online Emulator (Recommended)
1. Go to [jsTIfied](https://www.cemetech.net/projects/jstified/) in your browser
2. Click "Launch jsTIfied"
3. Load a TI-84 Plus ROM
4. Enter the program using the program editor, or import the `.bas` file
5. Run with `PRGM` > `SERPENT` > `ENTER`

### Option 2: TI-84 Hardware
1. Type the program into your calculator using `PRGM` > `NEW`
2. Run with `PRGM` > `SERPENT` > `ENTER`

## How the Mirror Mechanic Works

### The Grid

The TI-84 screen is 96 pixels wide and 64 pixels tall. We divide it into 8x8 pixel cells, creating a **12 x 8** grid:

```
Column: 0  1  2  3  4  5 | 6  7  8  9  10 11
        [--- LEFT HALF --]|[--- RIGHT HALF --]
        [  Your Snake    ]|[  Mirror Snake   ]
```

A vertical line down the middle separates the two halves.

### The Mirror Formula

This is the key insight -- the mirror reflection is just **one line of math**:

```
mirror_x = 11 - original_x
```

That's it! If your snake's head is at column 2, the mirror snake's head is at column 9 (11 - 2 = 9). If you're at column 0 (far left), the mirror is at column 11 (far right).

The Y coordinate stays the same -- horizontal mirroring only flips left-right, not up-down.

### Symmetric Food

When food spawns at position (3, 5) on the left half, a mirror food automatically appears at (8, 5) on the right half (11 - 3 = 8). You eat the left food; your twin eats the right food. Both snakes grow.

### Why Both Must Survive

This is what makes it strategic! Moving left might be safe for your snake, but the mirror snake moves RIGHT. If there's a wall on the right side, your mirror twin crashes. You have to think in two directions at once.

## Technical Details: How TI-BASIC Games Work

### The Game Loop

Every game, from Pong to Elden Ring, runs a **game loop** -- an infinite cycle of:

```
1. Read player input
2. Update game state (move things, check collisions)
3. Draw everything on screen
4. Repeat
```

In TI-BASIC, this loop is created with `Lbl` (label) and `Goto` (jump back):

```
:Lbl 1          -- Mark this spot as "1"
:getKey->K      -- Read input
: ... update ... -- Move snake, check collisions
: ... draw ...   -- Draw everything
:Goto 1         -- Jump back to label 1
```

### Why It's So Slow (~5 FPS)

TI-BASIC is an **interpreted** language. This means every single time a line of code runs, the calculator must:

1. Read the text of the line
2. Figure out what it means (parse it)
3. Execute it
4. Move to the next line

Modern languages are **compiled** -- translated to machine code once, then run at full speed. TI-BASIC re-interprets every line every time, which is why the game runs at roughly 5 frames per second.

This was totally normal in the 1980s! Early computer games often ran at similar speeds.

### Snake Body as a Linked List

The snake's body is stored using **TI-BASIC lists** (L1 for X coordinates, L2 for Y coordinates):

```
L1 = {2, 1, 0}     -- X positions: head=2, body=1, tail=0
L2 = {4, 4, 4}     -- Y positions: all on row 4
```

When the snake moves:
1. **Add** the new head position to the front of the lists
2. **Remove** the tail position from the end (unless we ate food -- then keep it, so the snake grows!)

This is conceptually similar to a **linked list** data structure, one of the most fundamental structures in computer science.

### Collision Detection

We check two types of collision:

1. **Wall collision:** Is the new head position outside the grid? (`H < 0` or `H > 5` or `V < 0` or `V > 7`)
2. **Self collision:** Does the new head position overlap any existing body segment? (Loop through all segments and compare coordinates)

Thanks to the mirror symmetry, if the left snake's collision rules are satisfied, the right snake is automatically safe too -- the grid boundaries are symmetric!

### Coordinate System

The TI-84 graphing screen uses a coordinate system centered at (0, 0):

```
Xmin = -47  Xmax = 47   (95 usable X positions)
Ymin = -31  Ymax = 31   (63 usable Y positions)
```

To convert from our grid (0-11 columns, 0-7 rows) to screen pixels:

```
pixel_x = grid_x * 8 - 47
pixel_y = grid_y * 8 - 31
```

## Why This Matters

- **Game loops** are the foundation of ALL interactive software, not just games
- **Coordinate mirroring** appears everywhere: physics simulations, image processing, 3D rendering
- **Data structures** (lists as snake bodies) show how programs organize information
- **Input handling** (`getKey` polling) is how all programs respond to users
- **Performance constraints** teach you to think about efficiency -- every operation counts on slow hardware
