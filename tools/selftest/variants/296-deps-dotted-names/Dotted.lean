-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Dotted
Selftest file for `./prove deps`: declarations in a structure's namespace keep their own lines and
arrows, and a `sorry` reached through an instance is named.
-/
namespace Dotted

structure Box where
  n : Nat

theorem Box.pos_lemma (b : Box) : 0 ≤ b.n := sorry

theorem Box.uses (b : Box) : 0 ≤ b.n := Box.pos_lemma b

theorem top (b : Box) : 0 ≤ b.n := Box.uses b

class Good (n : Nat) : Prop where
  ok : 0 < n

instance inst : Good 1 := ⟨sorry⟩

theorem via_instance {n : Nat} [h : Good n] : 0 < n := h.ok

theorem via_instance_used : 0 < 1 := via_instance

end Dotted
