-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Implies.Hidden

-- @lesson 43-02
/-- A chain groups to the right: `a ==> (b ==> c)`. -/
theorem chain_right : ∀ a b c : Bool, (a ==> b ==> c) = implies a (implies b c) := by
  decide

-- @lesson 43-02
/-- `&&` takes its arguments before `==>` does. -/
theorem looser_than_and : ∀ a b c : Bool, (a && b ==> c) = implies (a && b) c := by
  decide

-- @lesson 43-02
/-- `||` takes its arguments before `==>` does. -/
theorem looser_than_or : ∀ a b c : Bool, (a || b ==> c) = implies (a || b) c := by
  decide

-- @lesson 43-02
/-- The curry law written with the operator, as a property test would write it. -/
theorem curry_with_operator : ∀ a b c : Bool, (a ==> b ==> c) = (a && b ==> c) := by
  decide

end Implies.Hidden
