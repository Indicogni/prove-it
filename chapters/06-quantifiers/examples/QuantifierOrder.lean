-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuantifierOrder
Lesson 06-05's worked file. The chapter's two opening statements, settled side by side:
`A_holds` proves "for every `n` there is an `m` above it"; `B_fails` refutes "there is one `m`
above every `n`". Watch where each proof first mentions `n` and where it first mentions `m`.
Then two statements that test a rule of thumb about the order.
-/
namespace QuantifierOrder

/-- Statement A: for every number `n`, some number `m` is above it. Which value can `m` take,
and which names exist at the moment you have to say it? -/
theorem A_holds : ∀ n : Nat, ∃ m : Nat, m > n := by
  intro n -- @at s1 -- @safe
  refine ⟨n + 1, ?_⟩ -- @at s2 -- @choice
  exact Nat.lt_add_one n -- @at s3 -- @safe

/-- Statement B, refuted: no single number `m` is above every number `n`. Once the box is open,
which `n` would you test the promised `m` on? -/
theorem B_fails : ¬ ∃ m : Nat, ∀ n : Nat, m > n := by
  rintro ⟨m, hm⟩ -- @at s4 -- @safe
  have hmm := hm m -- @at s5 -- @safe
  exact Nat.lt_irrefl m hmm -- @at s6 -- @safe

/-- `∃` first, then `∀`. Is there one `m` that works for every `n`? -/
theorem zero_times_all : ∃ m : Nat, ∀ n : Nat, n * m = 0 := ⟨0, fun _ => by rfl⟩

/-- Statement A with the numbers stopping at 4: every quantifier is bounded by `< 5`. -/
theorem A_below_five_fails : ¬ ∀ n : Nat, n < 5 → ∃ m : Nat, m < 5 ∧ m > n := by
  decide -- @at s7 -- @safe

end QuantifierOrder
