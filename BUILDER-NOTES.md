<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Builder notes

What building chapter 05 (the reference chapter) taught, for every later chapter builder (AUTHORING §16.1 step 8). Sources: `AUDIT-LOG/05.md`, `DECISIONS/open-05-*.md` and the chapter files. AUTHORING wins where the two differ. Chapters 04 and 00 add their own sections when they are built.

## Standing rules

1. **Every starter outcome teaches something.** Each starter fails for the reason its `expect` names (`sorry …`, `unsolved`, a real error kind), never for a typo or a missing import.
2. **Every graded theorem has a witness or a stated reason.** Write the witness as an application of the theorem (`thm True False True (by decide) …`), never a bare `decide`. A vacuous or bare answer must fail.
3. **Nothing about Lean is typed by hand:** goals, messages, axiom lists, counts, line numbers, starter verdicts. If no generated source exists, write a demo first.
4. **No claim before its file compiles.** Elaborate every term, alternative solution and "this also works" in a scratch file before writing the sentence.
5. **Stay in your lane.** Never edit `tools/`, `site/`, global data or another chapter. Record what you need in `DECISIONS/open-NN-<slug>.md` and work around it without gaming a lint.

## Workflow that works

Run everything from the repository root. Timings are from the build machine, chapter 05 size.

| Step | Command | Time |
|---|---|---|
| Scratch copy for spikes, mutants, learner walks | `rsync -a --exclude .lake --exclude .git --exclude dist --exclude .prove-out ./ <scratch>/` | seconds |
| Grade on the scratch copy | `./prove --root <scratch> check <ID>` | ~1 s |
| Demos, examples, facts, states | `./prove dev facts --only NN` (then `--check`) | ~40 s |
| One lesson's starters | `./prove check NN-LL` → "4 in starter state, 0 passed, 0 not met" | ~1–2 s |
| One protected solution | `./prove check <ID> --reference` → "goal met: pass" | ~1 s |
| Whole chapter folder | `./prove check chapters/NN-slug` | ~12 s |
| Starters vs solutions, PREDICT, cards, output lints | `./prove dev gen --check` | <1 s |
| Lab data | `./prove dev labs --check` | <1 s |
| Site | `node site/build.mjs` (must say `lint: 0 errors`), `npm test` | <1 s |
| Look at it | `npm run serve`, then Chromium at 1280 and 390 px, light and dark | minutes |
| Everything CI runs locally | `scripts/ci/check-all.sh` (`--quick` skips the slow steps) | ~2 min 15 s |

Order:

1. **Policy spike first.** Before any prose, write a candidate reference for every planned exercise on a scratch copy and run `--reference`. It finds the tactics, constants and syntax your lesson budget refuses (05 found `nomatch h`, `+`/`<`, `Or.elim`, `.inl`). Move or change exercises then, not after the prose exists.
2. **Lead builds the shared base:** README, every demo with its `.check.toml`, `chapter.json` (`local_tags`), HINTS and CONCEPTS skeletons, facts. Lesson builders then work in parallel, one lesson each, plus one gate builder (gate, twin, review) and the AI items.
3. **Each lesson:** examples with anchors → `dev facts` → exercises (starter, `solutions/` mirror, `check.toml`, README, `EXPLAIN.md`, HINTS section) → lesson prose quoting only generated data → figure → AUDIT-LOG entry.
4. **Learner walk on a scratch copy for every exercise:** the solution as the learner file passes; the same file with one `-- GAP` left reports the marker; two plausible wrong answers fail with the error the lesson teaches.
5. **Integrator pass** across lessons (consistent EXPLAIN IT, cards, front matter vs `chapter.json`, IN YOUR EDITOR lines), then adversarial reader passes as programmer, mathematician and student, then a fixer round. Chapter 05 needed two review rounds and a third round to apply engine and site fixes. Plan for three.
6. **AUDIT-LOG entry per item**, with the exact commands run and their verdict lines, deviations from the brief, and what is still open.

## Patterns to copy

