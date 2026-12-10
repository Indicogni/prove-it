<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-site The Mastery review's site items: what changed, and three questions

Status: open (owner: §2.1; checkpoint and curriculum owners: §2.2; integrator: §2.3). The site items are applied (§1). Recorded 2026-12-09 by the site owner.

## 1. Applied

| Item | Change |
|---|---|
| Drills page redirected to itself | `red` writes no row whose source is its target; the build fails on any `_redirects` row that loops or redirects a page it writes. `/learn/prove-it/drills/` serves 200 with no redirect (checked with `site/serve.mjs`). |
| Imported hint levels ignored | The import keeps each row's `hint`; a gate counts as "passed with help" when the imported row has hint 3 or 4 or hint 3 or 4 was opened on the site. An import sets the reader's path from the line's `path` when none is set. |
| "Where you are" ignored the path | `course.json` carries each path's ordered steps per lens (checkpoints, capstones and drills included) and what completes each set; the home page resumes along the reader's path, says when every step is done, and links Mastery readers to `/mastery/#<path>`. |
| Map filter hid chapters only | Every lesson row on the course map carries `data-paths`; a bridge lesson says "Bridge, Mastery (…) only". |
| No pager on checkpoint, capstone and drills pages | Each carries the lessons' path-aware Previous and Next (CP4 to 43-01, a Mastery capstone to the drills); when paths disagree, each path's next step is listed. |
| `path_choice` expanded to its first entry | One variant per base path with the closure, as the engine does; `/paths/mastery-math/` explains both routes and has a switch; `/mastery/` shows the items of the reader's base path (their choice, else their latest import's path). |
| Progress page counted 31 gates and 183 lessons | It counts the gates and lessons of the reader's path (and variant), links to `/mastery/`, and asks a reader with no path to choose one. |
| 22-05 row overflowed at 390 px | A row with a label puts it under the title below 600 px; the home page no longer scrolls sideways (headless-Chrome test). |
| Probes never recorded; CP4 label | See §2.2; CP4 reads "Checkpoint CP4 (take it timed: `./prove check --checkpoint 4 --start`)". |
| `/mastery/` placement | The reader's own section first, the other in a fold; Mastery path cards list "drills D1, D2". |
| Drills page text | One sentence about `drills/CARDS.md`; a part whose title starts with its id shows the id once; `drills/README.md`'s table lists rep-18 as "not open yet", as the page's list does. |
| Lab wording | Mutation Arena: "4 of 9 verdicts matched what you ticked (unticked means you expected it to survive)". Blueprint Viewer: one stage label. |

The four site requests in the same batch are resolved in their own files: `open-40-site-requests.md` §1, `open-42-deps-encoding.md`, `open-43-site-glyphs.md`, `open-CP4-requests.md` §3.

## 2. Questions

### 2.1 CP2 and the Mathematics express route (owner)

AUTHORING §5.3 item 2 lists "CP1, CP2, CP3-S or CP3-M, and CP4". Mathematics express has no CP2, so neither has the engine's third variant of Mastery (mathematics). `/mastery/` follows the route: through Mathematics express it lists CP1, CP3-M and CP4, and marks CP2 "through Core: Mathematics only". Rule whether a Mastery learner who came through Mathematics express owes CP2 (then the path needs a CP2 step for that variant), or amend §5.3 item 2.

The gate list follows one rule the site chose: a lesson the closure adds (a prerequisite of one Mastery lesson) does not bring its chapter's gate, so through Mathematics express there is no gate 09 (23 gates against 24). If the owner wants the closure chapters' gates too, the site changes `gateChapters` only.

### 2.2 Transfer probes (checkpoint and curriculum owners)

§5.3 item 5 asks the page to show delayed-transfer accuracy (checkpoint probes) beside first-attempt accuracy. The site now records it the only way it can: each checkpoint page with `transfer/PROBES.md` offers "Right" and "Missed" for every `## Probe N`, after the reader checks the answer file; the note stays in the browser, and `/mastery/` shows "Delayed transfer, the checkpoint probes you recorded: k of n right" for the path's checkpoints. `./prove` still records nothing. CURRICULUM §4.8 says the probes are "done first, not recorded", and each `PROBES.md` says "Nothing here is recorded"; both remain true of `./prove`, but a reader may now note a result on the web page. Request: reword those lines (for example "`./prove` records nothing here; you may note each result on the checkpoint's web page"), or rule that the site should not offer the note and amend §5.3 item 5.

### 2.3 The engine's variant order (integrator)

The site treats a path's first variant as the path itself (its counts, pager and times), as `./prove path --list` prints it first, and stores the other variants beside it. If a later `path_choice` puts a different base path first, the site follows; nothing needs doing now.
