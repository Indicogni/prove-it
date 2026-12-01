-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DivisibilityChain
Lesson 03-04. Four one-step proofs about divisibility on `Nat`: a number divides itself, the
divisibility chain in two lenses (numbers, and batch sizes of an export job), and one
claim about two numbers. Before each step, ask which hypothesis or named fact justifies it.
Nothing here is about `Int`.
-/
namespace DivisibilityChain

/-- Six divides six. -/
theorem six_dvd_six : 6 ∣ 6 := by
  exact Nat.dvd_refl 6 -- @at d1 -- @safe

/-- If `a` divides `b` and `b` divides `c`, then `a` divides `c`. -/
theorem dvd_chain (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c := by
  exact Nat.dvd_trans hab hbc -- @at d2 -- @safe

/-- An export job splits `total` records into pages of `page` records, and each page into
batches of `batch` records. If the batch size divides the page size and the page size divides
the total, does the batch size divide the total? -/
theorem batch_chain (batch page total : Nat) (hb : batch ∣ page) (hp : page ∣ total) :
    batch ∣ total := by
  exact Nat.dvd_trans hb hp -- @at d3 -- @safe

/-- Three divides twelve: a claim about fixed values, with no variable in it. -/
theorem three_dvd_twelve : 3 ∣ 12 := by
  decide -- @at d4 -- @safe

end DivisibilityChain
