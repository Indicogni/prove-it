<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-22-05 An experimental lesson: policy, rendering and banner

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner: §1 and the `dev gen` half of §2; site owner: the site half of §2 and §3). Blocking for the graded practice of the experimental lesson 22-05 only (`--reference` of `22-05-st` and `22-05-ex3`); not blocking for 22-01 to 22-04, the gate, the twin or any path, because no path includes 22-05 (AUTHORING §4.2, §12.10). Recorded 2026-12-02 by the 22-05 lesson builder.

## 1. Check 12 cannot decide a policy for a lesson on no path

**Evidence.** `./prove check 22-05-st --reference` on the repository:

```text
22-05-st  LatencyConditions.lean  (theorem inv_start, theorem inv_step, theorem inv_finish)
elaborated: no errors
goal not met: expected pass, got 1 failed check
  policy: course problem: lesson 22-05 is on no path, so its policy cannot be decided
```

`22-05-ex3` reports the same line. The cause is `tools/Grade/Policy.lean` (`checkPolicy`): it returns this finding whenever `pathsThrough` is empty, and every experimental lesson is on no path by design (`site/paths.json` excludes 22-05; `site/lib/paths.mjs` drops experimental lessons). The docstring of `availableOnEveryPath` in `tools/Common/Registry.lean` says an experimental lesson "is checked against course order", which the code does not do yet.

