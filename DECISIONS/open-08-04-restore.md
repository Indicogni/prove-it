<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-08-04 Restore table for lesson 08-04

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator). Not blocking. Recorded 2026-12-01 by the 08-04 builder.

## Evidence

- `node site/build.mjs` (2026-12-01): `error … 04-when-the-hypothesis-is-too-weak.md: unknown lesson in {{lesson 06-01}}` while `chapters/06-quantifiers/lessons/` did not exist yet; and `warning … recall card 06-01-a is not in any built lesson yet`.
- `./prove check 08-04-ex2 --reference`, `08-04-ex2m --reference`, `08-04-st --reference`: refused only by `List.nil`/`List.cons` and `Nat.zero`/`Nat.succ` (the `| nil`, `| cons`, `| zero`, `| succ` alternatives in the GAP), the blocking rows of `DECISIONS/open-08-integrator-requests.md` §1. `08-04-ex1` passes (its alternatives are outside the GAP).

## What the lesson does now

- RECALL and "The fix: induction … generalizing" write "lesson 06-01" as plain text (two places).
- The three references are written in their final form and wait for the rows.

## Request

1. When 06-01 is built: replace the two plain "lesson 06-01" in `chapters/08-induction/lessons/04-when-the-hypothesis-is-too-weak.md` by `{{lesson 06-01}}`, and confirm card `06-01-a` exists (it is in the 08-04 `recall` list).
2. When the §1 rows land: re-run `./prove check 08-04-ex2 --reference`, `08-04-ex2m --reference`, `08-04-st --reference` (each should print "goal met: pass").
3. When `clear-failed` lands (`DECISIONS/open-08-engine-message-kinds.md`): nothing to change in 08-04; the lesson quotes the `clear` refusal through the demo's `lean` fence.

## Chapter applied (integrator, 2026-12-01)

- Item 1: 06-01 is built. Both plain "lesson 06-01" in `04-when-the-hypothesis-is-too-weak.md` (RECALL and "The fix") are now `{{lesson 06-01}}`, as are "lesson 08-01" in commit a's feedback and "lesson 06-05" in YOUR THEOREM. `node site/build.mjs` reports no error or warning for chapter 08, so card `06-01-a` resolves.
- Item 2: still waiting; the rows have not landed (`open-08-integrator-requests.md` §7).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (verified): kind `clear-failed` is in `generated/lean-kinds.json`. No engine item open.
