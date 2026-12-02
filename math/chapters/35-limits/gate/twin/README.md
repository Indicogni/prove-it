---
id: 35-gate-twin
tier: twin
minutes: 75
lesson: 35-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 35 twin: limits at infinity, and the product law

## Requirement

The gate's sequences had an index `n`. Here the input is a real number `x`, and the question is
what `f x` does as `x` grows without bound.

A function `f` from the reals to the reals *converges to* a real number `L` *at infinity* when,
for every positive tolerance, there is a real number `M` such that every input `x ≥ M` has `f x`
at most that tolerance away from `L`. Write this definition as `ConvergesAtTop f L` (GAP `s1`).
Nobody grades it by reading it. Below it, the file states theorems whose answers you know, and you
prove them about your definition: the decay curve `1 / (x * x + 1)` converges to 0 and not to 1;
every constant function converges to its value; the ramp `x` and the sawtooth wave (`Int.fract x`,
the part of `x` after the decimal point for `x ≥ 0`) converge to no real number; and from some
input on, every value of a convergent function is less than 1 away from its limit. Write the
definition for every function; it may not name the three functions of the file.

Then prove two laws. The bridge: `ConvergesAtTop f L` holds exactly when Mathlib's
`Filter.Tendsto f Filter.atTop (nhds L)` does. The product law: if `f` converges to `A` and `g`
converges to `B`, then `f x * g x` converges to `A * B`, by hand from your definition, not
through the bridge. It needs one idea the sum law did not: `f x` stays bounded from some input
on, and the tolerance you ask `g` for must account for that bound.

As in the gate, you may write `≤` or `<`, and you write the definition and every proof.

## Steps

1. Write `ConvergesAtTop` in GAP `s1`. In your own lines, the definition included, write the
   absolute value as `abs x`; it is the function the bars denote, and Lean prints it back as `|x|`.
2. Prove the six theorems that test your definition (`holds_decay` to `necessary`), then `bridge`,
   then `product_law`. A theorem can cite only what is above it in the file, so a lemma you need
   early goes in `helpers`.
3. Run `./prove check --gate 35 --twin` and read every line of the report.

## Required interface

| File | Namespace | Name | Statement or type | What you do |
|---|---|---|---|---|
| `OwnLimitAtInfinity.lean` | `OwnLimitAtInfinity` | `decay`, `ramp`, `wave` | `ℝ → ℝ`: `1 / (x * x + 1)`, `x`, `Int.fract x` | read |
| `OwnLimitAtInfinity.lean` | `OwnLimitAtInfinity` | `ConvergesAtTop` | `(f : ℝ → ℝ) (L : ℝ) : Prop` | write the body (`s1`) |
| `OwnLimitAtInfinity.lean` | `OwnLimitAtInfinity` | `holds_decay` | `ConvergesAtTop decay 0` | prove (tests your definition) |
| `OwnLimitAtInfinity.lean` | `OwnLimitAtInfinity` | `holds_const` | `(c : ℝ) : ConvergesAtTop (fun _ => c) c` | prove (tests your definition) |
| `OwnLimitAtInfinity.lean` | `OwnLimitAtInfinity` | `kills_ramp` | `(L : ℝ) : ¬ ConvergesAtTop ramp L` | prove (tests your definition) |
| `OwnLimitAtInfinity.lean` | `OwnLimitAtInfinity` | `kills_wave` | `(L : ℝ) : ¬ ConvergesAtTop wave L` | prove (tests your definition) |
| `OwnLimitAtInfinity.lean` | `OwnLimitAtInfinity` | `kills_wrong_limit` | `¬ ConvergesAtTop decay 1` | prove (tests your definition) |
| `OwnLimitAtInfinity.lean` | `OwnLimitAtInfinity` | `necessary` | `{f : ℝ → ℝ} {L : ℝ} (h : ConvergesAtTop f L) : ∃ M, ∀ x ≥ M, \|f x - L\| < 1` | prove (tests your definition) |
| `OwnLimitAtInfinity.lean` | `OwnLimitAtInfinity` | `bridge` | `(f : ℝ → ℝ) (L : ℝ) : ConvergesAtTop f L ↔ Filter.Tendsto f Filter.atTop (nhds L)` | prove |
| `OwnLimitAtInfinity.lean` | `OwnLimitAtInfinity` | `product_law` | `{f g : ℝ → ℝ} {A B : ℝ} (hf : ConvergesAtTop f A) (hg : ConvergesAtTop g B) : ConvergesAtTop (fun x => f x * g x) (A * B)` | prove, without `bridge` |

