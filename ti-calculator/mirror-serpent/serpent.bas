: ==========================================
: MIRROR SERPENT — Symmetric Snake Game
: ==========================================
: For the TI-83/84 graphing calculator
: Part of the "Epochs" Computing History Museum
:
: WHAT THIS PROGRAM DOES:
: A snake game with a twist! You control a
: snake on the LEFT half of the screen.
: A mirror twin moves in perfect horizontal
: reflection on the RIGHT half. Food spawns
: symmetrically on both sides. BOTH snakes
: must survive — if either hits a wall or
: its own body, it's game over!
:
: CONTROLS:
:   Up arrow (26)    = move up
:   Down arrow (34)  = move down
:   Left arrow (24)  = move left
:   Right arrow (25) = move right
:   CLEAR (45)       = quit
:
: THE GRID:
:   The 96x64 pixel screen is divided into
:   8x8 pixel cells, giving a 12x8 grid.
:   Left half: columns 0-5 (your snake)
:   Right half: columns 6-11 (mirror twin)
:
: HOW MIRRORING WORKS:
:   If your snake's head is at column C,
:   the mirror snake's head is at column (11-C).
:   Row stays the same. Left becomes right!
: ==========================================

: --- SETUP: Initialize the screen ---
:ClrDraw
:AxesOff
:FnOff
:~47→Xmin
:47→Xmax
:~31→Ymin
:31→Ymax

: --- SNAKE DATA STRUCTURE ---
: TI-BASIC doesn't have arrays, but it has
: "lists" — L1 through L6. We use:
:   L1 = X coordinates of snake body segments
:   L2 = Y coordinates of snake body segments
: The first element is the HEAD, the last
: element is the TAIL. When the snake moves,
: we add a new head and remove the tail.
: (Unless we just ate food — then keep the tail!)

: --- INITIALIZE THE SNAKE ---
: Start at position (2, 4) — middle-left area
: Snake begins with length 3, moving right
:3→L
:{2,1,0}→L1
:{4,4,4}→L2

: --- DIRECTION ---
: D stores the current direction:
:   1 = right, 2 = left, 3 = up, 4 = down
: We start moving right
:1→D

: --- SCORE ---
:0→S

: --- SPAWN FIRST FOOD ---
: Food X position: random column 0-5 (left half)
: Food Y position: random row 0-7
:int(6*rand)→F
:int(8*rand)→G

: --- DRAW THE PLAYING FIELD ---
: Draw a vertical line down the middle to
: show the mirror boundary
:Line(0,~31,0,31)

: --- DRAW INITIAL FOOD ---
: Food is drawn as a filled square.
: Left side food at (F,G), right side at (11-F,G)
: Each cell is 8x8 pixels. To convert grid
: coords to pixel coords:
:   pixelX = gridX * 8 - 47
:   pixelY = gridY * 8 - 31
:
: We draw food on BOTH halves (symmetric!)

: ==========================================
: MAIN GAME LOOP
: ==========================================
: This loop runs once per "frame." On a real
: TI-84, each loop iteration takes about
: 0.2 seconds, giving roughly 5 FPS. This is
: why TI-BASIC games feel sluggish compared
: to modern games — the language is fully
: interpreted, meaning each line is read and
: translated to machine code every single time
: it executes. No compilation!
: ==========================================

:Lbl 1

: --- READ INPUT ---
: getKey returns the code of whatever key is
: currently pressed, or 0 if nothing is pressed.
: Key codes for arrows:
:   24 = left, 25 = right, 26 = up, 34 = down
: We only change direction if a key is pressed,
: and we prevent 180-degree turns (you can't
: reverse into yourself).
:getKey→K

:If K=24 and D≠1
:2→D
:If K=25 and D≠2
:1→D
:If K=26 and D≠4
:3→D
:If K=34 and D≠3
:4→D

: --- CALCULATE NEW HEAD POSITION ---
: Based on direction D, compute where the
: snake's head will move to next.
:L1(1)→H
:L2(1)→V

:If D=1
:H+1→H
:If D=2
:H-1→H
:If D=3
:V-1→V
:If D=4
:V+1→V

