<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-40 M43 states as false a behaviour lesson 40-02 shows to be true

Status: open (integrator: `site/misconceptions/M43.json`, global data). Recorded 2026-12-08 by the chapter 40 fixer. Not blocking.

## Evidence

`site/misconceptions/M43.json`: belief "Matching on `n` refines everything that mentions `n`."; truth "Dependents must be matched together or generalized." Lesson 40-02 shows, with `demos/MatchOnVariable.lean` (`./prove check chapters/40-dependent-types/demos/MatchOnVariable.lean` → "goal met: pass"), that matching on the variable `n` (`match n with`, `cases n`) does refine `xs : Vec α n` and `i : Fin n`: in the `0` row `i : Fin 0`, and `nomatch i` closes it. The false belief the lesson's commit b tests is about matching an **expression**, `i.val` (`demos/MatchForgetsFin.lean`: no equation, `omega` fails). The review panel (pedagogy and spec-auditor) flagged that the record names as false what the lesson demonstrates.

## What the chapter does now

Commit b's distractor `misc=M43` reads "matching on `i.val` refines `i` as well", and the `:::misconception M43` callout talks only about matching an expression. The figure I32 had the misread "matching `n` updates everything"; it is now "matching on `i.val` refines `i` and its dependents" in `chapters/40-dependent-types/figures/figures.json` and in the directive. The lesson keeps one sentence that says matching a variable does update its dependents.

## Request

Restate M43 around matching an expression:

- belief: "Matching on `i.val` refines `i` and its dependents."
- truth: "Only a match on a variable refines its dependents; matching an expression records no equation. Keep the equation with `cases h : e`, or match on the variable or the structure itself."

21-05's preview placement reads the same under the new wording. When it lands, the chapter removes nothing further (the hedge "holds in one case and fails in the other" was already removed in this round).

## Fixer round 2 (2026-12-09, chapter 40 fixer)

The review found the hedge "as this demo shows on the course's version of Lean" in 40-02, which read as if the behaviour depended on the version. It is gone: the lesson now gives the reason (matching a variable lets Lean replace that variable in every hypothesis that mentions it; an expression has no variable to replace). The request above stands unchanged; `M43.json` is global data and is not edited here.

## Integrator resolution (Mastery fixes, 2026-12-09)

Applied: M43 now reads belief "Matching on `i.val` refines `i` and its dependents." and truth "Only a match on a variable refines its dependents; matching an expression records no equation. Keep the equation with `cases h : e`, or match on the variable or the structure itself." Placements unchanged (21-05 preview, 40-02).
