-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# Audit.Attr
Audit-tool capstone, part `tool`: the attribute `@[audited]`. A team marks a theorem `@[audited]`
once someone has reviewed it; from then on, `#audit` reports that theorem as an error, not as
information, if any check flags it, so a build that runs `#audit` stops on it.

An attribute registered with `initialize` exists only in files that import the file that registers
it: Lean runs the `initialize` line when it loads this module for another file, never while it
reads this file. That is why the attribute has a file of its own, and why `Audit/Command.lean`
starts with `import Audit.Attr`.
-/
namespace Audit
open Lean

/-- The message `@[audited]` gives when someone puts it on a declaration that is not a theorem. -/
def misplaced (n : Name) : MessageData :=
  m!"`@[audited]` marks theorems only, and `{n}` is not a theorem"

/- First `refuseNonTheorem n`, which succeeds when `n` is a theorem and fails with the message
`misplaced n` otherwise. Then register the tag attribute `audited` as `auditedAttr`, with the
description "reviewed by a person: `#audit` reports this theorem as an error if a check flags it"
and `refuseNonTheorem` as its validation. -/
-- >>> GAP s1 (capstone): `refuseNonTheorem`, then `@[audited]` registered as `auditedAttr`
def refuseNonTheorem (n : Name) : AttrM Unit :=
  do
    let info ← getConstInfo n
    if !info.isTheorem then throwError (misplaced n)

initialize auditedAttr : TagAttribute ←
  registerTagAttribute `audited
    "reviewed by a person: `#audit` reports this theorem as an error if a check flags it"
    (validate := refuseNonTheorem)
-- <<< GAP s1

end Audit
