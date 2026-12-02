<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-34 Gate 34 Part 4: the odd-degree law is stated with the handshake identity as a hypothesis

Status: open, **needs an owner ruling**. Recorded 2026-12-02 by the chapter 34 fixer (round 1). Not blocking the definition of done item by item (the gate and the twin pass with their references, and every mutant is refused), but Gate 34 does not assess lesson 34-04 until it is settled.

## Evidence

- `CURRICULUM.md`, Gate 34: the fourth law is unconditional, "the number of odd-degree vertices is even".
- `math/chapters/34-combinatorics/gate/CountingGate.lean`, `odd_degree_even`, takes `(hs : ∑ v, G.degree v = 2 * m)` as a hypothesis; the twin's `all_odd_even_card` does the same. With `hs` given, Part 4 is a parity fact about any finite sum of natural numbers whose total is even: the double count of lesson 34-04 is never done by the learner, so no gate part assesses 34-04.
- The cause is real. The gate forbids by absence (`check.toml` `imports`, `forbid_constants`, AUTHORING §7.8): `SimpleGraph.sum_degrees_eq_twice_card_edges` lives in `Mathlib.Combinatorics.SimpleGraph.DegreeSum`, the same module as `SimpleGraph.even_card_odd_degree_vertices`, which is the whole law. Importing the module to get the first lemma brings the second, and the absence check refuses the item ("the forbidden constant … is present under this item's imports").
- The statement was weakened by the gate builder without an owner ruling (AUDIT-LOG/34.md, gate entry).

## What the chapter does now

- `gate/README.md` Part 4 says plainly that this is the parity half of the odd-degree law, that the handshake identity is supplied as `hs` and not proved, and names the two moves (`Finset.card_filter`, `Finset.sum_nat_mod`), which lesson 34-04 now shows. The gate's docstring answers "which counting move" for Part 4 in the same words (starter, solution and the six mutants changed together). The twin README says the same of its Part 4.
- Lesson 34-04 now has a worked double count in Lean (`examples/PairsTwoWays.lean`, the lesson's lab), and `#check` cards for `Finset.card_filter` and `Finset.sum_nat_mod` (`demos/CountingLemmas.lean`).

## Options for the ruling

(a) **Unconditional statement, learner proves the degree sum under the current imports.** Drop `hs`; the learner proves `∑ v, G.degree v = 2 * G.edgeFinset.card` from `Finset.sum_comm` over the vertex–edge incidences (the plan of figure I3404), then the parity half. Cost: the incidence count over `Sym2 V` needs `Sym2` membership lemmas (`Sym2.mem_iff`, `SimpleGraph.card_incidenceFinset_eq_degree` or the dart count) that the lessons do not teach; the gate's 75 minutes would not hold without a new 34-04 example of the incidence count. The twin would follow.

(b) **Split Part 4.** Part 4a: a learner-proved double count or degree-sum lemma on a smaller structure that the lesson teaches (the pairs `(x, A)` of `examples/PairsTwoWays.lean`, or a vertex–edge incidence count given as a `Finset` of pairs); Part 4b: the parity corollary as now. This assesses 34-04's move without the `Sym2` machinery. Cost: one more locked statement and hidden check per gate and twin; the mutants M1–M6 stay valid.

(c) **A ruling that allows a constant walk instead of absence for this one lemma.** Import `Mathlib.Combinatorics.SimpleGraph.DegreeSum` and refuse `SimpleGraph.even_card_odd_degree_vertices` (and `Finset.even_sum_iff_even_card_odd`, `Finset.odd_sum_iff_odd_card_odd`) by a constant walk of the learner's proofs, instead of by absence; the learner then rewrites with the handshake lemma and proves the parity half, with an unconditional statement. Cost: a departure from §7.8's absence rule, which exists because a constant walk can be dodged by a lemma that wraps the forbidden one.

The fixer's recommendation is (b), which keeps §7.8 and tests the lesson's move.

## Request

An owner ruling among (a), (b) and (c), or another option. Until then the gate keeps `hs`, and AUDIT-LOG/34.md records Part 4 as the parity half.
