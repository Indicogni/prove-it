-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SetHasNoCard
Lesson 34-01's error: the size of a three-element set, asked of a `Set` instead of a `Finset`.
What does Lean say, and where? The sidecar `SetHasNoCard.check.toml` records the outcome.
-/
namespace SetHasNoCard

#check ({1, 2, 3} : Set ℕ).card

end SetHasNoCard
