-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IoIsOpaque
A program prints with `IO.println`. A proof can unfold a definition to see what it does. How far
down can it unfold `IO.println`, and what is at the bottom?
-/
namespace IoIsOpaque

/--
info: def IO.println.{u_1} : {α : Type u_1} → [ToString α] → α → IO Unit :=
fun {α} [ToString α] s => IO.print ((toString s).push '\n')
-/
#guard_msgs in
#print IO.println

/--
info: def IO.print.{u_1} : {α : Type u_1} → [ToString α] → α → IO Unit :=
fun {α} [ToString α] s => do
  let out ← liftM IO.getStdout
  out.putStr (toString s)
-/
#guard_msgs in
#print IO.print

/-- info: opaque IO.getStdout : BaseIO IO.FS.Stream -/
#guard_msgs in
#print IO.getStdout

/--
info: def IO.RealWorld : Type :=
IO.RealWorld.nonemptyType.type
-/
#guard_msgs in
#print IO.RealWorld

end IoIsOpaque
