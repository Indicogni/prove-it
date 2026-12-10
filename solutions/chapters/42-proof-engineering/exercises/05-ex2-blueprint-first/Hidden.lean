-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The blueprint's two nodes must state what the README's table says,
-- up to linear arithmetic, with the arguments in the order (e q) and (es q). A vacuous node
-- satisfies names_used but not these checks.
namespace BlueprintFirst.Hidden
open BlueprintFirst

/-- The learner's `used_apply_le`: one event adds at most its cost to `used`. -/
-- @lesson 42-05
theorem used_apply_le_states (e : Event) (q : Quota) : (apply e q).used ≤ q.used + e.cost := by
  have h := BlueprintFirst.used_apply_le e q
  omega

/-- The learner's `used_replay_le`: a log adds at most its cost to `used`, from any quota. -/
-- @lesson 42-05
theorem used_replay_le_states (es : List Event) (q : Quota) :
    (replay es q).used ≤ q.used + cost es := by
  have h := BlueprintFirst.used_replay_le es q
  omega

end BlueprintFirst.Hidden
