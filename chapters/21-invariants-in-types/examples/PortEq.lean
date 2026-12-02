-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PortEq
Lesson 21-02, the lab for commit a. Two ports of the edge service have the same number. Are they
the same port, and which first move proves it? `h` is about their numbers; the goal is about the
ports themselves. Nothing here models what listens on a port.
-/
namespace PortEq

/-- A TCP port: a natural number below 65536, stored together with a proof of that bound. -/
abbrev Port := {n : Nat // n < 65536}

/-- Two ports `p` and `q`, and a proof that their numbers are equal. The goal says the ports are
equal. Which first move uses `h`? -/
theorem port_eq (p q : Port) (h : p.val = q.val) : p = q := by
  ext -- @at e1
  exact h

end PortEq
