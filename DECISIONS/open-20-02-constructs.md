<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-20-02 Library constants for lesson 20-02

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator: construct rows; engine owner: none). Not blocking: every 20-02 item sets `search = true` (DECISIONS/open-20-requests.md §3). Recorded 2026-12-01 by the 20-02 lesson builder.

## Evidence

`./prove check 20-02-ex1 --reference` (and ex2, ex2m, ex3, st) prints "goal met: pass … tactics within the 20-02 policy" with `search = true`. `generated/constructs.core.json` has no row for any constant below (checked on 2026-12-01: `LawfulBEq`, `ReflBEq`, `List.contains`, `List.elem`, `List.mem_of_elem_eq_true`, `List.contains_iff_mem`, `instBEqOfDecidableEq`, `instLawfulBEq`, `Float`, `beq_iff_eq`, `List.contains_iff_exists_mem_beq` all absent; `ite_eq_left` is an 11-01 row). Each `#check` or `#print` card is pinned under `#guard_msgs` in `chapters/20-programs-that-do-things/demos/BeqCards.lean` (`BEq`, `instBEqOfDecidableEq`, `List.contains`, `List.mem_of_elem_eq_true`, `List.contains_iff_mem`, `beq_iff_eq`, `List.contains_iff_exists_mem_beq`) or in the lead's `demos/DecidableEqLaws.lean` (`#print LawfulBEq`, `#synth` of `instBEqOfDecidableEq` and `instLawfulBEq`).

## What the lesson does now

The lesson writes every constant as a code span, never `{{name …}}`, and shows its card from the demos above (§3.7 rule 6).

## Request

Construct rows at 20-02 (core, every software path), in addition to the 20-02 row of open-20-requests.md §3:

| Constant | Card (demo) | Note |
|---|---|---|
| `beq_iff_eq` | `demos/BeqCards.lean` | not in §3's list |
| `List.contains_iff_exists_mem_beq` | `demos/BeqCards.lean` | §3 lists it under 20-review "or move it to 20-02"; 20-02 shows its card, so the row can sit at 20-02 |
| `instLawfulBEq` | `demos/DecidableEqLaws.lean` (`#synth`) | reading only: it appears in `#synth` output |
| `instBEqOfDecidableEq` | `demos/BeqCards.lean` (`#print`) | in §3 already; reading only |
| `ReflBEq`, `ReflBEq.rfl` | `demos/DecidableEqLaws.lean` (`#print LawfulBEq`) | reading only |

Not needed by 20-02 (remove from §3's 20-02 row if no other lesson uses them): none; `Float` is used in prose and in `demos/FloatEquality.lean` and `demos/FloatInstances.lean`.

`∉` (`List` membership negated, read "is not in", typed `\notin`) appears in locked statements of 20-02-ex2 and 20-02-st, outside the learner regions; it has no registry entry. If check 12 starts to read supplied statements, it needs a row with `∈` (06-01).

## Integrator, branch fixes (2026-12-02)

Resolved with the chapter's rows (see `open-20-requests.md`, integrator section): the names of this file have rows at their lesson, reading-only where this file says so, and the items dropped `search = true` (except 20-03-ex1). Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Registry entries for the landed rows exist (`./prove dev constructs --check` clean). No engine item open.
