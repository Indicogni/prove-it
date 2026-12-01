-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstOmegaLast
Lesson 10-04. The same two alternatives as `demos/FirstLastError.lean`, in the other order. Both
still fail on the hook's claim, and `first` still reports only the last one, which is now
`omega`. The sidecar expects omega's error.
-/
namespace FirstOmegaLast

theorem sub_add_one (x : Nat) : x - 1 + 1 = x := by
  first
  | decide
  | omega

end FirstOmegaLast
