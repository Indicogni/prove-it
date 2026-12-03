---
id: 34-gate
tier: gate
minutes: 75
lesson: 34-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 34: four counting laws, each for every n

## Requirement

Part 1. The first `n` odd numbers, 1, 3, 5, …, add up to `n` squared. Prove it for every `n`.

Part 2. The numbers in row `n` of Pascal's triangle add up to `2 ^ n`. Prove it for every `n`.
Pascal's rule (`Nat.choose_succ_succ'`, lesson 34-05) is allowed.

Part 3. For `n ≥ 1`, among more than `n` integers, two different ones leave the same remainder
after division by `n`. Write the definition first: `SharesResidue s n` (GAP `s1`) says "two different elements
of `s` leave the same remainder mod `n`", for any finite set `s` of integers. Nobody grades it by
reading it. Below it, the file states theorems whose answers you know, and you prove them about
your definition: two that hold on named sets, four that fail on small sets (one of them a
one-element set, one with a negative number), the pigeonhole law itself (`holds_family`), and its
counterpart, that 0, 1, …, n − 1 share no remainder mod `n` (`kills_family`). A definition that
says something else makes one of them false. Remainders are the ones from school, from 0 to
`n − 1`, negative numbers included: -3 leaves remainder 2 after division by 5.

Part 4. The odd-degree law ("every finite graph has an even number of vertices of odd degree"),
in its two halves.

Part 4a, the handshake identity by double counting. Take a finite set of edges, each with two
ends in a finite set of vertices; the edges are any finite set, and `ends e` is the set of the two
ends of `e`. The degree of a vertex is the number of edges it ends. Prove that the degrees add up
to twice the number of edges, by counting the pairs (vertex, edge it ends) two ways: vertex by
vertex, and edge by edge. Lesson 34-04 works the same count on the pairs `(x, A)` with `x ∈ A`
(`examples/PairsTwoWays.lean`): `Finset.card_filter` to write each count as a sum of ones and
zeros, `Finset.sum_comm` to swap the two sums, then `Finset.sum_ite_mem` and
`Finset.card_eq_sum_ones` to read off one edge's count.

Part 4b, the parity half. In a finite graph whose degrees add up to an even number `2 * m`, the
vertices of odd degree come in an even number. The graph is Mathlib's `SimpleGraph`, and its
handshake identity is supplied as the hypothesis `hs`: its proof needs the library's edges as
unordered pairs (`Sym2`), which the lessons do not teach, and Part 4a has you do the same count on
edges you can see. What is left is a parity argument about a sum of natural numbers: write the
count of odd-degree vertices as a sum of ones and zeros, and take the degree sum mod 2. Lesson
34-04 works the same argument on a finite set of numbers (`examples/OddCount.lean`):
`Finset.card_filter` for the count, a per-term bridge from "1 if odd, else 0" to the remainder mod
2 (`by_cases`, `Nat.odd_iff`, `Nat.not_odd_iff_even`), and `Finset.sum_nat_mod` for the sum.

This is a stage IV gate: the file supplies the interface and the statements; you write the
definition of part 3 and every proof.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `CountingGate.lean` | `CountingGate` | `threeNumbers`, `withNegative` | `Finset ℤ`: `{1, 5, 8}` and `{-3, 2, 10}` | read |
| `CountingGate.lean` | `CountingGate` | `SharesResidue` | `(s : Finset ℤ) (n : ℤ) : Prop` | write the body (`s1`) |
| `CountingGate.lean` | `CountingGate` | `sum_odd` | `(n : ℕ) : ∑ i ∈ Finset.range n, (2 * i + 1) = n ^ 2` | prove |
| `CountingGate.lean` | `CountingGate` | `row_sum` | `(n : ℕ) : ∑ k ∈ Finset.range (n + 1), n.choose k = 2 ^ n` | prove |
| `CountingGate.lean` | `CountingGate` | `holds_ref`, `holds_neg` | `SharesResidue threeNumbers 4`, `SharesResidue withNegative 5` | prove (kill) |
| `CountingGate.lean` | `CountingGate` | `kills_m1`, `kills_single`, `kills_m2`, `kills_m3` | `¬ SharesResidue {0, 1, 2} 3`, `¬ SharesResidue {7} 1`, `¬ SharesResidue {2, 3} 2`, `¬ SharesResidue {-1, 1} 3` | prove (kill) |
| `CountingGate.lean` | `CountingGate` | `holds_family` | `(s : Finset ℤ) (n : ℕ) (hn : 0 < n) (hs : n < s.card) : SharesResidue s n` | prove (kill) |
| `CountingGate.lean` | `CountingGate` | `kills_family` | `(n : ℕ) : ¬ SharesResidue ((Finset.range n).image (fun i : ℕ => (i : ℤ))) n` | prove (kill) |
| `CountingGate.lean` | `CountingGate` | `ends_counted_two_ways` | `{V E : Type} [DecidableEq V] (verts : Finset V) (edges : Finset E) (ends : E → Finset V) (hsub : ∀ e ∈ edges, ends e ⊆ verts) (htwo : ∀ e ∈ edges, (ends e).card = 2) : ∑ v ∈ verts, (edges.filter (fun e => v ∈ ends e)).card = 2 * edges.card` | prove |
| `CountingGate.lean` | `CountingGate` | `odd_degree_even` | `{V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj] (m : ℕ) (hs : ∑ v, G.degree v = 2 * m) : Even (Finset.univ.filter (fun v => Odd (G.degree v))).card` | prove |

Readings: `∑ i ∈ s, f i` is "the sum over `i` in `s` of `f i`" (34-02); `n.choose k` is "n choose
k" (34-05); `s.card` is "the size of `s`" (34-01); `(Finset.range n).image g` is the finite set
of the values `g 0`, …, `g (n − 1)`; `Finset.univ.filter p` is the finite set of the vertices
that satisfy `p`; `edges.filter (fun e => v ∈ ends e)` is the finite set of the edges that `v`
ends, so its size is the degree of `v`. In Part 4a, `[DecidableEq V]` lets Lean decide `v ∈ ends
e`. In Part 4b, `[Fintype V]` is a real hypothesis (the graph has finitely many
vertices), while `[DecidableRel G.Adj]` is bookkeeping that lets Lean decide adjacency; classically
every relation has it (34-04).

Vocabulary: the body of `SharesResidue` may use membership `∈`, the integers, numerals, `=`, `≠`,
the arithmetic and order symbols (`+`, `-`, `*`, `/`, `%`, `∣`, `<`, `≤`) and the logic of
chapters 03 to 06 (`∧`, `∨`, `¬`, `∃`, `∀`). Library functions such as the absolute value are
refused. You may add lemmas of your own in `helpers`. For the proofs of part 3, lesson 34-03
works the integer pigeonhole in its trunk and shows the cards it needs: `Int.emod_nonneg`,
`Int.emod_lt_of_pos`, `Int.toNat_of_nonneg`, and, for `kills_family`, `Int.emod_eq_of_lt` (a
number from 0 up to `n` is its own remainder) and `Finset.mem_image` (what it means to be one of
the values `g 0`, …, `g (n − 1)`).

Imports: the file imports nine modules, listed at its top, and no others: enough for finite sums,
`choose`, finite graphs, parity and the tactics `ring`, `linarith` and `norm_num`. Under them,
the library's own versions of these laws do not exist: the row sum of Pascal's triangle, Gauss's
sum written as `∑ i * 2`, the handshake identity, the count of odd-degree vertices, and the
parity of a sum (`Finset.even_sum`, `Finset.odd_sum_iff_odd_card_odd`,
`Finset.even_sum_iff_even_card_odd`). The grader asserts that
they are absent, so a proof that names one of them does not elaborate.

Tactic policy: what the course has introduced by lesson 34-05 on every math path, including
`induction`, `rw`, `simp only`, `ring`, `omega`, `decide`, `obtain`, `rcases`, `by_cases`,
`wlog`, `fin_cases` and the search tactics (`exact?`, `apply?`, `rw?`). Nothing is denied on top
of that path set. `grind`, `native_decide` and `decide +kernel` are not on it.

## What the grader checks

`./prove check --gate 34` grades the file. A pass means your proofs were checked by the kernel
against the locked statements, and in detail:

- Every theorem is locked: it must exist with exactly the statement above. Your regions are `s1`,
  `helpers` and the GAPs inside the proofs.
- No `sorry` remains, and every proof uses only the standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`).
- The imports are the nine listed, and the forbidden names are absent under them.
- Vocabulary: the body of `SharesResidue` uses only what is listed above.
- The kills: the eight theorems about `SharesResidue` must be proved. A definition that is always
  true fails `kills_m1`; one that is always false fails `holds_ref`; one that lists the named sets
  fails `holds_family`.
