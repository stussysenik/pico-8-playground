: ==========================================
: FRACTAL EXPLORER — Mandelbrot Set Viewer
: ==========================================
: For the TI-83/84 graphing calculator
: Part of the "Epochs" Computing History Museum
:
: WHAT THIS PROGRAM DOES:
: Renders the Mandelbrot set on the 96x64
: graphing screen. Each pixel is tested to
: see if it belongs to the fractal. Uses a
: mirror optimization — only computes the
: top half, then reflects it to the bottom,
: because the Mandelbrot set is symmetric
: about the horizontal (real) axis.
:
: CONTROLS:
:   Arrow keys = pan the view
:   + key      = zoom in
:   - key      = zoom out
:   CLEAR      = quit
:
: THE MATH (simplified):
: The Mandelbrot set is built from the
: equation z = z^2 + c, where z and c are
: complex numbers. Start with z=0 and keep
: squaring z and adding c. If the result
: stays small (never "escapes"), the point
: c is IN the set. If it blows up, it's OUT.
: ==========================================

: --- SETUP: Configure the graphing window ---
: The TI screen is 96 pixels wide by 64 tall.
: We set the graphing window so each pixel
: maps to one unit. This lets us use Pt-On(
: to address individual pixels.
:ClrDraw
:AxesOff
:FnOff

: --- DEFAULT VIEW: Center on the Mandelbrot set ---
: The Mandelbrot set lives roughly at:
:   Real axis (x): -2.0 to 0.5
:   Imaginary axis (y): -1.25 to 1.25
: We store the view window in variables:
:   A = left edge (real min)
:   B = right edge (real max)
:   C = bottom edge (imag min) — only used for mirror
:   D = top edge (imag max)
:~2→A
:0.5→B
:0→C
:1.25→D

: --- MAIN RENDERING LOOP ---
: We use a labeled loop so we can re-render
: after the user pans or zooms.
:Lbl 0

: Set up the graphing window coordinates
: so Pt-On( maps nicely to our view
:~47→Xmin
:47→Xmax
:~31→Ymin
:31→Ymax
:ClrDraw

: --- PIXEL-BY-PIXEL RENDERING ---
: Outer loop: X pixels (0 to 95 = full width)
: Inner loop: Y pixels (0 to 31 = TOP HALF ONLY)
:
: WHY ONLY THE TOP HALF?
: The Mandelbrot set has bilateral symmetry:
: it's a mirror image above and below the
: real axis (y=0). So we compute pixels for
: y >= 0, then use Pt-On( to plot the same
: pixel at -y. This cuts render time IN HALF!

:For(P,0,95)
:For(Q,0,31)

: --- MAP PIXEL TO COMPLEX NUMBER ---
: Convert pixel coordinates (P,Q) to a point
: on the complex plane (R + Ii):
:   R = real part = A + (P/95) * (B - A)
:   I = imag part = C + (Q/31) * (D - C)
: This is a linear interpolation: pixel 0
: maps to the left/bottom edge, pixel 95/31
: maps to the right/top edge.
:A+(P/95)(B-A)→R
:(Q/31)*D→I

: --- ITERATE z = z^2 + c ---
: Start with z = 0 (so X=0, Y=0)
: N counts how many iterations before escape
:0→X
:0→Y
:0→N

: --- THE ESCAPE-TIME ALGORITHM ---
: Keep iterating while:
:   1. N < 20 (haven't hit max iterations)
:   2. |z|^2 < 4 (z hasn't "escaped")
:
: WHY |z|^2 < 4?
: If |z| > 2 (i.e., |z|^2 > 4), the sequence
: is guaranteed to escape to infinity. This is
: a proven mathematical fact about the
: Mandelbrot iteration. So we can stop early.
:
: WHY 20 MAX ITERATIONS?
: More iterations = more detail but MUCH slower.
: On a real TI-84, even 20 iterations takes
: several minutes for a full render. 20 gives
: a decent outline of the set at this resolution.
:
: HOW z^2 WORKS WITH COMPLEX NUMBERS:
: If z = X + Yi, then:
:   z^2 = (X + Yi)^2
:       = X^2 - Y^2 + 2*X*Y*i
: So the new real part = X^2 - Y^2
: And the new imag part = 2*X*Y
: Then we add c: real part += R, imag part += I

:While N<20 and X*X+Y*Y<4
:X*X-Y*Y+R→T
:2*X*Y+I→Y
:T→X
:N+1→N
:End

: --- PLOT THE PIXEL (WITH MIRROR) ---
: If N reached 20, the point never escaped,
: so it's IN the Mandelbrot set. Plot it!
: We plot at (P-47, Q) for the top half
: and at (P-47, -Q) for the mirrored bottom.
: (We subtract 47 because Xmin is -47)
:If N=20
:Then
:Pt-On(P-47,Q)
:Pt-On(P-47,~Q)
:End

:End
:End

: --- WAIT FOR USER INPUT ---
: After rendering, wait for a keypress to
: pan, zoom, or quit.
:
: getKey returns a number for each key:
:   24 = left arrow
:   25 = up arrow
:   26 = right arrow
:   34 = down arrow
:   92 = + (zoom in)
:   82 = - (zoom out)
:   45 = CLEAR (quit)
:0→K
:While K=0
:getKey→K
:End

: --- PAN: Shift the view window ---
: Pan amount = 1/4 of the current view width.
: This gives a smooth scrolling feel.
:(B-A)/4→S
:(D)/4→U

: Left arrow: shift view left
:If K=24
:Then
:A-S→A
:B-S→B
:End

: Right arrow: shift view right
:If K=26
:Then
:A+S→A
:B+S→B
:End

: Up arrow: shift view up
:If K=25
:Then
:D+U→D
:End

: Down arrow: shift view down
:If K=34
:Then
:D-U→D
:End

: --- ZOOM ---
: Zoom works by shrinking or expanding the
: view window around its center.
: Zoom in: multiply window size by 0.5
: Zoom out: multiply window size by 2.0

: + key: zoom in (see more detail)
:If K=92
:Then
:(A+B)/2→E
:(B-A)/4→F
:E-F→A
:E+F→B
:D/2→D
:End

: - key: zoom out (see more of the set)
:If K=82
:Then
:(A+B)/2→E
:(B-A)→F
:E-F→A
:E+F→B
:D*2→D
:End

: CLEAR key: quit the program
:If K=45
:Then
:ClrDraw
:Stop
:End

: Go back and re-render with new view
:Goto 0
