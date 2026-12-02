-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# Audit.Attr
Selftest item for `meta = "module"` (shaped like the `audit-tool` capstone): an attribute
registered with `initialize`, usable only from a module that imports this one.
-/
namespace Audit
open Lean

-- >>> GAP s1 (core): register a tag attribute `audited`.
-- GAP
-- <<< GAP s1

end Audit
