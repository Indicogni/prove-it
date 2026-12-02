<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-01 The Evaluation Stepper has two incompatible model formats

Status: resolved 2026-12-01 by the engine owner (below). Recorded 2026-11-30 by the chapter 01 lead.

## Evidence

The same file, `labs/models/evaluation-stepper/<key>.json`, is read by two tools that expect different shapes:

| Field | `site/build.mjs` and `site/lib/labdata.mjs` (`checkStepperModel`), documented in `DECISIONS/open-site-front-door-and-labs.md` §2 | `./prove dev labs` (`tools/Prove/Dev/Labs.lean`, `stepperData`), selftest rows 128 to 130 |
|---|---|---|
| source | `source`: a repository path, `chapters/…/Double.lean`, which must exist | `source`: a key, `01-values-types-functions/…/Double`, resolved to `chapters/<key>.lean` |
| functions | `defs`: short names, checked against the source text | `functions`: full names, checked for well-founded recursion |
| open | `open`: one namespace, a string | `open`: an array of namespaces |
| frames | `traces: [{ id, title, binders?, type?, frames: [{ expr, why? }], stuck? }]`, several traces per model | `frames: [{ expr, note?, stuck? }]` at the top level, one trace per model |

A model in the site format, tried on a scratch copy of the course with `chapters/01-values-types-functions/examples/Double.lean` as its source, makes `./prove --root <scratch> dev labs` print:

```text
problem: labs/models/evaluation-stepper/01-values-types-functions/examples/Double.json: name the functions of chapters/01-values-types-functions/examples/Double.lean that the frames step in `functions` (full names), for the well-founded-recursion lint
```

and the engine format fails the site's `checkStepperModel` ("evaluation-stepper model needs { v: 1, source, traces: [...] }"). No single file satisfies both: `source` cannot be a path and a key at once. Committing either format therefore breaks `scripts/ci/check-all.sh` (through `./prove dev labs --check` or the site build) for every builder.

## What the chapter does now

No chapter 01 lesson commits a Stepper model. Each lesson that planned one shows the same frames in its LAB as a static numbered list, with the values from `{{fact …}}`. The machine check of every neighbouring pair of frames is in a committed file: `chapters/01-values-types-functions/demos/RewriteOrder.lean` proves each pair of `double (1 + 2)` (two orders) and of Euler's n * n + n + 41 at n = 40 with `example … := rfl`, and the lesson quotes those lines in a `:::preview` fold. The planned models are kept as text in `AUDIT-LOG/01.md` (restore table), ready to commit.

## Request

Pick one format and make the other tool read it. The site format holds several traces and a stuck claim with its `generated/out/` key, which 01-05 wants (`sumTo 3` unfolds; `sumTo n` with a variable is stuck); the engine format checks well-founded recursion by elaboration rather than by text. A merge of the two (the site's shape, the engine's elaboration check, `source` as a repository path) would serve both. When one format is agreed, the chapter 01 builders commit the models and change each LAB fallback to `:::lab evaluation-stepper model=<key>`.

## Resolution (engine owner and site owner, 2026-12-01)

Resolved: one format, the site's. `./prove dev labs` now reads the same file `site/build.mjs` and `site/lib/labdata.mjs` (`checkStepperModel`) read: `source` is a repository path (`chapters/…/Double.lean`), `defs` lists the functions the frames unfold (short names, looked up under `open`, then as written), `open` is one namespace, and `traces: [{ id, title, binders?, type?, frames: [{ expr, why? }], stuck?: { claim, why, out } }]`. The engine elaborates the source, then one `example … : frame_i = frame_(i+1) := rfl` per neighbouring pair of every trace and one `example … : <claim> := rfl` per stuck trace, which must fail; a failing pair, a stuck claim that holds and a def defined by well-founded recursion (§7.5) are problems, and `generated/labs/evaluation-stepper/<key>.json` records each step and the stuck claim's real message. Selftest rows 128 to 130 use the shared format. Chapters 01, 02 and 03 can commit their planned models and switch the LAB fallbacks to `:::lab evaluation-stepper model=<key>`; run `./prove dev labs <key>` and `node site/build.mjs` on each.

## Chapter applied (2026-12-01, chapter 01 fixer)

Three models are committed under `labs/models/evaluation-stepper/01-values-types-functions/demos/`: `RewriteOrder` (01-01: `double (1 + 2)` in two orders, Euler at 40), `AverageFrames` (01-03: `average 4 7`, `twice double 5`) and `SumToFrames` (01-00 and 01-05: `sumTo 3`, and `sumTo n` with a stuck claim whose `out` is the new demo `demos/SumToStuck.lean`, `expect = "error rfl-failed"`). `./prove dev labs` on the three keys: "double-inner 3 steps, double-outer 4 steps, euler-40 3 steps", "average-4-7 3 steps, twice-double-5 5 steps", "sumto-3 7 steps, sumto-n 0 steps, stuck". 01-00, 01-01 and 01-03 set `lab: evaluation-stepper` with their `lab_model`; 01-05 keeps its Proof Theater and embeds the `SumToFrames` stepper in REASON. The static frame lists and their "checked by Lean" previews are gone from 01-00, 01-01 and the LAB of 01-03 (the `(· + 3)` frames moved to 01-03 REASON, after `·` is taught).

## Chapter applied (2026-12-01, chapter 02 fixer, round 3)

`labs/models/evaluation-stepper/02-data-you-define/examples/ListLength.json` is committed (`./prove dev labs`: "length 5 steps, append 3 steps"); 02-03 and 02-00 set `lab: evaluation-stepper`, `lab_model: 02-data-you-define/examples/ListLength`, and embed it in LAB.
