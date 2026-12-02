-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# HandshakeNeedsFintype
Lesson 34-04's error: a first attempt at stating "the degrees of a graph add up to an even
number". The statement names a graph on any type `V` and nothing else. Can Lean even read the
statement? The sidecar `HandshakeNeedsFintype.check.toml` records the outcome.
-/
namespace HandshakeNeedsFintype

theorem degree_sum_even {V : Type} (G : SimpleGraph V) [DecidableRel G.Adj] :
    Even (∑ v, G.degree v) := by
  sorry

end HandshakeNeedsFintype
