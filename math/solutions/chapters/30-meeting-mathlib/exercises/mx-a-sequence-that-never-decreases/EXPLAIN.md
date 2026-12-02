<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 30-mx · Why the solution works

The goal starts with `∀ n`, so `intro n` names an arbitrary index, and the claim about it is
proved by induction on `n` (chapter 08). For `n = 0` the goal is `f 0 ≤ f 0`, which is
reflexivity of `≤`: Mathlib's `le_refl`, a name built from the convention of 30-02 (`le` for the
relation, `refl` for the property). In the step, the induction hypothesis `ih : f 0 ≤ f k` and the
hypothesis at `k`, `h k : f k ≤ f (k + 1)`, chain into `f 0 ≤ f (k + 1)` by transitivity,
`le_trans`, which takes the two inequalities in the order they chain. The hypothesis `h` is used
at every step, once per index, so the proof would fail without it: a sequence that drops at one
step, such as `1, 0, 0, …`, breaks the conclusion at `n = 1`. Nothing about real numbers is used
except that `≤` is reflexive and transitive, so the same proof works for any preorder. Mathlib
proves a stronger general fact, `monotone_nat_of_le_succ`: over any preorder, the same hypothesis
makes `f` monotone, so `m ≤ n` gives `f m ≤ f n` for every pair, not only from `0`. A one-line
answer that applies it to `h` and `Nat.zero_le n` also passes; the induction is the point of the
item.
