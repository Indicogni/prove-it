-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PortCheck
Lesson 21-02, the lab. The edge service reads its listening port from its config once, at start-up,
through `Port.parse?`. If `Port.parse? n` hands back a port `p`, which number does `p` carry? The
proof unfolds the parser and splits its check. Watch which variable `subst` removes. Nothing here
models how the config text was read, or the socket that listens on the port.
-/
namespace PortCheck

/-- A TCP port: a natural number below 65536, stored together with a proof of that bound. It models
the number only, not what listens on it. -/
abbrev Port := {n : Nat // n < 65536}

/-- The smart constructor for `Port`: check the bound once; when it holds, return the number with
the proof `h` of the check, otherwise `none`. -/
def Port.parse? (n : Nat) : Option Port :=
  if h : n < 65536 then some ⟨n, h⟩ else none

/-- If parsing `n` gave the port `p`, then `p` carries the number `n`. After `split at hp`, what does
each case know? After `subst hp`, which variable is gone? -/
theorem parse_val (n : Nat) (p : Port) (hp : Port.parse? n = some p) : p.val = n := by
  unfold Port.parse? at hp -- @at p1
  split at hp -- @at p2
  · simp at hp -- @at p3
    subst hp -- @at p4
    rfl -- @at p5
  · contradiction -- @at p6

end PortCheck
