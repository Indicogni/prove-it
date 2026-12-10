-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CoordSum.Hidden
open CoordSum

-- A downstream file of the library, written before the rename: it still says `coordSum__apply`.
-- It must compile, and Lean must tell its author which name replaces the old one.
-- @lesson 46-02
/--
warning: `CoordSum.coordSum__apply` has been deprecated: Use `CoordSum.coordSum_apply` instead
-/
#guard_msgs (substring := true) in
theorem downstream_old (v : Fin 3 → ℚ) : coordSum v = v 0 + v 1 + v 2 :=
  CoordSum.coordSum__apply v

-- Mathlib's declaration linters, on the whole file.
-- @lesson 46-02
#lint

end CoordSum.Hidden
