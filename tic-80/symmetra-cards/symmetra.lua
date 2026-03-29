-- title:  Symmetra Cards
-- author: Epochs Museum
-- desc:   Balatro-inspired card game with symmetry bonus multipliers
-- script: lua

-- ============================================================
-- SYMMETRA CARDS
-- ============================================================
-- A card game where poker hands score points, but SYMMETRIC
-- card arrangements unlock powerful multiplier bonuses.
--
-- WHAT YOU'LL LEARN:
--   - State machines: how games manage different screens
--   - Deck shuffling: Fisher-Yates algorithm
--   - Poker hand evaluation: algorithmic pattern matching
--   - Drawing complex shapes from basic primitives
--   - Symmetry detection in data structures
--
-- CONTROLS:
--   Left/Right = move cursor between cards
--   A button   = toggle card selection (up to 3)
--   B button   = confirm discard & redraw / advance
--
-- TIC-80 BASICS:
--   Screen is 240 pixels wide by 136 pixels tall.
--   16 colors (Sweetie-16 palette, numbered 0-15).
--   TIC() is called 60 times per second (60 FPS).
--   BOOT() is called once when the program starts.
-- ============================================================

-- ============================================================
-- GAME CONSTANTS
-- ============================================================
-- Using ALL_CAPS names for values that never change.
-- This is a common convention that helps readers instantly
-- know "this value is fixed."

MAX_ROUNDS    = 8      -- total rounds in a game
BASE_TARGET   = 100    -- score needed to clear round 1
TARGET_INC    = 50     -- each round needs this much more
HAND_SIZE     = 5      -- cards dealt per hand
MAX_DISCARDS  = 3      -- max cards you can discard
CARD_W        = 24     -- card width in pixels
CARD_H        = 32     -- card height in pixels
CARD_SPACING  = 40     -- horizontal gap between card centers
CARD_Y        = 90     -- y-position where cards are drawn

-- Suit constants: we use numbers 0-3 internally.
-- Each suit has a different kind of symmetry!
HEART   = 0  -- bilateral (left-right mirror) symmetry
DIAMOND = 1  -- 4-fold rotational symmetry
SPADE   = 2  -- bilateral symmetry (like heart, inverted)
CLUB    = 3  -- approximate 3-fold rotational symmetry

-- Rank constants: 1=Ace through 13=King
-- We'll display these as text on each card.
RANK_NAMES = {
  "A","2","3","4","5","6","7","8","9","10","J","Q","K"
}

-- ============================================================
-- SWEETIE-16 COLOR REFERENCE (for quick lookup)
-- ============================================================
-- 0  = dark navy      4  = yellow      8  = dark blue
-- 1  = dark purple    5  = lime         9  = blue
-- 2  = red            6  = green       10  = light blue
-- 3  = orange         7  = dark teal   11  = cyan
-- 12 = white         13  = light gray  14  = gray
-- 15 = dark gray
-- ============================================================

-- ============================================================
-- GAME STATE VARIABLES
-- ============================================================
-- A "state machine" controls which screen the game shows.
-- The game transitions between states like this:
--
--   TITLE --> DEAL --> SELECT --> SCORE --+--> DEAL (next round)
--                                        +--> GAMEOVER
--
-- Only ONE state is active at a time. The TIC() function
-- checks which state we're in and runs the right code.

state       = "TITLE"  -- current game state
deck        = {}       -- the 52-card deck (shuffled)
hand        = {}       -- current 5-card hand
cursor      = 1        -- which card the cursor points at (1-5)
selected    = {}       -- boolean table: selected[i] = true means card i is marked for discard
score       = 0        -- player's total accumulated score
round       = 1        -- current round number (1-8)
deck_pos    = 1        -- position in the deck (which card to deal next)
hand_score  = 0        -- points earned from the current hand
hand_mult   = 1        -- multiplier from symmetry bonuses
hand_name   = ""       -- name of the poker hand (e.g. "PAIR")
sym_name    = ""       -- name of the symmetry bonus (if any)
anim_timer  = 0        -- timer for score animation
target      = BASE_TARGET  -- score needed to clear the current round
discard_count = 0      -- how many cards have been discarded this hand
has_discarded = false  -- have we already used our discard this hand?

