<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The site generator

`site/build.mjs` turns the course repository into the static site at `/learn/prove-it/` (AUTHORING §10). It is a port of the TLA+ course's generator: Node 20 or newer, no npm runtime dependencies.

| Command | What it does |
|---|---|
| `npm run build` | builds the repository into `dist/` (`dist/learn/prove-it/**`, `dist/404.html`, `dist/_headers`, `dist/_redirects`); exit code 1 on any lint error |
| `npm test` | the library and whole-build tests in `site/test/` |
| `npm run build:fixture` then `npm run serve:fixture` | builds the fixture lesson into `dist/fixture/` and serves it with the real headers at `http://127.0.0.1:8791/learn/prove-it/98-fixture-every-block/01-every-block/` |
| `node site/tools/truth-table-lean.mjs > T.lean && lean T.lean` | the Truth Table cross-check: one `decide` example per shipped formula (written for CI's labs job, which does not exist yet) |
| `node site/tools/evaluation-stepper-lean.mjs --run` | the Evaluation Stepper cross-check: every pair of neighbouring frames proved equal by `rfl`, every stuck claim shown to fail `rfl` (same status) |
| `PROVE=<prove shim> node site/test-fixtures/regen.mjs` | regenerates the fixture's `generated/` data with the engine (default `./prove`; `PROVE` points at another build, for example one made from a clean checkout) |

The fixture under `test-fixtures/course/` uses every block, directive and substitution once. It is the working example of the syntax in AUTHORING §3.2. Its `generated/` data is written by the course engine (`node site/test-fixtures/regen.mjs` runs `./prove --root site/test-fixtures/course dev facts` for facts, states and outputs, and `./prove goals --json` for the Tactic Predictor outcomes). A facts shard keeps its entries under a `facts` table next to its header fields; the generator also reads the older flat form.

## Where things live

- `lib/md.mjs`: the markdown subset, directives, data blocks and `{{…}}` substitutions.
- `lib/lint.mjs`: front matter against `chapter.json`, lesson anatomy, prose, hand-typed Lean output, built HTML and JS, byte budgets, tokens.
- `lib/lean-highlight.mjs`: build-time Lean highlighting and glyph readings (also shipped to the browser).
- `lib/state-parse.mjs`, `lib/goal.mjs`, `lib/figgen.mjs`: proof states (§9.2), their Infoview rendering, figures and the Goal Tree.
- `lib/prop.mjs`, `lib/labdata.mjs`: the Truth Table parser and the lab data contracts.
- `lib/livelink.mjs` with `lib/vendor/lz-string.mjs`: live.lean-lang.org links (§10.6), including the browser versions of Essentials practice items.
- `lib/registry.mjs`: the tactic and construct registries as `{{tactic}}`, `{{name}}` and the reference page read them (engine ids, schedule display names, the `<;>` and `·` aliases).
- `lib/paths.mjs`: `site/paths.json` expanded the way the engine expands it, and the lens rules for generated hours.
- `assets/pages.css`: the home page, path pages, start, reference, labs, review and progress (lessons never load it). `assets/fonts/`: Prove It Mono, a renamed JuliaMono subset under the SIL OFL (its README has the provenance).
- `assets/`: `course.css` (≤ 20 KB), `figures.css` (the Lean visual grammar, lesson components), `theme.js`, `course.js`, `labs/`.

## Syntax this generator settles where §3.2 is silent

These need a DECISIONS entry before chapter builders rely on them.

- `:::two-handed code name="…"` and `:::two-handed math name="…"`, placed next to each other, form one two-handed pair (§2.7). The lens switch puts its own side first. A lone or same-lens block fails the build.
- `:::built-but [<out-key>] prompt="…"`: the optional key shows the build output; the body is the explanation, folded until the learner has predicted.
- `:::read-the-error <key>`: the body is the annotation ("how to read it").
- `:::state <key>@<anchor>` defaults to `after` (what the Infoview shows with the cursor at the end of the anchored line).
- `:::lab`, `:::steps` and `:::tree` take an optional body, shown above the lab or the steps.
- `:::did-not-show`, `:::doesnt-buy`, `:::tlc`, `:::lying` and `:::first-time` are retired and fail the build with the name of their replacement.
- A number commit's `answer:` must be a `{{fact …}}`.
- Course labels at the end of a Lean line (`-- @at s1 -- @safe`) render as a SAFE or CHOICE badge and are removed from every displayed, copied and linked copy of the code, including Proof Theater's source pane. The pane also leaves out `#guard_msgs` pins (the expected-message comment, the `#guard_msgs in` line and the command it guards).
- `:::tree <key> dead=<key>@<anchor>` grafts a wrong choice from another proof's generated states at the goal it acted on (matched by exact text) and draws it as a dead end. Every tree carries hypothesis deltas ("+ hp : p, − h") and ships in two layouts: layered above 760 px, indented below.
- `{{time NN code|math|both}}` is a chapter's generated core time for one lens; chapter READMEs, exercise READMEs and HINTS may use it.
- `{{tactic <name>}}` takes the registry id or the display name (`{{tactic <;>}}`); `{{name <Const>}}` takes a constant the construct registry lists. Both warn when the lesson comes before every introducing lesson.
- `:::lab goal-tree model=<states key> [dead=<key>@<anchor>]`, `:::lab evaluation-stepper model=<labs/models/evaluation-stepper key>`, `:::lab plausible-proof model=<generated/labs/plausible-proof key>`, `:::lab quantifier-game model=<labs/models/quantifier-game key>` (statements over `Fin k`, parsed and played by `lib/quant.mjs`; every truth value decided in Lean by `scripts/ci/quantifier-game-check.sh`) and `:::lab mutation-arena model=<generated/labs/mutation-arena key>` (written by `./prove dev labs`); their data contracts are in `lib/labdata.mjs` and `lib/quant.mjs`. A Tactic Predictor model may set `mode` to `rewrite` (predict the goal a rewrite leaves) or `territory` (pick the tactic that closes the goal).
- Figure IDs are `I<n>` or `I<n>b` (a variant), as `scripts/ci/split-check.mjs` accepts.
- Core prose and REASON word counts leave out the bodies of `:::fold`, `:::from-code`, `:::from-math`, `:::deeper` and `:::preview` (§3.2); the prose lint still reads them.
- A `text` fence in `CONCEPTS.md` or `HINTS.md` that looks like Lean output must be a verbatim part of a file under `generated/out/`.
