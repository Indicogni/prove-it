-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RunWithoutFuel
Lesson 22-01's error. The same five statements, run by a function with no budget. A loop runs
its own command again, so the command does not get smaller. Does Lean accept the definition?
-/
namespace RunWithoutFuel

/-- The statements of the tiny language, as in `TinyLang`. -/
inductive Cmd (σ : Type) where
  | skip
  | assign (f : σ → σ)
  | seq (c₁ c₂ : Cmd σ)
  | ite (t : σ → Bool) (c₁ c₂ : Cmd σ)
  | loop (t : σ → Bool) (body : Cmd σ)

/-- Run a command to the end, with no budget. -/
def run {σ : Type} : Cmd σ → σ → σ
  | Cmd.skip, s => s
  | Cmd.assign f, s => f s
  | Cmd.seq c₁ c₂, s => run c₂ (run c₁ s)
  | Cmd.ite t c₁ c₂, s => if t s then run c₁ s else run c₂ s
  | Cmd.loop t c, s => if t s then run (Cmd.loop t c) (run c s) else s

end RunWithoutFuel