-- ============================================================
-- BOOT() — Called once when the program starts
-- ============================================================
-- We use this to initialize the random number generator.
-- Without this, math.random() would produce the same
-- sequence every time you run the program!

function BOOT()
  -- Seed the random number generator with the current time.
  -- time() returns milliseconds since TIC-80 started.
  -- This ensures each playthrough is different.
  math.randomseed(time())
end

-- ============================================================
-- DECK CREATION & SHUFFLING
-- ============================================================
-- A standard deck has 52 cards: 4 suits x 13 ranks.
-- We store each card as a Lua table: {suit=0-3, rank=1-13}

function create_deck()
  -- Start with an empty table, then add all 52 cards.
  local d = {}
  for suit = 0, 3 do
    for rank = 1, 13 do
      -- table.insert adds an element to the end of a table.
      -- This is how Lua builds dynamic arrays.
      table.insert(d, {suit=suit, rank=rank})
    end
  end
  return d
end

function shuffle_deck(d)
  -- FISHER-YATES SHUFFLE: the standard algorithm for
  -- creating a perfectly random ordering of a list.
  --
  -- How it works:
  --   Walk backwards through the array.
  --   At each position i, pick a random position j (from 1 to i).
  --   Swap elements at positions i and j.
  --
  -- This gives every possible ordering an equal probability,
  -- which is important for fair card games!

  for i = #d, 2, -1 do
    -- math.random(1, i) returns a random integer from 1 to i
    local j = math.random(1, i)
    -- Lua swap: simultaneous assignment swaps two values
    d[i], d[j] = d[j], d[i]
  end
end

-- ============================================================
-- DEALING CARDS
-- ============================================================
-- Deal HAND_SIZE cards from the deck starting at deck_pos.
-- Each time we deal, we advance deck_pos so we never
-- reuse cards within the same round.

function deal_hand()
  hand = {}
  selected = {}
  for i = 1, HAND_SIZE do
    hand[i] = deck[deck_pos]
    selected[i] = false
    deck_pos = deck_pos + 1
  end
end

-- ============================================================
-- CARD DRAWING — Pure Code Graphics (No Sprites!)
-- ============================================================
-- TIC-80 has a sprite system, but we're drawing everything
-- with code to demonstrate procedural graphics.
-- Each card is a 24x32 pixel rectangle with:
--   - A white background
--   - The rank (A, 2, 3, ... K) in the top-left corner
--   - A suit symbol drawn from geometric primitives
--   - A highlight border if the card is selected

function draw_card(x, y, card, is_selected, is_cursor)
  -- STEP 1: Draw the card background
  -- rect() fills a rectangle: rect(x, y, width, height, color)
  -- rectb() draws just the border (outline)
  rect(x, y, CARD_W, CARD_H, 12)       -- white fill
  rectb(x, y, CARD_W, CARD_H, 15)      -- dark gray border

  -- STEP 2: Determine the text color based on suit.
  -- Hearts and Diamonds are traditionally red;
  -- Spades and Clubs are traditionally black (dark navy here).
  local text_color = 0  -- dark navy (for spades/clubs)
  if card.suit == HEART or card.suit == DIAMOND then
    text_color = 2  -- red (for hearts/diamonds)
  end

  -- STEP 3: Print the rank in the top-left corner.
  -- print(text, x, y, color, fixed_width, scale)
  -- We use fixed=true so all characters are the same width,
  -- which keeps the layout neat.
  print(RANK_NAMES[card.rank], x+2, y+2, text_color, true)

  -- STEP 4: Draw the suit symbol in the center of the card.
  -- cx, cy = center of the card
  local cx = x + CARD_W / 2
  local cy = y + CARD_H / 2 + 2

  if card.suit == HEART   then draw_heart(cx, cy) end
  if card.suit == DIAMOND then draw_diamond(cx, cy) end
  if card.suit == SPADE   then draw_spade(cx, cy) end
  if card.suit == CLUB    then draw_club(cx, cy) end

  -- STEP 5: Draw selection highlight (yellow border).
  -- When the player selects a card for discard, we draw
  -- a bright border around it so it stands out.
  if is_selected then
    rectb(x-1, y-1, CARD_W+2, CARD_H+2, 4)  -- yellow
    rectb(x-2, y-2, CARD_W+4, CARD_H+4, 4)  -- double border
  end

  -- STEP 6: Draw cursor indicator (small triangle above card).
  -- This shows which card the player's cursor is pointing at.
  if is_cursor then
    -- A small downward-pointing triangle
    -- tri(x1,y1, x2,y2, x3,y3, color)
    tri(cx-3, y-6, cx+3, y-6, cx, y-2, 11)  -- cyan triangle
  end
