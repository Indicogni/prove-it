---
id: 46-02
title: Your first Mathlib PR
minutes: 42
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: ["#lint", alias]
requires: []
lens: both
lab: none
figures: [I161, I4602]
recall: [46-01-a, 36-05-b, 42-04-a]
skills: [acceptance, search]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 46-01}}: the four questions you ask of an unfamiliar area. Today a reviewer asks them of your lemma: is it in the right folder, at the right generality? From {{lesson 36-05}}: a declaration with no `sorry` of its own can still be unfinished. Today a pull request that builds can still be unready. From {{lesson 42-04}}: deprecation warnings read as a migration guide. Today you write them for other people.

## COMMIT

{{lesson 46-01}} proved that the kernel of the pair-sums map `(x, y, z) ↦ (x + y, y + z)` is a line. Suppose you want that result in Mathlib, the community library this branch has used since {{lesson 30-01}}. A **contribution** is a change you propose to a library someone else maintains. Here is a first draft, from `demos/LintReport.lean`. Lean accepts the file with one warning, and every proof in it is complete:

```lean src=math/chapters/46-mathlib-in-depth/demos/LintReport.lean lines=18-27
```

```lean src=math/chapters/46-mathlib-in-depth/demos/LintReport.lean lines=36-47
```

```commit
id: a
kind: choice
prompt: A reviewer adds `#lint` at the end of the draft: the command that runs Mathlib's checks on finished declarations. What does it print?
choice: y | Reports about the names, the documentation and the arguments of declarations. | correct
choice: x | Nothing to report: Lean's checker has already verified every proof. | misc=green-means-ready
choice: z | A report that a proof uses `simp` where a later Mathlib could break it. | misc=lint-reads-tactics
choice: w | A refusal: the command runs only inside the Mathlib repository. | misc=lint-needs-mathlib
feedback: y | Right. These checks read finished declarations for what Lean does not check: how they are named, whether they are documented, whether each argument is used. The reveal shows each report.
feedback: x | Lean checked that each proof proves its statement. That is one question. The checks behind `#lint` ask others: is this the name the convention gives, does this definition say what it is for, does this theorem ask for something it never uses? A file can answer every proof question and fail those.
feedback: z | That is a style linter's report, and style linters run while each command compiles, only when switched on (REASON shows one). The checks behind `#lint` read finished declarations: names, documentation, attributes and the shape of statements, not how a proof was written.
feedback: w | `#lint` comes from Batteries and is available in any file once Mathlib is imported, wherever that file lives (`demos/LintAnywhere.lean` runs it with one linear-algebra import). It checks the declarations of the current file.
```

The second prediction is about a name that has **shipped**. A teammate merged `pairSums_ker_dim`, with the same statement as your `finrank_ker_pairSums`, into the same library earlier, and other projects use it. Your PR renames it to the conventional name `finrank_ker_pairSums` and keeps the old name as a *deprecated alias* ({{lesson 42-04}}), like this (`demos/DeprecatedWrongTarget.lean`):

```lean src=math/chapters/46-mathlib-in-depth/demos/DeprecatedWrongTarget.lean lines=54-55
```

```commit
id: b
kind: choice
prompt: A rename keeps the old name `pairSums_ker_dim` ("the kernel of `pairSums` has dimension 1") as an alias: `@[deprecated pairSums_surjective (since := "2026-12-08")]` above `theorem pairSums_ker_dim … := finrank_ker_pairSums`. `pairSums_surjective` says the map is onto. What does Lean say when it compiles this library file?
choice: w | Nothing: the attribute is a label, and Lean does not read the name in it. | misc=alias-checks-nothing
choice: x | Nothing: the old name still proves its statement, so downstream proofs keep passing. | misc=M69
choice: z | An error: the attribute must name the lemma that the body cites. | misc=alias-needs-same-proof
choice: y | A warning on the alias: the lemma it names has a different statement. | correct
feedback: y | Right. Lean compares the old name's statement with the replacement's and warns when they differ. Every downstream file would be sent to `pairSums_surjective`, a lemma about something else.
feedback: w | Lean reads it: the name must exist, and Lean compares its type with the old declaration's. The reveal shows the comparison.
feedback: x | Downstream proofs do keep compiling, and that is not the end of the job. Each warning tells their authors which name to move to before the alias is deleted, and here it names the wrong lemma, so the migration it starts is wrong.
feedback: z | The body and the attribute are separate: any proof of the old statement is accepted. Lean only warns, because a replacement with another statement is sometimes intended.
```

## LAB

Settle both predictions. From the repository root, or in your editor with the math package set up ({{lesson 30-01}}), open `math/chapters/46-mathlib-in-depth/demos/LintReport.lean`. It ends with `#lint` and the report it produced, pinned under `#guard_msgs`, so that the course re-checks it on every change. Then open `demos/LintClean.lean`, the same contribution after review. Each change answers one report; the linter that asked for it heads each pair:

