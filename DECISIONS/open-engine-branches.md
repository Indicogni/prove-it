<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-engine Engine features for the branches and Mastery, and the requests they leave

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open question (integrator: schedule rows; site owner: two labs; owner: §7.8 wording). Not blocking for the engine: every feature below works and has selftest rows. Recorded 2026-12-01 by the engine owner.

## What landed (AUTHORING §16.1 feature table, rows "26-05" to "audit-tool")

| Feature | Where | Selftest rows |
|---|---|---|
| Math package: worker and clean grader with the math package's `LEAN_PATH` (read once with `lake env` in the engine checkout's `math/`), a setup message without Mathlib, at most `PROVE_MATH_JOBS` (default 2) math items at a time | `tools/Prove/Spawn.lean` (`mathLeanPath`, `pkgEnv`), `tools/Prove/Check.lean` (`runGrader`, `runJobs`) | 238 to 242 (a Mathlib exercise: reference passes, starter state, `sorry`, an axiom, a changed statement) |
| Math registries (`generated/tactics.math.json`: the 38 math tactics of the schedule; `generated/constructs.math.json`: the 29 items of its 9 math rows), and one availability for an entry of the same form in both registries (`ext`, `split`) | `tools/registry/{tactics,constructs}.math.json`, `tools/registry/math/`, `tools/Prove/Dev/Registry.lean`, `tools/Grade/Policy.lean` | through 238 to 247 |
| Kills items in the math package (check 11 accepts Mathlib's numeral and order instances, such as `Zero.toOfNat0`, as core classes) and the vacuity guard there | `tools/Grade/Vocabulary.lean` (`coreClassInstance`) | 243, 244 |
| Forbid by absence in the math package (narrow Mathlib imports) | existing check 10, now run with Mathlib | 245 to 247 |
| `./prove ai-check <file|folder> [--against CONTRACT.lean] [--spec S --impl I]`, and AI hand-off fixtures (`.lean.txt`, folders) | `tools/Prove/Cmd/AiCheck.lean`, `tools/Grade/Statement.lean` (`notationOnly`), `tools/Grade/Axioms.lean` | 248 to 252 |
| Free-file kernel replay (open-00-kernel-bypass-free-file request 2) | `./prove ai-check <file>` without a contract | 252 |
| `./prove deps <file> [--json]` and Blueprint Viewer data (`generated/deps/<key>.json`) | `tools/Prove/Cmd/Deps.lean`, `tools/Prove/Dev/Labs.lean` (`blueprintData`) | 253, 254 |
| `./prove dev names` and Name Forge data (`generated/names/<lesson>.json`) | `tools/Prove/Dev/Names.lean` | 263 |
| Library variants (`libs`, check 19) | `tools/Prove/Check.lean` (`checkFileLibs`, `compileLib`), `tools/Grade/Env.lean` | 255 to 257 |
| `meta = "same-file"`: gaps of commands, learner syntax accepted by the graded worker, learner tactics as the `macro-defined` registry entry | `tools/Common/Gap.lean`, `tools/Prove/Check.lean`, `tools/Grade/Policy.lean`, `tools/registry/tactics.core.json` | 258 to 260 |
| `meta = "module"`: the item's files compiled as real modules, each graded with the modules it imports, and the course's fixtures run with initializers enabled | `tools/Prove/Check.lean` (`itemModules`, `moduleDeps`, `moduleFixtures`), `tools/Grade/Lint.lean` | 261, 262 |

The data formats the site reads are in `tools/ARCHITECTURE.md`, "Generated data" (Blueprint Viewer, Name Forge, `ai-check`, math registries). How items use these features is in the same file: §2 ("Math items", "Compiled course modules") and §5 ("Metaprogramming modes").

## Requests

### 1. Integrator: construct schedule rows for the metaprogramming chapters

Gate 43, Gate 44, `reflect` and `audit-tool` cannot pass check 12 today. The grading of their modes works (rows 258, 261 tolerate only check 12), but the planted references are refused for constructs and constants that have no schedule row:

- commands and their parts: `macro` (kinds `Lean.Parser.Command.macro`, `macroArg`, `macroRhs`, `macroTail`), `macro_rules`, `syntax`, `notation`, `infix`, `elab`, `elab_rules`, `initialize`, the tactic quotation `` `(tactic| …) `` (`Lean.Parser.Tactic.quot`);
- library constants a learner writes in them: the categories (`Lean.Parser.Category.tactic`, `Lean.Parser.Category.command`), `Lean.Parser.ident`, and the API of 44 and `audit-tool` (`Lean.logInfo`, `Lean.Elab.Command.liftCoreM`, `Lean.Elab.realizeGlobalConstNoOverloadWithInfo`, `Lean.MonadEnv.getEnv`, `Lean.TagAttribute`, `Lean.registerTagAttribute`, …), or `search = true` on those items;
- `do` notation is introduced at 02-06 only, and check 12 reports that the `mastery-math` path through 44-05 does not include it.

**Request.** Add rows for 43-01 to 44-05 (and the capstones' steps) for these items; the engine owner then registers each with a demo (`tools/registry/core/Constructs.lean`), as for every other row. The tactic side is done: `macro-defined` (43-03) is registered and covers every tactic a learner's file declares.

### 2. Integrator: `^` in the construct schedule

No construct row introduces `^` (`«term_^_»`), so check 12 refuses `(a - b) ^ 2` in a learner's proof on every path. Math items (31 on) and spine items that square things need it. **Request.** A row at the lesson that first uses powers (01 or 08 for core, 30-01 for the math paths).

### 3. Integrator and math chapter builders: Mathlib constants

Check 12 refuses a library constant no row introduces unless the item sets `search = true` (§3.7 rule 6). Mathlib items will name many lemmas. The planted forbid-by-absence item (row 245) sets `search = true`. **Request.** Decide per chapter which Mathlib names are introduced (rows) and which items set `search = true`; `./prove dev names <prefix>…` lists what a namespace holds on the pin.

### 4. Site owner: the Name Forge and Blueprint Viewer labs

The engine writes the data (formats in `tools/ARCHITECTURE.md`); `site/site.json` still lists both labs at phase 3. Each lab needs a `site/build.mjs` block (data copy, static fallback: a table of names; a list of declarations with their status per stage, or a generated SVG), a validator in `site/lib/labdata.mjs`, and a module in `site/assets/labs/`. That is more than the small change the engine owner may make in `site/`, so it is requested. Suggested behaviour: Name Forge shows a statement and its `type`, takes a guessed name, and answers from the `prefixes` lists (exists, with its type; deprecated, with the new name; does not exist); Blueprint Viewer draws `nodes` and `edges` of one stage with the status as the node style, and steps through `stages` with the `sorry` count.

### 5. Owner: AUTHORING §7.8 wording for `libs` and `meta = "module"`

§7.8 says `libs = ["Lib.v1", "Lib.v2"]` without the file layout, and `meta = "module"` without the fixtures' place. **Request.** Add: "each `libs` entry `M.vK` is the protected file `solutions/<item>/libs/M.vK.lean`, compiled as module `M` (the learner file writes `import M`); the course library's declarations are supplied text for check 12"; and "the fixtures of a `meta = \"module\"` item are `solutions/<item>/fixtures/*.lean`, each importing the learner's modules, with `-- @lesson NN-LL` for remediation; a gap of commands ships the placeholder `-- GAP`". §7.9 says `initialize` is allowed "in `Audit/Attr.lean` only"; the engine allows it in any region of a `module` item that holds no locked statement, because it cannot tell the attribute file by name in general. Rule whether that is acceptable.

### 6. Capstone builder (essentials): `ai-check` as evidence

`open-capstone-essentials-engine.md` §5 asked for this: `./prove ai-check capstones/essentials/impl/agent-handoff --against capstones/essentials/audit/contract/CONTRACT.lean` now names the native-decide axiom on `toClock_roundtrip` and reports no statement drift (the `1440 > minutes` against `m < 1440` difference is advice). **Request.** Add `"ai-check"` to `evidence` in `solutions/capstones/essentials/audit/VERDICTS.toml`, as that file proposed.

## Limits recorded

- `ai-check` on a folder checks each file on its own; an agent's reply split over several files is reported per file.
- Blueprint edges are the identifiers written in a declaration; a lemma that a search tactic or `simp` found is not an edge.
- In `meta = "module"`, the fixtures' findings are attached to the item's last file, and its raw log does not list them.
- The math registries are generated only where the math package is set up; elsewhere `dev tactics --check` and `dev constructs --check` say "not checked" for them.

## Engine size (owner ruling 0006 #24)

Measured after this round: see `AUDIT-LOG/engine.md`, entry "Branch preparation". The estimates recorded on 2026-12-01 for the features of this round were 300 (`ai-check --against`), 150 (`deps`), 150 (`dev names`), 100 (library variants), 200 (`meta = "module"`) and 40 (free-file replay).

## Site owner, 2026-12-02 (branch round): resolution

§4 landed: `site/assets/labs/name-forge.js` and `blueprint-viewer.js` (phase 0 in `site/site.json`), validators `checkNamesData` and `checkDepsData` in `site/lib/labdata.mjs`, static fallbacks (a table of statements, names, types and prefix families; each blueprint stage as layers of cards with status, uses and what a blocked card waits for), and the `:::deps <key> [stage=N]` directive. 30-03 now sets `lab: name-forge` (`lab_model: 30-03`, the Tactic Predictor stays as a second lab; minutes re-stamped to the new reading floor, 44) and 36-05 `lab: blueprint-viewer` (the Goal Tree became a `:::tree` figure in LAB). The /labs/ page names planned lessons (`planned` in `site.json`) when no built lesson uses a lab.

## Integrator, branch fixes (2026-12-02)

§2 resolved. `^` (`«term_^_»`) now has a math-package row at 30-01 on `math`, `math-express` and `mastery-math` (`generated/schedule.constructs.json`, registry entry `pow-math` with its demo in `tools/registry/math/Constructs.lean`), so check 12 accepts it in learner lines from 30-01 on every math path; the core paths keep 23-00/23-01. Learner walk: `30-03-ex2` with `rw [add_comm (b ^ 2) (a ^ 2)]` passes ("tactics within the 30-03 policy"). §3: the Mathlib names of chapters 30 to 36 have rows (see each chapter's request file); `search = true` stays only where finding a name is the task. Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1, engine half, **resolved 2026-12-08**: registry entries with demo regions, waiting for their schedule rows (`./prove dev constructs` lists them): `macro`, `macro_rules`, `syntax`, `declare_syntax_cat`, `notation`, `infix` (every mixfix form), `elab`, `elab_rules`, `initialize`, the tactic quotation `` `(tactic| …) ``, the term quotation `` `(…) ``, `(← e)`, ``` ``n ```, `m!`, and the attributes `@[deprecated]`, `@[reducible]`, `@[irreducible]`. Check 12 judges the parts of a command's signature (arguments, atoms, categories, precedences), the antiquotations of a quotation and the pieces of `s!`/`m!` with the command that holds them, and the `Lean.Parser.*` constants a signature names (the category `tactic`, the parser `ident`) are part of the command (`Grade.metaHolderKinds`, `metaSubKind`). The planted Gate 43 and `audit-tool` references now fail check 12 only on the command itself (row missing) and on the Lean API constants (rows, or `search = true`). The rows are the integrator's: one per lesson of 43-01 to 44-05 and the capstones' steps.
- Also landed for Mastery: the `closure` step of `mastery-math` (`Course.closeRequires`: 44-01 `requires` 02-06, so the math-express variant takes 02-06 before chapter 40; the planted `audit-tool` item no longer refuses `do`); a `dev gen` lint that refuses `example`, `#guard`, `#eval`, `#check` and `#print` in a `meta` item's hidden fragment, which check 16 cannot lock (`Prove.Dev.Gen.metaHiddenProblems`, red-team open item 3); selftest row 286 (a learner tactic that closes the hidden goals with `sorry` fails check 16).
- §5 stays the owner's (AUTHORING §7.8 wording).
