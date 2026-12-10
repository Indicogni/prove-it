<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-24 Construct rows chapter 24 needs

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, not blocking; priority raised in review round 1 (2026-12-02): the missing rows now cause learner-facing failures, listed under "Learner-facing failures". Chapter 24 works around every row below (section "What the chapter does now"); its exercises become simpler and its prose can use `{{name …}}` once the rows land. Owner of the change: the integrator (schedule rows in `generated/schedule.constructs.json` and the matching `constructs` lists in `chapters/24-round-trips/chapter.json`, in one change, since `scripts/ci/split-check.mjs` requires the two to agree) and the engine owner (registry demo regions). Recorded 2026-12-01 by the chapter 24 lead.

## Evidence

Policy spike on a scratch copy of the repository (`.prove-out/scratch/ch24-lead/course`, deleted after the run): a candidate 24-03 warm-up whose reference writes `List.cons_append` and, inside a `show`, `UInt8.ofNat` and `UInt8.toNat`. `./prove --root <copy> check 24-03-ex1 --reference`:

```text
policy: `List.cons_append` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 35, TakeExactAppend.takeExact_append)
policy: `UInt8.toNat` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 42, TakeExactAppend.decodeFrame_encodeFrame)
policy: `UInt8.ofNat` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 42, TakeExactAppend.decodeFrame_encodeFrame)
```

`List.length_cons` (10-01) passed. A 24-04 mutation item (the learner writes `Canonical` for a 16-bit length header and proves it for the reference decoder, with two hand mutants) passes `--reference` only with `search = true`, because its proof uses `UInt8.ofNat_toNat` and `UInt8.toNat_lt`.

The chapter's `#check` cards for these names are pinned in `chapters/24-round-trips/demos/CheckCards.lean`, grouped by lesson.

## Learner-facing failures (review round 1)

Review round 1 (engineer, lean-truth, mathematician and beginner reviewers) found these, each traced to a row below:

- 24-02 shows `List.cons_append` as a pinned `#check` card and calls it "the library fact", and the exercise checks then refuse the name. A learner who copies the card into 24-03-ex1 or 24-04-ex1 gets "`List.cons_append` is a real library name, but it is not introduced in the course yet".
- Helpers written over `List UInt8` are refused because `UInt8` has no row; the 24-03-ex2 README did not warn about it, and the 24-02-ex2 Core sets `search = true` only to allow the type.
- The 24-03-ex1 README said `List.length_cons` was refused too. It is registered at 10-01 and was always allowed; the README now says so.
- The 24-04 Mutation Arena model and the supplied lemmas of several items write `List.cons_append` and `UInt8.ofNat_toNat` outside the learner regions, so the learner reads names the check refuses in their own regions.

Chapter 23's working tree (not yet committed by its builder) lists `UInt8` and `UInt8.toNat` in the 23-01 front matter (`constructs: [… UInt8, … UInt8.toNat, …]`). When that lands with its schedule row, drop `UInt8` and `UInt8.toNat` from the 24-01 row below: every path in `site/paths.json` that holds 24-01 holds 23-01 before it.

## What the chapter does now

- Supplied lemmas outside the GAP regions carry the library names: `toNat_lenByte` (a length below 256 survives one byte), `takeExact_append` and `takeExact_sound` where they are not the exercise, so learner regions name only local declarations.
- Learner regions write `show … _ …` with holes instead of `UInt8.ofNat …`, and leave binder types to inference (`∀ bytes, …`) instead of writing `List UInt8`, so no unregistered identifier is written.
- Items whose point includes finding a library fact (24-04's canonicity Core, the Stretch, Gate 24 and its twin) set `search = true` (§3.7 rule 6; chapter 24's skills include `search`).
- Prose names these constants in code spans, not `{{name …}}`, until the rows land.
- Since review round 1: after the `List.cons_append` card, 24-02 says that `::` binds tighter than `++` (so the card moves the parentheses), that the two sides are definitionally equal, so `show` gets the result by computation with no lemma, and that the exercise checks do not accept the name yet. The 24-03-ex2 README asks for helpers over any type `α`, not `UInt8`. The new 24-03-ex1 needs no append lemma at all.

## Request

