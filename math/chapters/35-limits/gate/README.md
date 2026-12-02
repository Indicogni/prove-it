---
id: 35-gate
tier: gate
minutes: 75
lesson: 35-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 35: your own limit, from prose

## Requirement

A sequence of real numbers `a`, indexed from 0, *converges to* a real number `L` when, for every
positive tolerance, from some index on every term's distance to `L` is at most that tolerance.
Write this definition as `ConvergesTo a L` (GAP `s1`). Nobody grades it by reading it. Below it,
the file states theorems whose answers you know, and you prove them about your definition: the
sequence 3, 3/2, 1, 3/4, … (`threeOver`, its term with index `n` is `3 / (n + 1)`) converges to 0
and not to 1; every constant sequence converges to its value; the alternating sequence `alt` and
the counting sequence `counting` converge to no real number; and from some index on, every term of
a convergent sequence is less than 1 away from its limit. A definition that says something else
makes one of them false. Write it for every sequence; it may not name the three sequences of the
file.

Then prove two laws about your definition. The bridge: `ConvergesTo a L` holds exactly when
Mathlib's `Filter.Tendsto a Filter.atTop (nhds L)` does (lesson 35-04). The sum law: if `a`
converges to `A` and `b` converges to `B`, then `a n + b n` converges to `A + B`, proved by hand
from your definition (lesson 35-02), not through the bridge.

"At most" is on purpose. The lessons write `<` in the chapter's `TendsTo`; you may write `≤` or
`<`, and either passes if the rest is right. With `≤`, the bridge needs one small change from
lesson 35-04's proof, and finding it is part of the gate.

The file supplies the interface and the statements; you write the definition and every proof.

## Steps

1. Write `ConvergesTo` in GAP `s1`. In your own lines, the definition included, write the
   absolute value as `abs x`; it is the function the bars denote, and Lean prints it back as `|x|`.
2. Prove the six theorems that test your definition (`holds_three` to `necessary`), then `bridge`,
   then `sum_law`. A theorem can cite only what is above it in the file, so a lemma you need early,
   such as your own copy of a bridge step, goes in `helpers`.
3. Run `./prove check --gate 35` and read every line of the report.

## Required interface

| File | Namespace | Name | Statement or type | What you do |
|---|---|---|---|---|
| `OwnLimit.lean` | `OwnLimit` | `threeOver`, `counting`, `alt` | `ℕ → ℝ`: `3 / ((n : ℝ) + 1)`, `(n : ℝ)`, `if n % 2 = 0 then 1 else -1` | read |
| `OwnLimit.lean` | `OwnLimit` | `ConvergesTo` | `(a : ℕ → ℝ) (L : ℝ) : Prop` | write the body (`s1`) |
| `OwnLimit.lean` | `OwnLimit` | `holds_three` | `ConvergesTo threeOver 0` | prove (tests your definition) |
| `OwnLimit.lean` | `OwnLimit` | `holds_const` | `(c : ℝ) : ConvergesTo (fun _ => c) c` | prove (tests your definition) |
| `OwnLimit.lean` | `OwnLimit` | `kills_alt` | `(L : ℝ) : ¬ ConvergesTo alt L` | prove (tests your definition) |
| `OwnLimit.lean` | `OwnLimit` | `kills_counting` | `(L : ℝ) : ¬ ConvergesTo counting L` | prove (tests your definition) |
| `OwnLimit.lean` | `OwnLimit` | `kills_wrong_limit` | `¬ ConvergesTo threeOver 1` | prove (tests your definition) |
| `OwnLimit.lean` | `OwnLimit` | `necessary` | `{a : ℕ → ℝ} {L : ℝ} (h : ConvergesTo a L) : ∃ N, ∀ n ≥ N, \|a n - L\| < 1` | prove (tests your definition) |
| `OwnLimit.lean` | `OwnLimit` | `bridge` | `(a : ℕ → ℝ) (L : ℝ) : ConvergesTo a L ↔ Filter.Tendsto a Filter.atTop (nhds L)` | prove |
| `OwnLimit.lean` | `OwnLimit` | `sum_law` | `{a b : ℕ → ℝ} {A B : ℝ} (ha : ConvergesTo a A) (hb : ConvergesTo b B) : ConvergesTo (fun n => a n + b n) (A + B)` | prove, without `bridge` |

