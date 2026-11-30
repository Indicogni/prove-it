-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SharedHole
Lesson 04-03. The same backward step as `demos/ApplyLeavesMiddle.lean`, with one more fact in the
context: `had : a ∣ d`. After `apply Nat.dvd_trans`, the first goal is `a ∣ ?b`, and the second
goal mentions the same hole `?b`. The first bullet lets `assumption` choose a hypothesis. Which
one does it pick, and what does the second goal become?
-/
namespace SharedHole

theorem dvd_link_extra (a b c d : Nat) (hab : a ∣ b) (hbc : b ∣ c) (had : a ∣ d) : a ∣ c := by
  apply Nat.dvd_trans -- @at h1 -- @choice
  · assumption -- @at h2 -- @choice
  · exact hbc -- @at h3 -- @safe

end SharedHole