end

-- ============================================================
-- SUIT DRAWING FUNCTIONS
-- ============================================================
-- Each suit is drawn from basic geometric primitives.
-- This demonstrates how complex shapes can be built from
-- simple circles, triangles, and rectangles.
--
-- The key insight: each suit has its own TYPE of symmetry!

function draw_heart(cx, cy)
  -- HEART: Bilateral (mirror) symmetry along the vertical axis.
  -- Built from two filled circles (the lobes) and a triangle
  -- (the pointed bottom).
  --
  -- The LEFT lobe and RIGHT lobe are perfect mirror images:
  --   left  lobe at (cx - 3, ...)
  --   right lobe at (cx + 3, ...)
  -- This is bilateral symmetry in action!

  circ(cx-3, cy-2, 3, 2)  -- left lobe (red, color 2)
  circ(cx+3, cy-2, 3, 2)  -- right lobe (MIRROR of left)
  -- The bottom triangle connects the lobes to a point below
  tri(cx-6, cy-1, cx+6, cy-1, cx, cy+5, 2)
end

function draw_diamond(cx, cy)
  -- DIAMOND: 4-fold rotational symmetry.
  -- A diamond (rhombus) looks the same after rotating
  -- 90, 180, or 270 degrees. Built from two triangles.
  --
  -- Top half + bottom half = complete diamond shape.
  -- You could also rotate it 90 degrees and it looks identical!

  tri(cx, cy-5, cx-4, cy, cx+4, cy, 2)   -- top triangle
  tri(cx, cy+5, cx-4, cy, cx+4, cy, 2)   -- bottom triangle (mirror of top)
end

function draw_spade(cx, cy)
  -- SPADE: Bilateral symmetry (like heart, but inverted).
  -- The spade is essentially an upside-down heart with a stem.
  -- Note how the two circles mirror left-to-right, just like the heart.

  circ(cx-3, cy+1, 3, 0)   -- left lobe (dark navy, color 0)
  circ(cx+3, cy+1, 3, 0)   -- right lobe (MIRROR of left)
  tri(cx-6, cy+2, cx+6, cy+2, cx, cy-5, 0)  -- top point (inverted triangle)
  rect(cx-1, cy+3, 2, 4, 0)  -- stem below
end

function draw_club(cx, cy)
  -- CLUB: Approximate 3-fold rotational symmetry.
  -- Three circles arranged in a triangle pattern,
  -- plus a small stem. The three lobes are roughly
  -- 120 degrees apart (like a trefoil).

  circ(cx, cy-3, 3, 0)    -- top lobe (dark navy)
  circ(cx-3, cy+2, 3, 0)  -- bottom-left lobe
  circ(cx+3, cy+2, 3, 0)  -- bottom-right lobe
  rect(cx-1, cy+4, 2, 4, 0)  -- stem
end

