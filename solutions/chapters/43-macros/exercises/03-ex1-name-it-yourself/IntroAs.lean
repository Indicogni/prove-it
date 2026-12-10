-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IntroAs
Warm-up for lesson 43-03: a tactic `intro_as h` that introduces one hypothesis under a name the
user of the tactic chooses. The proofs below use it and then refer to the hypothesis by that
name; the course's hidden checks use it with names you have not seen.
-/
namespace IntroAs

-- >>> GAP s1 (warm-up): the tactic `intro_as`, which takes a name and introduces one hypothesis under it.
macro "intro_as " h:ident : tactic => `(tactic| intro $h:ident)
-- <<< GAP s1

/-- Keep a proof of `q` while introducing `p`. -/
theorem keep (p q : Prop) (hq : q) : p → p ∧ q := by
  -- >>> GAP g1 (warm-up): introduce the hypothesis with your tactic, name it, then build the pair.
  intro_as hp
  exact And.intro hp hq
  -- <<< GAP g1

/-- Take the two arguments of `h` in the other order. -/
theorem swap_args (p q r : Prop) (h : p → q → r) : q → p → r := by
  -- >>> GAP g2 (warm-up): introduce both hypotheses with your tactic, then apply `h`.
  intro_as hq
  intro_as hp
  exact h hp hq
  -- <<< GAP g2

/-- `keep` applies: its hypothesis `hq` can be met. -/
theorem keep_witness : True → True ∧ True := keep True True trivial

/-- `swap_args` applies: its hypothesis `h` can be met. -/
theorem swap_args_witness : True → True → True := swap_args True True True (fun _ _ => trivial)

end IntroAs
