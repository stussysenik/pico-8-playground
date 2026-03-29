: ==========================================
: SYMMETRIC SPIROGRAPH
: Parametric Curve Generator
: ==========================================
: For the TI-83/84 graphing calculator
: Part of the "Epochs" Computing History Museum
:
: WHAT THIS PROGRAM DOES:
: Draws beautiful spirograph curves using
: parametric equations — the same math that
: governs physical Spirograph toys! Adjust
: the gear ratios to create curves with
: different symmetry patterns.
:
: THE PHYSICAL CONNECTION:
: A real Spirograph toy has two gears:
:   - A large fixed ring (radius R)
:   - A small rotating disc (radius r)
:   - A pen hole in the disc (offset d)
: As the small gear rolls inside the big one,
: the pen traces a curve called a HYPOTROCHOID.
:
: THE MATH:
:   x(t) = (R-r)*cos(t) + d*cos((R-r)*t/r)
:   y(t) = (R-r)*sin(t) + d*sin((R-r)*t/r)
:
: WHERE:
:   R = radius of fixed outer ring
:   r = radius of rolling inner disc
:   d = distance from center of disc to pen
:   t = angle parameter (increases over time)
:
: THE SYMMETRY:
: The ratio R/r determines the symmetry!
:   R=5, r=3 → 5-fold symmetry (star shape)
:   R=4, r=1 → 4-fold symmetry (square-ish)
:   R=6, r=2 → 3-fold symmetry (triangle-ish)
:   R=7, r=3 → 7-fold symmetry (heptagram)
: Specifically: N-fold symmetry where N = R/GCD(R,r)
:
: CONTROLS:
:   1/2 keys = decrease/increase R (outer ring)
:   4/5 keys = decrease/increase r (inner disc)
:   7/8 keys = decrease/increase d (pen offset)
:   CLEAR    = quit
:   ENTER    = redraw with current parameters
: ==========================================

: --- SETUP ---
:ClrDraw
:AxesOff
:FnOff
:~10→Xmin
:10→Xmax
:~10→Ymin
:10→Ymax

: --- DEFAULT PARAMETERS ---
: R=5, r=3, d=3 produces a 5-petaled flower
: This is one of the prettiest spirograph curves!
: Try changing these to see different symmetries.
:5→R
:3→S
:3→D

: --- MAIN LOOP ---
: After drawing, wait for user to adjust
: parameters, then redraw.
:Lbl 0

: --- DISPLAY CURRENT PARAMETERS ---
: Show R, r, d values in the top-left corner
: so the user knows what they're working with.
: Text( row, col, string ) draws on the screen.
: Row/col are in pixel coordinates from top-left.
:ClrDraw
:Text(0,0,"R=")
:Text(0,12,R)
:Text(0,30,"r=")
:Text(0,42,S)
:Text(0,60,"d=")
:Text(0,72,D)

: --- DRAW THE SPIROGRAPH CURVE ---
: We trace the parametric curve by computing
: points at small increments of t, then
: drawing lines between consecutive points.
:
: HOW MANY STEPS?
: The curve completes one full pattern when
: t goes from 0 to 2*pi*r/GCD(R,r).
: For simplicity, we use t from 0 to ~25
: (about 4 full rotations), which is enough
: to complete most patterns.
:
: STEP SIZE:
: Smaller steps = smoother curve but slower.
: 0.05 radians is a good balance for the TI-84.
:
: WHY Line( INSTEAD OF Pt-On(?
: Line( draws a smooth line between two points.
: If we used Pt-On( for individual dots, the
: curve would look dotted and ugly. Line(
: connects the dots to make it smooth!

: Calculate the first point (at t=0)
:(R-S)+D→A
:0→B

: Store first point as "previous" point
:A→E
:B→F

: --- TRACE THE CURVE ---
: For each step, compute the next point using
: the parametric equations, then draw a line
: from the previous point to this one.
:For(T,0.05,25,0.05)

: --- THE PARAMETRIC EQUATIONS ---
: These are the heart of the program!
:
: x(t) = (R-r)*cos(t) + d*cos((R-r)*t/r)
:
: The first term (R-r)*cos(t) traces a circle
: where the center of the small gear moves.
:
: The second term d*cos((R-r)*t/r) adds the
: wobble from the pen rotating with the small
: gear. The ratio (R-r)/r determines how fast
: the pen rotates relative to the gear's orbit.
:
: Same idea for y(t), but with sin instead of cos.

:(R-S)*cos(T)+D*cos((R-S)*T/S)→A
:(R-S)*sin(T)+D*sin((R-S)*T/S)→B

: Draw a line from previous point (E,F) to
: current point (A,B)
:Line(E,F,A,B)

: Update previous point for next iteration
:A→E
:B→F

:End

: --- WAIT FOR USER INPUT ---
: Show parameter adjustment instructions
:Text(56,0,"1/2=R 4/5=r 7/8=d")

:0→K
:While K=0
:getKey→K
:End

: --- PROCESS INPUT ---
: Number keys adjust the three parameters.
: We clamp values to keep them sensible:
:   R: 2 to 12 (outer ring must be larger)
:   r: 1 to R-1 (inner disc must be smaller)
:   d: 1 to 8 (pen offset)

: Key 92 = 1: decrease R
:If K=92
:Then
:If R>2
:R-1→R
:End

: Key 93 = 2: increase R
:If K=93
:Then
:If R<12
:R+1→R
:End

: Key 82 = 4: decrease r
:If K=82
:Then
:If S>1
:S-1→S
:End

: Key 83 = 5: increase r
:If K=83
:Then
:If S<R-1
:S+1→S
:End

: Key 72 = 7: decrease d
:If K=72
:Then
:If D>1
:D-1→D
:End

: Key 73 = 8: increase d
:If K=73
:Then
:If D<8
:D+1→D
:End

: ENTER key (105) = redraw
:If K=105
:Goto 0

: CLEAR key (45) = quit
:If K=45
:Then
:ClrDraw
:Stop
:End

: Any other key = just redraw
:Goto 0
