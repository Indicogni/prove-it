-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaTerritory
Where `omega` closes a goal and where it gives up. Each goal it closes compiles. Each refusal is
pinned with `#guard_msgs`: read what `omega` lists under `where`, the pieces it treats as unknown
numbers. `omega` is a black box in this course until lesson 10-02.
-/
namespace OmegaTerritory

/-! ## Inside the territory: `+`, `-`, comparisons, and `*`, `/`, `%` by fixed numbers -/

example (a b : Nat) : 3 * (a + b) = 3 * a + 3 * b := by omega

example (n : Nat) : n / 2 + n / 2 ≤ n := by omega

example (n : Nat) : n % 2 = 0 ∨ n % 2 = 1 := by omega

example (x : Nat) (h : 0 < x) : x - 1 + 1 = x := by omega

/-- A product of variables is fine as long as it is only added and compared: it becomes one atom. -/
example (x y : Nat) (h : x * y > 5) : x * y + 1 > 6 := by omega

/-- After the products are spread out by rewriting, what is left is linear in three atoms. -/
example (a b : Nat) : (a * a + a * b) + (a * b + b * b) = a * a + 2 * (a * b) + b * b := by omega

/-! ## Outside: products of variables that must be multiplied out -/

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  f ≥ 0
  e ≥ 0
  d ≥ 0
  c ≥ 0
  c + 2*d + e - f ≥ 1
where
 c := ↑a * ↑a
 d := ↑a * ↑b
 e := ↑b * ↑b
 f := ↑(a + b) * ↑(a + b)
-/
#guard_msgs in
example (a b : Nat) : (a + b) * (a + b) = a * a + 2 * (a * b) + b * b := by
  omega

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  d ≥ 0
  c ≥ 0
  b ≥ 0
  b + c - d ≥ 1
  a ≥ 0
where
 a := ↑base
 b := ↑i * ↑size
 c := ↑size
 d := ↑(i + 1) * ↑size
-/
#guard_msgs in
example (base i size : Nat) : base + (i + 1) * size = base + i * size + size := by
  omega

/-! ## Truncated subtraction: false at `x = 0`, and `omega` says little -/

/--
error: omega could not prove the goal:
No usable constraints found. You may need to unfold definitions so `omega` can see linear arithmetic facts about `Nat` and `Int`, which may also involve multiplication, division, and modular remainder by constants.
-/
#guard_msgs in
example (x : Nat) : x - 1 + 1 = x := by
  omega

/-! ## "There exists": `omega` does not look for a witness -/

/--
error: omega could not prove the goal:
No usable constraints found. You may need to unfold definitions so `omega` can see linear arithmetic facts about `Nat` and `Int`, which may also involve multiplication, division, and modular remainder by constants.
-/
#guard_msgs in
example : ∃ x : Nat, x = 3 := by
  omega

/-! Name the witness first with `exists`; what is left is a linear fact, and `omega` proves it. -/

example (n : Nat) (h : 2 ≤ n) : ∃ x : Nat, x + 2 = n := by
  exists n - 2
  omega

end OmegaTerritory
