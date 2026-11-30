-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AndPatternOnOr
A conjunction pattern used on a disjunction (lessons 05-02 and 05-02-st). `rcases` reads the
pattern `⟨hp, hq⟩` against the first constructor of `Or`, whose only field is a proof of `p`,
and then tries to split that proof as if it were a pair. The message names the hidden
hypothesis `h✝ : p`. The sidecar declares the message kind, and the message itself is
generated into `generated/out/`.
-/
namespace AndPatternOnOr

theorem or_swap (p q : Prop) (h : p ∨ q) : q ∨ p := by
  obtain ⟨hp, hq⟩ := h
  exact Or.inl hq

end AndPatternOnOr
