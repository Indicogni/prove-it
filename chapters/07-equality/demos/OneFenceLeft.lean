-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OneFenceLeft
Read-the-state item 07-04-st. A fee function takes two inputs, a base price and a fee, and
returns `base + (0 + fee)`. A teammate wants to show it is the plain sum `base + fee`. They named
the first input with `funext base`, then rewrote with `Nat.zero_add`, and Lean refused. The
message, captured by `#guard_msgs`, is the comment directly above the attempt. Which part of the
goal is still behind a binder after `funext base`?
-/
namespace OneFenceLeft

/--
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  0 + ?n
in the target expression
  (fun fee => base + (0 + fee)) = fun fee => base + fee

base : Nat
⊢ (fun fee => base + (0 + fee)) = fun fee => base + fee
-/
#guard_msgs in
example : (fun base : Nat => fun fee : Nat => base + (0 + fee)) = (fun base fee => base + fee) := by
  funext base
  rw [Nat.zero_add]

end OneFenceLeft