Rows for the core package. If chapter 23 registers `UInt8`, `UInt8.ofNat` or `UInt8.toNat` at 23-01, drop them from the 24-01 row: every path in `site/paths.json` that holds 24-01 holds 23-01 before it (check again if a path changes).

| Lesson | Items | Text |
|---|---|---|
| 24-01 | `UInt8`, `UInt8.ofNat`, `UInt8.toNat`, `UInt8.toNat_ofNat'`, `List.take`, `List.take_length` | "`UInt8` (a byte, 0 to 255), `UInt8.ofNat` (write a `Nat` into a byte, keeping the remainder mod 256), `UInt8.toNat`; `UInt8.toNat_ofNat'`; `List.take` and `List.take_length`, each with a `#check` card" |
| 24-02 | `List.cons_append` | "`List.cons_append`, with a `#check` card" |
| 24-03 | `List.append_inj` | "`List.append_inj` (the math pair's library name, found with `exact?`), with a `#check` card" |
| 24-04 | `UInt8.ofNat_toNat`, `UInt8.toNat_lt`, `List.drop`, `List.take_append_drop`, `List.length_take` | "`UInt8.ofNat_toNat`, `UInt8.toNat_lt`, `List.drop`, `List.take_append_drop`, `List.length_take`, each with a `#check` card" |

`UInt8.toNat_lt` has no card in `CheckCards.lean` yet; the 24-04 builder adds it with the others if the row is accepted.

## Restore step, once the rows land

1. Replace the code spans with `{{name …}}` in 24-01 to 24-04.
2. Remove `search = true` from items that set it only for these names (keep it where finding the lemma is the task) and rerun `./prove check chapters/24-round-trips --reference` to 0 not met.
3. Append "Chapter applied" here and a line to `AUDIT-LOG/24.md`.

## Review round 2 (2026-12-02): the `rfl` pattern in `obtain` and `rcases`

**Evidence.** 24-03 teaches `obtain ⟨c, heq, rfl⟩ := takeExact_cons_some n x tl chunk rest h` (REASON, "What a take answer is made of", with the pinned before/after state `examples/TakeExactLemmas@s3`): an `rfl` in the last place of a pattern substitutes the equation instead of naming it. No row of `generated/schedule.constructs.json` and no entry of `tools/registry/constructs.core.json` covers that use of `rfl` (the registry's `rfl` is `rfl-term`, the term). The policy does not tell the two apart: on a scratch copy, a 24-03-ex2 helper `obtain ⟨c, rfl, rfl⟩ := h` passes `./prove check 24-03-ex2` ("tactics within the 24-03 policy"). So the lesson's front matter cannot list the construct: `split-check.mjs` requires every listed construct to have a schedule row.

**What the chapter does now.** 24-03 explains the pattern in prose at first use (three parts, one per piece of the `∃ … ∧ …`; `rfl` substitutes as `subst` does) and shows the state before and after. Its `constructs` list stays empty.

**Request.** A construct row "`rfl` in an `rcases`/`obtain` pattern" at 24-03 (or wherever the schedule owner places its first teaching), a registry entry that recognises it, and then `constructs: ["rfl pattern"]` (or the agreed name) in 24-03's front matter and `chapter.json`, in one change.

## Integrator, branch fixes (2026-12-02)

Resolved. Rows at 24-01 (`UInt8.ofNat`, `UInt8.toNat_ofNat'`, `List.take`, `List.take_length`; `UInt8` and `UInt8.toNat` come from 23-01), 24-03 (`List.append_inj`, and `rfl pattern`, a concept entry for `rfl` in an `rcases`/`obtain` pattern, which the policy cannot tell apart) and 24-04 (`UInt8.ofNat_toNat`, `UInt8.toNat_lt`, `List.drop`, `List.take_append_drop`, `List.length_take`); `List.cons_append` comes from 20-04, so 24-02 has no row. Restore applied: `search = true` dropped from 24-02-ex2 and the review (kept where finding the lemma is the task: 24-04-ex2, 24-04-ex3, the gate and twin, 24-ai1, and 24-05-ex2, which names `List.reverse_nil`); `{{name …}}` at first mentions. `./prove check chapters/24-round-trips --reference`: "56 passed, 8 as expected, 0 not met". Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Registry entries exist for every row that landed (`./prove dev constructs --check` clean); the rows are the integrator's.
