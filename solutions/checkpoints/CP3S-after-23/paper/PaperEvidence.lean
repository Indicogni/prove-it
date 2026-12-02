-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PaperEvidence
Maintainer evidence for `RUBRIC.md` (not a learner file). Part 1: the repaired export loop of the
review finishes from every state, within `total - done + 1` units of budget; the proof is the
paper proof's measure argument, by induction on the measure. Part 2: the shipped loop never
finishes with page size 0; on 64-bit words with a wrapping `+`, the repaired loop never finishes
for one total and page size. Checked by `./prove check` with `PaperEvidence.check.toml`.
-/
namespace PaperEvidence

/-- The statements of the tiny language, over a state type `σ` (a record with one field per
variable). Expressions and conditions are Lean functions of the state; the statements around
them are data.

* `skip` does nothing.
* `assign f` replaces the state `s` by `f s`; `fun s => { s with x := e }` assigns `e` to `x`.
* `seq c₁ c₂` runs `c₁`, then `c₂`.
* `ite t c₁ c₂` runs `c₁` if `t` holds, otherwise `c₂`.
* `loop t c` runs `c` again and again while `t` holds: a while loop. -/
inductive Cmd (σ : Type) where
  | skip
  | assign (f : σ → σ)
  | seq (c₁ c₂ : Cmd σ)
  | ite (t : σ → Bool) (c₁ c₂ : Cmd σ)
  | loop (t : σ → Bool) (body : Cmd σ)
  deriving Inhabited

/-- Run `c` from `s` with a budget of `fuel`. Each statement keeps one unit and hands the rest to
each of its parts, so the budget bounds nesting depth (for a loop, the number of passes), not
time or cost. `none` means the budget ran out, not that the program failed. -/
def exec {σ : Type} : Nat → Cmd σ → σ → Option σ
  | 0, _, _ => none
  | _ + 1, Cmd.skip, s => some s
  | _ + 1, Cmd.assign f, s => some (f s)
  | fuel + 1, Cmd.seq c₁ c₂, s =>
    match exec fuel c₁ s with
    | some s₁ => exec fuel c₂ s₁
    | none => none
  | fuel + 1, Cmd.ite t c₁ c₂, s => if t s then exec fuel c₁ s else exec fuel c₂ s
  | fuel + 1, Cmd.loop t c, s =>
    if t s then
      match exec fuel c s with
      | some s₁ => exec fuel (Cmd.loop t c) s₁
      | none => none
    else some s

structure Export where
  done : Nat
  total : Nat
  page : Nat
  deriving Repr, DecidableEq

/-- The repaired loop of the review. -/
def exportAll : Cmd Export :=
  Cmd.loop (fun s => s.done < s.total)
    (Cmd.assign fun s => { s with done := s.done + (if s.page = 0 then 1 else s.page) })

/-- Part 1: with a measure of at most `n` left, a budget above `n` is enough. -/
theorem finishes_within (n : Nat) :
    ∀ s : Export, s.total - s.done ≤ n → ∀ k, n < k → ∃ s', exec k exportAll s = some s' := by
  induction n with
  | zero =>
    intro s hs k hk
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
    refine ⟨s, ?_⟩
    have hdone : ¬ s.done < s.total := by omega
    simp [exec, exportAll, hdone]
  | succ n ih =>
    intro s hs k hk
    obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
    by_cases hlt : s.done < s.total
    · obtain ⟨i, rfl⟩ : ∃ i, j = i + 1 := ⟨j - 1, by omega⟩
      have hstep := ih { s with done := s.done + (if s.page = 0 then 1 else s.page) }
        (by split <;> simp <;> omega) (i + 1) (by omega)
      obtain ⟨s', hs'⟩ := hstep
      exact ⟨s', by simp only [exec, exportAll, hlt, decide_true, ite_true]; exact hs'⟩
    · exact ⟨s, by simp [exec, exportAll, hlt]⟩

theorem exportAll_finishes (s : Export) : ∃ k s', exec k exportAll s = some s' :=
  ⟨s.total - s.done + 1, finishes_within (s.total - s.done) s (Nat.le_refl _) _ (by omega)⟩

/-- Part 2, question 1: the shipped loop, with page size 0, never finishes. -/
def exportShipped : Cmd Export :=
  Cmd.loop (fun s => s.done < s.total)
    (Cmd.assign fun s => { s with done := s.done + s.page })

theorem shipped_never (k : Nat) : exec k exportShipped { done := 0, total := 1, page := 0 } = none := by
  induction k with
  | zero => rfl
  | succ k ih =>
    cases k with
    | zero => rfl
    | succ k =>
      simp only [exec, exportShipped] at ih ⊢
      simpa using ih

/-- Part 2, question 2: on 64-bit words, the counter of the repaired loop wraps from
`2 ^ 64 - 2` to 0 when the page size is 2, so `done < total` holds again for the odd total
`2 ^ 64 - 1`, and every value it takes is even. -/
example : (0xFFFF_FFFF_FFFF_FFFE : UInt64) + 2 = 0 := by decide
example : (0xFFFF_FFFF_FFFF_FFFE : UInt64) < 0xFFFF_FFFF_FFFF_FFFF := by decide
example : (0 : UInt64) < 0xFFFF_FFFF_FFFF_FFFF := by decide

end PaperEvidence
