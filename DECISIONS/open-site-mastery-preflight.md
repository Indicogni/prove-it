<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-site Mastery pre-flight: what the site has for chapters 40 to 46, and what it asks of others

Status: engine side triaged 2026-12-08 (§4.3 resolved, last section); site work resolved 2026-12-08 by the site owner (§1 to §3); open requests for the integrator (§4.1), the engine owner (§4.3) and the owner (§4.4). Not blocking for any chapter. Recorded 2026-12-08 by the site owner, before Phase 4 starts.

## 1. Site requests triaged

Every `DECISIONS/open-*.md` request addressed to the site owner was read. All but the ones below already carried a site owner resolution.

| Request | Outcome |
|---|---|
| `open-22-time-and-long-goals.md` §3 | resolved (long-goal warning per declaration, one per lab; `lint-allow: long-goal`) |
| `open-23-00-placement-third-commit.md` | site half already landed with `open-35-00-placement-commits.md`; marked |
| `open-09-tree-case-blocks.md` | site half resolved by `open-08-03-goal-tree-case`; re-measured and marked |
| `open-36-requests.md` §1 | `part` optional when `chapter.json` has none; needed by every Mastery README, whose `chapter.json` has no `part` |
| `open-30-requests.md` §6 (I95 hierarchy-slice renderer) | still not built: optional, and no Mastery chapter places I95 |
| `open-site-math-express-budget.md` | an owner question; nothing for the site to build |
| `open-32-05-setoid-registry.md` (filed during this round) | resolved: `constructIndex` merges a constant's introducing lessons across registries |

## 2. What Mastery needs from the site, checked against CURRICULUM.md

- **Labs.** Every Mastery `chapter.json` lists `labs: []`, and CURRICULUM.md names no lab line for chapters 40 to 46. The labs their lessons mention exist and are phase 0 in `site/site.json`: Spot the Plausible Proof (45-03), Blueprint Viewer and `:::deps` (blueprints in 42-05), Proof Theater, Goal Tree and Tactic Predictor.
- **Blocks.** `:::built-but`, `:::not-proved scope=system` (the lint requires it of chapter 45), `:::read-the-error`, `:::deeper`, `{{date build}}` (45-01's dated survey), `{{version lean}}`, `lane: bridge` with `for_paths` (40-00, 41-00), `track: mastery`, `branch: mastery` and `block: mastery` all render and lint today.
- **Pages** (AUTHORING §16.1 step 16), added in this round:
  - `/drills/` from `drills/README.md` (optional), `drills/reps/<rep>/` and `drills/mastery/D<n>/` with `software/` and `math/` variants and their twins. A drill's time is the longer variant; a drill README has no `minutes`. Short URLs `/x/D1`, `/x/D1-software`, `/x/D1-software-twin`; the Mastery path pages link it with its time and count it in the time budget. Until a drill is written the paths say "in preparation".
  - `/mastery/` (§5.3): for each Mastery path, every gate on the route, the checkpoints, the branch and metaprogramming capstones and the two mastery drills, marked from the `./prove progress` results imported on the progress page (a gate needs a pass with no hint 3 or 4 opened), and calibration over the last third of the path. Linked from the progress page and the Mastery path pages.
  - `/coverage/` ("Coverage and where next", §10.1): the chapters by block and the registry counts, generated; then `site/pages/coverage.md`, the areas the course leaves out with primary sources (see §4.4).
- **CP4.** A checkpoint's `software/` and `math/` variant folders are alternatives in its time, as twins are (`site/lib/sets.mjs`), and `timed_minutes` in `site/paths.json` shows as "Timed: 2 h, from `./prove check --checkpoint 4 --start`"; the build warns when the parts add up to more than that.
- **Capstones `reflect` and `audit-tool`** use the generic capstone page; nothing new is needed until their folders exist.
- **Not built, waiting for a data contract:** the four Mastery figures of form G (generated from Lean output): I31 (the motive error, 40-03), I120 (an import graph, 42-03), I127 (an `Expr` tree, 44-02), I164 (a heartbeat profile, 42-01). The chapter lead files the data each needs (a pinned output under `generated/out/`, or engine data such as `./prove deps` gives the Blueprint Viewer), and the site draws it, as it did for `:::instances` and `:::deps`.

## 3. Lint warnings

The build reported 145 warnings at the Phase 3 gate. Site-side fixes in this round:

- the long-goal warning of §1 (77 warnings became 2);
- the reading-time floor read every `band:` line of a number commit and the keys and tags of every commit (`id:`, `kind:`, `answer:`, `misc=…`), though a learner reads one band, as it already left out the per-choice `feedback:` lines; it now counts a commit's prompt and choice text only (`onClockWords`, test updated).
- the hand-typed-count lint read a code span that names something (`` `case1` ``, `` `h2` ``) as a number when a count word stood near it; a code span that starts with a letter is now a name (test in `site/test/mastery.test.mjs`).

What remains (52 warnings, 0 errors, on 2026-12-08, with the content owners' rounds of the same day and the `Setoid` fix of §4.2) is content advice for the content owners: 33 lessons whose `minutes` sit below the reading floor (spine lessons by 1 to 6 minutes, 26-01 by 12), 9 `close` bands that cannot fire, 8 slugs that end mid-phrase, 1 REASON beat over length, and the `:::steps` in 05-01 without a Proof Theater to link to.

## 4. Requests

### 4.1 Integrator: CP4's place on the Mastery paths

CURRICULUM §4.7 and AUTHORING §16.1 put CP4 after chapter 42 ("Checkpoint CP4 (`checkpoints/CP4-after-42`)", "40–42, CP4, 43–44"), and `site/paths.json` gives CP4 `after: "42"`. But both Mastery paths list `{ "chapters": ["40", …, "45"] }` before `{ "checkpoint": "CP4" }`, so the route, the path pages and `./prove next` place CP4 after chapter 45 (46 on the math path). **Request:** split the step into chapters 40 to 42, CP4, then 43 to 45 (46).

### 4.2 Withdrawn: `Setoid` on the math paths

The schedule already has a math row for `Setoid` at 32-05; the warning came from the site's registry index, which kept only the first package's introducing lessons for an undotted constant. Resolved in `open-32-05-setoid-registry.md`.

### 4.3 Engine owner: card IDs in `drills/CARDS.md`

`./prove dev gen` writes each card's heading as the lesson ID plus the card's `id`, but a card's `id` already starts with its lesson (`id: 00-01-a`), so the terminal copy reads `### 00-01-00-01-a`. **Request:** use the card's `id` as written (`tools/Prove/Dev/Gen.lean`, the cards gathered for `drills/CARDS.md`).

### 4.4 Owner: the coverage page's text

`site/pages/coverage.md` names, for each area the course leaves out, where it stops and the primary sources to go to next: *Mathematics in Lean* for linear algebra, calculus, measure theory and topology; Mathlib's overview and undergraduate list; *Functional Programming in Lean*; *The Lean Language Reference* and *Theorem Proving in Lean 4*; *Metaprogramming in Lean 4*; Dafny, Verus and Iris for program verification outside Lean; the Lean Zulip. **Request:** confirm the list, or name sources to add or drop, before Release 3. The weekly link check covers its links once it runs.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §4.3 **resolved 2026-12-08** (`Prove.Dev.Gen`): a card whose `id` already starts with its lesson is written under that `id` (`### 00-01-a`); `./prove dev gen` regenerated `drills/CARDS.md`, and `--check` is clean.
