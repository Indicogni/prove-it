-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PairOrder
Lesson 03-02. Both proofs are in the context, and the angle brackets build a pair. Does the
order of the two proofs inside the brackets matter? Check the file and read the message.
-/
namespace PairOrder

theorem both (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  exact ⟨hq, hp⟩ -- @at o1 -- @safe

end PairOrder