Readings as in the gate, with `Filter.atTop` now on the reals: "as the input grows without bound".
`Int.fract x` is "the fractional part of `x`", `x` minus the largest
integer at most `x`; `Int.ceil M` is "the ceiling of `M`", the smallest integer at least `M`. For
the sawtooth you need a few facts about them, which the lessons did not show: look for them with
`exact?` or `#check` in your editor (`Int.fract_intCast`, `Int.fract_intCast_add`,
`Int.fract_eq_self`, `Int.le_ceil`). Write the ceiling as `Int.ceil M`, the function the brackets `⌈M⌉` denote;
Lean prints it back with the brackets.

Vocabulary, tactic policy and refused lemmas: as in the gate (`README.md` one folder up), with the
product law in place of the sum law. Anywhere in the file, Mathlib's own laws for limits of sums
and products are refused; inside `product_law`, `Metric.tendsto_atTop`, `Metric.tendsto_nhds` and
a citation of `bridge` are refused too.

## What the grader checks

`./prove check --gate 35 --twin` grades the file. A pass means Lean re-checked your finished
proofs against the statements above, and in detail:

- Every theorem keeps exactly the statement above; your regions are `s1`, `helpers` and the GAPs
  inside the proofs.
- No `sorry` remains, and every proof uses only the three standard axioms.
- Vocabulary: the body of `ConvergesAtTop` uses only `abs`, numerals, arithmetic, order and logic.
- The tests of your definition, each a theorem a wrong definition cannot satisfy, as a
  counterexample refutes a conjecture: a definition that is always true cannot prove
  `kills_ramp`; one that is always false cannot prove `holds_decay`; one that lists `decay` cannot
  prove `kills_wrong_limit` or `holds_const`.
- Hidden checks use your definition on functions the file does not name (`1 / x`, `x * x`, the
  square of the decay curve and three times it, through your product law) and derive uniqueness
  of the limit through your bridge.
- Witness checks: hidden theorems apply `product_law` and `necessary` to the decay curve, which
  shows that their hypotheses can hold together (a different use of the word from the witness of
  an `∃`).
- The tactic policy of lesson 35-05, the refused lemmas, and the constructs the gate refuses in
  your regions (`axiom`, `set_option`, `native_decide`, `macro`, `notation`, `instance`,
  `attribute`, `unsafe`, `opaque`, `#eval` with `IO`).

How much to trust a local pass: as in the gate. The statement check, the axiom list, the
vocabulary check and the check that the supplied functions are unchanged hold even if you edit
files on your machine, and Lean re-checks the finished proofs from the start; the tactic policy and
the refused lemmas are checks on what you wrote. The grader cannot fully check that the product law
is done by hand; do it by hand. Local runs are not a sandbox (lesson 12-05).

<!-- Maintainer note: the refused list names library routes only. A helper that reaches the
product law through a library result the list does not name passes; see
DECISIONS/open-35-gate-helper-transitivity.md and mutants M7 and M8. -->

The paper item is `PAPER.md` in this folder; its rubric is "35-gate-twin paper rubric" in
`math/chapters/35-limits/HINTS.md`.

Done when: `./prove check --gate 35 --twin` prints "goal met: pass".
