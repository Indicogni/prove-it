-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# PlausibleRuns
Before you prove a claim, try to break it. `plausible` tests a goal on random inputs. The first
claim is Euclid's lemma with the word "prime" left out; the second is a true fact about divisors.
What does `plausible` report on each, and what does Lean record for the second declaration?
Your own runs draw other inputs: the first example fixes the random seed, so this page can show
one run.
-/
namespace PlausibleRuns

/--
error:
===================
Found a counter-example!
a := 12
b := 18
c := 6
guard: ⋯
issue: ⋯ does not hold
issue: ⋯ does not hold
(0 shrinks)
-------------------
-/
#guard_msgs in
example (a b c : ℕ) (h : a ∣ b * c) : a ∣ b ∨ a ∣ c := by
  plausible (config := { randomSeed := some 42 })

/--
info: Unable to find a counter-example
---
warning: declaration uses `sorry`
-/
#guard_msgs in
theorem le_of_dvd_guess (a b : ℕ) (h : a ∣ b) (hb : 0 < b) : a ≤ b := by
  plausible

/-- info: 'PlausibleRuns.le_of_dvd_guess' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms le_of_dvd_guess

end PlausibleRuns
