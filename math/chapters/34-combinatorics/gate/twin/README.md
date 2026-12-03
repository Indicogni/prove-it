---
id: 34-gate-twin
tier: twin
minutes: 75
lesson: 34-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 34 twin: four parallel counting laws

## Requirement

Part 1. Six times the sum of the squares `0 ^ 2 + 1 ^ 2 + … + n ^ 2` is
`n * (n + 1) * (2 * n + 1)`. Prove it for every `n`.

Part 2. Row `n + 1` of Pascal's triangle adds up to twice row `n`. Prove it for every `n`, from
Pascal's rule (`Nat.choose_succ_succ'`, lesson 34-05), without knowing what either row adds up to.

Part 3. For `n ≥ 1`, among more than `n` natural numbers, two different ones leave the same
remainder after division by `n`. Write the definition first: `SharesRemainder s n` (GAP `s1`) says "two
different elements of `s` leave the same remainder mod `n`", for any finite set `s` of natural
numbers. Below it, the file states theorems whose answers you know, and you prove them about your
definition: two that hold on named sets, four that fail on small sets, the pigeonhole law
(`holds_family`), and that 0, 1, …, n − 1 share no remainder mod `n` (`kills_family`).
Subtraction on `ℕ` stops at 0 (chapter 01), so a definition through a difference needs care.

Part 4a. A club splits its places into teams: a finite set of teams, each with three members
from a finite set of players (`members t` is the set of the members of team `t`; a player may be
on several teams). Prove that the players' numbers of teams add up to three times the number of
teams, by counting the pairs (player, team the player is on) two ways, as the gate's Part 4a does
for the ends of edges.

Part 4b. In a finite graph whose degrees add up to `2 * m` and are all odd, the number of vertices
is even. As in the gate's Part 4b, the handshake identity of the library graph is supplied as the
hypothesis `hs`, and what is left is a parity argument about a sum: take the degree sum mod 2.

This is a stage IV twin: the file supplies the interface and the statements; you write the
definition of part 3 and every proof.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `CountingGateTwin.lean` | `CountingGateTwin` | `threeNumbers`, `withZero` | `Finset ℕ`: `{2, 4, 9}` and `{0, 3, 6, 10}` | read |
| `CountingGateTwin.lean` | `CountingGateTwin` | `SharesRemainder` | `(s : Finset ℕ) (n : ℕ) : Prop` | write the body (`s1`) |
| `CountingGateTwin.lean` | `CountingGateTwin` | `sum_sq` | `(n : ℕ) : 6 * ∑ i ∈ Finset.range (n + 1), i ^ 2 = n * (n + 1) * (2 * n + 1)` | prove |
| `CountingGateTwin.lean` | `CountingGateTwin` | `row_sum_double` | `(n : ℕ) : ∑ k ∈ Finset.range (n + 2), (n + 1).choose k = 2 * ∑ k ∈ Finset.range (n + 1), n.choose k` | prove |
| `CountingGateTwin.lean` | `CountingGateTwin` | `holds_ref`, `holds_zero` | `SharesRemainder threeNumbers 7`, `SharesRemainder withZero 4` | prove (kill) |
| `CountingGateTwin.lean` | `CountingGateTwin` | `kills_m1`, `kills_single`, `kills_m2`, `kills_m3` | `¬ SharesRemainder {0, 1, 2, 3} 4`, `¬ SharesRemainder {5} 2`, `¬ SharesRemainder {4, 5} 2`, `¬ SharesRemainder {1, 2} 5` | prove (kill) |
| `CountingGateTwin.lean` | `CountingGateTwin` | `holds_family` | `(s : Finset ℕ) (n : ℕ) (hn : 0 < n) (hs : n < s.card) : SharesRemainder s n` | prove (kill) |
| `CountingGateTwin.lean` | `CountingGateTwin` | `kills_family` | `(n : ℕ) : ¬ SharesRemainder (Finset.range n) n` | prove (kill) |
| `CountingGateTwin.lean` | `CountingGateTwin` | `places_counted_two_ways` | `{P T : Type} [DecidableEq P] (players : Finset P) (teams : Finset T) (members : T → Finset P) (hsub : ∀ t ∈ teams, members t ⊆ players) (hthree : ∀ t ∈ teams, (members t).card = 3) : ∑ p ∈ players, (teams.filter (fun t => p ∈ members t)).card = 3 * teams.card` | prove |
| `CountingGateTwin.lean` | `CountingGateTwin` | `all_odd_even_card` | `{V : Type} [Fintype V] (G : SimpleGraph V) [DecidableRel G.Adj] (m : ℕ) (hs : ∑ v, G.degree v = 2 * m) (h : ∀ v, Odd (G.degree v)) : Even (Fintype.card V)` | prove |

Readings as in the gate. `Fintype.card V` is "the number of elements of the finite type `V`"
(34-04).

Vocabulary: the body of `SharesRemainder` may use membership `∈`, the natural numbers, numerals,
`=`, `≠`, the arithmetic and order symbols (`+`, `-`, `*`, `/`, `%`, `∣`, `<`, `≤`) and the logic of
chapters 03 to 06. You may add lemmas of your own in `helpers`.

Imports, forbidden names and tactic policy: the same as the gate's. The library's own row sum,
handshake identity, odd-degree count and parity-of-a-sum lemmas are absent under the nine
imports; the tactic policy is the path set of lesson 34-05, with nothing denied on top.

## What the grader checks

`./prove check --gate 34 --twin` grades the file, with the same checks as the gate: the locked
statements, no `sorry`, the standard axioms, the imports and the absent names, the vocabulary of
`SharesRemainder`, the eight theorems about it (a definition that is always true, always false or
a list of the named sets makes one of them false), the tactic policy of lesson 34-05, and the
constructs a gate refuses. Hidden checks apply each law at concrete values (the squares up to 4,
rows 5 and 6, the numbers 0 to 4 mod 4 and mod 5), derive from part 4a that teams of three never
fill exactly 10 places, and derive from part 4b that no graph on three vertices has every degree
odd. Hidden witnesses apply `holds_family` to seven numbers and six remainders,
`places_counted_two_ways` to four players on four teams of three, and `all_odd_even_card` to the
graph with two vertices and one edge.

How much to trust a local pass, and how to write a sum in a line of your own: as in the gate's
README.

The paper item for the twin is `PAPER.md`; its rubric is "34-gate-twin paper rubric" in
`math/chapters/34-combinatorics/HINTS.md`.

Done when: `./prove check --gate 34 --twin` prints "goal met: pass".
