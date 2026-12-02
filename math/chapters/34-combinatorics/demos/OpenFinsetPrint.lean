-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# OpenFinsetPrint
The same term, printed twice: once as this course writes its files, once after `open Finset`, as
most Mathlib files and search results do. Is the second one a different function?
-/
namespace OpenFinsetPrint

/-- info: (Finset.range 3).card : ℕ -/
#guard_msgs in
#check (Finset.range 3).card

/-- info: #(range 3) : ℕ -/
#guard_msgs in
open Finset in
#check (Finset.range 3).card

end OpenFinsetPrint
