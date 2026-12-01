-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PairwiseCard
The `#check` card for `List.Pairwise`, the library definition behind this chapter's `Sorted`. Read
its type: what does it take, and what does it return?
-/
namespace PairwiseCard

/-- info: List.Pairwise.{u} {α : Type u} (R : α → α → Prop) : List α → Prop -/
#guard_msgs in
#check List.Pairwise

end PairwiseCard
