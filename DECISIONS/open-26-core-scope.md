<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-26 Core exercises and the eight-minute Core (integrator, owner)

Status: open: "Round 4 (Phase 3 content fixer, 2026-12-08): still the owner's", owner, 26-01 is stamped 45 minutes, below its reading-time floor of 57 (`node site/build.mjs`, 2026-12-09). Recorded 2026-12-02 by the chapter 26 fixer, round 1.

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

## Round 3 (fixer, 2026-12-02): the review accepts the split; the ruling is still the owner's

Status of this part: open, **blocking for release** of lesson 26-01, as in round 2. The round-3 review (site QA) found the same build warning, "minutes: 45 is below the reading-time floor of 57 (3398 on-clock words …)", and the triage accepted option (a) as its recommendation, together with the Core-size question of round 1 (recommended there: option (a) of round 1, a kills item may run to about twelve minutes when §5.1's floor needs it).

**Why the fixer did not split.** The finding's fix is addressed to the owner ("Owner rules option (a) … Also rule on the Core-size question"), and no ruling is recorded in `DECISIONS/0000`, `0006` or `0007`. A split renumbers 26-02 to 26-05, every exercise folder under them (`02-ex1` … `05-st`, with their `solutions/` twins, `generated/out/` keys, check ids and recall ids), and the references in 284 files across the repository (other chapters' `{{lesson 26-0x}}`, both branch capstones, `ai/byo/26-05/`, `ai/prompts/26-05.txt`, `site/misconceptions/M45.json`, `M65.json`, `M66.json`, `M94.json`, the lab model of `LeaderNotInductive`, `drills/CARDS.md`, `my-proofs-template/*/MILESTONES.md`, `scripts/ci/lib.mjs`, `CURRICULUM.md` §4.5), so it should start from a recorded ruling, not from a fixer's reading of a triage note.

**A rule the ruling must also settle.** AUTHORING §4.1 caps a software-branch chapter at five lessons plus the first-time `NN-00`. Chapter 26 has five (26-01 to 26-05), so option (a) makes six and breaks the cap. §3.4 says "a split that would break a cap moves a lesson to the next chapter's front or into `CONCEPTS.md`", and chapter 26 is the last software chapter (the next is Mastery 40). Option (a) therefore needs one of: (a1) a cap exception for chapter 26 (six lessons plus 26-00); (a2) the split with one lesson's depth moved to `CONCEPTS.md` to stay at five (no lesson of 26-02 to 26-05 is a good candidate: each carries a part of the gate); (a3) the split's second half, "Runs and invariants", taught as 26-02's opening, which pushes 26-02 (floor 45) over the cap in turn.

**Request (owner).** Rule (a1), (a2) or (a3), or option (b) or (c) of round 2; and rule the Core-size question of round 1. The fixer will apply the ruling in one pass (renumbering, `site/redirects.old.json` entries for the moved short URLs, recall ids, `generated/` regenerated).

## Round 4 (Phase 3 content fixer, 2026-12-08): still the owner's

Status of this part: open, **blocking for release** of lesson 26-01, as in rounds 2 and 3. The Phase 3 gate left "26-01 stamped below its reading-time floor" as open advice, with "re-time honestly or trim" as the fix.

**Evidence.** `node site/build.mjs` on 2026-12-08: "minutes: 45 is below the reading-time floor of 57 (3367 on-clock words at 200 a minute = 17, 2 commits x 1, 1 lab x 3, practice 30, EXPLAIN IT 5)". The site lint now counts only a commit's prompt and choices, so the on-clock count fell from 3,398 to 3,367; the floor is unchanged.

**Why neither fix applies.** Re-timing to the floor is refused by the build: `minutes` above 45 is an error (`site/lib/lint.mjs`, "minutes must be an integer from 1 to 45"). Trimming cannot reach it either: practice (30), EXPLAIN IT (5), the lab (3) and two commits (2) already sum to 40, which leaves 5 minutes, about 1,000 on-clock words, for RECALL, COMMIT, LAB and the whole of REASON (now 3,367). Folding that much would fold the lesson's core, which §3.2 forbids ("split, never compressed into folds a first-timer must open"). So the lesson keeps `minutes: 45` and the warning, and the split of round 2 option (a), with the cap question of round 3, is still the open ruling. Ruling 0006 #9 (09-04) is the nearest precedent: no split before a measurement, and the curriculum owner names the move that keeps the chapter cap.
