-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ForallIsDependentArrow
A function type whose argument has a name, `(n : Nat) → …`. What does `#check` print for it when
the result is a number, and what does it print when the result is a statement about `n`? Last, a
library lemma with arguments in braces: what does `@` show about them?
-/
namespace ForallIsDependentArrow

/-- info: Nat → Nat : Type -/
#guard_msgs in
#check (n : Nat) → Nat

/-- info: ∀ (n : Nat), n < n + 1 : Prop -/
#guard_msgs in
#check (n : Nat) → n < n + 1

/-- info: @Nat.le_trans : ∀ {n m k : Nat}, n ≤ m → m ≤ k → n ≤ k -/
#guard_msgs in
#check @Nat.le_trans

end ForallIsDependentArrow