Spike on a scratch copy with 22-05 put on the software path (scratch only: `experimental: false`, `track: core`, `22-05` removed from the path's `exclude`): `22-05-st --reference` → "goal met: pass … tactics within the 22-05 policy"; `22-05-ex3 --reference` fails only on `vcgen invariants` ("unknown to the course registry"), which is the `vcgen` row of `DECISIONS/open-22-construct-rows.md`.

**What the chapter does now.** Both items ship. Their starters are in starter state as expected (`./prove check 22-05`), their learner walks were run on the scratch copy above, and their `check.toml` comments name this file. `./prove check 22-05-st --reference` and `22-05-ex3 --reference` report the policy line until §1 lands (and, for `22-05-ex3`, the `vcgen` row).

**Request.** Decide the policy of an experimental lesson as for a chapter-level item (`itemLesson` in `tools/Prove/Check.lean`): the policy at the chapter's last non-experimental lesson, on every path that includes that lesson, plus whatever the experimental lesson's own `introduces` and `constructs` add. That keeps the firewall one-way: an experimental lesson may use what the stable chapter introduced, and nothing stable can use what it introduces.

## 2. `lessons/experimental/` is not read

**Evidence.** AUTHORING §12.10 puts experimental lessons in `lessons/experimental/`. `site/build.mjs` reads only `<chapter>/lessons/NN-slug.md` (the loop over `ls(join(ROOT, ch.folder, 'lessons'))`), and `tools/Prove/Dev/Gen.lean` the same (`listDir (dir / "lessons")`). So `chapters/22-hoare-triples/lessons/experimental/05-leans-shipped-tools.md` is not linted, not rendered, and its commits and cards are not in `PREDICT.md`, `PREDICT-ANSWERS.md` or `drills/CARDS.md`. A scratch copy with the file also placed at `lessons/05-leans-shipped-tools.md` builds the page with no lint finding for the lesson (`node site/build.mjs --root <copy> --out <copy>/dist`).

**What the chapter does now.** The lesson lives where §12.10 says. It was linted and rendered through the scratch copy above.

**Request.** Read `lessons/experimental/*.md` as well, for lessons whose `chapter.json` entry sets `experimental: true`, in the site build, the lint and `dev gen`.

## 3. The banner

**Evidence.** §12.10 asks for "a banner generated from facts ('experimental in Lean {{version lean}}')". No directive or template does this; only the SPDX comment may come before `## RECALL` (`site/lib/lint.mjs`, "only the SPDX comment may come before ## RECALL").

**What the chapter does now.** The lesson opens `## RECALL` with a blockquote that uses `{{version lean}}` and `{{date build}}`, followed by figure I80.

**Request.** Render a banner from facts on every page whose lesson sets `experimental: true` (title strip or top of page), so the wording is the same on every experimental lesson; the lesson's own blockquote can then go.

## 4. Tier-1 cut: no Warm-up or Core in 22-05 (fixer round 1, 2026-12-02)

**Evidence.** Review round 1 noted that 22-05 has no Warm-up and no Core item; its practice is the read-the-state item `22-05-st` and the chapter's Stretch `22-05-ex3`. The course registry has no `vcgen` row (`DECISIONS/open-22-construct-rows.md`), and an item that counts toward progress may use only registered tools.

**What the chapter does now.** The cut is recorded here as AUTHORING §16.3 tier 1, item 8 (the experimental lesson 22-05, already optional): the lesson keeps its two off-the-clock items and no Warm-up or Core. The lesson stays blocking in `AUDIT-LOG/22.md` until §1 and §2 land.

**Request.** None beyond §1 and §2; when the `vcgen` row exists, a later round may add a Warm-up (the three obligations of a `for` loop, by hand) without changing any stable lesson.

## 5. Declared verdict until §1 lands (fixer round 2, 2026-12-02)

**Evidence.** `./prove check 22-05-st --reference` and `./prove check 22-05-ex3 --reference`, before this round, ended "goal not met: expected pass, got 1 failed check" with the one line "policy: course problem: lesson 22-05 is on no path, so its policy cannot be decided". That was the only failure of `./prove check chapters/22-hoare-triples --reference`. The outcome grammar of AUTHORING §7.8 has `policy <regex>`, and the engine accepts it as a `goal` (tried on a scratch copy first).

**What the chapter does now.** Both `check.toml` files set `goal = "policy lesson 22-05 is on no path"`, and each comment says why and points here. Both READMEs say that the engine cannot decide the policy yet and end "Done when: … prints "goal met: policy lesson 22-05 is on no path"". Now `--reference` on each prints "goal met: policy lesson 22-05 is on no path  (got 1 failed check)": every other check passes, and the policy is the one that fails. The chapter reference run ends "0 in starter state, 48 passed, 10 as expected, 0 not met".

**Restore table** (apply when §1 is resolved, and for `22-05-ex3` the `vcgen` row of `open-22-construct-rows.md` too):

| File | Now | Restore to |
|---|---|---|
| `chapters/22-hoare-triples/exercises/05-st-the-conditions-vcgen-wrote/check.toml` | `goal = "policy lesson 22-05 is on no path"` and its comment | `goal = "pass"` |
| `chapters/22-hoare-triples/exercises/05-ex3-peak-with-vcgen/check.toml` | the same | `goal = "pass"` |
| the two READMEs | the paragraph on the policy and the policy "Done when" line | `Done when: ./prove check <ID> prints "goal met: pass".` |

## Site owner, 2026-12-02 (branch round): resolution

Site half of §2 and §3 landed: the site build and its lint read `lessons/experimental/*.md` for `chapter.json` entries with `experimental: true` (a file there without the flag, or a flagged lesson outside the folder, is an error); every experimental page gets a banner from facts ("Experimental, off every path", the pinned Lean version, the build date), lesson lists label it, and it is left out of core times and the course map's dots. The lesson's own blockquote is removed, and the chapter README's 22-05 sentence now says the lesson is experimental and on no path. Still open: §1 (engine policy) and the `dev gen` half of §2 (`tools/Prove/Dev/Gen.lean`, engine owner).

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: resolved. An item of an experimental lesson is graded with the chapter's policy: the lesson is placed after the chapter's last non-experimental lesson on every path that takes it, so it sees what is available there plus what it introduces itself (`Prove.withExperimental`, selftest row 275). `vcgen` is registered at 22-05 (kind `Lean.Parser.Tactic.vcgenMacro`, version-scoped). Applied: 22-05-st and 22-05-ex3 have `goal = "pass"` again, and both pass `--reference`.
- §5: the 22-02 `decide_eq_true_eq` row is the integrator's (the registry entry exists).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 and the `dev gen` half of §2 done (`Prove.withExperimental`, row 275). No engine item open.