: --- COLLISION DETECTION ---
: Check if the new head position hits:
:   1. A wall (outside the 6x8 left-half grid)
:   2. The snake's own body
:
: For the MIRROR snake, we check (11-H) against
: the mirrored body. Since the mirror snake
: perfectly reflects, if the left snake would
: hit a wall on the left, the mirror snake
: hits the corresponding wall on the right.
:
: WALL CHECK (left snake):
:If H<0 or H>5 or V<0 or V>7
:Goto 9

: MIRROR WALL CHECK:
: Mirror head X = 11-H. If H is valid (0-5),
: then 11-H is always 6-11, which is valid.
: So we only need to check the left snake walls!

: SELF-COLLISION CHECK:
: Loop through the snake body to see if the
: new head would overlap any existing segment.
:For(J,1,L)
:If L1(J)=H and L2(J)=V
:Goto 9
: Also check mirror self-collision
: Mirror body X = 11 - L1(J)
:If (11-L1(J))=(11-H) and L2(J)=V
:Then
: (This is the same as checking L1(J)=H,
:  which we already did above, so the mirror
:  snake collides with itself in the same
:  situations. Elegant symmetry!)
:End
:End

: --- CHECK IF WE ATE FOOD ---
:0→E
:If H=F and V=G
:Then
: Food eaten! Increase score, grow snake
:S+1→S
:1→E
: Spawn new food at random position
:int(6*rand)→F
:int(8*rand)→G
:End

: --- MOVE THE SNAKE ---
: Strategy: Add the new head to the front of
: the lists. If we didn't eat food, remove
: the tail (last element) to keep length constant.

: First, erase the tail from screen (if not growing)
:If E=0
:Then
: Erase left tail
:L1(L)*8-47→M
:L2(L)*8-31→N
:Line(M,N,M+7,N,0)
:Line(M,N,M,N+7,0)
:Line(M,N+7,M+7,N+7,0)
:Line(M+7,N,M+7,N+7,0)
: Erase mirror tail
:(11-L1(L))*8-47→M
:L2(L)*8-31→N
:Line(M,N,M+7,N,0)
:Line(M,N,M,N+7,0)
:Line(M,N+7,M+7,N+7,0)
:Line(M+7,N,M+7,N+7,0)
:End

: Shift all body segments back by one
: (This makes room for the new head at position 1)
:If E=0
:Then
:For(J,L,2,~1)
:L1(J-1)→L1(J)
:L2(J-1)→L2(J)
:End
:Else
: Growing: increase length, shift to make room
:L+1→L
:For(J,L,2,~1)
:L1(J-1)→L1(J)
:L2(J-1)→L2(J)
:End
:End

: Place new head
:H→L1(1)
:V→L2(1)

: --- DRAW THE SNAKES ---
: Draw each segment as a filled rectangle.
: Left snake at (L1(J), L2(J))
: Mirror snake at (11-L1(J), L2(J))
:For(J,1,L)

: Left snake segment
:L1(J)*8-47→M
:L2(J)*8-31→N
:Line(M,N,M+7,N)
:Line(M,N,M,N+7)
:Line(M,N+7,M+7,N+7)
:Line(M+7,N,M+7,N+7)

: Mirror snake segment — notice the X
: coordinate is reflected: (11 - L1(J))
: This single formula creates the entire
: mirror effect!
:(11-L1(J))*8-47→M
:L2(J)*8-31→N
:Line(M,N,M+7,N)
:Line(M,N,M,N+7)
:Line(M,N+7,M+7,N+7)
:Line(M+7,N,M+7,N+7)

:End

: --- DRAW FOOD ---
: Left food
:F*8-47→M
:G*8-31→N
:Pt-On(M+3,N+3)
:Pt-On(M+4,N+3)
:Pt-On(M+3,N+4)
:Pt-On(M+4,N+4)

: Mirror food at (11-F, G)
:(11-F)*8-47→M
:G*8-31→N
:Pt-On(M+3,N+3)
:Pt-On(M+4,N+3)
:Pt-On(M+3,N+4)
:Pt-On(M+4,N+4)

: --- REDRAW DIVIDER LINE ---
:Line(0,~31,0,31)

: --- LOOP BACK ---
:Goto 1

: ==========================================
: GAME OVER
: ==========================================
:Lbl 9
:ClrDraw
:ClrHome
:Disp "GAME OVER"
:Disp "MIRROR SERPENT"
:Disp ""
:Disp "SCORE:"
:Disp S
:Disp ""
:Disp "FOOD EATEN:"
:Disp S
:Pause
:ClrHome