**COMMIT.** `chapters/05-connectives/lessons/03-false-has-no-constructors-not-p.md`, commits a and b.
- Choice: every wrong choice has `misc=` and a `feedback:` that explains the belief, not only "wrong".
- Number: `answer: {{fact <key>#<anchor> goals_after}}`; `other` band leads with the likeliest wrong count.
- Choices render as A–D, so a reveal names a choice by its text, never by its key.
- Remove giveaway words and the "longest answer is right" pattern. Vary the answer of number commits (not always two).
- Answerable from earlier lessons only. Use `misc=` local tags (`chapter.json` `local_tags`, shape `{tag, lesson, belief, truth}`) when no M-ID fits.

**Read the error.** Demo `chapters/05-connectives/demos/WrongSide.lean` with `WrongSide.check.toml` (`expect = "error type-mismatch"`), shown in 05-02 by `:::read-the-error 05-connectives/demos/WrongSide`. Four bullets: where Lean underlines (line from `{{fact <key> first_error_line}}`), what each phrase of the message means, the real cause (often a line earlier), the fix. A message kind missing from `generated/lean-kinds.json` is an engine request (05 got `anonymous-constructor`, `function-expected`, `rcases-failed`, `apply-failed`).

**Proof Theater with SAFE/CHOICE.** `chapters/05-connectives/examples/OrSwap.lean`: each step ends `-- @at s3 -- @choice` or `-- @safe`; the page shows badges and strips the labels from copied code. One `:::lab proof-theater` per lesson, equal to `lab_model`. Define SAFE and CHOICE on kinds of move, over every state ("keeps any provable goal provable"), and call a correct choice "a CHOICE that is harmless here". Contrast `right` (CHOICE) with `exact Or.inr hp` (SAFE: a wrong side fails on that line). Show a wrong branch with `:::tree <key> dead=<demo>@<anchor>` (05-02).

**Tactic Predictor.** Model `labs/models/tactic-predictor/05-connectives/demos/NotGoalMoves.json` (anchor plus candidates), data by `./prove dev labs`, embedded in 05-03 LAB.

**Lens blocks.** `:::two-handed math name="the divisor fork"` and `:::two-handed code name="the edit rule"` (05-02). Refer to each by its name only. Core comes in two variants of the same skill, `NN-LL-ex2` (code) and `NN-LL-ex2m` (math). Use `:::familiar code|math` around trunk paragraphs a lens may skim.

**Witness tied to its theorem.** `exercises/05-ex2-catch-the-clash/PolicyClash.lean`: the `apply locked_not_owner False False True` line is supplied outside the GAPs, each remaining hypothesis is its own GAP under a `·`, and `check.toml` sets `witness_applies = { locked_not_owner_witness = "locked_not_owner" }`.

**Exercise README.** Front matter (`id`, `tier`, `minutes`, `lesson`), the task in numbered steps, the file path, and a last line `Done when: ./prove check <ID> prints "goal met: pass".` Put doc comments above the GAP open marker, never inside the region. GAP comments are one-line goals; recipes go in hint 2.

**Gate and hidden fragment.** `chapters/05-connectives/gate/check.toml` (`axioms_by_name` for per-theorem allow-lists, `hidden = "Hidden.lean"`, `banned = "gate"`); `solutions/chapters/05-connectives/gate/Hidden.lean` starts `-- @fragment` and tags each check `-- @lesson NN-LL` for remediation. Six hand mutants under `solutions/…/gate/mutants/M1`–`M6`, each with `WHAT.md`, one per way to cheat (classical shortcut, extra hypothesis, `sorry`, declared `axiom`, out-of-budget tactic, library lemma). Copy each over the starter on a scratch copy; each must fail for its stated reason, and the reference must still pass. Never prove a gate statement, renamed or permuted, in any lesson, example or demo (`./prove dev facts` now flags it; mark a deliberate exception `-- @gate-leak-ok reason=…`).

**Review.** `chapters/05-connectives/review/`: exactly one flaw; `PR.md` confident and about 150 words; untrusted-fixture banner on the `.lean` file and `PR.md`; the flawed proof inside the GAP with ` -- @shipped` at the end of the open line (starter and solution); `expect = "unsolved"`.

