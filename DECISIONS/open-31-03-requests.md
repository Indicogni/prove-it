<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-31-03 Lesson 31-03: a misconception tag, a lab anchor, and a walk note

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator for §1; nothing blocking). Recorded 2026-12-02 by the 31-03 lesson builder.

## §1 Commit b tests M51 by local tags

**Evidence.** The 31-03 brief tags the wrong choices of commit b ("On natural numbers, is `a - b + b = a` true for all `a` and `b`?") with `misc=M51`. `site/lib/lint.mjs` (the placement check after the commit checks) then requires a placement `{ "lesson": "31-03", "note": "revisit" }` in `site/misconceptions/M51.json` and the same entry under 31-03 in `chapter.json`. The chapter brief forbids lesson builders to edit `site/`.

**What the chapter does now.** Choice x ("subtracting `b` and adding it back cancels, as in algebra") carries `misc=ring-knows-nat-sub` (the chapter's local tag, home lesson 31-03, whose truth is exactly the reveal), and choice z ("Lean refuses `a - b` when `b` is larger") carries `misc=nat-sub-errors` (01-02's local tag). `node site/build.mjs` reports no error for 31-03.

**Request (optional).** If the integrator prefers the registry ID: add `{ "lesson": "31-03", "note": "revisit" }` to `site/misconceptions/M51.json` and `{ "id": "M51", "note": "revisit" }` to the 31-03 entry of `chapter.json`, then change choice x to `misc=M51` in `lessons/03-the-algebra-toolbox-part-1.md`.

## §2 The bare tenths cannot be a territory-mode anchor

**Evidence.** `./prove dev labs 31-numbers-and-casts/examples/Territories` needs one closing candidate per anchor (DECISIONS/open-10-engine-requests.md §5.6). Probed on the pin: `(0.1 + 0.2 : ℝ) = 0.3` is closed by `norm_num`, `ring` and `linarith` (pinned in `demos/ToolsOverlap.lean`), and so are `((7 : ℕ) : ℝ) / 2 = 3.5`, `(0.1 + 0.2 : ℝ) ≠ 0.4` (`linarith` proves `≠` between numerals) and `(1000 : ℝ) < 2 ^ 10`. `(3 : ℤ) ∣ 2 ^ 10 - 1` is closed by `omega` and `norm_num`.

**What the chapter does now.** Anchor t5 is `(0.1 + 0.2 : ℝ) = 0.3 ∧ (7 : ℝ) / 2 = 3.5`: only `norm_num` closes it (`ring` leaves `True ∧ True`, `linarith` fails on the `∧`). The plain ring identity is replaced by `x ^ (n + 1) = x * x ^ n` (t2), which `linarith` cannot close. The lab data: one closer per anchor (t1 `linarith`, t2 `ring`, t3 `omega`, t4 `positivity`, t5 `norm_num`). The overlaps are taught in REASON from `demos/ToolsOverlap.lean`.

**Request.** None.

## §3 A walk with one GAP marker left

**Evidence.** With the reference solution as the learner file and one `-- GAP` marker appended to a solved line, `./prove check 31-03-ex1` prints "starter state not as expected: expected sorry …, got pass", not the "g1 still has its GAP marker" line of AUTHORING §7.6. `05-03-ex1` behaves the same way on this engine, so this is engine behaviour, not an item problem.

**Request.** For the engine owner, if the §7.6 wording is still wanted: report the marker by name when a file in starter state elaborates with no `sorry`.

## Integrator resolution, 2026-12-02

§1 closed as is: CURRICULUM.md places only M46 in 31-03, so commit b keeps the local tags `ring-knows-nat-sub` and `nat-sub-errors`; `node site/build.mjs` reports nothing for 31-03.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- The marker case (§2) is done (open-21-02-one-line-marker). No engine item open.
