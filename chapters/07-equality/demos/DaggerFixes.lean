-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DaggerFixes
Ways out of the dagger of `DaggerSlot.lean`, and one more trap. Rewrite the goal instead of
the slot; or carry the slot's proof across the equation as a term with `▸`, with the equation
either way round. What term does Lean build from `▸`? The last attempt copies the slot's proof into a hypothesis and rewrites
that: why does Lean refuse to abstract `size` there?
-/
namespace DaggerFixes

/-- A position in a buffer with `size` places: an index together with a proof that it is in range. -/
structure Slot (size : Nat) where
  index : Nat
  inRange : index < size

/-- Rewrite the goal, right to left: `8` becomes `size`, and the slot's own proof fits. -/
example (size : Nat) (h : size = 8) (s : Slot size) : s.index < 8 := by
  rw [← h]
  exact s.inRange

/-- The same in one term: `h ▸ s.inRange` carries `s.index < size` across `size = 8`. -/
theorem via_subst (size : Nat) (h : size = 8) (s : Slot size) : s.index < 8 :=
  h ▸ s.inRange

/-! What Lean builds from `▸`, printed without notation. -/

/--
info: theorem DaggerFixes.via_subst : ∀ (size : Nat), Eq size 8 → ∀ (s : Slot size), LT.lt s.index 8 :=
fun size h s => Eq.rec s.inRange h
-/
#guard_msgs in
set_option pp.notation false in
#print via_subst

/-- The equation the other way round, `8 = size`: `▸` uses it all the same. -/
example (size : Nat) (h : 8 = size) (s : Slot size) : s.index < 8 :=
  h ▸ s.inRange

/-- The term inside a tactic proof, to see the state it starts from. -/
example (size : Nat) (h : size = 8) (s : Slot size) : s.index < 8 := by
  exact h ▸ s.inRange -- @at x1 -- @safe

/-! The trap: `size` also occurs, hidden, in the type of `s` inside `s.index`. -/

/--
error: Tactic `rewrite` failed: motive is not type correct:
  fun _a => s.index < _a
Error: Application type mismatch: The argument
  s
has type
  Slot size
but is expected to have type
  Slot _a
in the application
  s.index

Explanation: The rewrite tactic rewrites an expression 'e' using an equality 'a = b' by the following process. First, it looks for all 'a' in 'e'. Second, it tries to abstract these occurrences of 'a' to create a function 'm := fun _a => ...', called the *motive*, with the property that 'm a' is definitionally equal to 'e'. Third, we observe that 'congrArg' implies that 'm a = m b', which can be used with lemmas such as 'Eq.mpr' to change the goal. However, if 'e' depends on specific properties of 'a', then the motive 'm' might not typecheck.

Possible solutions: use rewrite's 'occs' configuration option to limit which occurrences are rewritten, or use 'simp' or 'conv' mode, which have strategies for certain kinds of dependencies (these tactics can handle proofs and 'Decidable' instances whose types depend on the rewritten term, and 'simp' can apply user-defined '@[congr]' theorems as well).

size : Nat
h : size = 8
s : Slot size
hs : s.index < size
⊢ s.index < 8
-/
#guard_msgs in
example (size : Nat) (h : size = 8) (s : Slot size) : s.index < 8 := by
  have hs := s.inRange
  rw [h] at hs
  exact hs

end DaggerFixes
