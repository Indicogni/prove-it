-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# InstanceSearchCost
Lesson 42-01: work that no tactic line shows. `checked n` asks instance search for `Counted n`,
Gauss's formula at `n`, and the search builds it one step at a time from `Counted 0`. Which
counter in the diagnostics grows with `n`, what happens at a larger `n` under a small search
budget, and what does a local instance change?
-/
namespace InstanceSearchCost

/-- The `n`-th triangular number, `0 + 1 + ⋯ + n`. -/
def tri : Nat → Nat
  | 0 => 0
  | n + 1 => tri n + (n + 1)

/-- `Counted n`: Gauss's formula, doubled, holds at `n`. A class, so instance search builds it. -/
class Counted (n : Nat) : Prop where
  two_mul : 2 * tri n = n * (n + 1)

/-- One step: from the formula at `n` to the formula at `n + 1`. -/
theorem Counted.step (n : Nat) (h : Counted n) : Counted (n + 1) := by
  have ih := h.two_mul
  constructor
  simp only [tri, Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at *
  omega

instance : Counted 0 := ⟨rfl⟩

instance (n : Nat) [h : Counted n] : Counted (n + 1) := Counted.step n h

/-- A check that asks instance search for `Counted n` every time it is used. -/
def checked (n : Nat) [Counted n] : Nat := n

/--
trace: [diag] Diagnostics
  [type_class] used instances (max: 40, num: 1):
    [type_class] instCountedHAddNatOfNat ↦ 40
  [kernel] unfolded declarations (max: 82, num: 4):
    [kernel] OfNat.ofNat ↦ 82
    [kernel] instOfNatNat ↦ 41
    [kernel] Add.add ↦ 40
    [kernel] HAdd.hAdd ↦ 40
  use `set_option diagnostics.threshold <num>` to control threshold for reporting counters
-/
#guard_msgs in
set_option diagnostics true in
example : checked 40 = 40 := rfl

/--
error: failed to synthesize
  Counted 400
(deterministic) timeout at `typeclass`, maximum number of heartbeats (50) has been reached

Note: Use `set_option synthInstance.maxHeartbeats <num>` to set the limit.

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
set_option synthInstance.maxHeartbeats 50 in
example : checked 400 = 400 := rfl

/-- One lemma for every `n`, proved once by induction: each case uses the one before. -/
theorem counted_all (n : Nat) : Counted n := by
  induction n with
  | zero => exact ⟨rfl⟩
  | succ k ih => exact Counted.step k ih

section
/-- The fix: a local instance that answers every `Counted n` in one step, from the lemma. -/
local instance (n : Nat) : Counted n := counted_all n

-- The same check, the same small search budget, and no counter reaches the threshold.
#guard_msgs in
set_option diagnostics true in
set_option synthInstance.maxHeartbeats 50 in
example : checked 400 = 400 := rfl
end

end InstanceSearchCost
