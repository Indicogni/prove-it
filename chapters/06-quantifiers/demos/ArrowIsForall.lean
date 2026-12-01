-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ArrowIsForall
A `∀` whose bound name the body never mentions (the leading `_` in `_h` says so). What does Lean
print for it? Then: are `∀ (_ : p), q` and `p → q` two statements or one?
-/
namespace ArrowIsForall

/-- info: 1 = 1 → 2 = 2 : Prop -/
#guard_msgs in
#check ∀ (_h : 1 = 1), 2 = 2

/-- The two spellings, compared by `rfl`: does Lean accept them as one statement? -/
theorem arrow_is_forall (p q : Prop) : (∀ (_ : p), q) = (p → q) := rfl

end ArrowIsForall
