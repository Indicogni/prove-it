-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). 40-00-ex2 asks the learner to build `tick h` as a pair: a number and
-- its proof of range. Lean's own `+` on `Fin 12` computes the same hours, so no locked theorem
-- tells the two apart, and `names_used` is met by `h + ⟨1 % 12, Nat.mod_lt …⟩`. This check opens
-- `tick` and compares it, at reducible transparency, with the pair: `Fin.add` does not unfold
-- there, so a `tick` written with `Fin`'s `+` fails, while the pair passes in either order of the sum
-- and with any proof of range. `use_tick_ne` applies the learner's statement at every hour, so a
-- statement about some hours only, or a weaker one, fails here.
namespace ClockTick.Hidden
open ClockTick

/-- Hidden check: `tick h` is built as the pair of the next hour's number and its proof. -/
-- @lesson 40-00
theorem tick_builds_pair (h : Fin 12) :
    tick h = ⟨(h.val + 1) % 12, Nat.mod_lt _ (by decide)⟩ ∨
      tick h = ⟨(1 + h.val) % 12, Nat.mod_lt _ (by decide)⟩ := by
  first
  | (apply Or.inl; unfold tick; with_reducible rfl)
  | (apply Or.inr; unfold tick; with_reducible rfl)
  | (cases h; apply Or.inl; unfold tick; with_reducible rfl)
  | (cases h; apply Or.inr; unfold tick; with_reducible rfl)
  | fail "build `tick h` as a pair `⟨number, proof⟩`: the number `(h.val + 1) % 12` and its proof from `Nat.mod_lt`, not Lean's own `+` on `Fin 12`"

/-- Hidden check: the learner's `MovesEveryHour`, through `tick_ne`, at every hour. -/
-- @lesson 40-00
theorem use_tick_ne (h : Fin 12) : tick h ≠ h := by
  have H : MovesEveryHour tick := tick_ne
  unfold MovesEveryHour at H
  first
  | exact H h
  | exact fun e => H h e.symm
  | exact fun e => H h (congrArg Fin.val e)
  | exact fun e => H h (congrArg Fin.val e).symm
  | fail "your statement `MovesEveryHour` must say, for every hour `h`, that `f h` is not `h`"

end ClockTick.Hidden
