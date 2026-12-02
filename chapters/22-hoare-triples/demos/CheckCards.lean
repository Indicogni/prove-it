-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckCards
The `#check` card of every library constant chapter 22 introduces (AUTHORING §3.7 rule 6). Every
output is pinned with `#guard_msgs`, so lessons quote these blocks verbatim. Sections follow the
lesson that first shows each card.
-/
namespace CheckCards

/-! ## 22-02: a condition written as a `Prop` comes back out of `decide` -/

/-- info: decide_eq_true_eq {p : Prop} [Decidable p] : (decide p = true) = p -/
#guard_msgs in
#check decide_eq_true_eq

end CheckCards