**`defsWithUnderscore` and `docBlame`**, before and after:

```lean src=math/chapters/46-mathlib-in-depth/demos/LintReport.lean lines=18-18
```

```lean src=math/chapters/46-mathlib-in-depth/demos/LintClean.lean lines=16-17
```

**`unusedArguments`**, before and after:

```lean src=math/chapters/46-mathlib-in-depth/demos/LintReport.lean lines=36-37
```

```lean src=math/chapters/46-mathlib-in-depth/demos/LintClean.lean lines=28-28
```

| Linter | Reads | Why it matters |
|---|---|---|
| `defsWithUnderscore` | definition names | definitions are lowerCamelCase, so a name tells a definition from a theorem |
| `docBlame` | docstrings of definitions | a definition is read far more often than written |
| `unusedArguments` | every argument | an unused argument is a cost every caller pays |

For the second prediction, open `demos/DeprecatedWrongTarget.lean`: the warning Lean printed sits above the attribute.

:::reveal a
`#lint` reports problems, and none of them is about a proof. The pinned report:

```lean src=math/chapters/46-mathlib-in-depth/demos/LintReport.lean lines=49-67
```

Each block names a linter, the declarations it found, and how to switch it off for one declaration:

- `defsWithUnderscore`: the definition `pair_sums` has an underscore in its name. Definitions take lowerCamelCase, `pairSums`.
- `docBlame`: the definition `pair_sums` has no docstring.
- `unusedArguments`: `pair_sums_surjective` asks for `[FiniteDimensional ℚ (Fin 3 → ℚ)]` and never uses it. Lean already knows that instance, so the argument only gets in every caller's way.

`demos/LintClean.lean` answers each report, and the same command prints "All linting checks passed!". The draft's one warning, pinned above `pair_sums_surjective`, comes from Mathlib's `concreteInstances` linter, which is on by default: there is already a global instance of that type, so the assumption should go.
:::

:::reveal b
A warning on the alias, before any downstream file is compiled:

```lean src=math/chapters/46-mathlib-in-depth/demos/DeprecatedWrongTarget.lean lines=40-52
```

Lean printed the type of `pairSums_surjective` and the type of `pairSums_ker_dim`, and they differ. The right target is the lemma with the old name's statement, `finrank_ker_pairSums`; `+typeChanged` is for a replacement that is meant to have another statement.
:::

## REASON

If you picked "downstream proofs keep passing", you read a passing build as a finished job, the belief of {{lesson 42-04}}:

:::misconception M69 src=math/chapters/46-mathlib-in-depth/demos/DownstreamBreaks.lean
A build that passes today is a fact about today's names. The alias keeps downstream files compiling, and its warning is their notice: before a later clean-up deletes the old name, they must move to the replacement it names. A wrong replacement makes that notice wrong.
:::

### The notation of this lesson

| Symbol | Read | Typed |
|---|---|---|
| `/-- … -/` | docstring: documents the declaration below it | `/--`, text, `-/` |
| `/-! … -/` | module docstring: documents the whole file | `/-!`, text, `-/` |
| `@[deprecated new (since := "…")]` | deprecated in favour of `new` since the date, such as 2026-12-08 ({{lesson 42-04}}) | above the old declaration |
| `#lint` | run the declaration linters on this file | available once Mathlib is imported (the command comes from Batteries) |
| `set_option linter.mathlibStandardSet true` | switch on Mathlib's other linters | at the top of a file |

