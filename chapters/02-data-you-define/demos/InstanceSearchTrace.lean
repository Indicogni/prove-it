-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# InstanceSearchTrace
Lean's own record of how it looked for a way to print a list of sessions: once where `Session` has
no printer, once where it derives one. Which goal does the search open first, which smaller goal
does that lead to, and where does the first search stop?
Read-only: the trace option is shown in lesson 02-05's folds, never written by learners.
-/
namespace InstanceSearchTrace

/-- No `deriving` clause. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- The same fields, with a derived printer. -/
structure PrintableSession where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
  deriving Repr

/--
error: failed to synthesize
  Repr (List Session)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
---
trace: [Meta.synthInstance] ❌️ Repr (List Session)
  [Meta.synthInstance] ✅️ new goal Repr (List Session)
    [Meta.synthInstance.instances] #[@instReprList, @instReprListOfReprAtom]
  [Meta.synthInstance.apply] ✅️ apply @instReprListOfReprAtom to Repr (List Session)
    [Meta.synthInstance.tryResolve] ✅️ Repr (List Session) ≟ Repr (List Session)
    [Meta.synthInstance] ✅️ no instances for Repr Session
      [Meta.synthInstance.instances] #[]
  [Meta.synthInstance.apply] ✅️ apply @instReprList to Repr (List Session)
    [Meta.synthInstance.tryResolve] ✅️ Repr (List Session) ≟ Repr (List Session)
    [Meta.synthInstance] ✅️ no instances for Repr Session
      [Meta.synthInstance.instances] #[]
  [Meta.synthInstance] result <not-available>
-/
#guard_msgs in
set_option trace.Meta.synthInstance true in
#synth Repr (List Session)

/--
info: instReprList
---
trace: [Meta.synthInstance] ✅️ Repr (List PrintableSession)
  [Meta.synthInstance] ✅️ new goal Repr (List PrintableSession)
    [Meta.synthInstance.instances] #[@instReprList, @instReprListOfReprAtom]
  [Meta.synthInstance.apply] ✅️ apply @instReprListOfReprAtom to Repr (List PrintableSession)
    [Meta.synthInstance.tryResolve] ✅️ Repr (List PrintableSession) ≟ Repr (List PrintableSession)
    [Meta.synthInstance] ✅️ new goal Repr PrintableSession
      [Meta.synthInstance.instances] #[instReprPrintableSession]
  [Meta.synthInstance.apply] ✅️ apply instReprPrintableSession to Repr PrintableSession
    [Meta.synthInstance.tryResolve] ✅️ Repr PrintableSession ≟ Repr PrintableSession
    [Meta.synthInstance.answer] ✅️ Repr PrintableSession
  [Meta.synthInstance.resume] ✅️ propagating Repr
        PrintableSession to subgoal Repr PrintableSession of Repr (List PrintableSession)
    [Meta.synthInstance.resume] size: 1
    [Meta.synthInstance] ✅️ no instances for ReprAtom PrintableSession
      [Meta.synthInstance.instances] #[]
  [Meta.synthInstance.apply] ✅️ apply @instReprList to Repr (List PrintableSession)
    [Meta.synthInstance.tryResolve] ✅️ Repr (List PrintableSession) ≟ Repr (List PrintableSession)
  [Meta.synthInstance.resume] ✅️ propagating Repr
        PrintableSession to subgoal Repr PrintableSession of Repr (List PrintableSession)
    [Meta.synthInstance.resume] size: 1
    [Meta.synthInstance.answer] ✅️ Repr (List PrintableSession)
  [Meta.synthInstance] result instReprList
-/
#guard_msgs in
set_option trace.Meta.synthInstance true in
#synth Repr (List PrintableSession)

end InstanceSearchTrace
