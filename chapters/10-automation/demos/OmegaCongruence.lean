-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OmegaCongruence
Lesson 10-03. The congruence goal of `GrindCongruence.lean`, given to `omega` alone. The
sidecar expects omega's failure: its `where` lines show `f a` as an atom of its own, unrelated
to `f b`.
-/
namespace OmegaCongruence

theorem f_eq (f : Nat → Nat) (a b c : Nat) (h1 : a = b) (h2 : f b = c) : f a = c := by
  omega

end OmegaCongruence
