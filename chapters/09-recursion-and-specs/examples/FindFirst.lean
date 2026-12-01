-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FindFirst
`findFrom p n` looks at `n`, `n + 1`, `n + 2`, … for the first number with the property `p`, with
no budget at all. Marked `partial_fixpoint`, it returns an `Option Nat`. What does Lean give back
for it: an equation you can rewrite with, and a rule for proving things about every answer it
returns. What does `none` stand for here, and does anything below say the search stops?
-/
namespace FindFirst

/-- The first number from `n` on with the property `p`, or `none` if the search never ends. -/
def findFrom (p : Nat → Bool) (n : Nat) : Option Nat :=
  if p n then some n else findFrom p (n + 1)
partial_fixpoint

/-- Does `n * n` reach at least 10? -/
def bigSquare (n : Nat) : Bool := 10 ≤ n * n

#eval findFrom bigSquare 0 -- @at run0

/-- A closed fact, proved by reading the equation one call at a time. -/
theorem findFrom_bigSquare : findFrom bigSquare 2 = some 4 := by
  rw [findFrom] -- @at e1
  show findFrom bigSquare 3 = some 4 -- @at e2
  rw [findFrom]
  show findFrom bigSquare 4 = some 4
  rw [findFrom]
  rfl

/-- Soundness: whatever `findFrom` returns has the property. The rule Lean made for `findFrom`
asks for a step: what must you show about one unfolding of the body? -/
theorem findFrom_sound (p : Nat → Bool) (n m : Nat) (h : findFrom p n = some m) :
    p m = true := by
  apply findFrom.partial_correctness p (fun _ r => p r = true) _ n m h -- @at p1
  intro f ih k r hk -- @at p2
  split at hk -- @at p3
  · cases hk -- @at p4
    assumption -- @at p5
  · exact ih (k + 1) r hk -- @at p6

/-- A search that never finds anything: in the logic its value is `none`. -/
theorem findFrom_never (n : Nat) : findFrom (fun _ => false) n = none := by
  cases hr : findFrom (fun _ => false) n with -- @at n1
  | none => rfl
  | some r =>
    have hp := findFrom_sound (fun _ => false) n r hr -- @at n2
    cases hp -- @at n3

end FindFirst
