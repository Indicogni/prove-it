-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstLastError
Lesson 10-04's error. `first | omega | decide` tries `omega`, and when it fails tries `decide`.
Both fail on the hook's claim. `first` reports only the failure of the last alternative, so the
message is about `decide`, and omega's more useful report is gone. The sidecar expects decide's
error.
-/
namespace FirstLastError

theorem sub_add_one (x : Nat) : x - 1 + 1 = x := by
  first
  | omega
  | decide

end FirstLastError