**AI items.** `chapters/05-connectives/ai/2-vacuous/` (flawed) and `ai/1-needless-classical/` (correct; aim for 25–30 % correct across the course). README front matter `kind`, `verdict`, `tags`, `revealed_by`, `provenance`; the first prose line says the README is task text. Every file under `output/` opens with the banner in its own comment syntax and holds no URL, shell command, `IO` or `#eval`. No vendor or model names, including in `provenance.json`. Keep the assistant's theorem outside the GAPs (the overlay rule locks it) and have the learner prove a named copy. Turn off unused-hypothesis advice per name with `hypotheses = { off = [...], reason = "…" }`.

**Ends of REASON.** `:::not-proved` (40–120 words, its axiom list a `{{fact … axioms}}`), `:::paper`, and in chapters listed by §3.1 a `:::built-but` (05-05, `demos/Vacuous`).

**Overflow.** Depth that does not fit goes to `CONCEPTS.md` under "More from the lesson" (05-03, 05-05, 05-06), or into folds, which no longer count toward REASON.

## Frequent review findings, and how to avoid them

| Finding | What happened in 05 | Do this up front |
|---|---|---|
| Hand-typed output | Line numbers ("line 15, the `rcases` line"), "neither proof uses any axiom", "4 met" verdicts, output in CONCEPTS fences | Name lines by content or `{{fact <key>#<anchor> line}}`; axioms by `{{fact … axioms}}`; messages by `{{output}}`, `:::expected`, `:::read-the-error`; CONCEPTS/HINTS `text` fences must be substrings of `generated/out/` (`dev gen` lints it) |
| Terms before definitions | Course labels, starter-state wording, "atom", "witness", `a ∣ b`, `propext`, SAFE/CHOICE used before being defined | Define at first use, in one sentence. Give every symbol its reading and input on first use ("`∣` is read divides, typed `\mid`"). Run a student-reader pass that lists every undefined word |
| Missing illustrations | Review added I165, I166, I167, I168 after round 1 and 2 | Plan one concept figure per new connective or move before writing; every lesson with `introduces` or `constructs` needs an S or F figure (§3.6) |
| Exercise closable by an untaught move | `trivial` skipped the skill; `simp_all`, `not_or.mp`, `And.symm` closed gate laws; a bare `decide` passed a witness | `tactics_deny = ["trivial"]` where it hides the move (05-01-ex1, 03-ex1, 03-ex2m, 05-ex1); `witness_applies`; attack your own items with library lemmas and later tactics; check 12 now refuses unregistered constants (`Or.elim`, `And.left`, `h.left`; `h.1` is fine) |
| Too-long sections | All six REASONs ended at 1,583–1,599 words (cap 1,600); README 751 words (target 250–550); twin requirements 400 words | Draft REASON at 1,200. Move depth to CONCEPTS. Count with the build lint, not `wc` |
| Positional back-references | "the example above" next to lens pairs | Name each example; the lint (`site/lib/lint.mjs`, `POSITIONAL`) rejects "the first example", "the former" and similar |
| Prediction answered by the page | Proof Theater showed docstrings with the answer and maintainer notes | Write example and demo docstrings in learner voice: goal and question, no answer. Maintainer notes go in `.check.toml` comments |
| Imprecise mathematics | Modus tollens vs contraposition; "constructive" vs decidable excluded middle; soundness stated loosely | Have a mathematician pass check every logic claim; cite primary sources; read a source before quoting it |

Check reviewer suggestions before applying them: one suggested phrase in 05 held a banned phrase (§2.8), and a suggested two-world Kripke countermodel cannot work (three worlds needed). Record each deviation and its reason in the AUDIT-LOG.

## Figure craft that worked in both themes and at phone width

