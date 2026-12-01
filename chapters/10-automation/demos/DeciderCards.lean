-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeciderCards
The `#check` cards lesson 10-02 shows, pinned with `#guard_msgs`: the classes that say "equality
on this type can be decided" and "this predicate can be decided at every input", and the
instance that decides equality of natural numbers.
-/
namespace DeciderCards

/-- info: DecidableEq.{u} (α : Sort u) : Sort (max 1 u) -/
#guard_msgs in
#check DecidableEq

/-- info: DecidablePred.{u} {α : Sort u} (r : α → Prop) : Sort (max 1 u) -/
#guard_msgs in
#check DecidablePred

/-- info: Nat.decEq (n m : Nat) : Decidable (n = m) -/
#guard_msgs in
#check Nat.decEq

end DeciderCards
