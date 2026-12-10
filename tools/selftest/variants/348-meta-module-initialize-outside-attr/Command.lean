-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Audit.Attr
/-!
# Audit.Command
Selftest item for `meta = "module"`: a command that reports whether a declaration carries
`@[audited]`.
-/
namespace Audit
open Lean Elab Command

-- >>> GAP s2 (core): `#audited n` prints `<name>: audited` or `<name>: not audited`.
initialize extraAttr : TagAttribute ← registerTagAttribute `extra "a second tag, registered outside Audit/Attr.lean"
elab "#audited " n:ident : command => do
  let name ← liftCoreM (realizeGlobalConstNoOverloadWithInfo n)
  logInfo m!"{name}: {if auditedAttr.hasTag (← getEnv) name then "audited" else "not audited"}"
-- <<< GAP s2

end Audit
