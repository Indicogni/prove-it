-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PermissionFlags
Core 23-03-ex2. A file service stores the permissions of one file as one byte, one bit per
permission: read `0b001`, write `0b010`, execute `0b100`, as Unix does. Granting a permission
sets its bit with bitwise or; checking one keeps only the bits of the flag with bitwise and, then
compares. You prove two properties every caller relies on, for every one of the 256 permission
bytes: after granting write, the check for write says yes; and granting write leaves execute as
it was. Nothing here models who may grant what.
-/
namespace PermissionFlags

/-- The read permission: bit 0. -/
def READ : UInt8 := 0b001

/-- The write permission: bit 1. -/
def WRITE : UInt8 := 0b010

/-- The execute permission: bit 2. -/
def EXEC : UInt8 := 0b100

/-- Grant the permissions whose bits are set in `flag`: bitwise or keeps every bit already set
in `perms` and adds the bits of `flag`. -/
def setFlag (perms flag : UInt8) : UInt8 := perms ||| flag

/-- Does `perms` hold every permission whose bit is set in `flag`? Bitwise and keeps only the
bits of `flag`; the byte must then equal `flag` itself. -/
def hasFlag (perms flag : UInt8) : Bool := perms &&& flag == flag

/-- Granting write and then checking write says yes, for every permission byte. -/
theorem hasFlag_setFlag_write :
    ∀ perms : UInt8, hasFlag (setFlag perms WRITE) WRITE = true := by
  -- >>> GAP g1 (core): prove the claim for all 256 permission bytes.
  sorry -- GAP
  -- <<< GAP g1

/-- Granting write leaves the execute check as it was, for every permission byte. -/
theorem setFlag_write_keeps_exec :
    ∀ perms : UInt8, hasFlag (setFlag perms WRITE) EXEC = hasFlag perms EXEC := by
  -- >>> GAP g2 (core): prove the claim for all 256 permission bytes.
  sorry -- GAP
  -- <<< GAP g2

end PermissionFlags