- Draw on a `viewBox` 300 units wide; 11 px text stays readable at 1:1 on a 360 px phone. Taller is fine; wider is not. A figure taller than 1.6 times its width (over about 480 units) gets the `fig-tall` class: no height cap, at most 22rem wide, so its text is never shrunk; a shorter one is capped at 34rem high.
- Use only classes from `site/assets/figures.css` (`fig-card`, `fig-goal`, `fig-label`, `fig-muted`, `fig-ink`, `fig-accent`, `fig-line`, `fig-fence`, `fig-safe-shape`, `fig-choice-shape`, `fig-arrow`, …). No `style=`, no `<style>`, no colours, no `fill=`. The inliner themes them.
- `role="img"`, `<title>` stating the claim (not the picture), a full `<desc>`, SPDX comment first. Under 30 KB; 05's are 3–7 KB.
- Colour is never the only signal: SAFE is circle plus word, CHOICE diamond plus word, failure is dashed plus a word ("dead end", "needs a classical principle").
- Draw concepts, not Lean behaviour. Goal states, trees, axiom lists and counts come from `:::state`, `:::tree`, `:::steps`; I12 was redrawn without Lean text for this reason. No figure prints a count.
- Centre labels with `text-anchor="middle"`; keep a label off arrows (I12's `rcases` label had to move beside its card). Keep text lines at least one font size apart; the build's `figureWarnings` now flags overprints (I165 had two lines 4 units apart).
- Every `:::figure` has `caption="What you're looking at: …"` (≤ 40 words) and a `misread=` taken from `figures/figures.json`. Register new figures in `figures.json` and `chapter.json` in the same change; a variant takes a new number or an `I<n>b` id.
- Check in the built page, not the raw SVG: Chromium at 390 and 1280 px, with `prefers-color-scheme` light and dark and with `data-theme` set; no sideways page scroll.
- Borrowed figures that do not exist yet (05 waits on I9 in 03, I21 in 02, I7 in 04, I149 in 03): leave the directive out and record the directive text and insertion point in DECISIONS. **Builders of 02, 03 and 04: draw these first**; `DECISIONS/open-05-integrator-requests.md` §4 holds the directives for 05.

## Lean and engine facts that cost time

- `Nat.dvd_trans`, `Nat.dvd_add` and `decide` on numeral divisibility depend on `propext`. Never write "uses no axiom" without the generated list.
- A `match` with a catch-all row after overlapping rows depends on `propext`; list the cases one by one in axiom-free gate definitions.
- `#guard_msgs` cannot capture `show_term`; pin `#print` of the proof instead.
- `nomatch h` is a term: write `exact nomatch h`. Write `Or.inl`, never `.inl`.
- Directives never nest: no `:::state` inside `:::reveal`; use `{{goals <key>@<anchor>}}` inline instead.
- `cases h with` and its alternatives are one step for the extractor; take states from the `rcases` version.
- `-- @readonly` demos (any tactic) may appear only in a hook, `:::preview` or `:::deeper`.
- `:::steps` warns unless a Proof Theater with the same model is on the page.
- `{{name}}` and `{{tactic}}` resolve only for registered entries; write unregistered names as code spans. New constants are proposals in `chapter.json` for the integrator. Chapters 01–04 need `rfl`, `trivial`, `id`, `Nat.succ` and similar registered before their items can be graded.

## Branch and Mastery engine features (engine owner, 2026-12-01)

The engine side of every §16.1 row from 26-05 to `audit-tool` is built; the formats are in `tools/ARCHITECTURE.md` and the record is `DECISIONS/open-engine-branches.md`. Planted examples of each are under `tools/selftest/course/`.

- **Math package.** Run `cd math && lake exe cache get` once (about 7 GB). Items under `math/` grade through Mathlib with no extra setting; at most two math items run at a time (`PROVE_MATH_JOBS`). Import the narrowest modules (`Mathlib.Basic.Real.Basic` gives `ℝ`; `Mathlib.Data.Real.Basic` is deprecated on the pin). `^` has a row at 30-01 on every math path, and chapters 30 to 36 have rows for the Mathlib names they teach; check 12 refuses every other Mathlib lemma name unless the item sets `search = true`, which an item keeps only where finding the name is its task.
- **Kills items over ℝ** work as in the spine; give the vacuity guard a family theorem or a `vacuity/ListsObjects.lean` refutation, since `decide` cannot refute over ℝ. **Forbid by absence:** `imports` lists exact modules (with `Init`); `./prove check <ID> --reference` fails the item if a forbidden name exists under them.
- **`./prove ai-check <file> --against CONTRACT.lean`** (26-05, branch capstones): the agent's file may use another namespace; `>` written for `<` is advice, not drift. `.lean.txt` fixtures are elaborated as copies, never in place.
- **Blueprint Viewer** (36-05, `blueprint`): a model `labs/models/blueprint-viewer/<key>.json` lists `stages` (files of the same development); `./prove dev labs` writes `generated/deps/<key>.json`. **Name Forge** (30): a model `labs/models/name-forge/<lesson>.json` lists `names` and `prefixes`; `./prove dev names` writes `generated/names/<lesson>.json`. The site labs themselves are requested (§4).
- **`libs` (42):** put each variant at `solutions/<item>/libs/<M>.<vK>.lean`; the learner file writes `import <M>`.
- **`meta` items (43, 44, `reflect`, `audit-tool`):** a gap of commands (`macro`, `elab`, `initialize`, …) ships the placeholder `-- GAP`. A learner's tactic is the registry entry `macro-defined` (43-03). In `module` items, module files sit in folders (`Audit/Attr.lean`) and the fixtures are `solutions/<item>/fixtures/*.lean`, each with `-- @lesson`. Check 12 refuses the metaprogramming commands until their schedule rows exist (request §1).

## Mastery pre-flight (engine owner, 2026-12-08)

- **Paths.** `mastery-math` through math-express takes 02-06 before chapter 40 (the `closure` step reads each lesson's `requires`); list any other lesson a Mastery lesson builds on in its `requires`.
- **Metaprogramming rows.** `macro`, `macro_rules`, `syntax`, `declare_syntax_cat`, `notation`, `infix`, `elab`, `elab_rules`, `initialize`, the quotations, `(← e)`, ``` ``n ```, `m!`, `@[deprecated]`, `@[reducible]`, `@[irreducible]` are registered and wait for their schedule rows (propose them in `chapter.json`). A signature's parts (`n:ident`, `: tactic`) are judged with the command. Lean API names need rows or `search = true`.
- **Hidden suites of `meta` items** state every check as a named `theorem`: `dev gen` refuses `example`, `#guard`, `#eval`, `#check` and `#print` there (a learner `macro_rules` could rewrite them). A learner tactic that closes a hidden goal with `sorry` fails check 16 (row 286).
- **`names_used`** reads the elaborated proof: dot notation counts, an unused `have` does not, `[["a", "b"]]` accepts either. **`constructs_deny_types = ["Filter.Tendsto"]`** refuses any constant the learner's declarations use whose statement mentions a listed constant; `constructs_deny_by_name` follows the learner's helpers.
- **Reviews whose flaw is the statement** may set `locked`: in starter state a `-- @shipped` header is judged against itself. `survives <Name>` tolerates a failed hidden check on `<Name>`.
- **Trust ladder (41-05).** `./prove doctor` says whether this machine has the sandbox; `./prove check <ID> --sandbox` runs `lake comparator` (core items); `./prove my-proofs export <dir>` gives a project `lake check` accepts. Quote comparator and `lake check` output only from generated or CI sources.
- **Gate 46 shape** (planted `46-02-ex1`, rows 289, 290): `libs` variants that import Mathlib compile through the math package; a hidden `#lint only docBlame in <Ns>` (with `import Mathlib.Tactic.Linter.Lint`) refuses a learner definition without a docstring. `-- @shipped` is for review and AI items only.

## Mastery fixes (engine owner, 2026-12-09)

- **Math-lens items of 40 to 45** resolve by ID from `math/chapters/4x-…/` and are judged on `mastery-math` only; `./prove check 45-05` and `./prove check 45` read both folders.
- **One toolkit by chapter 40.** `split`, `simpa`, `ext`, the cast tactics, `^` and `subst` are available on both Mastery paths: a core item counts the math registry's introduction of the same form. `grind`, `try`, `first`, `trace_state` and `rename_i` are still not on math-express.
- **Kernel refusals are axioms.** After the kernel refuses a theorem, Lean keeps it as an axiom; `./prove axioms`, check 9 and a demo's verdict now list it, as `#print axioms` does. A demo that pins a kernel error with `#guard_msgs` expects `axioms <Ns.name>`.
- **New `check.toml` keys and markers.** `constructs_deny = ["Lean.Elab.Tactic.*"]` denies a namespace, `constructs_allow` keeps names in it; `warnings = "deny-deprecated"`; a GAP open marker ending `-- @header-extras` lets the learner write a doc comment or attribute above the region's declaration header (the starter leaves them out). `tactics_require = ["cases-eq"]` asks for the named split (`cases h : e` or `rcases h : e`). Audit verdicts may grade a `tag` (`tag = ["…"]` in the protected file).
- **Check 11 objects.** A supplied object that a kill names is forbidden in learner definitions unless the vocabulary names it exactly (a setoid that `Quotient.lift₂` needs).
- **Error goals have hidden checks too.** An item whose goal is an `error` outcome passes only when its hidden checks pass.
- **Fixtures with sidecars inside an item folder** (an AI item's `output/`, a gate's `audit/`) are checked by `check --all` and get facts from `dev facts`. A sidecar's `imports` silences the import advice for those modules.
- **A supplied `def` whose value names a `learner_defs` definition** differs between challenge and solution in its reducibility height, which comparator compares: make it an `abbrev`, or put it in the learner's region.
- **New kinds:** `dependent-elimination`, `induction-index-not-variable`, `recursor-no-code`, `prop-large-elim`, `kernel-type-mismatch`, `monad-eval`, `not-defeq`, `lint-failed`. An `expect = "error unclassified …"` no longer matches a message that has a kind.

## Requests to the engine, site and integrator

- One file per topic, `DECISIONS/open-NN-<slug>.md`, with a `Status:` line and three parts: **Evidence** (command, output, file), **What the chapter does now**, **Request**. The owner appends a resolution; you append "Chapter applied" when you use it.
- Mark a request **blocking** only when it stops the definition of done (§16.2), and say so in the AUDIT-LOG.
- Expect turnaround within the round: 05 filed 16 files and got every engine and site item resolved in about a day. Do not wait idle; ship the workaround, keep a restore table (`open-05-integration.md` §1), apply it when the fix lands.

## Schedule, checkpoint and CI conventions (integrator, 2026-12-01)

- **Construct rows.** A new token needs a schedule row (`generated/schedule.constructs.json`), the same list in `chapter.json` and in the lesson's front matter, and a registry entry (engine). The fast-lane lessons 01-00 and 02-00 list the union of the lessons they replace (DECISIONS/0006 #3); `./prove dev constructs` repeats every replaced lesson's introduction there by itself.
- **What counts toward the six.** The registry's `counts` field. A family taught together counts once, on its first member: the comparisons on `<` (`≤`, `>`, `≥` do not count), the Boolean operators on `&&` (`||`, `!`), the projections on `.1` (`.2`). A literal counts with its type, which is a constant: `-x` and `string literal` do not count; nor does the product type `α × β`, a type former like `Option` and `List`.
- **Front matter.** Quote an item that starts with `#`, `@`, `{`, `*`, `%`, `!`, `|`, `>`, `&`, `[` or a backtick, or holds `,`, brackets or braces: `"⟨hp, hq⟩"`, `"{α}"`, `"#check"`. Both readers accept quoted items.
- **Checkpoints share one shape** (DECISIONS/open-CP2-requests.md §10): a states task is a graded item (`ANSWERS.toml` plus a locked proof, as CP2's `states/` and 08-04-st), not a self-checked answer file; README `covers` lists lessons (`[05-02, 06-04, …]`), because remediation links to lessons. Both checkpoints have this shape: a states task is `states/<k>-<slug>/` with the task README (`id: CPn-st<k>`), `attempt/<File>.lean` and its sidecar, a fix file with one GAP, `check.toml` and a learner `ANSWERS.toml`; the protected mirror holds `ANSWERS.toml` (a `lesson` per question, answers that are numbers or short terms), `EXPLAIN.md` and the fix's solution.
- **Attacks and evidence run in CI.** Every folder with a `WHAT.md` under `solutions/…/gate[/twin]/{mutants,cheats}/`, `solutions/…/exercises/<item>/cheats/`, `solutions/checkpoints/…/spec[/twin]/…` and `solutions/capstones/<name>/<part>/…`, and the same under `math/solutions/`, is copied over the starter and must be refused when any graded file of the part is not met (`node scripts/ci/gate-attacks.mjs [--core | --math]`, one scratch copy per run; in a `mutation` item only `cheats/` are attacks). A folder under `accepts/` is an honest variant that must pass (CP3-S's `%`-based page count). `node scripts/ci/referenced-items.mjs` runs `--reference` on every item a built lesson names and fails on check 12 or check 9; dated exceptions sit in `scripts/ci/referenced-items.exceptions.json`. A recorded gap starts its `WHAT.md` with `KNOWN SURVIVOR` and names the open request. Answer-key evidence lives in `solutions/**/residue/*.lean` or `solutions/**/*Evidence.lean`, which `node scripts/ci/evidence-check.mjs` checks. A capstone's `templates/*.lean` and `impl/**/*.lean` with a `.check.toml` sidecar are checked by `./prove check --all` (never by a learner's `--capstone` run); a hand-off verdict that rests on `ai-check` names a protected tightened contract (`reference_against`) and the line its output must show (`shows`), and the reply's run against the first draft is pinned in `node scripts/ci/handoff-replies.mjs`.
- **Shipped `check.toml` comments hold no answers.** Maintainer notes that name the flaw, the fix, a tactic line or which slot of an `either` pair is true go in the protected mirror (`node scripts/ci/answer-leak-lint.mjs`; checkpoints fail on it, gates are reported with `--gates`).
- **When a branch lands,** check `site/site.json` `paths_info` and `personas` against `CURRICULUM.md`.

## Time budget realities

- Authored minutes: `ceil(core words / 140) + 13` (Warm-up and Core) `+ 5` (EXPLAIN IT) `+ 3` (commit and lab). 05 lands at 36–41 per lesson, 225 for the chapter; core prose 2,038–2,715 words. 05-01 (41) is the first split candidate. No pilot has measured them yet; the 45-minute cap is on measured time.
- Prose fills to the cap. Every 05 REASON grew to the 1,600-word limit through review fixes; leave 300 words of headroom at first draft.
- The chapter took two days of parallel agent work: build, integration, two review rounds with fixes, and an engine-and-site follow-up round. Each round touched every lesson. Budget a full fixer pass per review round.
- Verification is cheap: a reference check takes about a second, `check-all.sh` about two minutes. Run it before every hand-off.

## Mastery fixes (integrator, 2026-12-09)

- **Rows on both Mastery paths.** A name a math path meets in a math-package lesson gets an `also_introduced_in` entry on the core row, scoped to `mastery-math` (41-00's quotient names at 32-05, the subtype names at 40-00). `split-check` compares a lesson's `constructs` with the schedule as sets, so such an entry may repeat names the lesson's own row has. A row's `lesson` may be a capstone step (`capstone-audit-tool`) for what only a capstone brief teaches.
- **Attributes** are listed by registry key (`attr-reducible`, `attr-deprecated`) in front matter and `chapter.json`, as 10-01 lists `attr-simp`; check 12 judges the parts of an attribute with it, by name.
- **Learner notation** may be used in the learner's own lines from 43-02 on (check 12 treats syntax the file declares like `macro-defined`).
- **Refusals name paths now.** A name introduced on some paths only is refused with the lesson that introduces it and the path that does not take it ("… so it cannot be used here: Mastery (mathematics) does not take it"), and with "your path" when the learner chose one; README prose need not explain path gaps.
- **Reps** are linked from the PRACTICE of the lesson their README names (`lesson:`) and from the path pages; no lesson line is needed.

