-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ScaleTwoWays
Core 40-05-ex2m. A polynomial `a₀ + a₁·x + … + aₙ₋₁·xⁿ⁻¹` with natural-number coefficients is
stored as its list of coefficients, `a₀` first. Its value at `x = 1` is the sum of the
coefficients. Multiplying the polynomial by `c` multiplies every coefficient by `c`. You write
that operation in two designs, a vector with its length in its type and a plain list, and prove
the same facts about both. The file models no other operation on polynomials.
-/
namespace ScaleTwoWays

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The sum of the coefficients: the value of the polynomial at `x = 1`. -/
def Vec.sum {n : Nat} : Vec Nat n → Nat
  | nil => 0
  | cons a xs => a + xs.sum

/-- The sum of a plain list of coefficients. -/
def sumL : List Nat → Nat
  | [] => 0
  | a :: as => a + sumL as

/-- An earlier attempt, kept for comparison: it multiplies only the first coefficient by `c`. -/
def scaleHead (c : Nat) : List Nat → List Nat
  | [] => []
  | x :: rest => c * x :: rest

/-- Inside the type: every coefficient multiplied by `c`. The type already says that the number
of coefficients does not change. -/
-- >>> GAP s1 (core): multiply every coefficient of the vector by `c`.
def Vec.scale (c : Nat) {n : Nat} (xs : Vec Nat n) : Vec Nat n :=
  match xs with
  | Vec.nil => Vec.nil
  | Vec.cons a ys => Vec.cons (c * a) (ys.scale c)
-- <<< GAP s1

/-- Beside the type: every coefficient of a plain list multiplied by `c`. -/
-- >>> GAP s2 (core): multiply every coefficient of the list by `c`.
def scaleL (c : Nat) (xs : List Nat) : List Nat :=
  match xs with
  | [] => []
  | a :: as => c * a :: scaleL c as
-- <<< GAP s2

/-- Beside the type: keep only the first `k` coefficients, the polynomial truncated below degree
`k`. How many coefficients are left depends on `k` and on the list. -/
-- >>> GAP s3 (core): keep the first `k` coefficients of the list.
def truncL (k : Nat) (xs : List Nat) : List Nat :=
  match k, xs with
  | 0, _ => []
  | _ + 1, [] => []
  | j + 1, a :: as => a :: truncL j as
-- <<< GAP s3

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- `1 + 2·x`, multiplied by 3, in the vector design. -/
theorem scale_example :
    Vec.scale 3 (Vec.cons 1 (Vec.cons 2 Vec.nil)) = Vec.cons 3 (Vec.cons 6 Vec.nil) := by
  -- >>> GAP g1 (core): both sides compute to the same vector.
  rfl
  -- <<< GAP g1

/-- The same polynomial, multiplied by 3, in the list design. -/
theorem scaleL_example : scaleL 3 [1, 2] = [3, 6] := by
  -- >>> GAP g2 (core): both sides compute to the same list.
  rfl
  -- <<< GAP g2

/-- `4 + 5·x`, multiplied by 0. -/
theorem scaleL_zero_example : scaleL 0 [4, 5] = [0, 0] := by
  -- >>> GAP g3 (core): both sides compute to the same list.
  rfl
  -- <<< GAP g3

/-- `1 + 2·x + 3·x²`, multiplied by 2, in the list design. -/
theorem scaleL_three : scaleL 2 [1, 2, 3] = [2, 4, 6] := by
  -- >>> GAP g8 (core): both sides compute to the same list.
  rfl
  -- <<< GAP g8

/-- `4 + 5·x + 6·x²`, truncated below degree 2. -/
theorem truncL_example : truncL 2 [4, 5, 6] = [4, 5] := by
  -- >>> GAP g9 (core): both sides compute to the same list.
  rfl
  -- <<< GAP g9

/-- Truncating below a degree higher than the polynomial's keeps every coefficient. -/
theorem truncL_short : truncL 5 [7, 8] = [7, 8] := by
  -- >>> GAP g10 (core): both sides compute to the same list.
  rfl
  -- <<< GAP g10

/-- Inside: the value at 1 is multiplied by `c`. -/
theorem sum_scale (c : Nat) {n : Nat} (xs : Vec Nat n) : (xs.scale c).sum = c * xs.sum := by
  -- >>> GAP g4 (core): one case per constructor of `xs`.
  induction xs with
  | nil => rfl
  | cons a ys ih => simp [Vec.scale, Vec.sum, ih, Nat.mul_add]
  -- <<< GAP g4

/-- The statement that a scaling `sc` on lists scales the value at 1, the sum of the coefficients,
by the same factor. -/
-- >>> GAP s4 (statement): scaling by `c` multiplies the sum of the coefficients by `c`.
def ScalesSum (sc : Nat → List Nat → List Nat) : Prop :=
  ∀ (c : Nat) (xs : List Nat), sumL (sc c xs) = c * sumL xs
-- <<< GAP s4

/-- Beside: the same fact for a plain list. Compare the proof with `sum_scale`. -/
theorem sumL_scaleL : ScalesSum scaleL := by
  -- >>> GAP g5 (core): your statement, for your `scaleL`.
  intro c xs
  induction xs with
  | nil => rfl
  | cons a ys ih => simp [scaleL, sumL, ih, Nat.mul_add]
  -- <<< GAP g5

/-- Kill: scaling the first coefficient alone does not scale the sum. -/
theorem kills_scaleHead : ¬ ScalesSum scaleHead := by
  -- >>> GAP g12 (core): one factor and one short list are enough.
  intro h
  exact absurd (h 2 [1, 1]) (by decide)
  -- <<< GAP g12

/-- Beside, the number of coefficients is a theorem of its own. Inside, it is the type of
`Vec.scale`. -/
theorem length_scaleL (c : Nat) (xs : List Nat) : (scaleL c xs).length = xs.length := by
  -- >>> GAP g6 (core): one case per shape of `xs`.
  induction xs with
  | nil => rfl
  | cons a ys ih => simp [scaleL, ih]
  -- <<< GAP g6

/-- After multiplying by `c`, the value at 1 is a multiple of `c`. -/
theorem dvd_sum_scale (c : Nat) {n : Nat} (xs : Vec Nat n) : c ∣ (xs.scale c).sum := by
  -- >>> GAP g7 (core): turn the sum into `c * …` first.
  rw [sum_scale]
  exact Nat.dvd_mul_right c xs.sum
  -- <<< GAP g7

/-- The number of coefficients left after truncation: `k`, or all of them if there are fewer. In
the vector design this would have to be the length in the type. -/
theorem length_truncL (k : Nat) (xs : List Nat) : (truncL k xs).length = min k xs.length := by
  -- >>> GAP g11 (core): the length of a truncated list, for every `k`.
  induction xs generalizing k with
  | nil => cases k <;> rfl
  | cons a as ih =>
    cases k with
    | zero => simp [truncL]
    | succ j => simp [truncL, ih]
  -- <<< GAP g11

end ScaleTwoWays
