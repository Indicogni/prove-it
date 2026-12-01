<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02 What still stands between chapter 02 and its definition of done

Status: open. Items 1 and 2 are **blocking** (§16.2); items 3 to 6 are not. Updated by the chapter 02 fixer, round 1 (2026-12-01): §1 now points to the BLOCKING status of `open-02-registry.md`; §3 is rewritten with the corrected construct counts. Updated by the fixer, round 2 (2026-12-01): §1 brought up to date (4 of 22, two more rows); §3 adds `>>=` in 02-06 and `∘`, `|>` in 02-03. Recorded 2026-12-01 by the chapter 02 integrator. This file adds no new request: it collects the open ones, with one verification run that the owners can repeat, so that the chapter can close as soon as they land.

## 1. Construct and constant rows (engine owner and schedule owner; blocking)

Round 2 (2026-12-01): still blocking. The exact rows still missing are in the Status and "Still missing" sections of `open-02-registry.md`, and its "Round 2 walk" records the patched-copy run.

**Evidence.** On the real registry on 2026-12-01, `./prove check <ID> --reference` passes for 4 of the chapter's 22 graded items: `02-02-ex1`, `02-02-ex2m`, `02-04-ex2`, `02-06-ex1`. The other 18 fail only with `policy:` findings (for example "`z.re * w.re` is not part of the course yet … (construct `«term_*_»`)", "`Option.none` is not introduced in the course yet", "`code == 0` (`beq`) is not available yet at lesson 02-02: it is introduced in 03-01"). `02-00-ex2`, which passed in the integrator's run, regressed when fixer round 1 added the `MyNat.pred` GAP: it needs the `Option.some` and `Option.none` rows. On `.prove-out/scratch/02-fixer-r2/course`, patched with the 61 rows of `open-02-registry.md` by its recipe, all 22 print "goal met: pass (no sorry; axioms: none; definitions unchanged; hidden checks pass; constructs within the 02-0N policy)", and the solution of each of the 20 exercises and the review, copied over its starter, passes `./prove check <ID>` the same way.

**Request.** Register those 61 rows (the 01 rows as `open-01-construct-rows.md` places them). Round 2 added two: `Option.bind` and `do-doMatch` at 02-06, which honest answers to `02-06-ex1` and `02-06-ex2m` use. Nothing in chapter 02 changes when they land.

## 2. Front-matter spelling of three construct tokens (site and engine, or the schedule owner; blocking for "lint: 0 errors")

**Evidence.** `node site/build.mjs` and `./prove dev gen --check` report "`constructs` differs from chapter.json" for 02-01 (`{ x := … }`), 02-02 (`[a, b]`) and 02-05 (`deriving Repr, BEq, DecidableEq, Hashable`, `[C α]`). Neither front-matter parser accepts a flow-list item holding `,`, `[`, `]`, `{` or `}`, and `scripts/ci/split-check.mjs` ties `chapter.json` to `generated/schedule.constructs.json`, so the chapter cannot respell the token on its side alone.

**Request.** As `open-02-01-front-matter-constructs.md`, `open-02-02-front-matter-constructs.md` and `open-02-05-front-matter-and-figures.md` §1: accept quoted items in both parsers, or respell the tokens in the schedule data. Each lesson file names its restore line.

## 3. Construct counts of 02-01, 02-02 and 02-06 (schedule owner)

**Evidence.** `node site/build.mjs`: 02-02 "at most six new constructs per lesson, library constants aside (found 7, §3.7)"; 02-06 "(found 10, §3.7)". Round 1 checked the counts against what the lessons teach:

- **02-02** counts `:::deeper` (a lesson directive, not a construct) and `mutual` (shown only in a read-only demo inside a `:::deeper` fold). Remove both from the schedule row; the count is then 6 with `[a, b]` restored.
- **02-01** is at 6 only because `{ x := … }` cannot be written in front matter (§2). Restoring it makes 7. Merge `.1` and `.2` into one row (`.1`, `.2`, `.3` are one notation, positional projection), or move `open` to 01-06, where namespaces are taught.
- **02-06** lists `do` twice and counts `let` separately from `do` (`let x := e` and `let x ← e` are both `do` elements). Drop the duplicate `do` and merge `let` into `do`. `Id.run` and `StateT σ (Except ε)` now appear only in `:::deeper` folds (round 1 moved the `Id.run` block and the budget example there), so they can move to a later lesson or out of the counted list. Round 1 tried to drop the duplicate `do` in `chapter.json` and the front matter: `scripts/ci/split-check.mjs` then reports "02-06: constructs disagree with generated/schedule.constructs.json", so the change has to start in the schedule data; the chapter reverted it.

- **02-06, round 2.** `>>=` now appears only in a `:::deeper` fold ("bind as an operator"), with `parseLineBind`; the trunk runs `Option` → bind → `do` → `Except` → `StateM`. `>>=` can leave 02-06's counted constructs (move it to a later lesson, or keep it uncounted as a deeper-only notation).
- **02-03, round 2.** `∘` and `|>` appear only in the `:::deeper` fold "chaining functions" of 02-03 (and in a `:::preview` of 02-00, which no longer says that 02-03 uses them). They can leave 02-03's counted constructs. The front matter cannot drop them alone: `split-check` ties it to the schedule.

**Request.** Apply these changes to the schedule data (`generated/schedule.constructs.json` and the chapter rows), then the chapter copies them into front matter.

## 4. Figure I18 inside `:::deeper` (site)

`open-02-05-front-matter-and-figures.md` §2: directives cannot nest, so 02-05 lists I18 in front matter and leaves the directive out of the universes fold. The SVG is drawn.

## 5. The Evaluation Stepper (engine and site)

`open-02-requests.md` §7: 02-00 and 02-03 show the frames of `length [10, 20, 30]` as a numbered list beside `demos/LengthSteps.lean`, whose `rfl` lines check every frame. `lab: none` in both until `open-01-stepper-model-format.md` is resolved.

## 6. For the chapter 05 integrator (record)

I21 exists (`chapters/02-data-you-define/figures/I21-inductive-types-as-trees.svg`, four panels: `List`, `Nat`, `Or`, `False`), so the 05-02 and 05-03 placements that the 05 build warns about ("figures … differ from the register placements in chapter.json") can be applied from `open-05-integrator-requests.md` §4.
