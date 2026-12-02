-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BallBag
A bag starts with one red ball. A move swaps one red ball for two blue balls, or two blue balls for
one red ball. Can the bag ever hold two red balls? The claim "at most one red ball" is true in
every state a run reaches; is it the claim that induction proves?
-/
namespace BallBag

/-- How many balls of each colour the bag holds. -/
structure Bag where
  red : Nat
  blue : Nat
  deriving Repr, DecidableEq

/-- The bag starts with one red ball and no blue ball. -/
def start : Bag := { red := 1, blue := 0 }

/-- The two moves. -/
inductive Move where
  | split
  | merge
  deriving Repr, DecidableEq

/-- One move: `split` swaps a red ball for two blue ones, `merge` swaps two blue balls for a red
one. -/
inductive Step : Bag → Move → Bag → Prop where
  | split (b : Bag) (h : 1 ≤ b.red) : Step b Move.split { red := b.red - 1, blue := b.blue + 2 }
  | merge (b : Bag) (h : 2 ≤ b.blue) : Step b Move.merge { red := b.red + 1, blue := b.blue - 2 }

/-- The bags some sequence of moves reaches from `start`. -/
inductive Reachable : Bag → Prop where
  | start : Reachable start
  | step (b c : Bag) (m : Move) (hb : Reachable b) (hm : Step b m c) : Reachable c

/-- The claim: at most one red ball. -/
def AtMostOneRed (b : Bag) : Prop := b.red ≤ 1

/-- The quantity no move changes: two for each red ball, one for each blue ball. -/
def weight (b : Bag) : Nat := 2 * b.red + b.blue

/-- One red ball and two blue balls. Is it inside the claim? Does a move take it out? -/
def cti : Bag := { red := 1, blue := 2 }

/-- `cti` satisfies the claim, and `merge` takes it out. -/
theorem cti_steps_out : AtMostOneRed cti ∧ ∃ c, Step cti Move.merge c ∧ ¬ AtMostOneRed c := by
  refine ⟨?_, _, Step.merge cti (by decide), ?_⟩
  · unfold AtMostOneRed
    decide
  · unfold AtMostOneRed
    decide

/-- Every move keeps the weight at two, from any bag with weight two. -/
theorem weight_step (b c : Bag) (m : Move) (h : weight b = 2) (hm : Step b m c) :
    weight c = 2 := by
  unfold weight at h ⊢
  cases hm with
  | split hr =>
    show 2 * (b.red - 1) + (b.blue + 2) = 2 -- @at w1
    omega
  | merge hb =>
    show 2 * (b.red + 1) + (b.blue - 2) = 2 -- @at w2
    omega

/-- Every reachable bag has weight two. -/
theorem weight_reachable (c : Bag) (h : Reachable c) : weight c = 2 := by
  induction h with
  | start => decide
  | step b d m hb hm ih => exact weight_step b d m ih hm

/-- The claim, for every reachable bag. -/
theorem at_most_one_red (c : Bag) (h : Reachable c) : AtMostOneRed c := by
  have hw := weight_reachable c h
  unfold weight at hw
  unfold AtMostOneRed
  omega

-- The weight of `cti`:
#eval weight cti -- @at e1

end BallBag
