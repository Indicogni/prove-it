-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OrLikeAnd
The hook's failing half: the last line of the conjunction swap, reused for a disjunction. Lean
refuses the anonymous constructor `⟨…⟩` because `q ∨ p` has two constructors, so there is no
single way to build it. The sidecar declares the message kind, and the message itself is
generated into `generated/out/`. Uses only constructs from 03-02 and 05-01.
-/
namespace OrLikeAnd

theorem or_swap (p q : Prop) : p ∨ q → q ∨ p := by
  intro h
  exact ⟨h.2, h.1⟩

end OrLikeAnd