- Hidden checks apply each law at concrete values (the first ten odd numbers, row 10 of Pascal's
  triangle, the numbers 0 to 6 mod 6 and mod 7, the graph with two vertices and no edge), derive
  from part 4a that edges with two ends each never have degrees adding up to 7, and derive from
  part 4b that a graph whose degrees add up to `2 * m` never has exactly one vertex of odd
  degree. Hidden witnesses apply `holds_family` to six integers and five remainders,
  `ends_counted_two_ways` to the triangle (three edges on three vertices), and `odd_degree_even`
  to the graph with two vertices and one edge, so the hypotheses can hold.
- The tactic policy of lesson 34-05.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are
  refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the absence check, the
definition check and the kernel replay are hard to fake. The tactic policy and the
banned-construct check are honour-system level for a learner who owns the files, because you can
edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code.
The course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a CI
job; both are still being brought up, and until they land no sandboxed verdict is in force
(lesson 12-05).

If a line of yours states a sum, write it as `(Finset.range n).sum f`; it is the same sum as
`∑ i ∈ Finset.range n, f i` (34-02 shows the two forms side by side).

The paper item for this gate is `PAPER.md`; its rubric is "34-gate paper rubric" in
`math/chapters/34-combinatorics/HINTS.md`. If the gate fails, read which check and which theorem
the report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 34 --twin`) after at least a day.

Done when: `./prove check --gate 34` prints "goal met: pass".
