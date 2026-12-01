-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TrivialPair
Lesson 03-02. `trivial` proves `True`. Does it also close a goal that is a pair of two
hypotheses you already hold? Check the file.
-/
namespace TrivialPair

theorem pair_by_trivial (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  trivial -- @at t1 -- @safe

end TrivialPair
