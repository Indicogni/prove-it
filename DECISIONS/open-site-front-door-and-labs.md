<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-site Site features before chapters 00 to 04: what to ratify, and what other owners need to do

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); §1 and §4 resolved 2026-12-01 by the owner (DECISIONS/0006 #25, #26); otherwise open question (integrator: data shapes; engine owner: the Spot the Plausible Proof generator; workflow owner: the labs job). Recorded 2026-11-30 by the site owner. Everything below builds, and `node --test site/test/*.test.mjs` passes (31 tests); the evidence is in `site/test/` and `site/test-fixtures/`.

## 1. New lesson syntax (`site/README.md`, "Syntax this generator settles")

| Syntax | What it does | Evidence |
|---|---|---|
| `:::lab goal-tree model=<states key> [dead=<key>@<anchor>]` | the Goal Tree lab (§10.5, Tier A): the generated tree grown one tactic at a time, a predict mode ("how many goals does it leave?"), any goal selectable to show its Lean text and the step that made it | fixture lesson, `site/assets/labs/goal-tree.js` |
| `:::tree <key> dead=<key>@<anchor>` | a wrong choice from another proof's states, grafted as a dead end | `open-05-tree-dead-end.md` |
| `:::lab evaluation-stepper model=<key>` | the Evaluation Stepper (§7.13, Tier B), model in `labs/models/evaluation-stepper/<key>.json` | fixture model `double.json` |
| `:::lab plausible-proof model=<key>` | Spot the Plausible Proof (§10.5, Tier A), data in `generated/labs/plausible-proof/<key>.json` | fixture data from real `./prove` runs |
| `{{time NN code\|math\|both}}` | a chapter's generated core time for one lens | `open-05-readme-times.md` |
| `{{fact <key>#<anchor> line}}` | the engine's new `line` fact | `open-05-engine-requests.md` §5.5 |

Course labels (`-- @at s1 -- @safe`) now render as badges and never reach displayed or copied code. A `-- @shipped` marker (the engine's, on a GAP open line) is not a course label and stays visible, because the learner meets it in the file.

**Request (integrator):** ratify these, or name the change; chapter builders should not rely on them before that.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #25).** Ratified: the six forms above are in AUTHORING §3.2 (the `:::lab` and `:::tree` rows, `{{time}}`) and §9.1 (the `line` fact). Chapter builders may rely on them.

## 2. Data contracts other owners write (`site/lib/labdata.mjs`)

**Evaluation Stepper model** (hand-written, Tier B): `{ v: 1, source, defs: [name], open?, traces: [{ id, title, binders?, type?, frames: [{ expr, why? }], stuck?: { claim, why, out } }] }`. `source` is the committed `.lean` file that defines `defs`; the build rejects a def with `termination_by`, `decreasing_by`, `partial` or `@[implemented_by]` (§7.13). `stuck.out` is a `generated/out/` key whose file holds Lean's real `rfl` failure (the fixture's is `demos/ZeroAddStuck`, "Tactic `rfl` failed: The left-hand side 0 + n is not definitionally equal to the right-hand side n"). `site/tools/evaluation-stepper-lean.mjs --run` writes one Lean file per model (the source, then `example … := rfl` for each pair of neighbouring frames, then `fail_if_success rfl` for each stuck claim) and elaborates it with `lean`; on the fixture: "7 frame pairs checked by rfl; 1 stuck claims fail rfl". A wrong frame and a stuck claim that checks both fail it (tried on a scratch copy).

**Request (workflow owner):** run `node site/tools/evaluation-stepper-lean.mjs --run` wherever `scripts/ci/truth-table-check.sh` runs (it needs the pinned `lean` on `PATH`, or the same `lake env` wrapper).

**Spot the Plausible Proof data** (Tier A): `{ v: 1, item, file, claim, lines: [{ n, text }], suspect: [{ lines: [n], why }], tags: [tag], tag, verdicts: [{ tool, says, flag }] }`. `tags` are from `site.json` `ai_tags` and include the answer `tag`; a `correct` item has no suspect lines; every verdict quotes a real tool run. The site fixture's copy is written by `site/test-fixtures/regen.mjs` step 3 from `generated/out/` (Lean's warnings) and `./prove axioms`; the flagged line and the tag are the fixture's own answer.

