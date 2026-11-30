-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-! Selftest: an example that gives a gate law away, and a marked exception. -/
namespace Leak

theorem split_neither (b a : Prop) (h : ¬(a ∨ b)) : ¬a ∧ ¬b :=
  ⟨fun ha => h (Or.inl ha), fun hb => h (Or.inr hb)⟩

-- @gate-leak-ok reason=the selftest shows the exception
theorem allowed_copy (p q : Prop) (h : ¬(p ∨ q)) : ¬p ∧ ¬q :=
  ⟨fun hp => h (Or.inl hp), fun hq => h (Or.inr hq)⟩

end Leak
