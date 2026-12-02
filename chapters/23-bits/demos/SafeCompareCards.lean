-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SafeCompareCards
Lesson 23-04: the two library facts that turn a Boolean check into a statement. A `Bool` that
says `true` for an `&&`, and a `decide` that says `true`: what does each become?
-/
namespace SafeCompareCards

/-- info: Bool.and_eq_true (a b : Bool) : ((a && b) = true) = (a = true ∧ b = true) -/
#guard_msgs in
#check Bool.and_eq_true

/-- info: decide_eq_true_eq {p : Prop} [Decidable p] : (decide p = true) = p -/
#guard_msgs in
#check decide_eq_true_eq

end SafeCompareCards