A **linter** is a program that reads code that already compiles and reports patterns its authors judged to be problems. `#lint` runs Mathlib's *declaration linters*, the ones that read finished declarations.

### A contribution and the path it takes

:::familiar code
Mathlib is a **repository**, a folder of files with its history, kept with git on GitHub. A **commit** is one recorded change; a **fork** is your own copy; a **branch** is a line of work beside the main line. A **pull request** (PR) asks the maintainers to take your branch's commits. **CI** is the set of checks run on every push. A **label** tags a PR's state; a **bot** is a program that acts on PRs; a **maintainer** may merge; a **merge queue** builds approved PRs together before they land.
:::

:::figure I161 caption="What you're looking at: the path of a Mathlib pull request: fork and branch, the PR, the checks, review; each revision runs the checks again; then a maintainer's approval, the merge queue, accepted." misread="a green build means the PR is ready"

**Before you push.** The commands a first contributor runs, from Mathlib's README and [`lakefile.lean`](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/lakefile.lean) at the pin:

1. Fork the repository on GitHub and clone your fork.
2. `lake exe cache get`: download compiled Mathlib instead of building it.
3. Make a branch. Start a new file with Mathlib's header: the copyright comment, then `module`, then `public import` lines.
4. `lake exe mk_all`: list a new file in `Mathlib.lean`.
5. `lake build Mathlib.LinearAlgebra.YourFile`: build only your file.
6. `lake exe lint-style` for the text style linters, `lake lint` for the declaration linters.
7. Commit, push to your fork, and open a PR titled `kind(scope): subject`.

**The title.** A check reads every PR title. Mathlib's own `validateTitle` ([`ValidatePRTitle.lean`](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/Mathlib/Tactic/Linter/ValidatePRTitle.lean)) expects `kind(scope): subject`. Run on two titles (`demos/PrTitle.lean`), it returns an empty list, no complaint, for the first:

```lean src=math/chapters/46-mathlib-in-depth/demos/PrTitle.lean lines=12-18
```

| Kind | For |
|---|---|
| `feat` | new definitions or results |
| `fix`, `chore`, `refactor`, `perf`, `style` | repairs, upkeep, restructuring, speed, formatting |
| `doc`, `test`, `ci` | documentation, tests, the checks themselves |

**The checks.** For a PR from a fork, the workflow `build_fork.yml` "builds, lints and tests Mathlib" ([`docs/workflows.md`](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/docs/workflows.md)). Green says the files compile and pass those checks; it says nothing about whether anyone has read them.

**Review.** Mathlib's guide ([how to contribute](https://mathlib.org/contribute/how-to-contribute.html), read 2026-12-08) says: "The review queue is controlled by GitHub 'labels'." Reviewers leave comments and add `awaiting-author`; you answer with commits and remove the label "to start the process over again". To ask for a review, "create a topic in the PR reviews stream on Zulip". A reviewer who considers the PR ready adds `maintainer-merge`, and "Maintainers are always the ones to give final approval."

:::fold Write something before opening: a reviewer added `awaiting-author`. Whose move is it, and what runs again when you push?
Yours: the label says the next step is the author's. A push runs every check again, the build, the linters, the tests and the title check, and a reviewer reads the new commits once you remove the label. A push after approval takes the PR off the merge queue.
:::

