<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The site generator

`site/build.mjs` turns the course repository into the static site at `/learn/prove-it/` (AUTHORING §10). It is a port of the TLA+ course's generator: Node 20 or newer, no npm runtime dependencies.

| Command | What it does |
|---|---|
| `npm run build` | builds the repository into `dist/` (`dist/learn/prove-it/**`, `dist/404.html`, `dist/_headers`, `dist/_redirects`); exit code 1 on any lint error |
| `npm test` | the library and whole-build tests in `site/test/` |
| `npm run build:fixture` then `npm run serve:fixture` | builds the fixture lesson into `dist/fixture/` and serves it with the real headers at `http://127.0.0.1:8791/learn/prove-it/98-fixture-every-block/01-every-block/` |
| `node site/tools/truth-table-lean.mjs > T.lean && lean T.lean` | the Truth Table cross-check CI runs: one `decide` example per shipped formula |

The fixture under `test-fixtures/course/` uses every block, directive and substitution once. It is the working example of the syntax in AUTHORING §3.2. Its `generated/` data is written by the course engine (`node site/test-fixtures/regen.mjs` runs `./prove --root site/test-fixtures/course dev facts` for facts, states and outputs, and `./prove goals --json` for the Tactic Predictor outcomes). A facts shard keeps its entries under a `facts` table next to its header fields; the generator also reads the older flat form.

## Where things live

- `lib/md.mjs`: the markdown subset, directives, data blocks and `{{…}}` substitutions.
- `lib/lint.mjs`: front matter against `chapter.json`, lesson anatomy, prose, hand-typed Lean output, built HTML and JS, byte budgets, tokens.
- `lib/lean-highlight.mjs`: build-time Lean highlighting and glyph readings (also shipped to the browser).
- `lib/state-parse.mjs`, `lib/goal.mjs`, `lib/figgen.mjs`: proof states (§9.2), their Infoview rendering, figures and the Goal Tree.
- `lib/prop.mjs`, `lib/labdata.mjs`: the Truth Table parser and the lab data contracts.
- `lib/livelink.mjs` with `lib/vendor/lz-string.mjs`: live.lean-lang.org links (§10.6).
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
