-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SealedRemaining
Lesson 42-02: `remaining` is sealed with `@[irreducible]`, and the library states one lemma that
says what it means. Several proofs of one closed goal follow. Which ones still go through, and what
do the ones that pass have in common?
-/
namespace SealedRemaining

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit (0 once the limit is passed). -/
@[irreducible] def remaining (q : Quota) : Nat := q.limit - q.used

/-- The characterizing lemma: what `remaining` means, stated once by the library. -/
theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := by
  unfold remaining
  rfl

/--
error: Tactic `rfl` failed: The left-hand side
  { used := 2, limit := 5 }.remaining
is not definitionally equal to the right-hand side
  3

⊢ { used := 2, limit := 5 }.remaining = 3
-/
#guard_msgs in
example : (Quota.mk 2 5).remaining = 3 := by
  rfl

/--
error: Tactic `decide` failed to reduce
  @decide ({ used := 2, limit := 5 }.remaining = 3) (instDecidableEqNat { used := 2, limit := 5 }.remaining 3)
to `true` or `false`.

After unfolding the instances `instDecidableEqNat` and `Nat.decEq`, reduction got stuck at
  { used := 2, limit := 5 }.remaining.beq 3
-/
#guard_msgs in
example : (Quota.mk 2 5).remaining = 3 := by
  decide

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  limit ?q - used ?q
in the target expression
  { used := 2, limit := 5 }.remaining = 3

⊢ { used := 2, limit := 5 }.remaining = 3
-/
#guard_msgs in
example : (Quota.mk 2 5).remaining = 3 := by
  rw [← remaining_eq]

/-- Through the lemma. -/
example : (Quota.mk 2 5).remaining = 3 := by
  simp only [remaining_eq] -- @at s1

/-- By unfolding the definition by name: the seal does not stop this. -/
example : (Quota.mk 2 5).remaining = 3 := by
  unfold remaining
  rfl

/-- By naming the definition to `simp`: the seal does not stop this either. -/
example : (Quota.mk 2 5).remaining = 3 := by
  simp only [remaining]

/-- A general client fact, through the lemma. -/
theorem remaining_le_limit (q : Quota) : q.remaining ≤ q.limit := by
  rw [remaining_eq]
  omega

end Quota

end SealedRemaining
