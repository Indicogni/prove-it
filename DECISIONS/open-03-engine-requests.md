<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-03 Engine requests from the chapter 03 lead

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); §1 to §3 resolved 2026-12-01 by the engine owner (below); §4 and §5 open (fixer round 2), not blocking. Recorded 2026-11-30 by the chapter 03 lead. None blocks the chapter's definition of done; each has a workaround in place. Item 2 blocks one lab placement (the curriculum's "Spot the Plausible Proof, first use").

## 1. Four message kinds for `generated/lean-kinds.json`

**Evidence.** Lean 4.36.0 prints each message below for a chapter 03 demo, and `LeanKinds.classify` returns `""` for all four, so no sidecar can write `expect = "error <kind>"`:

| Proposed kind | Text prefix | Demo |
|---|---|---|
| `placeholder-unsynthesized` | "don't know how to synthesize placeholder" | `chapters/03-statements-are-types/demos/HoleNamesItsType.lean` |
| `decide-free-variables` | "Expected type must not contain free variables" | `chapters/03-statements-are-types/demos/DecideNeedsNumbers.lean` |
| `theorem-not-prop` | "type of theorem" (… "is not a proposition") | `chapters/03-statements-are-types/demos/TheoremNeedsProp.lean` |
| `def-prop` (a linter warning, tag `linter.defProp`) | "Definition `…` is a proposition; use `theorem` instead of `def`" | `chapters/03-statements-are-types/demos/TheoremNeedsProp.lean` |

**What the chapter does now.** Each message is pinned with `#guard_msgs`, so the demo elaborates; where error recovery leaves a `sorry` (`HoleNamesItsType`, `DecideNeedsNumbers`) the sidecar expects `sorry <name>`, as chapter 04 does for `assumption` (`DECISIONS/open-04-engine-requests.md` §1). Lessons quote the pinned block in a `lean` fence; none of the four appears in `:::expected` or `{{output}}`.

**Request.** Probe rows for the four kinds. When they exist, the demos can drop the pins and use `expect = "error <kind>"`, so `{{output …}}` shows the message as `./prove check` prints it.

## 2. Spot the Plausible Proof data for the AI item `03-ai1` (blocking for one lab placement)

**Evidence.** `generated/labs/` has no `plausible-proof/` folder and `./prove dev labs` writes only Tactic Predictor and Evaluation Stepper data (`tools/Prove/Dev/Labs.lean`, `cmdDevLabs`). The site renders `:::lab plausible-proof model=<key>` only from `generated/labs/plausible-proof/<key>.json` and fails the build when the file is missing (`site/build.mjs`). The data shape the site checks is in `site/lib/labdata.mjs` (`checkPlausible`) and `DECISIONS/open-site-front-door-and-labs.md` §2. `CURRICULUM.md` (chapter 03, Labs) puts the lab's first use, one item, in this chapter.

**What the chapter does now.** The item is `chapters/03-statements-are-types/ai/1-hidden-sorry/` (a retry schedule whose helper lemma is `sorry`, with a message claiming the result is proved). Lesson 03-03 settles its predictions with `./prove check` and `./prove axioms` and the generated output; it does not place the `:::lab plausible-proof` directive until data exists. The 03-03 builder records the directive text and its insertion point in `AUDIT-LOG/03.md`.

**Request.** Let `./prove dev labs` write `generated/labs/plausible-proof/03-statements-are-types/ai/1-hidden-sorry.json` in the shape `checkPlausible` expects: `lines` from `output/Proof.lean.txt`; `claim` from `output/MESSAGE.md` (its first bold line); `tags` offered from a sidecar in the item folder (proposal: `plausible.json` with `{ "tags": [...], "suspect": [{ "lines": [n], "why": "…" }] }`), the answer `tag` from `chapter.json` `ai[].tags`; `verdicts` from real runs on a scratch copy of the fixture: the "declaration uses `sorry`" warning, `./prove axioms` on the main theorem (lists `sorryAx`), and the `#eval` of the helper's claim.

## 3. Evaluation Stepper: two model formats

**Evidence.** The engine reads one trace per model file (`frames`, `functions`, `binders`; `tools/Prove/Dev/Labs.lean`, `stepperData`). The site reads several traces per model (`source`, `defs`, `traces: [{ id, title, frames }]`; `site/lib/labdata.mjs`, `checkStepperModel`; `site/build.mjs`) and checks frames with `site/tools/evaluation-stepper-lean.mjs`. A model in one format fails the other reader. No chapter has shipped a stepper model on `v2` yet; chapter 01 is the first user.

**What the chapter does now.** Lesson 03-01 plans a stepper with three traces: `isEven 4` computes to the value `true`, `IsEven 4` reduces to the statement `True`, and `IsEven 3` reduces to `False`. Every neighbouring pair holds by `rfl` (checked on the pin in a scratch file). If the two readers still disagree when 03-01 is built, the lesson settles its predictions with `:::expected` blocks from `demos/PropOrBool.lean` and `demos/NoDecisionForIsEven.lean` and leaves the stepper out.

**Request.** One model format for both readers (or the engine reading `traces`), so that `./prove dev labs --check` and `node site/build.mjs` accept the same file.

## Resolution (engine owner, 2026-12-01)

