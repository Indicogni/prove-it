<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-06 Check 12 does not see the `h :` of `cases h : e`

Status: open question (engine). Not blocking: the chapter no longer uses the form. Recorded 2026-12-01 by the chapter 06 fixer (round 1).

## Evidence

- `generated/schedule.tactics.json` introduces `cases` with an equation (`cases h : e`, and the same for `rcases` and `match h : e`) at lesson 40-02.
- The round-1 Stretch `06-05-ex3` (solution `solutions/chapters/06-quantifiers/exercises/05-ex3-a-list-and-its-maximum/ListMaximum.lean`, before this round) used `cases h : xs.max? with`. On a scratch copy with the chapter's construct rows simulated, `./prove check 06-05-ex3 --reference` printed "goal met: pass … tactics within the 06-05 policy": the policy accepted a form scheduled 34 chapters later, because it classified the step as plain `cases` (05-02).

## What the chapter does now

The Stretch splits with `rcases Option.eq_none_or_eq_some xs.max? with h | ⟨m, h⟩` (05-02 and 06-03 forms, plus one 06-05 constant), so no out-of-budget form remains.

## Request

Have check 12 (`Grade.checkPolicy`) recognise the equation-binding forms `cases h : e`, `rcases h : e with …` and `match h : e with` as the 40-02 form, so an item at an earlier lesson that uses them is refused with the usual "not available yet" message.