-- ============================================================
-- POKER HAND EVALUATION
-- ============================================================
-- This section evaluates a 5-card hand to determine its
-- poker ranking. The algorithm works by:
--   1. Counting how many cards share each rank ("rank counts")
--   2. Checking for straights (consecutive ranks)
--   3. Checking for flushes (all same suit)
--   4. Combining these checks to identify the hand
--
-- SCORING TABLE (base points before multiplier):
--   High Card       = 10     Full House    = 100
--   Pair             = 20     Four of Kind  = 150
--   Two Pair         = 30     Straight Flush = 200
--   Three of Kind   = 50
--   Straight         = 60
--   Flush            = 70

function evaluate_hand(h)
  -- STEP 1: Count how many cards have each rank.
  -- rank_counts[r] = number of cards with rank r
  local rank_counts = {}
  for r = 1, 13 do rank_counts[r] = 0 end
  for i = 1, #h do
    rank_counts[h[i].rank] = rank_counts[h[i].rank] + 1
  end

  -- STEP 2: Categorize the counts.
  -- How many pairs, trips, quads do we have?
  local pairs = 0
  local trips = 0
  local quads = 0
  for r = 1, 13 do
    if rank_counts[r] == 2 then pairs = pairs + 1 end
    if rank_counts[r] == 3 then trips = trips + 1 end
    if rank_counts[r] == 4 then quads = quads + 1 end
  end

  -- STEP 3: Check for a flush (all cards same suit).
  -- If every card matches the first card's suit, it's a flush.
  local is_flush = true
  for i = 2, #h do
    if h[i].suit ~= h[1].suit then
      is_flush = false
      break  -- no need to check further
    end
  end

  -- STEP 4: Check for a straight (5 consecutive ranks).
  -- First, collect the ranks and sort them.
  local ranks_sorted = {}
  for i = 1, #h do
    ranks_sorted[i] = h[i].rank
  end
  table.sort(ranks_sorted)

  -- A straight means each card is exactly 1 higher than the previous.
  -- Special case: A-2-3-4-5 (Ace can be low).
  local is_straight = true
  for i = 2, #ranks_sorted do
    if ranks_sorted[i] ~= ranks_sorted[i-1] + 1 then
      is_straight = false
      break
    end
  end
  -- Check for Ace-low straight: A(1), 10, J(11), Q(12), K(13)
  -- Actually the ace-high straight: 10-J-Q-K-A
  if not is_straight then
    if ranks_sorted[1]==1 and ranks_sorted[2]==10 and
       ranks_sorted[3]==11 and ranks_sorted[4]==12 and
       ranks_sorted[5]==13 then
      is_straight = true
    end
  end

  -- STEP 5: Determine the hand type.
  -- We check from best to worst, returning as soon as we match.
  -- This is a common pattern: check the most valuable first.

  if is_straight and is_flush then
    return "STRAIGHT FLUSH", 200
  end
  if quads >= 1 then
    return "FOUR OF A KIND", 150
  end
  if trips >= 1 and pairs >= 1 then
    return "FULL HOUSE", 100
  end
  if is_flush then
    return "FLUSH", 70
  end
  if is_straight then
    return "STRAIGHT", 60
  end
  if trips >= 1 then
    return "THREE OF A KIND", 50
  end
  if pairs >= 2 then
    return "TWO PAIR", 30
  end
  if pairs >= 1 then
    return "PAIR", 20
  end
  return "HIGH CARD", 10
end

-- ============================================================
-- SYMMETRY BONUS CHECKER
-- ============================================================
-- This is what makes Symmetra Cards unique!
-- We check if the 5 cards form a SYMMETRIC arrangement.
--
-- A palindrome pattern like A-B-C-B-A means:
--   Position 1 matches Position 5 (mirror)
--   Position 2 matches Position 4 (mirror)
--   Position 3 is the center pivot
--
-- Think of it like the word "RACECAR" — it reads the same
-- forwards and backwards. Here, the "letters" are card ranks.
--
-- SYMMETRY BONUSES:
--   Mirror pair (positions 1&5 OR 2&4 match rank) = x2
--   Full palindrome (both pairs match)             = x3
--   Suit symmetry (suit pattern mirrors)            = x1.5

