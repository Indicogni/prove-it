-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AndPatternOnOr
A conjunction pattern used on a disjunction (lessons 05-02 and 05-02-st). `rcases` reads the
pattern `⟨hp, hq⟩` against the first constructor of `Or`, whose only field is a proof of `p`,
and then tries to split that proof as if it were a pair. The message names the hidden
hypothesis `h✝ : p`. Pinned with `#guard_msgs`; the sidecar expects the synthetic `sorry`
that Lean's error recovery leaves behind.
-/
namespace AndPatternOnOr

/--
error: Tactic `rcases` failed: `h✝ : p` is not an inductive datatype
-/
#guard_msgs in
theorem or_swap (p q : Prop) (h : p ∨ q) : q ∨ p := by
  obtain ⟨hp, hq⟩ := h
  exact Or.inl hq

end AndPatternOnOr