Readings, as in the lessons: `ε` is "epsilon" (typed `\epsilon`); `|x|` is "the absolute value of
`x`", the distance from `x` to 0, so `|a n - L|` is the distance between the term and `L`;
`Filter.atTop` is "as the index grows without bound" and `nhds L` is "the neighbourhoods of `L`"
(35-04).

Vocabulary: the body of `ConvergesTo` may use the absolute value `abs` (with the order structure
of `ℝ` it needs), numerals, `=`, the arithmetic and order symbols (`+`, `-`, `*`, `/`, `<`, `≤`,
`>`, `≥`) and the logic of chapters 03 to 06 (`∀`, `∃`, `∧`, `∨`, `¬`, `→`). It may not use
`Filter.Tendsto`, `Filter.atTop`, `nhds`, `dist`, anything from `Metric`, or the three sequences.

Tactic policy: what the course has introduced by lesson 35-05 on every math path, including
`filter_upwards` and the search tactics (`exact?`, `apply?`, `rw?`). Library lemmas are allowed,
including ones no lesson introduced, so `exists_nat_gt`, `abs_sub_lt_iff`, `Metric.tendsto_atTop`,
the other cards of `demos/LimitCards.lean` and whatever `exact?` finds are yours to use, with two
exceptions. Anywhere in the file, Mathlib's own laws for limits of sums and products
(`Filter.Tendsto.add`, `Filter.Tendsto.mul`, their relatives, and the laws for finite sums and
products such as `tendsto_finsetSum`) are refused. Inside `sum_law`,
`Metric.tendsto_atTop` and `Metric.tendsto_nhds` are refused too, and so is a citation of
`bridge`, directly or through a lemma of your own.

## What the grader checks

`./prove check --gate 35` grades the file. A pass means Lean re-checked your finished proofs
against the statements above, and in detail:

- Every theorem keeps exactly the statement above. Your regions are `s1`, `helpers` and the GAPs
  inside the proofs.
- No `sorry` remains, and every proof uses only the three standard axioms (`propext`,
  `Classical.choice`, `Quot.sound`). An `axiom` of your own is refused.
- Vocabulary: the body of `ConvergesTo` uses only what is listed above. A definition that calls
  Mathlib's `Filter.Tendsto` fails here, although it would make the bridge one line.
- The tests of your definition. Each of the six is a theorem that a wrong definition cannot
  satisfy, as a counterexample refutes a conjecture: a definition that is always true cannot prove
  `kills_alt`; one that is always false cannot prove `holds_three`; one that lists `threeOver`
  cannot prove `kills_wrong_limit` or `holds_const`.
- Hidden checks use your definition and your theorems on sequences the file does not name: 5 /
  (n + 2), the squares 0, 1, 4, 9, …, and 2 + 3 / (n + 1) through your sum law. They also derive,
  through your bridge, that a sequence converges to at most one limit.
- Witness checks: hidden theorems apply `sum_law` and `necessary` to `threeOver`, which shows that
  their hypotheses can hold together. This is a different use of the word from the witness of an
  `∃`.
- The tactic policy of lesson 35-05 and the refused lemmas above.
- In your regions the grader also refuses `axiom`, `set_option`, `native_decide`, `macro`,
  `notation`, `instance`, `attribute`, `unsafe`, `opaque` and `#eval` with `IO`: anything that
  changes what Lean checks instead of proving.

How much to trust a local pass: the statement check, the axiom list, the vocabulary check and the
check that the supplied sequences are unchanged hold even if you edit files on your machine, and
Lean re-checks the finished proofs from the start. The tactic policy and the refused lemmas are
checks on what you wrote: they hold for an honest file. The grader cannot fully check that the sum
law is done by hand; do it by hand.

<!-- Maintainer note: the refused list names library routes only. A helper that reaches the sum law
through a library result the list does not name passes; see
DECISIONS/open-35-gate-helper-transitivity.md and mutants M7 and M8. -->

<details>
<summary>Why a local pass is not a sandboxed verdict</summary>

Elaborating a Lean file runs code, so a local run is not a sandbox. The course plans a sandboxed
check, `./prove check --sandbox`, and a CI job that runs it; both are still being set up, and until
they run, no sandboxed verdict exists for this gate (lesson 12-05).
</details>

The paper item for this gate is `PAPER.md`; its rubric is "35-gate paper rubric" in
`math/chapters/35-limits/HINTS.md`. If the gate fails, read which check and which theorem the
report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 35 --twin`) after at least a day.

Done when: `./prove check --gate 35` prints "goal met: pass".
