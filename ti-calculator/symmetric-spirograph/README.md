# Symmetric Spirograph

**Era 1: The Dawn** -- TI Calculator (1975-1985)
Part of the [Epochs Interactive Computing History Museum](../../README.md)

![Symmetric Spirograph Screenshot](screenshot.svg)

## What Is This?

A parametric curve generator that draws beautiful spirograph patterns on your TI-83/84 calculator. Adjust three parameters -- the outer ring radius (R), the inner disc radius (r), and the pen offset (d) -- to create curves with different rotational symmetries.

This is the same math that governs a physical Spirograph toy, turned into code.

## Controls

| Key | Action |
|-----|--------|
| `1` / `2` | Decrease / Increase R (outer ring) |
| `4` / `5` | Decrease / Increase r (inner disc) |
| `7` / `8` | Decrease / Increase d (pen offset) |
| `ENTER` | Redraw with current parameters |
| `CLEAR` | Quit |

## How to Run

### Option 1: jsTIfied Online Emulator (Recommended)
1. Go to [jsTIfied](https://www.cemetech.net/projects/jstified/) in your browser
2. Click "Launch jsTIfied"
3. Load a TI-84 Plus ROM
4. Enter the program or import the `.bas` file
5. Run with `PRGM` > `SPIROGRAPH` > `ENTER`

### Option 2: TI-84 Hardware
1. Type the program into your calculator
2. Run from the `PRGM` menu

## The Math Explained

### What Is a Spirograph?

A Spirograph is a geometric drawing toy invented in 1965. It has:
- A **large fixed ring** with teeth on the inside (radius R)
- A **small disc** with teeth on the outside (radius r)
- **Holes** in the small disc where you put a pen (distance d from center)

As you roll the small disc inside the large ring, the pen traces a curve called a **hypotrochoid**.

### The Parametric Equations

The pen's position at any moment is given by these two equations:

```
x(t) = (R - r) * cos(t) + d * cos((R - r) * t / r)
y(t) = (R - r) * sin(t) + d * sin((R - r) * t / r)
```

Where `t` is the angle of rotation (increasing over time).

Let's break each piece down:

#### First Term: `(R - r) * cos(t)`
This traces a **circle** -- it's the path of the center of the small disc as it orbits inside the large ring. The radius of this orbit is `R - r` (the large radius minus the small radius).

#### Second Term: `d * cos((R - r) * t / r)`
This adds the **wobble** from the pen rotating with the small disc. The key is the ratio `(R - r) / r` -- this determines how fast the pen rotates relative to the disc's orbit.

- If `(R-r)/r = 2`, the pen makes 2 full rotations for every orbit
- If `(R-r)/r = 0.5`, the pen makes half a rotation per orbit
- Non-integer ratios create the most interesting patterns!

### How Gear Ratios Create Symmetry

This is the magical part. The **ratio R:r** determines the rotational symmetry of the curve:

```
N-fold symmetry = R / GCD(R, r)
```

Where GCD is the Greatest Common Divisor.

Examples with the default values and beyond:

| R | r | d | GCD(R,r) | Symmetry | Shape |
|---|---|---|----------|----------|-------|
| 5 | 3 | 3 | 1 | **5-fold** | 5-pointed star flower |
| 4 | 1 | 1 | 1 | **4-fold** | Square-ish pattern |
| 6 | 2 | 2 | 2 | **3-fold** | Triangular pattern |
| 7 | 3 | 3 | 1 | **7-fold** | 7-pointed star |
| 8 | 3 | 3 | 1 | **8-fold** | Octagonal beauty |
| 6 | 4 | 3 | 2 | **3-fold** | Rounded triangle |

### Why Line( Instead of Pt-On(?

We use the `Line(` command to draw straight lines between consecutive calculated points. If we used `Pt-On(` to plot individual dots, the curve would look like a scatter plot of disconnected points. `Line(` connects the dots, producing a smooth, continuous curve.

### How the Drawing Works

```
1. Calculate the FIRST point at t=0
2. For each small increment of t (step = 0.05 radians):
   a. Calculate the NEW point using the parametric equations
   b. Draw a LINE from the previous point to the new point
   c. Store the new point as the "previous" point
3. Repeat until t reaches ~25 (about 4 full rotations)
```

This is called **polyline rendering** -- approximating a smooth curve with many tiny straight line segments.

## Try These Combinations!

Here are some beautiful parameter sets to try:

1. **Classic Star:** R=5, r=3, d=3 (the default -- 5-pointed flower)
2. **Triangle Rose:** R=6, r=2, d=2 (3-fold symmetry, very organic)
3. **Perfect Square:** R=4, r=1, d=1 (4-fold, sharp corners)
4. **Spiraling Star:** R=7, r=2, d=3 (7-fold, intricate)
5. **Simple Circle:** R=3, r=1, d=1 (3-fold, basic trefoil)
6. **Complex Web:** R=10, r=3, d=4 (10-fold, many petals)
7. **Nested Loops:** R=8, r=5, d=3 (8-fold with inner loops)

## The Physical Connection

If you've ever used a real Spirograph toy:

```
              ___________
           /    Large    \        The large ring stays fixed.
          |    Ring (R)    |       The small disc rolls inside it.
          |   _______      |       The pen traces the curve.
          |  / Small \     |
          | | Disc(r) |    |
          | |   * pen |    |       * = pen position, at distance d
          |  \_____/       |         from center of small disc
          |                |
           \______________/

As the small disc rolls:
  - Its center orbits in a circle of radius (R-r)
  - The pen rotates with the disc
  - The combination creates the spirograph pattern
```

The pen never lifts off the paper, and the gear teeth ensure perfect precision. Our program replaces the physical gears with mathematics, but the curves are identical!

## Why This Matters

- **Parametric equations** are used throughout engineering, animation, and physics
- **Trigonometry** (sin, cos) is the language of circles, waves, and rotations
- **Gear ratios** appear in mechanical engineering, clockwork, and transmissions
- **N-fold symmetry** connects to crystallography, molecular chemistry, and architecture
- **Physical-to-digital translation** shows how math bridges the physical and computational worlds

The Spirograph toy was one of the best-selling toys of the 1960s-70s, introducing millions of children to mathematical beauty without them even knowing it. This program does the same thing, 50 years later, on a pocket computer.
