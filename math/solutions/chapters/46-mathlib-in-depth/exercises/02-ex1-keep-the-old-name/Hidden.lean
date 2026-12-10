-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace KeepTheOldName.Hidden

-- A downstream file written before the rename: it must still compile, with the deprecation
-- warning that names the new definition (and the old name must still be the parity check).
-- @lesson 46-02
/--
warning: `KeepTheOldName.parity` has been deprecated: Use `KeepTheOldName.parityCheck` instead
-/
#guard_msgs (substring := true) in
theorem downstream_parity_apply (v : Fin 4 → ZMod 2) : parity v = v 0 + v 1 + v 2 + v 3 :=
  rfl

-- The old name still computes the parity check: `1100` passes and `1110` fails.
-- @lesson 46-02
#guard parity ![1, 1, 0, 0] = 0
#guard parity ![1, 1, 1, 0] = 1

end KeepTheOldName.Hidden

-- Mathlib's declaration linters, default set, on the whole file.
-- @lesson 46-02
#lint
