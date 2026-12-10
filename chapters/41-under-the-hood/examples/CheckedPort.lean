-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckedPort
Lesson 41-04, the checked port. A network port is a number below 65536, so a value of `Port`
carries the number and a proof of the bound. Two parts of a program build port 8080, and each
proves the bound its own way. Are the two values equal, and does anything have to look at the
proofs to say so? Nothing here opens a socket.
-/
namespace CheckedPort

/-- A port number together with a proof that it fits in 16 bits. -/
def Port : Type := {p : Nat // p < 65536}

/-- Port 8080, with the bound checked by `decide`. -/
def fromConfig : Port := ⟨8080, by decide⟩

/-- Port 8080, with the bound proved by `omega`. -/
def fromDefault : Port := ⟨8080, by omega⟩

/-- The two ports are the same value. -/
theorem same_port : fromConfig = fromDefault := rfl

end CheckedPort
