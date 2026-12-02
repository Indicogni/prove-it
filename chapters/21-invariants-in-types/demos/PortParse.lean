-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PortParse
Lesson 21-02. A TCP port is a number below 65536. `Port.parse?` is the only door from `Nat` into
`Port`: it checks the bound once and hands back the number with its proof. What do the calls
below print, and where did the proof go when a port is printed?
-/
namespace PortParse

/-- A TCP port: a natural number below 65536, together with a proof of that. -/
abbrev Port := {n : Nat // n < 65536}

/-- Check the bound once; on success, return the number together with the proof `h`. -/
def Port.parse? (n : Nat) : Option Port :=
  if h : n < 65536 then some ⟨n, h⟩ else none

/-- info: some 8080 -/
#guard_msgs in
#eval Port.parse? 8080

/-- info: none -/
#guard_msgs in
#eval Port.parse? 70000

/-- The well-known HTTPS port, built with its proof. -/
def https : Port := ⟨443, by decide⟩

/-- info: 443 -/
#guard_msgs in
#eval https

/-- info: 443 -/
#guard_msgs in
#eval https.val

/--
error: Tactic `decide` proved that the proposition
  70000 < 65536
is false
-/
#guard_msgs in
def tooBig : Port := ⟨70000, by decide⟩

end PortParse