A first contribution is small: the [contributor guide](https://mathlib.org/contribute/index.html) names "Small fixes (for example fixes in docstrings) and single-lemma additions in already-existing theories". Before anything large, ask in the `mathlib4` channel of the [Lean Zulip](https://leanprover.zulipchat.com/), with a minimal working example ({{lesson 11-06}}).

### Names say what the statement says

In Mathlib's [naming convention](https://mathlib.org/contribute/naming.html), a theorem's name is in snake_case and describes its conclusion, the operations in the order they appear: `finrank_ker_pairSums` reads "the finrank of the kernel of the pair-sums map". Hypotheses follow `_of_`. Definitions are in lowerCamelCase (`pairSums`), types and structures in UpperCamelCase (`LinearMap`). {{name LinearMap.ker_eq_bot}} says "the kernel equals bottom". The old name `pairSums_ker_dim` puts the map first and says `dim` where Mathlib's definition is `finrank`: a reader has to translate it.

A linter checks one corner of this, `defsWithUnderscore`; the rest is a reviewer's reading.

### Docstrings and module docstrings

A **docstring** is a comment Lean attaches to the declaration below it, shown on hover and on the documentation site. Mathlib's [documentation style](https://mathlib.org/contribute/doc.html) requires one on every definition and major theorem; `docBlame` enforces the definitions. A **module docstring**, `/-! … -/`, documents a whole file: a title, a summary, "Main definitions", "Main results". See the head of [`RankNullity.lean`](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/Mathlib/LinearAlgebra/Dimension/RankNullity.lean) at the pin.

### The linters, two kinds

**Declaration linters** read finished declarations; `#lint` runs them on the current file. Each is registered by a library file, so which ones exist depends on what the file imports (the list on this pin is in a fold below).

**Mathlib's other linters** run while each command compiles and warn in place. A few are on by default: `concreteInstances` warned on the draft; `nameCheck` warns about a double underscore (`demos/DoubleUnderscore.lean`). `set_option linter.mathlibStandardSet true` switches on the rest ([`Mathlib/Init.lean`](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/Mathlib/Init.lean)). `demos/StyleLinters.lean` does, and a working proof draws this:

```lean src=math/chapters/46-mathlib-in-depth/demos/StyleLinters.lean lines=36-48
```

That is the fragile `simp` of {{lesson 42-01}}, named by a linter: the next step depends on what today's simp set made of `h0`. Each message names the option that switches it off; `@[nolint …]` silences a declaration linter for one declaration, an exception a reviewer must accept.

:::fold Write something before opening: `#lint` passes on `demos/LintClean.lean`. Name two things a reviewer could still object to.
Whether the lemma already exists, perhaps more generally under another name: search first, with `exact?` and Loogle ({{lesson 30-03}}). Whether it is stated at the right generality and in the right folder: a fact about one particular map from `ℚ³` may not be wanted in Mathlib at all, which prefers general statements filed beside their neighbours ({{lesson 46-01}}). Whether the PR description matches what the statements say. No linter reads any of these.
:::

### Imports: only what the file needs

Every file that imports yours loads everything you import and is rebuilt when any of it changes, so Mathlib keeps imports small. `#min_imports in` ({{lesson 46-01}}, `demos/WhereItLives.lean`) prints the smallest set of modules a declaration needs.

### Renaming a shipped name

A project that depends on Mathlib pins one commit of its main branch (this course pins the tag `v4.36.0`; `math/lake-manifest.json` records its commit). So a name is **public** once it is merged: a downstream project may have pinned a commit that has it. A **downstream** file imports yours and uses its names; you never see most of them. Rename a public name, and they break:

:::read-the-error 46-mathlib-in-depth/demos/DownstreamBreaks
- Lean underlines `pairSums_ker_dim` on line {{fact 46-mathlib-in-depth/demos/DownstreamBreaks first_error_line}}, the downstream use. The library above it compiles.
- "Unknown identifier": no declaration in scope has that name. The lemma is not gone; its name is.
- The cause is the rename upstream, not this line, which was correct when it was written.
- The fix: the downstream file moves to the new name; better, the library keeps the old name as a deprecated alias, so that the downstream file compiles while its author moves.
:::

`demos/DeprecatedAlias.lean` keeps the old name in the form the course's exercises use, a theorem with the same statement, proved by the new one, and shows the downstream warning:

```lean src=math/chapters/46-mathlib-in-depth/demos/DeprecatedAlias.lean lines=41-52
```

:::figure I4602 caption="What you're looking at: after a rename, the author writes a second declaration, the alias; a downstream file then compiles with a warning, and without it does not compile. Below, the old name's life until a clean-up deletes the alias." misread="a deprecated alias keeps the old name working forever"

:::two-handed code name="the renamed function"
A library renames a public function, `parse_cfg` to `parse_config`. Removed outright, the old symbol breaks every caller. So it stays for a while, marked deprecated: each call compiles with a warning naming the replacement (Rust writes `#[deprecated(since = "…", note = "…")]`, [Rust Reference](https://doc.rust-lang.org/reference/attributes/diagnostics.html#the-deprecated-attribute)). A later release removes it.
:::

:::two-handed math name="the renamed lemma"
A paper that renumbers its lemmas breaks every citation. A deprecation is a forwarding note at the old number: the citing paper still works, and its reader learns the new number. The statement is unchanged, so the alias's proof cites the new name.
:::

The date matters too. Without `since`, Lean warns and `#lint` reports `deprecatedNoSince` (`demos/DeprecatedNoSince.lean`). The date schedules the removal: Mathlib's `#clear_deprecations` deletes declarations deprecated within a date range ([`FindDeprecations.lean`](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/Mathlib/Tactic/Linter/FindDeprecations.lean)), run monthly by the workflow `remove_deprecated_decls.yml` (`docs/workflows.md` at the pin). Only public names need aliases: rename freely only the names your own unmerged PR introduced, because nobody can have used them yet.

### How reviewers read a pull request

A review of the draft, written by the course as an example of the comments a reviewer leaves, each answered by a change in `demos/LintClean.lean`:

| Reviewer (course example) | Author's change |
|---|---|
| "Definitions are lowerCamelCase: `pairSums`." | renamed, with every use (the name was never merged) |
| "Please add a docstring to the definition." | a docstring: `/-- The pair sums … -/` |
| "The surjectivity lemma never uses its instance argument." | the argument removed |
| "Is this already in Mathlib, more generally?" | searched: the general fact is rank–nullity, already there; the author asks on Zulip whether the example is wanted |

The first three are linter reports read aloud; the last, no tool writes. A green build and a clean `#lint` let a reviewer start.

:::paper
The kernel of the pair-sums map `f(x, y, z) = (x + y, y + z)` from ℚ³ to ℚ² is a line. `f` is onto, since `f(a, 0, b) = (a, b)`, so its range has dimension 2, and rank–nullity, `dim range f + dim ker f = 3`, gives `dim ker f = 1`. The nonzero vector `(1, −1, 1)` lies in the kernel, so it spans it. The PR cites rank–nullity and re-proves nothing; the Lean proof is `finrank_ker_pairSums` in `examples/PairSums.lean`.
:::

:::not-proved
A clean `#lint` says the declaration linters found nothing in this file. It does not say that downstream files still compile (`demos/DownstreamBreaks.lean`'s library passes every linter and breaks its user), that the statement has the right generality, that the lemma is new, or that a maintainer will merge it. The proofs rest on {{fact 46-mathlib-in-depth/demos/LintClean axioms}}, Mathlib's definitions, and Lean's checker.
:::

:::deeper
**Merging.** A maintainer's command hands the PR to **bors**, a bot that builds it again in a batch with other approved PRs ([`bors.toml`](https://github.com/leanprover-community/mathlib4/blob/v4.36.0/bors.toml)); "Mathlib PRs are squashed upon merge", and "pushing a commit to a PR will take it off the merge queue". A **squash** merge turns all of a PR's commits into one.

**`public import` and the module system.** A file that starts with `module` says which imports its users also see (`public import`) and which it uses only inside its own proofs. `#min_imports` prints its answer in that form. The course's files do not use the module system, so they write plain `import`; Mathlib's [quickstart on the module system](https://leanprover-community.github.io/extras/module-system-quickstart.html) has the details.

**Mathlib's alias form.** Mathlib's files write a renamed declaration with the `alias` command (from Batteries) under the same attribute (`demos/AliasForm.lean`, read-only):

```lean src=math/chapters/46-mathlib-in-depth/demos/AliasForm.lean lines=42-42
```

The command writes a docstring for the alias by itself, so `#lint` passes on an aliased definition with none written (the same demo pins it). The course's exercises use the theorem and definition forms, which the grader can rebuild: in the definition form (46-02-ex1, the gate) `docBlame` asks you for the docstring; the theorem form needs none for the linter.
:::

:::deeper
**The declaration linters on this pin.** With linear algebra imported (`demos/ListLinters.lean`; the default set is marked):

```lean src=math/chapters/46-mathlib-in-depth/demos/ListLinters.lean lines=13-34
```

Mathlib runs them on itself: its `lakefile.lean` names `batteries/runLinter` as the lint driver, the program `lake lint` starts.
:::

:::from-code
Code review in a software team works the same way: CI must be green before a human looks, and the review asks what no CI can, whether this change belongs here and whether its interface will hold. Mathlib adds a long memory: a name, once merged, is part of an interface that files you will never see compile against.
:::

:::from-math
A pull request resembles a submission to a journal whose referee no longer checks correctness, because Lean's checker has; the referee still reads the proofs for robustness, speed and length, and reads the rest of the paper: whether the result is new, whether it is stated in the right generality, whether the notation and the names fit the field.
:::

## IN YOUR EDITOR

Open `math/chapters/46-mathlib-in-depth/examples/PairSumsContribution.lean`, the reviewed contribution with a module docstring that lists its main definition and results, a docstring on the definition, and a `#lint` with nothing to report. Put the cursor on the `omega` line of `finrank_ker_pairSums`, line {{fact 46-mathlib-in-depth/examples/PairSumsContribution#r3 line}}. The Infoview shows what rank–nullity left after the rewrites, the arithmetic of the paper proof in REASON:

:::state 46-mathlib-in-depth/examples/PairSumsContribution@r3 before

Delete the docstring of `pairSums` and watch the `#lint` pin turn red: the report it prints names `docBlame`. Undo your edit. Then check this lesson's exercises from the repository root:

```sh
./prove check 46-02
```

Each item reports "starter state" until you fill its GAPs. The Warm-up, for example:

:::expected 46-mathlib-in-depth/exercises/02-ex1-keep-the-old-name/KeepTheOldName

## PRACTICE

This chapter is on one path, Mastery (mathematics), so every item below is for every lens: Code, Math and Both take the same Warm-up and the same Core.

**Warm-up** (`46-02-ex1`, about 5 minutes): a library renamed the parity check of {{lesson 46-01}} from `parity` to `parityCheck` after the old name shipped. Keep the old name working for downstream files, to Mathlib's standard.

**Core** (`46-02-ex2`, about 10 minutes): a small contribution about the differences `(x, y, z) ↦ (x − y, y − z)`, to bring to the point where a reviewer can start.

**Read the output** (`46-02-st`, off the clock): questions on the lint report, the wrong-target warning, the title check, and one name to choose.

The chapter's review (`46-review`) and AI item (`46-ai1`) are off the clock too: a teammate's pull request and an assistant's "fix" of linter warnings. Judge each before you merge it.

:::exercises

## EXPLAIN IT

Open `math/chapters/46-mathlib-in-depth/NOTES.md` (run `./prove notes 46` first if it does not exist yet) and answer the three prompts under 46-02, about the Core exercise, `46-02-ex2`. For the second prompt, name the hypothesis of rank–nullity your proof relies on, and how Lean supplies it (which instance `#synth` finds). For the third, use the box "What this proof does not establish" in REASON.

Compare your answers with "46-02 check your explanation" in `math/chapters/46-mathlib-in-depth/HINTS.md`.

## CARDS

```card
id: 46-02-a
q: Name three things a reviewer checks that a green build does not.
a: Any three of: names follow the convention; every definition has a docstring; `#lint` is clean; a renamed public name keeps a dated deprecated alias aimed at the right replacement; the result is not already in Mathlib; it is stated at the right generality and in the right file; the description matches the statements.
```

```card
id: 46-02-b
q: A pull request renamed the merged lemma `pairSums_ker_dim`. A downstream file that still uses the old name now gives: {{output 46-mathlib-in-depth/demos/DownstreamBreaks lean}} An AI summary says: "The lemma was deleted from the library, so this proof must be rewritten." Is the summary accurate?
a: No. The lemma still exists under its new name, `finrank_ker_pairSums`, with the same statement: change the name and the proof stands (`demos/DownstreamBreaks.lean`). The library should have kept the old name as a deprecated alias.
```
