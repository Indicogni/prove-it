<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02-06 Lesson 02-06 (`do`, `Option`, `Except`, `StateM`): registry, schedule and site requests

Status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open. Section 1 extends the **blocking** registry request in `open-02-registry.md`; sections 2 to 5 are not blocking. Recorded 2026-12-01 by the 02-06 lesson builder. Site requests resolved 2026-12-01 by the site owner (4, 5; a note under each).

## 1. One more construct row: `doIfProp` (engine and integrator; blocking with `open-02-registry.md`)

**Evidence.** On a scratch copy patched with every row of `open-02-registry.md` (its recipe), `./prove --root <scratch> check 02-06-ex2 --reference` and `… 02-06-ex2m --reference` each fail with one finding:

```text
policy: `k == ""` is not part of the course yet, so it cannot be used here (construct `Lean.Parser.Term.doIfProp`) (line 33, ParseConfigLine.parseLine)
policy: `b == 0` is not part of the course yet, so it cannot be used here (construct `Lean.Parser.Term.doIfProp`) (line 25, GcdLog.gcdSteps)
```

An `if` inside a `do` block records the condition under the kind `doIfProp` as well as `doIf`. With the row below added, all three 02-06 references print "goal met: pass (no sorry; axioms: none; definitions unchanged; hidden checks pass; tactics within the 02-06 policy)".

**What the chapter does now.** Nothing changes in the files; the AUDIT-LOG entry lists this finding with the others from `open-02-registry.md`.

**Request.** Add to the registry proposal:

```json
{"id": "do-doIfProp", "name": "do", "kind": "Lean.Parser.Term.doIfProp", "lessons": ["02-06"]}
```

A learner who writes `match … with` inside a `do` block (a plausible wrong answer to `02-06-ex2`) also meets `Lean.Parser.Term.doMatch`, which has no row. The course does not need it in a reference; register it with 02-06 if the integrator wants `match` inside `do` to be allowed there.

## 2. The 02-06 schedule row has ten counted constructs (integrator)

**Evidence.** `node site/build.mjs` reports `chapters/02-data-you-define/lessons/06-effects-as-values-option-except-state.md:1 at most six new constructs per lesson, library constants aside (found 10, §3.7)`. The lesson copies `constructs` from `chapter.json` exactly (split-check ties them): `[do, ←, return, let, do, Id.run, Option, Except, StateM, StateT σ (Except ε), >>=]`. The lint treats only dotted names as library constants, so `Option`, `Except` and `StateM` count, and `do` is listed twice. The same lint error appears on 01-02, 01-03, 01-06 and 02-02, so this is a schedule-level question.

**What the chapter does now.** The lesson keeps the schedule's list (the error stays on the build until the row changes). The lesson teaches `do`, `←`, `return`, `let` inside `do`, `Id.run`, `Except`, `StateM`, `StateT σ (Except ε)` and `>>=`, and uses `Option` from 02-02.

**Request.** Drop the duplicate `do` and drop `Option` (introduced at 02-02), and either let the lint treat undotted library type names (`Except`, `StateM`, `Option`) as library constants, or move `StateT σ (Except ε)` to `:::deeper`-only status. Six counted constructs would then remain: `do`, `←`, `return`, `let`, `StateT σ (Except ε)`, `>>=`.

## 3. `>>=` in front matter must be quoted (record for builders; engine optional)

**Evidence.** `./prove dev gen --check` printed "front matter does not parse" for this lesson while `constructs` ended with a bare `>>=`. `tools/Common/FrontMatter.lean` rejects a scalar that starts with `>` (also `{`, `&`, `*`, `|`, `!`, `%`, `@`, backtick). Written `">>="`, both `dev gen` and the site parse it, and split-check agrees with `chapter.json`.

**What the chapter does now.** The lesson writes `">>="`. 02-01 (`{ x := … }`) and 02-05 hit the same parser rule; any lesson listing `|>`, `>>=`, `{ … }` or `@f` needs the quotes.

**Request.** Optional: say so in AUTHORING §7.3, or have the parser accept those characters inside a flow list.

## 4. `←` is read aloud as "from (rewrite right to left)" inside `do` (site)

**Evidence.** `site/lib/lean-highlight.mjs` lists `['←', '\\l', 'from (rewrite right to left)']`. In the built 02-06 page (Chromium, 390 px), every `let x ← e` in a `do` block carries the hidden text "from (rewrite right to left)". In a `do` block `←` means "run this step and bind its result"; there is no rewrite.

**What the chapter does now.** The lesson gives the reading "from" in its prose at first use (`\l`).

**Request.** Read `←` as "from" in general, and add "(rewrite right to left)" only inside `rw [← h]` (after `rw [`, `rewrite [`, `simp only [` and the like).

**Site owner, 2026-12-01: resolved.** `←` reads "from" in general, and "from, rewriting right to left" only inside the brackets of `rw`, `rewrite`, `rwa`, `simp` and their variants (`readingAt` in `site/lib/lean-highlight.mjs`).

## 5. Lesson titles with backticks render the backticks literally (site)

**Evidence.** The built 02-06 page's `<h1>` text is "Effects as values: \`Option\`, \`Except\`, \`State\` and \`do\`", backticks included; the `<title>` too. The title comes from `chapter.json` and the lesson front matter, which CURRICULUM writes with code spans. 02-05 has the same title shape.

**Request.** Render code spans in lesson titles (as code in the heading, plain in `<title>`), or drop the backticks from the titles in `chapter.json`.

**Site owner, 2026-12-01: resolved.** As `open-09-title-backticks.md`.

## Integrator resolution (2026-12-01)

- **§2: resolved.** The 02-06 row drops the duplicate `do` and `Option` (introduced at 02-02). `let` stays: its key is the term-level `let` (`Lean.Parser.Term.let`), which nothing else introduces; `let` inside `do` is part of `do`. `Id.run`, `Except`, `StateM` and `StateT σ (Except ε)` are constants and do not count. 02-06 now counts six (`do`, `←`, `return`, `let`, `>>=`, `(a, b)`) and also lists `pure`, `Option.bind`, `Except.ok`, `Except.error`, `get`, `set`, `modify`, `throw`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§3:** **Resolved** with open-02-01-front-matter-constructs: inside a flow list an unquoted item may start with `>`, `&`, `*`, `|`, `!`, `%`, `@`, `{` or a backtick; outside a list such a scalar is refused with "write it in double quotes".
