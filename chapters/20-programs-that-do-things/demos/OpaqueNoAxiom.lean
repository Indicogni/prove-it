-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OpaqueNoAxiom
`IO.getStdout` is opaque: Lean's logic knows its type and nothing else. Is an opaque constant an
axiom? What does `#print axioms` say about it? Can you declare an opaque constant of any type, even
one with no values? And what is `IO` itself made of, down to `IO.RealWorld`?
-/
namespace OpaqueNoAxiom

/-- info: opaque IO.getStdout : BaseIO IO.FS.Stream -/
#guard_msgs in
#print IO.getStdout

/-- info: 'IO.getStdout' does not depend on any axioms -/
#guard_msgs in
#print axioms IO.getStdout

/--
error: failed to synthesize 'Inhabited' or 'Nonempty' instance for
  Empty

If this type is defined using the 'structure' or 'inductive' command, you can try adding a 'deriving Nonempty' clause to it.
-/
#guard_msgs in
opaque noValue : Empty

/--
info: @[reducible] def IO : Type → Type :=
EIO IO.Error
-/
#guard_msgs in
#print IO

/--
info: def EIO : Type → Type → Type :=
fun ε α => EST ε IO.RealWorld α
-/
#guard_msgs in
#print EIO

/--
info: def IO.RealWorld : Type :=
IO.RealWorld.nonemptyType.type
-/
#guard_msgs in
#print IO.RealWorld

/-- info: opaque IO.RealWorld.nonemptyType : NonemptyType -/
#guard_msgs in
#print IO.RealWorld.nonemptyType

end OpaqueNoAxiom
