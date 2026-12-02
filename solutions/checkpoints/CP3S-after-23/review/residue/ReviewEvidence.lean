-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReviewEvidence
Maintainer evidence for `REVIEW-ANSWER.md` (not a learner file). The shipped loop never finishes
an export of one record with page size 0, for any budget; with a positive page size, every export
of the acceptance check finishes within a budget of 4; a loop that also requires `0 < page` stops
at once with nothing written; a loop that jumps to `total` changes the result for pages of 2; a
default step of 100 for page size 0 overshoots the locked postcondition.
Checked by `./prove check` with `ReviewEvidence.check.toml`.
-/
namespace ReviewEvidence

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

/-- The teammate's loop. -/
def exportShipped : Cmd Export :=
  Cmd.loop (fun s => s.done < s.total)
    (Cmd.assign fun s => { s with done := s.done + s.page })

theorem shipped_never (k : Nat) :
    exec k exportShipped { done := 0, total := 1, page := 0 } = none := by
  induction k with
  | zero => rfl
  | succ k ih =>
    cases k with
    | zero => rfl
    | succ k =>
      simp only [exec, exportShipped] at ih ⊢
      simpa using ih

example : ∀ total < 4, ∀ page < 3, 0 < page →
    (exec 4 exportShipped { done := 0, total, page }).isSome = true := by decide

/-- A wrong fix: stop when the page size is 0. -/
def exportStops : Cmd Export :=
  Cmd.loop (fun s => s.done < s.total && 0 < s.page)
    (Cmd.assign fun s => { s with done := s.done + s.page })

example : exec 5 exportStops { done := 0, total := 1, page := 0 } = some { done := 0, total := 1, page := 0 } := by
  decide
example : ¬ (1 ≤ 0) := by decide

/-- A wrong fix: jump to the end in one pass. -/
def exportJump : Cmd Export :=
  Cmd.loop (fun s => s.done < s.total)
    (Cmd.assign fun s => { s with done := s.total })

#guard exec 20 exportJump { done := 0, total := 5, page := 2 } == some { done := 5, total := 5, page := 2 }
#guard exec 20 exportShipped { done := 0, total := 5, page := 2 } == some { done := 6, total := 5, page := 2 }

/-- A repair with a default step of 100 for page size 0: it overshoots, so the locked
postcondition `done ≤ total + page` fails at `page = 0`. -/
def exportDefault100 : Cmd Export :=
  Cmd.loop (fun s => s.done < s.total)
    (Cmd.assign fun s => { s with done := s.done + (if s.page = 0 then 100 else s.page) })

#guard exec 20 exportDefault100 { done := 0, total := 3, page := 0 } == some { done := 100, total := 3, page := 0 }
example : ¬ (100 ≤ 3 + 0) := by decide

end ReviewEvidence
