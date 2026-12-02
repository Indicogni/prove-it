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
-- GAP
-- <<< GAP s2

end Audit
