-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ArraySetModel
`Array.set` replaces one element of an array. What does the library's definition say it does, as
far as a proof is concerned? Does the definition mention memory at all? And `Array.modify`, which
applies a function to one element: what is it built from?
-/
namespace ArraySetModel

/--
info: def Array.set.{u_1} : {α : Type u_1} →
  (xs : Array α) → (i : Nat) → α → autoParam (i < xs.size) Array.set._auto_1 → Array α :=
fun {α} xs i v h => { toList := xs.toList.set i v }
-/
#guard_msgs (whitespace := lax) in
#print Array.set

/--
info: def Array.modify.{u} : {α : Type u} → Array α → Nat → (α → α) → Array α :=
fun {α} xs i f => (xs.modifyM i fun x => pure (f x)).run
-/
#guard_msgs in
#print Array.modify

/--
info: def Array.modifyM.{u, u_1} : {α : Type u} →
  {m : Type u → Type u_1} → [Monad m] → Array α → Nat → (α → m α) → m (Array α) :=
fun {α} {m} [Monad m] xs i f =>
  if h : i < xs.size then
    have v := xs[i];
    do
    let v ← f v
    pure (xs.set i v h)
  else pure xs
-/
#guard_msgs in
#print Array.modifyM

end ArraySetModel
