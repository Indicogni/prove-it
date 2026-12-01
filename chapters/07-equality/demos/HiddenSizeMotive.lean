-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HiddenSizeMotive
A slot `s` at index 15 of a buffer with `size = 16` places. The hypothesis `hs : s.index = 15`
shows no `size` at all. Can `rw [h] at hs` rewrite it, and if not, where is the `size` it trips
over? The goal mentions `s.index` too: does `rw [h]` on the goal fare any better while `s.index`
is still there? A goal rewrite in the wrong direction is pinned as well.
-/
namespace HiddenSizeMotive

/-- A position in a buffer with `size` places: an index together with a proof that it is in range. -/
structure Slot (size : Nat) where
  index : Nat
  inRange : index < size

/--
error: Tactic `rewrite` failed: motive is not type correct:
  fun _a => s.index = 15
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
h : size = 16
s : Slot size
hs : s.index = 15
⊢ s.index + 1 = size
-/
#guard_msgs in
example (size : Nat) (h : size = 16) (s : Slot size) (hs : s.index = 15) :
    s.index + 1 = size := by
  rw [h] at hs
  sorry

/-! The goal holds `s.index` too, so `rw [h]` on the goal meets the same hidden `size` while
`s.index` is still in it. -/

/--
error: Tactic `rewrite` failed: motive is not type correct:
  fun _a => s.index + 1 = _a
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
h : size = 16
s : Slot size
hs : s.index = 15
⊢ s.index + 1 = size
-/
#guard_msgs in
example (size : Nat) (h : size = 16) (s : Slot size) (hs : s.index = 15) :
    s.index + 1 = size := by
  rw [h, hs]
  sorry

/-! The same trap on the goal: with `h : 32 = size`, `rw [← h]` replaces `size`, and the only
`size` in the goal is the hidden one inside `s.index`. -/

/--
error: Tactic `rewrite` failed: motive is not type correct:
  fun _a => s.index < 32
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
h : 32 = size
s : Slot size
⊢ s.index < 32
-/
#guard_msgs in
example (size : Nat) (h : 32 = size) (s : Slot size) : s.index < 32 := by
  rw [← h]
  exact s.inRange

end HiddenSizeMotive