function check_symmetry(h)
  local mult = 1.0
  local name = ""

  -- Check rank palindrome: do outer cards mirror?
  -- Position 1 vs 5 (the outermost cards)
  local outer_match = (h[1].rank == h[5].rank)
  -- Position 2 vs 4 (the inner cards)
  local inner_match = (h[2].rank == h[4].rank)

  if outer_match and inner_match then
    -- FULL PALINDROME: A-B-C-B-A pattern!
    -- Both mirror pairs match. This is rare and very rewarding.
    mult = mult * 3.0
    name = "PALINDROME x3"
  elseif outer_match or inner_match then
    -- MIRROR PAIR: one pair of positions mirrors.
    -- Not a full palindrome, but still shows partial symmetry.
    mult = mult * 2.0
    name = "MIRROR x2"
  end

  -- Check suit symmetry separately.
  -- Does the suit pattern read the same forwards and backwards?
  -- Example: Heart-Diamond-Club-Diamond-Heart = symmetric!
  local suit_mirror = (h[1].suit == h[5].suit) and
                      (h[2].suit == h[4].suit)
  if suit_mirror and mult < 3.0 then
    -- Only add suit bonus if we didn't already get palindrome
    mult = mult * 1.5
    if name == "" then
      name = "SUIT MIRROR x1.5"
    else
      name = name .. " +SUIT"
    end
  end

  return mult, name
end

-- ============================================================
-- GAME STATE MANAGEMENT
-- ============================================================
-- These functions handle transitions between game states.
-- A state machine is one of the most important patterns in
-- game development. It prevents bugs by ensuring the game
-- is always in exactly ONE well-defined state.

function start_new_game()
  -- Reset everything for a fresh game
  score = 0
  round = 1
  target = BASE_TARGET
  deck = create_deck()
  shuffle_deck(deck)
  deck_pos = 1
  state = "DEAL"
end

function start_deal()
  -- Deal a new hand and move to the SELECT state
  deal_hand()
  cursor = 1
  has_discarded = false
  discard_count = 0
  state = "SELECT"
end

function do_discard()
  -- Replace selected cards with new ones from the deck.
  -- This is like asking "can I trade some cards for better ones?"
  for i = 1, HAND_SIZE do
    if selected[i] then
      -- Draw a replacement card from the deck
      hand[i] = deck[deck_pos]
      deck_pos = deck_pos + 1
      selected[i] = false
    end
  end
  has_discarded = true
end

function score_hand()
  -- Evaluate the hand and apply symmetry bonuses.
  -- The final score = base_points * symmetry_multiplier
  hand_name, hand_score = evaluate_hand(hand)
  hand_mult, sym_name = check_symmetry(hand)

  -- Apply the multiplier to the base score
  hand_score = math.floor(hand_score * hand_mult)

  -- Add to the player's total
  score = score + hand_score

  -- Start the score reveal animation
  anim_timer = 120  -- 2 seconds at 60 FPS

  state = "SCORE"
end

function advance_round()
  -- Move to the next round, or end the game
  if score < target then
    -- Didn't meet the target — game over!
    state = "GAMEOVER"
    return
  end

  round = round + 1
  if round > MAX_ROUNDS then
    -- Completed all rounds — victory!
    state = "GAMEOVER"
    return
  end

  -- Increase the target for the next round
  target = BASE_TARGET + (round - 1) * TARGET_INC

  -- If we're running low on cards, reshuffle the deck.
  -- A real casino would use multiple decks, but we just reshuffle.
  if deck_pos + HAND_SIZE > 52 then
    deck = create_deck()
    shuffle_deck(deck)
    deck_pos = 1
  end

  state = "DEAL"
end

