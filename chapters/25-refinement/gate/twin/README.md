---
id: 25-gate-twin
tier: twin
minutes: 45
lesson: 25-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 25 twin: a sorted list of user ids

## Requirement

A permissions service keeps the user ids allowed into a shared folder in `SortedSet`: a list of ids that should be strictly increasing. Because the list is sorted, `SortedSet.contains` can stop early: it answers `false` at the first id larger than the one it looks for. `SortedSet.insert` walks past the smaller ids, puts the new id before the first larger one, and leaves the list alone when the id is already there.

You write three definitions, then prove three theorems about them.

1. `SortedSet.view`, the abstraction function: for each user id, `true` when it is in the set. It reads the list without using the order.
2. `increasing`, the representation invariant, written as a check you could run in a debug build: `true` when the list is strictly increasing (so it also holds no id twice). The supplied `SortedSet.Inv s` says that the check passes on the list of `s`.
3. `spec insert`, what one insert must do. For every set that satisfies `SortedSet.Inv`, every id `x` to insert and every id `y` asked about, taken together as one triple `p : SortedSet × Nat × Nat`: the new set still satisfies `SortedSet.Inv`, and the new set's `view` at `y` is `true` exactly when `y` is `x` or the old set's `view` at `y` is `true`.

Then prove `empty_inv` (the empty list passes your check), `spec_ref` (`SortedSet.insert` meets your statement) and `contains_eq_view`: on a set that satisfies the invariant, the early exit gives the answer your abstraction function gives. That last theorem is the observation square: it is the reason the invariant matters, because on an unsorted list the early exit is wrong.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `SortedSet.lean` | `SortedSet` | `UserIds`, `SortedSet`, `SortedSet.xs` | `UserIds := List Nat`; a structure holding one `UserIds` (supplied) | read |
| `SortedSet.lean` | `SortedSet` | `insertList`, `SortedSet.insert` | the walk that inserts, and `SortedSet → Nat → SortedSet` (supplied) | read |
| `SortedSet.lean` | `SortedSet` | `containsList`, `SortedSet.contains` | the early-exit search, and `SortedSet → Nat → Bool` (supplied) | read |
| `SortedSet.lean` | `SortedSet` | `eraseList`, `SortedSet.erase` | removal (supplied; used in `PAPER.md` only) | read |
| `SortedSet.lean` | `SortedSet` | `SortedSet.view` | `(s : SortedSet) : Nat → Bool` | write the body (region `s1`) |
| `SortedSet.lean` | `SortedSet` | `increasing` | `(xs : UserIds) : Bool` | write the body (region `s2`) |
| `SortedSet.lean` | `SortedSet` | `SortedSet.Inv` | `(s : SortedSet) : Prop := increasing s.xs = true` (supplied) | read |
| `SortedSet.lean` | `SortedSet` | `spec` | `(insert : SortedSet → Nat → SortedSet) : Prop`, of the form `∀ p : SortedSet × Nat × Nat, …` | write the body (region `s3`) |
| `SortedSet.lean` | `SortedSet` | `empty_inv` | `SortedSet.Inv ⟨[]⟩` | prove |
| `SortedSet.lean` | `SortedSet` | `spec_ref` | `spec SortedSet.insert` | prove |
| `SortedSet.lean` | `SortedSet` | `contains_eq_view` | `(s : SortedSet) (y : Nat) (h : s.Inv) : s.contains y = s.view y` | prove |

Mutation: the grader decides your `spec` on hidden triples of type `SortedSet × Nat × Nat`, so keep every part of it decidable. `increasing` returns a `Bool`, and `SortedSet.Inv` stays as supplied, for that reason.

Vocabulary: your three bodies may use `SortedSet` and its field, `SortedSet.view`, `SortedSet.Inv`, `increasing`, `UserIds`, `List.Pairwise`, `∈`, `Bool` and its operators (`==`, `&&`, `||`, `!`), the projections `.1` and `.2`, `match`, `if`, `decide`, numerals, `<`, `≤`, `=` and logic. They may not use `SortedSet.insert`, `insertList` or a list function that builds a list: a statement says what an insert must achieve, not how it computes it. You may add lemmas in `helpers`.

Tactic policy: the software path up to lesson 25-05, for example `intro`, `unfold`, `split`, `cases … with` (also on a `List.Pairwise` hypothesis), `constructor`, `induction … with`, `obtain`, `refine`, `simp only`, `rw`, `grind`, `omega` and `decide`. Not `generalize`, `conv`, `repeat` or `cases h : e`, and no library lemma the course has not introduced.

## What the grader checks

`./prove check --gate 25 --twin` grades `SortedSet.lean`: the locked statements and supplied definitions are unchanged; no `sorry`, standard axioms only; hidden checks run your `SortedSet.view` and `increasing` on concrete lists (an id in the list and one not in it; an increasing list, one with a repeated id, one out of order); your `spec` is proved for `SortedSet.insert` and false for every wrong version of `insert` the course tried, each named by its author's one-line description if it survives; a hidden witness applies `contains_eq_view` to a set of three ids that passes your check; the gate constructs of AUTHORING §7.9 are refused in your regions. What a local pass is worth is lesson 12-05's trust ladder.

The paper item for the twin is `PAPER.md` in this folder; its rubric is "25-gate-twin paper rubric" in `chapters/25-refinement/HINTS.md`.

File: `chapters/25-refinement/gate/twin/SortedSet.lean`

Done when: `./prove check --gate 25 --twin` prints "goal met: pass".
