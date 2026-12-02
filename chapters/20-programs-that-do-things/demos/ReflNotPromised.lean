-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReflNotPromised
A list that starts with the id `t` contains `t`. With `deriving BEq`, can `simp` show it? What
is left when it stops, and which promise would close it? With `deriving DecidableEq`?
-/
namespace ReflNotPromised

/-- A transaction id whose `==` comes from `deriving BEq`. -/
structure TxId where
  n : Nat
  deriving BEq, Repr

/--
error: unsolved goals
t : TxId
ids : List TxId
⊢ (t == t) = true ∨ ids.contains t = true
-/
#guard_msgs in
example (t : TxId) (ids : List TxId) : (t :: ids).contains t = true := by
  simp

/-- The same id type, deriving `DecidableEq`. -/
structure LawfulTxId where
  n : Nat
  deriving DecidableEq, Repr

example (t : LawfulTxId) (ids : List LawfulTxId) : (t :: ids).contains t = true := by
  simp

end ReflNotPromised
