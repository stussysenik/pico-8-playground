# Symmetra Cards

A **Balatro-inspired card game** for TIC-80 where symmetric card arrangements unlock powerful multiplier bonuses.

![Screenshot](screenshot.svg)

## How to Play

1. **DEAL** — You receive 5 cards from a shuffled 52-card deck
2. **SELECT** — Use Left/Right to move the cursor, press A to mark up to 3 cards for discard
3. **DISCARD** — Press B to discard selected cards and draw replacements (one chance per round)
4. **SCORE** — Press B again to score your hand. Poker hand value x symmetry bonus = your points!
5. **ADVANCE** — Meet the target score to proceed to the next round

## Controls

| Button | Action |
|--------|--------|
| Left/Right | Move cursor between cards |
| A | Toggle card selection (up to 3) |
| B | Confirm discard / Score hand |

## Scoring

### Poker Hands (Base Points)
| Hand | Points |
|------|--------|
| High Card | 10 |
| Pair | 20 |
| Two Pair | 30 |
| Three of a Kind | 50 |
| Straight | 60 |
| Flush | 70 |
| Full House | 100 |
| Four of a Kind | 150 |
| Straight Flush | 200 |

### Symmetry Bonuses (Multipliers)
The twist! If your 5 cards form a symmetric pattern, you get bonus multipliers:

- **Mirror Pair** (positions 1&5 OR 2&4 match rank): **x2**
- **Full Palindrome** (A-B-C-B-A rank pattern): **x3**
- **Suit Symmetry** (suit pattern reads same forwards & backwards): **x1.5**

These stack! A palindrome with suit symmetry = x3 base + additional suit bonus.

## Symmetry in Card Design

Each suit demonstrates a different type of symmetry:

- **Hearts** — Bilateral symmetry (left-right mirror). Two circular lobes + pointed bottom.
- **Diamonds** — 4-fold rotational symmetry. Looks the same rotated 90/180/270 degrees.
- **Spades** — Bilateral symmetry (inverted heart with stem).
- **Clubs** — Approximate 3-fold rotational symmetry (three lobes at 120-degree intervals).

## Technical Details

- **State machine**: TITLE -> DEAL -> SELECT -> SCORE -> GAMEOVER
- **Deck**: Fisher-Yates shuffle for mathematically fair randomness
- **Graphics**: All card art drawn with code primitives (circ, tri, rect) — no sprites
- **8 rounds** with increasing target scores (100, 150, 200, 250, ...)

## Running

Load `symmetra.lua` in TIC-80 (desktop app or [tic80.com](https://tic80.com)):
1. Open TIC-80
2. Type `load symmetra.lua` in the console
3. Type `run` to play

## What You'll Learn

- **State machines** — The most important pattern in game development
- **Fisher-Yates shuffle** — How to create truly random orderings
- **Poker hand evaluation** — Pattern matching with rank counts
- **Procedural graphics** — Drawing complex shapes from basic primitives
- **Symmetry detection** — Comparing mirrored positions in a data structure
