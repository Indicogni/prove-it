<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Decisions

Every tool rests on choices made before any code: what counts as a hypothesis, when a check runs, what a finding means. Name each choice, give the reason, and give one alternative you did not take. Then say, as precisely as you can, what your tool does **not** check. The `RUBRIC.md` skills this file shows: **abstraction**, **adversarial-inputs**, and part of **evidence**.

## Design choices

Some choices were made for you by `BRIEF.md`; say why you think they were made, and what you would have chosen.

| Choice | Why | An alternative, and what it would change |
|---|---|---|
| "Unused" is read in the proof term, not in the text the author wrote | | |
| Dead `let` and `have` bindings are removed first, the innermost first | | |
| A hypothesis is a binder whose type is a proposition; binders hidden behind a definition (`¬ p`) are not opened | | |
| The probe's tactic is fixed: `intros`, then `contradiction`, `omega` or `simp_all` | | |
| The probe has a budget of 100 (thousand heartbeats), counted from its own start | | |
| A probe that gave up is no finding | | |
| A stale `@[audited]` theorem is an error, not a warning | | |
| `@[audited]` is a tag: it records that someone reviewed the theorem, not who, when, or which version | | |
| The attribute lives in its own module | | |
| … | | |

## Inputs where the tool can be wrong

For each theorem below, write what your tool reports and whether a reviewer would agree (lesson 12-02). Add your own.

| Theorem | What `#audit` reports | Would a reviewer agree? |
|---|---|---|
| a statement with no hypothesis | | |
| `theorem t (h : ¬ p) : …`, where the probe would need to unfold `¬` | | |
| a proof that is a lemma applied to the variables, with no `fun` of its own | | |
| a hypothesis used only to build a `have` that nothing uses | | |
| a hypothesis `omega` reads but does not need (`(h' : n < 100)` beside `(h : 0 < n)` for `1 ≤ n`) | | |
| a proof with `sorry` | | |
| contradictory hypotheses the probe's tactic cannot see (`x * x = 2` over `Nat`) | | |
| a probe that needs a little more than the budget | | |
| a `private` theorem | | |
| a theorem in a `section` with a `variable (h : …)` | | |
| | | |

## Not checked

What your tool leaves open. Be specific: name the property, and say why it matters or why it does not. Some places to look: whether a statement says what its author meant; whether hypotheses the probe did not refute can hold (a witness is the only proof); definitions, which the tool never reads; a theorem that restates another; what the kernel, the compiler and `native_decide` are trusted for; what a tool that runs inside Lean, with the powers of any Lean program, can be fooled by, including by the file it audits.

-
-
-
