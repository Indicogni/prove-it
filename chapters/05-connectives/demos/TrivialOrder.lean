-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TrivialOrder
Lesson 05-03 :::deeper note on `trivial`. Each goal below could be closed by `assumption`, because
the hypothesis `h` is the goal itself. `#print` shows the proof that `trivial` actually built, so
you can see which of its closing moves ran first: `decide` on `1 = 1`, and `And.intro` (written
`⟨_, _⟩`) on `True ∧ True`. Neither proof uses `h`; `drop warning` drops Lean's note that `h` is
unused.
-/
namespace TrivialOrder

#guard_msgs (drop warning) in
theorem one_eq_one (h : 1 = 1) : 1 = 1 := by
  trivial

#guard_msgs (drop warning) in
theorem true_and_true (h : True ∧ True) : True ∧ True := by
  trivial

/--
info: theorem TrivialOrder.one_eq_one : 1 = 1 → 1 = 1 :=
fun h => of_decide_eq_true (id (Eq.refl true))
-/
#guard_msgs in
#print one_eq_one

/--
info: theorem TrivialOrder.true_and_true : True ∧ True → True ∧ True :=
fun h => ⟨True.intro, True.intro⟩
-/
#guard_msgs in
#print true_and_true

end TrivialOrder
