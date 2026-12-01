-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FixpointRule
Two functions that Lean accepts without a termination proof. `spin` is `partial`: suppose its
equation were a fact, as a hypothesis. What could you prove from it? `findFrom` is
`partial_fixpoint`: what did Lean build for it, which equation does it give, and which rule for
proving things about its answers? Does `rfl` compute it?
-/
namespace FixpointRule

/-- A function that never returns. Accepted, because it is `partial`. -/
partial def spin (n : Nat) : Nat := spin n + 1

/-- If the equation of `spin` were available, it would prove anything. -/
theorem no_spin_equation (h : ∀ n, spin n = spin n + 1) : False := by
  have h0 := h 0
  omega

/-- The first number from `n` on with the property `p`, or `none` if the search never ends. -/
def findFrom (p : Nat → Bool) (n : Nat) : Option Nat :=
  if p n then some n else findFrom p (n + 1)
partial_fixpoint

/-- Does `n * n` reach at least 10? -/
def bigSquare (n : Nat) : Bool := 10 ≤ n * n

/--
info: @[irreducible] def FixpointRule.findFrom : (Nat → Bool) → Nat → Option Nat :=
fun p => Lean.Order.fix (fun f n => if p n = true then some n else f (n + 1)) ⋯
-/
#guard_msgs (whitespace := lax) in
#print findFrom

/--
info: findFrom.eq_1 : ∀ (p : Nat → Bool) (n : Nat), findFrom p n = if p n = true then some n else findFrom p (n + 1)
-/
#guard_msgs (whitespace := lax) in
#check @findFrom.eq_1

/--
info: findFrom.partial_correctness : ∀ (p : Nat → Bool) (motive : Nat → Nat → Prop),
  (∀ (findFrom : Nat → Option Nat),
      (∀ (n r : Nat), findFrom n = some r → motive n r) →
        ∀ (n r : Nat), (if p n = true then some n else findFrom (n + 1)) = some r → motive n r) →
    ∀ (n r : Nat), findFrom p n = some r → motive n r
-/
#guard_msgs (whitespace := lax) in
#check @findFrom.partial_correctness

/--
error: Type mismatch
  rfl
has type
  ?m.8 = ?m.8
but is expected to have type
  findFrom bigSquare 2 = some 4
-/
#guard_msgs in
example : findFrom bigSquare 2 = some 4 := rfl

/-! With a test that is always false, the equation `findFrom.eq_1` says only that the answer from
`n` equals the answer from `n + 1`. A function that is `none` everywhere satisfies that, and so does
one that is `some 5` everywhere, and one that is `some 7` everywhere. -/

example : ∀ n : Nat,
    (fun _ : Nat => (none : Option Nat)) n =
      if (fun _ : Nat => false) n = true then some n else (fun _ : Nat => (none : Option Nat)) (n + 1) := by
  intro n
  rfl

example : ∀ n : Nat,
    (fun _ : Nat => some 5) n =
      if (fun _ : Nat => false) n = true then some n else (fun _ : Nat => some 5) (n + 1) := by
  intro n
  rfl

example : ∀ n : Nat,
    (fun _ : Nat => some 7) n =
      if (fun _ : Nat => false) n = true then some n else (fun _ : Nat => some 7) (n + 1) := by
  intro n
  rfl

end FixpointRule
