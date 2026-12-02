<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-26 Core exercises and the eight-minute Core (integrator, owner)

Status: open question (integrator; owner ruling needed). Not blocking. Recorded 2026-12-02 by the chapter 26 fixer, round 1.

## Evidence

The round-1 review of chapter 26 (engineer timing finding, beginner 26-01-ex2 finding) found the Core estimates far below a learner walk, and asked to re-scope each Core to about eight minutes of learner work (§3.3, §3.1 PRACTICE), moving the rest to a Stretch. Three rules stand in the way:

- §7.10: "Each chapter has exactly one Stretch"; chapter 26 has it in 26-02 (`26-02-ex3`).
- §5.1 kind 5: every kills item has at least one family theorem on each side, two reference objects and three mutants. The Cores of 26-02 (`next_sound`, `next_complete`), 26-03 (`inv_start`, `inv_step`, `inv_safe`) and 26-04 (two holds, five kills, two of them families) are at that floor or close to it.
- §3.3 stage IV: the Core is a blank page, so skeletons inside the GAPs are out of the fade.

## What the chapter does now

- `26-01-ex2` is re-scoped: the Core keeps the definition, `holds_two`, `kills_stay`, the holds family `holds_cycle`, and a new kills family `kills_wrong_event` (every end state of a run that starts with a delivery; it also kills a `Run` that ignores the event's label). `run_reachable` and its witness left the item; the lesson's `run_reachable` covers the idea for the inductive `Run`. Minutes 10 to 9.
- Lesson 26-01 now shows a `Prop` written by recursion (`AllPos`), the form the Core asks for.
- `26-05-ex2` grew (review finding on its kills): `holds_nested`, `kills_incomplete` and `kills_unsound`. Minutes 10 to 12.
- `26-02-ex2`, `26-03-ex2` and `26-04-ex2` keep their scope; `26-04-ex2` gained `kills_skip_back` (a second kill shape). Their minutes are unchanged.

## Request

Rule one of: (a) the eight-minute Core is a target, and a kills item may run to about twelve minutes when §5.1's floor needs it; (b) a chapter may have one Stretch per lesson that sheds Core work; (c) a stage IV Core may ship a case skeleton outside the GAPs. The chapter will re-scope the three Cores to the ruling.

## Round 2 (fixer, 2026-12-02): honest Core minutes and the 45-minute cap

Status of this part: open, **blocking for release** of lesson 26-01 (§3.4: a lesson over 45 measured minutes is split before its release freezes); not blocking the round.

**Evidence.** The round-2 review set `26-01-ex2` to 25 minutes (a recursive `Prop` and six theorems, one an induction, after two kills were added) and `26-04-ex2` to about 15 or 20. With those minutes the build's reading-time floor (`site/lib/lint.mjs`, `readingFloor`) is, from `node site/build.mjs`:

- 26-01: floor 57 (17 minutes of on-clock reading, 2 commits, 1 lab, practice 30 = 5 + 25, EXPLAIN IT 5). The lint caps `minutes` at 45, so the front matter says 45 and the build warns "minutes: 45 is below the reading-time floor of 57".
- 26-04: floor 45 after the round-2 edits (practice 20 = 5 + 15). Met, with no margin.

**What the chapter does now.** 26-01 stamps 45 and carries the warning. The cases-names material moved into a fold to keep REASON at 1,591 words; no further reading can be folded without folding the lesson's core. 26-04-ex2 replaced `kills_out_of_order` by the strictly stronger family `kills_stale_under` (its `l = []` instance is the old theorem), so the item has six theorems and three families and is stamped 15 minutes, the review's figure for that size.

**Request (owner).** Rule one of: (a) split 26-01 into two lessons, "Transition systems" (state, rules, guards, `Reachable`, taking a step apart) and "Runs and invariants" (`Run`, `run_reachable`, the counter, the Core), renumbering 26-02 to 26-05 and their recall ids; (b) allow a second Stretch in chapter 26 for `holds_cycle` and `kills_wrong_end`, which brings 26-01-ex2 to about 15 minutes and the floor to about 47, still over; (c) accept a stated `minutes` below the floor for 26-01 until a pilot measures it. The chapter recommends (a).