-- ============================================================
-- INPUT HANDLING
-- ============================================================
-- TIC-80 input functions:
--   btn(id)  = true if button is currently HELD down
--   btnp(id) = true only on the frame the button is first PRESSED
--
-- Using btnp() prevents a single button press from
-- triggering multiple times (a common beginner mistake!).
--
-- Button IDs: 0=up, 1=down, 2=left, 3=right, 4=A, 5=B

function handle_select_input()
  -- LEFT: move cursor left
  if btnp(2) then
    cursor = cursor - 1
    if cursor < 1 then cursor = HAND_SIZE end  -- wrap around
  end

  -- RIGHT: move cursor right
  if btnp(3) then
    cursor = cursor + 1
    if cursor > HAND_SIZE then cursor = 1 end  -- wrap around
  end

  -- A BUTTON: toggle selection on current card
  if btnp(4) then
    if selected[cursor] then
      -- Already selected: deselect it
      selected[cursor] = false
      discard_count = discard_count - 1
    else
      -- Not selected: select it (if we haven't hit the max)
      if discard_count < MAX_DISCARDS then
        selected[cursor] = true
        discard_count = discard_count + 1
      end
    end
  end

  -- B BUTTON: confirm action
  if btnp(5) then
    if not has_discarded and discard_count > 0 then
      -- First press with selections: discard and redraw
      do_discard()
    else
      -- Second press (or no selections): score the hand
      score_hand()
    end
  end
end

-- ============================================================
-- DRAWING FUNCTIONS
-- ============================================================
-- These functions render each game state to the screen.
-- In TIC-80, you draw everything every frame — there's no
-- persistent screen buffer. cls() clears the screen, then
-- you redraw everything from scratch. This is called
-- "immediate mode" rendering.

function draw_title()
  -- TITLE SCREEN: shown when the game first starts
  cls(0)  -- clear to dark navy

  -- Game title — large text in the center
  print("SYMMETRA CARDS", 52, 20, 12, true, 2)

  -- Subtitle explaining the game's twist
  print("A card game about", 70, 46, 13)
  print("SYMMETRIC patterns", 66, 56, 4)

  -- Draw a few decorative cards to preview the suits
  draw_card(40, 70, {suit=HEART, rank=1}, false, false)
  draw_card(78, 70, {suit=DIAMOND, rank=13}, false, false)
  draw_card(116, 70, {suit=SPADE, rank=12}, false, false)
  draw_card(154, 70, {suit=CLUB, rank=11}, false, false)

  -- Prompt to start
  -- We use time() to create a blinking effect:
  -- math.floor(time()/500) alternates between even/odd
  -- every 500ms, so the text "blinks" on and off.
  if math.floor(time()/500) % 2 == 0 then
    print("Press A to start!", 72, 118, 11)
  end
end

function draw_hud()
  -- HUD (Heads-Up Display): score and round info always visible.
  -- Drawn at the top of the screen during gameplay.

  -- Left side: round counter
  print("ROUND "..round.."/"..MAX_ROUNDS, 4, 4, 12)

  -- Center: target score for this round
  print("TARGET:"..target, 88, 4, 4)

  -- Right side: current total score
  print("SCORE:"..score, 178, 4, 11)

  -- Draw a thin divider line below the HUD
  line(0, 14, 240, 14, 15)
end

function draw_select()
  -- SELECT STATE: player sees their hand and can pick discards
  cls(0)
  draw_hud()

  -- Instruction text
  if not has_discarded then
    print("A:select  B:discard/score", 40, 20, 13)
    print("Select up to 3 cards to discard", 28, 30, 14)
  else
    print("Cards redrawn! B:score hand", 40, 20, 5)
  end

  -- Draw each card in the hand
  for i = 1, HAND_SIZE do
    -- Calculate x position: center 5 cards across 240px
    -- Starting x = (240 - (5 * CARD_SPACING)) / 2
    local x = 20 + (i-1) * CARD_SPACING
    local y = CARD_Y

    -- Cards selected for discard float up slightly
    if selected[i] then y = y - 5 end

    draw_card(x, y, hand[i], selected[i], (i == cursor))
  end

  -- Show discard counter
  if not has_discarded then
    print("Discards: "..discard_count.."/"..MAX_DISCARDS, 4, 126, 14)
  end
end

function draw_score()
  -- SCORE STATE: reveals the hand evaluation and symmetry bonus
  cls(0)
  draw_hud()

  -- Draw the hand (no cursor or selection highlights)
  for i = 1, HAND_SIZE do
    local x = 20 + (i-1) * CARD_SPACING
    draw_card(x, CARD_Y, hand[i], false, false)
  end

  -- Hand name (e.g., "PAIR", "FLUSH")
  -- Animate by "typing" the text character by character
  local reveal = math.min(#hand_name, math.floor((120 - anim_timer) / 2))
  local shown_name = string.sub(hand_name, 1, reveal)
  print(shown_name, 80, 30, 12, true, 2)

  -- Base score
  if anim_timer < 90 then
    print("Base: "..math.floor(hand_score / hand_mult).." pts", 80, 50, 13)
  end

  -- Symmetry bonus (if any)
  if anim_timer < 60 and sym_name ~= "" then
    print(sym_name, 70, 60, 4)
  end

  -- Final score for this hand
  if anim_timer < 30 then
    print("+ "..hand_score.." pts!", 90, 72, 5, true, 1)
  end

  -- Prompt to continue
  if anim_timer <= 0 then
    if score >= target then
      print("Target reached! B:next round", 32, 126, 5)
    else
      print("B:continue", 84, 126, 13)
    end
  end
end

function draw_gameover()
  -- GAME OVER STATE: shows final results
  cls(0)

  if round > MAX_ROUNDS then
    -- Victory!
    print("CONGRATULATIONS!", 48, 20, 4, true, 2)
    print("You completed all "..MAX_ROUNDS.." rounds!", 44, 46, 12)
  else
    -- Didn't meet the target
    print("GAME OVER", 68, 20, 2, true, 2)
    print("Didn't reach target of "..target, 44, 46, 13)
  end

  print("Final Score: "..score, 68, 66, 11, true, 1)
  print("Round reached: "..math.min(round, MAX_ROUNDS), 72, 86, 13)

  -- Prompt to restart
  if math.floor(time()/500) % 2 == 0 then
    print("Press A to play again!", 56, 116, 11)
  end
end

-- ============================================================
-- TIC() — Main Loop (called 60 times per second)
-- ============================================================
-- This is the HEART of every TIC-80 program.
-- It handles BOTH game logic (update) and drawing (render)
-- in a single function. Each frame:
--   1. Process input based on current state
--   2. Update game logic
--   3. Draw everything to the screen
--
-- The state machine pattern makes this clean: each state
-- has its own draw function and input handling.

function TIC()
  if state == "TITLE" then
    draw_title()
    -- A button starts the game
    if btnp(4) then
      start_new_game()
    end

  elseif state == "DEAL" then
    -- DEAL state is instant: deal cards and go to SELECT
    start_deal()

  elseif state == "SELECT" then
    handle_select_input()
    draw_select()

  elseif state == "SCORE" then
    draw_score()
    -- Count down the animation timer
    if anim_timer > 0 then
      anim_timer = anim_timer - 1
    end
    -- B button advances after animation finishes
    if anim_timer <= 0 and btnp(5) then
      advance_round()
    end

  elseif state == "GAMEOVER" then
    draw_gameover()
    -- A button restarts
    if btnp(4) then
      start_new_game()
    end
  end
end

-- ============================================================
-- END OF SYMMETRA CARDS
-- ============================================================
-- KEY TAKEAWAYS:
--   1. State machines organize complex game logic cleanly.
--   2. Fisher-Yates shuffle ensures fair randomness.
--   3. Poker hand evaluation is pure pattern matching on counts.
--   4. Symmetry can be detected by comparing mirrored positions.
--   5. Code-drawn graphics are made from simple primitives.
--   6. The TIC() function runs every frame: update + draw.
-- ============================================================
