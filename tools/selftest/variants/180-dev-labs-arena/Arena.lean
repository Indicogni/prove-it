-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Selftest source for a Mutation Arena model: one implementation, four candidate statements. -/
namespace Arena

def capAt10 (n : Nat) : Nat := Nat.min n 10

def inputs : List Nat := List.range 16

/-- Only the upper bound. -/
def bounded (f : Nat → Nat) : Prop := ∀ n : Nat, f n ≤ 10

/-- Only the small inputs. -/
def keepsSmall (f : Nat → Nat) : Prop := ∀ n : Nat, n ≤ 10 → f n = n

/-- Both halves. -/
def capSpec (f : Nat → Nat) : Prop := ∀ n : Nat, f n ≤ 10 ∧ (n ≤ 10 → f n = n)

/-- Says nothing. -/
def anything (_f : Nat → Nat) : Prop := ∀ _n : Nat, True

end Arena