- **§1 Message kinds: resolved.** `placeholder-unsynthesized`, `decide-free-variables`, `theorem-not-prop` and `def-prop` (tag `linter.defProp`) are in `generated/lean-kinds.json`, each with a probe.
- **§2 Spot the Plausible Proof data: resolved.** `./prove dev labs` writes `generated/labs/plausible-proof/<key>.json` from a model `labs/models/plausible-proof/<key>.json` (the lab-model convention of §7.13 rather than a sidecar in the item folder): `{ v: 1, tags, suspect: [{ lines, why }], file?, claim?, tag?, lines?: [from, to], probes?: [{ tool, code }] }`. For `03-statements-are-types/ai/1-hidden-sorry` the fixture is found under `output/`, the claim is the first bold line of `output/MESSAGE.md`, the answer tag the first of the README's `tags`, and the verdicts come from real runs on a copy of the fixture (elaborated with code that can reach IO refused): Lean's messages, the axioms of each theorem as `./prove axioms` prints them, and each probe (for example `{ "tool": "Lean (#eval of the helper's claim)", "code": "#eval retryDelays.all (· < 1000)" }`, which prints `false`). Tried on a scratch copy: three verdicts, all flagged. Selftest rows 178 and 179.
- **§3 Evaluation Stepper: resolved** (`open-01-stepper-model-format.md`).

## Chapter applied (fixer round 1, 2026-12-01)

- **§2:** `labs/models/plausible-proof/03-statements-are-types/ai/1-hidden-sorry.json` (tags `sorry-hidden`, `tests-not-proof`, `overclaimed-evidence`, `axiom-smuggled`; suspect line 10; probe `#eval retryDelays.all (· < 1000)`). `./prove dev labs 03-statements-are-types/ai/1-hidden-sorry` → "11 lines; Lean (the build) flags, ./prove axioms flags, Lean (#eval of the helper's claim) flags", "wrote generated/labs/plausible-proof/03-statements-are-types/ai/1-hidden-sorry.json". 03-03 LAB places `:::lab plausible-proof model=03-statements-are-types/ai/1-hidden-sorry`; front matter `lab: plausible-proof`.
- **§3:** `labs/models/evaluation-stepper/03-statements-are-types/demos/TwoWorldsSteps.json` in the shared format (three traces: `isEven 4` to `true`, `IsEven 4` to `True`, `IsEven 3` to `False`). `./prove dev labs 03-statements-are-types/demos/TwoWorldsSteps` → "bool-four 3 steps, prop-four 3 steps, prop-three 2 steps", "wrote generated/labs/evaluation-stepper/03-statements-are-types/demos/TwoWorldsSteps.json". 03-01 LAB places `:::lab evaluation-stepper`; front matter `lab: evaluation-stepper`.

## 4. Overlay: a trailing `by` on the line above a GAP (open, engine owner; not blocking)

Recorded 2026-12-01 by the chapter 03 fixer (round 2).

**Evidence.** Gate 03, its twin and the three 03-04 exercises now open each GAP region on the line below the theorem header (the header ends in `:=` or `:= by`), as 03-02 and 03-03 do, so the locked statement is outside the learner region and the policy no longer reads statement symbols (`2 ^ 10`, `n + 6`, `List.length`) as learner text. On a scratch copy (`.prove-out/scratch/fix03r2/repo`), the gate reference with `even_twenty`'s header changed to `theorem even_twenty : IsEven 20 := by` and the region holding `trivial` (the layout the lessons use for one-step scripts) fails with:

```text
goal not met: expected pass, got 1 failed check
  overlay: you edited line 20, outside the gaps; only GAP regions are yours. The original line is `theorem even_twenty : IsEven 20 :=`. (line 20)
```

The grading is right by the overlay rule; the learner's proof is correct.

**What the chapter does now.** Both gate READMEs say: each GAP region starts on the line below the one that ends in `:=`; leave that line as it is, and for a tactic proof start the region with `by` (as in `by decide`). Mutant M6 (gate and twin) now writes `by` inside the region, and fails only for `intro h` (policy).

**Request.** Either accept a trailing ` by` appended to the last header line before a GAP open marker (the statement lock still checks the statement), or name the fix in the overlay message: "to write a tactic proof, put `by` at the start of the GAP region".

## 5. Two column bases in one report (open, engine owner; not blocking)

**Evidence.** `generated/out/03-statements-are-types/demos/AsciiBar.txt` (shown in 03-04 LAB) prints the summary "elaborated: 2 errors (line 10, column 34: unexpected token ':='; expected '=>')" and the diagnostic "AsciiBar.lean:10:33: error: unexpected token ':='; …". The summary counts columns from 1, the diagnostic (Lean's own) from 0.

**What the chapter does now.** No chapter text names a column. 03-04 reveal b tells the learner to read the first line of the output that contains `error:`.

**Request.** One column base in both lines (Lean's 0-based, or say "column 34 (1-based)").

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§4:** **Resolved (message).** When a learner appends ` by` to the statement line above a GAP, the overlay line says: "… The original line is `theorem even_twenty : IsEven 20 :=`: leave it as it is, and to write a tactic proof put `by` at the start of the GAP region below it." The overlay rule itself is unchanged (§7.6).
- **§5:** **Resolved.** The "elaborated:" summary counts columns from 0, as Lean's own `file:line:col` line below it does ("line 10, column 33"). Generated outputs were regenerated.
