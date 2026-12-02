-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IdIsPure
The hook's loop runs inside `Id.run do`. Which effects does `Id` allow: printing, reading a
file, changing memory? `#print` shows how the library defines `Id` and `Id.run`.
-/
namespace IdIsPure

/--
info: @[implicit_reducible] def Id.{u} : Type u → Type u :=
fun type => type
-/
#guard_msgs in
#print Id

/--
info: @[implicit_reducible] protected def Id.run.{u_1} : {α : Type u_1} → Id α → α :=
fun {α} x => x
-/
#guard_msgs in
#print Id.run

end IdIsPure
