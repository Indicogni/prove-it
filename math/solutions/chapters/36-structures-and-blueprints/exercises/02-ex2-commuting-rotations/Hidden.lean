-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CommutingRotations.Hidden
open CommutingRotations

/-- Your `rot_mul_comm`, applied to two rotations the file does not name. -/
-- @lesson 36-02
theorem rot_mul_comm_check (a b : Rot) : a * b = b * a := by
  first
    | exact rot_mul_comm (a := a) (b := b)
    | exact rot_mul_comm a b

end CommutingRotations.Hidden
