---
chapter: 34
title: Combinatorics and finite sums
part: ""
branch: math
package: math
skills: [search, adversarial-inputs]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 34 · Combinatorics and finite sums

One lemma from Mathlib, with the type that `#check` prints for it in the version this course uses:

```lean src=math/chapters/34-combinatorics/demos/PigeonholeHook.lean
/--
info: @Finset.exists_ne_map_eq_of_card_lt_of_maps_to : ∀ {α : Type u_1} {β : Type u_2} {s : Finset α}
  {t : Finset β}, t.card < s.card → ∀ {f : α → β}, Set.MapsTo f ↑s ↑t → ∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ f x = f y
-/
#guard_msgs (whitespace := lax) in
#check @Finset.exists_ne_map_eq_of_card_lt_of_maps_to
```

This is the pigeonhole principle: with more pigeons than holes, two pigeons share a hole. Where are the pigeons, the holes and "more pigeons than holes" in this type? Lesson 34-03 reads it part by part.

Programmers count too: more keys than buckets must collide (34-03), a loop's running total is a sum (34-02), and the settings of a 64-bit flag word split into groups by how many flags are on (the review). This chapter counts finite things in Lean: finite sets, sums over them, and four counting arguments. Small cases are checked with `#eval` or `decide` first, then proved for every `n`.

## Before you start

**Assumed knowledge:** school counting (the size of a finite set, a sum written with Σ, "n choose k" as the number of ways to pick k things from n) and expanding a power such as (x + 1)²; each is defined again where it is first used. From the course: induction (08-01), `decide` (chapter 10), lemma search (30-03), `ring` and `norm_num` (31-03), sets as predicates (32-01) and `interval_cases` (33-04).

**Time:** about {{time 34 code}} on the Code lens, {{time 34 math}} on the Math lens and {{time 34 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** a `Finset` is data you can compute with; a `Set` is a predicate `#eval` cannot print.
- **Mathematicians:** the arguments are familiar; the work is in side goals such as the `↑` from `Finset` to `Set`.
- **Students:** `Finset.range n` starts at 0 and stops before n. Check small cases with `#eval` first.
- **Curious self-learners:** "checked up to 30" is not "proved for every n".
- **Main misconception (M37):** a lemma that looks like your goal will apply. Here the hidden difference is usually a `Finset` where a `Set` is.

## Lessons

Each lesson has a Warm-up, a Core and a read-the-proof-state item; 34-02 adds a Stretch.

| ID | Lesson | What it covers |
|---|---|---|
| 34-01 | Finite sets and their sizes | `Finset` versus `Set`; `card`; counting subsets |
| 34-02 | Big operators | `∑` and `∏`; peeling off the last term |
| 34-03 | Pigeonhole | the lemma's parts; the coercion; `wlog` |
| 34-04 | Double counting | one grid, two orders; the handshake lemma |
| 34-05 | Binomial coefficients | Pascal's rule; `fin_cases` |

Also here: a Mixed item (`34-mx`), the review (`34-review`), two AI items (`34-ai1`, `34-ai2`), and Gate 34 with its twin; the gate and the twin each include a paper proof.

## Run it

```sh
./prove check 34-01
./prove check --gate 34
```

## Skills

`search` and `adversarial-inputs`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/34-combinatorics/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 34` writes your `NOTES.md`.
- Solutions: `math/solutions/chapters/34-combinatorics/`.
- Further reading: [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), its chapter on discrete mathematics; M. Aigner and G. M. Ziegler, *Proofs from THE BOOK*, the chapter on pigeonhole and double counting.
