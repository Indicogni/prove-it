-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProtectedNames
Lesson 01-06: `open Nat` makes the names in the namespace `Nat` usable without the prefix. Does it
make all of them usable? Try `Nat.succ`, which adds one, and `Nat.add`.
-/
namespace ProtectedNames

/-- info: Nat.succ : Nat → Nat -/
#guard_msgs in
#check (Nat.succ)

/-- info: Nat.add : Nat → Nat → Nat -/
#guard_msgs in
#check (Nat.add)

/-- info: 5 -/
#guard_msgs in
open Nat in
#eval succ 4

/-- error: Unknown identifier `add` -/
#guard_msgs in
open Nat in
#eval add 2 3

namespace Wallet

/-- Add an amount to a balance. `protected` keeps this name from being used without `Wallet.`. -/
protected def add (balance amount : Nat) : Nat := balance + amount

end Wallet

/-- error: Unknown identifier `add` -/
#guard_msgs in
open Wallet in
#eval add 10 5

/-- info: 15 -/
#guard_msgs in
open Wallet in
#eval Wallet.add 10 5

end ProtectedNames
