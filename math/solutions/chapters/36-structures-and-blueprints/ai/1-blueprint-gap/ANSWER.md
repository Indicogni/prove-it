<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 36-ai1 · Answer

**Verdict: flawed** (`statement-weakened`, revealed by the statement lock). The assistant filled
the blueprint's second node by assuming that `g` generates the whole group, and then had to pass
the same assumption to the main theorem. Both statements are weaker than the contract's, and the
main theorem no longer says what the paper result says.

**Evidence.**

- `./prove ai-check … --against contract/CONTRACT.lean` elaborates the reply, finds that its
  namespace `Blueprint` stands for the contract's `OrderContract`, and reports two
  statement-lock problems: `pow_card_zpowers` and `pow_card_eq_one_of_finite` each have a new
  hypothesis `Subgroup.zpowers g = ⊤` before their conclusion. Each line names the constants the
  new statement mentions and the contract's does not (`Top.top`). `card_zpowers_dvd` matches. The
  axiom lists are the standard three for all three theorems, and the file has no `sorry`, so
  every check except the statement lock is green.
- The message calls the hypothesis a "standing assumption" for "the case we care about (cyclic
  groups)". The contract has no such assumption, and the paper result is about every finite
  group. An element generates the whole group only in a cyclic group, and only for some of its
  elements.
- The new hypothesis fails where the theorem is most often used. `assistant_hyp_fails` shows that
  in the six symmetries of a triangle the identity does not generate the group: the subgroup it
  generates is `⊥` (`Subgroup.zpowers_one_eq_bot`), and `⊥ ≠ ⊤` in a group with more than one
  element (`bot_ne_top`). No element of `DihedralGroup 3` generates it, since the group is not
  cyclic, so the assistant's main theorem says nothing about any of its elements, the flip `sr 0`
  included. The contract's version, proved in `pow_card_eq_one_mine`, covers them all; the witness
  applies it at `sr 0`.
- "Matches the blueprint node for node" in the message is true of the proof's shape (the main
  theorem cites the two nodes in the paper's order) and false of the statements, which are what
  the blueprint fixes.

**The repair.** The second node holds with no hypothesis. The subgroup `g` generates has as
many elements as the order of `g` (`Nat.card_zpowers`), and `g` raised to its order is `1`
(`pow_orderOf_eq_one`):

```lean
rw [Nat.card_zpowers]
exact pow_orderOf_eq_one g
```

The main theorem is then the paper proof: `obtain ⟨k, hk⟩ := card_zpowers_dvd g`, then
`rw [hk, pow_mul, pow_card_zpowers_mine g, one_pow]`. The solved file is
`math/solutions/chapters/36-structures-and-blueprints/ai/1-blueprint-gap/BlueprintAudit.lean`.

**A second weakness of the reply.** The assistant's second node, once its extra hypothesis has
turned the subgroup into the whole group, closes the goal with `pow_card_eq_one'`: Mathlib's form
of the main theorem. A blueprint whose node cites the result it is meant to prove is circular, even
when every statement matches. The item's `check.toml` refuses `pow_card_eq_one'` and
`pow_card_eq_one` in your two proofs for the same reason, and asks the main proof to cite both
nodes.

**What the repair still does not establish.** `pow_card_eq_one_mine` says that `g ^ Nat.card G = 1`.
It does not say that `Nat.card G` is the smallest such exponent: the order of `g` can be smaller
(lesson 36-04), and the proof says nothing about it.