**Request (engine owner):** when the first chapter (03, per §16.1) needs one item, let `./prove dev labs` write this shape for an AI item: the lines of the fixture's theorems, the verdicts from the item's own run (`generated/out/<key>.txt`, `./prove axioms`, a failed witness or kill), the tag from `chapter.json` `ai[].tags`, and the suspect lines from the item (its `ANSWER.md` or a sidecar the engine owner picks). If a different shape suits the engine better, change `checkPlausible` and the lab together; the site owner will follow.

## 3. Front door and paths

- Home page: tagline, long sentence, a generated example (a real proof from `site.json` `hero_example` and the goals after one step, from `generated/states/`), "Start in your browser" (chapter 00 when written, else the first written lesson, saying so), how a lesson works, the four personas (§2.6), "Choose your way in" (four questions: programming, proofs, goal, hours per week; the page suggests a path, a lens and the math fast lane), path cards, the course map with a path filter and every planned lesson.
- Path pages at `/paths/<name>/` (and an index at `/paths/`), one per path in `site/paths.json`, expanded as the engine expands them (`site/lib/paths.mjs` mirrors `Course.expand`), with lens rules for hours: first-time lessons count on the lens that lacks the background, and the Math lens takes the fast lane where a path offers it.
- Times: every published time is a sum of written lessons' generated minutes per lens. Where a path is mostly unwritten, the page states the lesson count and the binding 45-minute cap ("at most N hours of lessons"), never a hand-typed total.
- Storage: the answers to the four questions are never stored; "Make this my path and lens" stores only `path` and `lens` under `prove-it:v1`. Self-reported browser practice is `exercises[<id>].browser`, a new field inside an existing key (§10.8 lists the keys, not their inner fields).

**Request (integrator):** the `paths_info` and `personas` text in `site/site.json` describes the paths and personas in the site's voice; check it against `CURRICULUM.md` when a branch changes.

## 4. One deviation to rule on

§10.2 asks for a sticky repo strip. Below 760 px it is now static (it still starts collapsed), because on a phone the sticky strip covered Proof Theater's controls (`open-05-integrator-requests.md` §6.5). Above 760 px it stays sticky. **Request (owner or integrator):** accept, or ask for a different fix (for example, a strip that hides while a lab has focus).

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #26).** Accepted: below 760 px the repo strip is static (AUTHORING §10.2, amended).

## 5. Not done here

- The weekly live-link check (§10.6, §11) is a workflow; every link the build makes is already round-trip checked at build time (`decodeLiveLink`), and a source over 6,000 characters gets a `#url=` link to the raw file (`site.json` `repo_raw`).
- Quantifier Game, Mutation Arena, Name Forge and Blueprint Viewer are later features (§16.1); `site.json` keeps them at their phase, and the labs page says "In preparation".
- `NOTICE.md` needs the JuliaMono entry (`open-05-glyph-font.md`).
- The reference page now shows each registry entry's meaning, territory and failure, so the build runs the prose lint over that text (warnings only). Today it reports one line for the engine owner: `generated/tactics.core.json`, entry `exists`, territory "∃ goals with an easy remainder" ("easy" as a judgement, §2.8). Suggested: "∃ goals whose remainder a tactic can close".

## Integrator resolution (2026-12-01)

- **§2 (workflow): resolved.** `proofs.yml` runs `node site/tools/evaluation-stepper-lean.mjs --run` beside `scripts/ci/truth-table-check.sh` (three models, every frame pair checked by `rfl`).
- **§3: resolved as a standing check.** BUILDER-NOTES ("Schedule, checkpoint and CI conventions") tells the integrator to compare `site/site.json` `paths_info` and `personas` with CURRICULUM.md when a branch lands; checked today, they agree.
- **§5 NOTICE: resolved** (`open-05-glyph-font.md`).

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§5 (registry wording):** **Resolved.** `exists` territory reads "∃ goals whose remainder a tactic can close" (`tools/registry/tactics.core.json`; `generated/tactics.core.json` regenerated).
