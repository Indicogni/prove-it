---
id: 42-03
title: Projects
minutes: 37
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [module, public, public section, public import, import all, attr-expose, lake test, lake lint, lake shake]
requires: []
lens: both
lab: none
figures: [I4254, I120]
recall: [42-02-b, 42-01-a, 11-06-b]
skills: [abstraction, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `@[irreducible]` stops and what still works ({{lesson 42-02}}), why a non-terminal `simp` is fragile ({{lesson 42-01}}), and what goes into a minimal working example ({{lesson 11-06}}). The first matters most today. A seal tells clients which way in to use, one definition at a time, and leaves the body readable. This lesson draws a line around a whole file, and what does not cross it is not there for clients to read.

## COMMIT

You built a Lean project once already: on the core paths in {{lesson 09-06}} (or {{lesson 30-01}} on the math paths, with Mathlib as a dependency). A **project** is a folder that Lake, Lean's build tool, can build: a `lean-toolchain` file naming the Lean version, a `lakefile.toml` naming the libraries, and your files. Every Lean file has a **module name**, from its path, and other files import it by that name: in {{lesson 09-06}}, on the core paths, your file had the module name `MyProofs.SortLines`. Until now every file could see every name in every file it imported. Lean's **module system** changes that for a file whose first word is the keyword `module`: such a file decides what other files may see. This lesson calls it a **`module` file**, and a file without the keyword a **plain file**. So the word has two senses: every file has a module name and can be imported, but only a `module` file is inside the module system, and this lesson keeps the word "module" for such files, calling any other unit of a project a file.

Every declaration has two parts. Its **type** is what it claims: for a definition, the kinds of its inputs and output; for a theorem, its statement. Its **body** is how it is computed or proved: the definition's formula, the theorem's proof. A `module` file chooses, separately, whether to export each part.

Here is the start of a `module` file, `demos/ModuleExpose.lean`. Its first line is `module`, and `public section` opens a part of the file whose declarations other files may use:

```lean src=chapters/42-proof-engineering/demos/ModuleExpose.lean lines=3-18
```

Further down, in the same public section, the file states what `remaining` means and proves it with the term `rfl`, which asks Lean to compute both sides ({{lesson 07-01}}):

```lean
theorem remaining_eq (q : Quota) : remaining q = q.limit - q.used := rfl
```

A theorem proved by the bare term `rfl` is special. Besides its statement, Lean offers it to the files that import it as an unfolding rule, a **definitional lemma**, which tools such as `dsimp` may use there by unfolding both sides.

```commit
id: a
kind: choice
prompt: The `module` file has `def remaining` and `theorem remaining_eq … := rfl` in its `public section`; nothing else is marked. What does Lean do with the theorem?
choice: x | It accepts it: a public section exports each declaration whole, its body included. | misc=public-exports-body
choice: w | An error: each importing file checks the proof again, and it cannot see the body. | misc=importers-recheck-proofs
choice: y | An error: importers may use the theorem to unfold, so the body must be exported. | correct
choice: z | It accepts it: the proof is checked inside the module, where the body is visible. | misc=rfl-ignores-exports
feedback: x | A public section exports each declaration's type. A definition's body is a separate thing to export, and nothing here asked for it.
feedback: w | Importers never check a proof again; they trust what the module's own build checked. The error is about what the theorem offers to importers, not about checking it.
feedback: y | Right. The LAB shows Lean's message, and a fold asks why two other proofs of the same statement pass.
feedback: z | That is the rule for almost every proof: `by rfl`, or `unfold` then `rfl`, would be accepted. The bare term `rfl` is the exception described above the commit: the theorem is also an unfolding rule for importers, so what it unfolds must be exported.
```

Now a `module` file that uses the standard library's hash map, a lookup table (`Std.HashMap String Nat` maps strings to numbers). It imports the file that defines it:

```lean
module
import Std.Data.HashMap.Basic
```

and, further down:

```lean
public section
namespace PublicImport

/-- An empty table of counts, offered to other files. -/
def counts : Std.HashMap String Nat := {}
```

```commit
id: b
kind: choice
prompt: The `module` file imports `Std.Data.HashMap.Basic` with a plain `import`, then exports `counts`, whose type mentions `Std.HashMap`. What does Lean say?
choice: y | An error at `Std.HashMap`, with a note that suggests `public import`. | correct
choice: x | Nothing: an imported name may be used anywhere in the file. | misc=imports-are-global
choice: z | A warning that the import is private, and the file builds. | misc=private-import-is-lint
feedback: x | In a `module` file, a plain `import` is private to the file. Its names may appear in proofs and in private declarations, never in the type of something the file exports.
feedback: z | It is not a style warning: a file that imports this module could not even read the type of `counts`. Lean refuses it, with an error.
feedback: y | Right. A file that imports this module would see `counts : Std.HashMap String Nat` and need `Std.HashMap` to read that type, so the import has to be passed on.
```

## LAB

Today's lab is two files in your editor, both in `chapters/42-proof-engineering/demos/`.

**1. The exported `rfl`.** Open `ModuleExpose.lean`. The comment block above `remaining_eq` is the message Lean prints there, locked in by `#guard_msgs`, as in every demo of this course:

```lean src=chapters/42-proof-engineering/demos/ModuleExpose.lean lines=20-29
```

Then read the three declarations after it. `remaining_eq_by` proves the same statement with the tactic `rfl`, `by rfl`; `remaining_eq_unfold` with `unfold remaining` then `rfl`; Lean accepts both. Last, `remaining'` is the same definition tagged `@[expose]`, and its term-`rfl` lemma `remaining'_eq` is accepted too.

:::fold Write something before opening: `remaining_eq_unfold` and `remaining_eq_by` prove the same statement as `remaining_eq`, both by unfolding `remaining`, and Lean accepts them. Why are they not refused too?
Because a public theorem exports its statement, never its proof. The proofs of `remaining_eq_by` and `remaining_eq_unfold` are checked inside the module, where the body of `remaining` is visible, and then stay there; importers receive only the statement. The bare term `rfl` is different: a theorem written `:= rfl` is registered as a definitional lemma, one that tools such as `dsimp` use by unfolding both sides, in the importing files too. That use needs the body there, so Lean checks the equation with only the exported bodies, and refuses it.
:::

**2. The plain import.** From the repository root, run:

```sh
./prove check chapters/42-proof-engineering/demos/PublicImport.lean
```

It reports an error, as its sidecar `PublicImport.check.toml` expects. REASON reads the message line by line.

:::reveal a
Lean refuses `remaining_eq`. **Exposed** means exported together with its body, and `@[expose]` (read "tagged expose") asks for it. The rule has two halves. A public theorem exports its statement, never its proof: the reference manual's [Modules and Visibility](https://lean-lang.org/doc/reference/4.36.0/Source-Files-and-Modules/#module-scopes) section says that proofs of theorems are in the private scope, public or not. And a theorem whose proof is the bare term `rfl` is marked as a definitional lemma that clients may use by unfolding; the docstring of the `@[defeq]` attribute in Lean's source (`src/lean/Lean/DefEqAttrib.lean`) says that in the module system such a theorem is allowed only if every definition it unfolds is exported and exposed. So `remaining'_eq` passes, `remaining_eq_by` and `remaining_eq_unfold` pass, and only `remaining_eq` is refused.
:::

:::reveal b
Lean reports the unknown identifier `Std.HashMap` at the type of `counts`, and adds a note: the name exists but was imported privately, so consider `public import Std.Data.HashMap.Basic`. A `public import` passes the imported names on to every file that imports this one.
:::

## REASON

### From a file to a project

If you picked "an imported name may be used anywhere", you treated an import as a fact about one file. In a project it is an edge in a graph, and the module system gives each edge a direction. Start with the files that hold a project together.

`lean-toolchain` holds one line, the Lean version; elan, Lean's version manager, reads it. `lakefile.toml` describes the package to Lake. Here is the course's own math package, `math/lakefile.toml`, without its comment lines:

```toml
name = "proveit_math"

allowNonModules = true

[leanOptions]
autoImplicit = false
relaxedAutoImplicit = false

[[require]]
name = "mathlib"
git = "https://github.com/leanprover-community/mathlib4"
rev = "v4.36.0"
```

`[[require]]` declares a dependency, and it names it by a Git address and a revision. Git is the version-control tool these projects use; four of its words matter here ({{lesson 42-04}} adds three more):

| Git word | What it names |
|---|---|
| **repository** | a folder together with its whole history |
| **commit** | one saved state of that history, named by a long hexadecimal identifier that never changes |
| **tag** | a fixed, readable name for one commit, such as `v4.36.0` |
| **branch** | a name that moves forward to each new commit made on it, such as `master` |

So `rev = "v4.36.0"` asks for exactly one state of Mathlib. `allowNonModules` exists because Mathlib's files are `module` files and the course's chapter files are not; it tells Lake that this mix is intended.

Three words name the layers. A **package** is what one lakefile describes. It holds **libraries**, groups of files built together, and **executables**, programs with a `main` function that you run from a terminal. A **target** is anything Lake can build. The project `./prove my-proofs export` writes declares one library, the files you write:

```toml
[[lean_lib]]
name = "MyProofs"
```

Lake records the exact commit of every dependency in `lake-manifest.json`; {{lesson 42-04}} moves it on purpose. A dependency can also be named by its owner and package name instead of a Git address, when it is listed on [Reservoir](https://reservoir.lean-lang.org/), the Lean package index (as of {{date build}}). The [Lake chapter of the reference manual](https://lean-lang.org/doc/reference/4.36.0/Build-Tools-and-Distribution/Lake/) has every field.

A project needs checks besides "it builds", and Lake runs two kinds. A **test driver** is the target that `lake test` runs: a script, an executable or a library that the lakefile names as `testDriver`. A script or executable is run; a library is only built. So in Lean a test can be a file of `#guard` lines: building it evaluates each one, and the build fails if one is false. A **linter** is a check that reads code and reports a pattern, such as an unused variable, without changing whether the file builds; `lake lint` runs the package's lint driver, and with `builtinLint = true` in the lakefile, Lean's built-in linters as well. `lake shake` reports imports that contribute nothing to a file. These descriptions paraphrase `lake test --help`, `lake lint --help` and `lake shake --help` on the pin; the manual's [test and lint drivers section](https://lean-lang.org/doc/reference/4.36.0/Build-Tools-and-Distribution/Lake/#test-lint-drivers) is the full account. IN YOUR EDITOR has you set one up.

:::familiar code
Every ecosystem has these layers under other names: a package manifest, a lockfile, a test runner and a linter. The two Lean-specific points are that a test can be a file that only needs to build, and that the lockfile pins proofs as well as code.
:::

### The module system

If you picked "it accepts it, exported whole", you read public as everything; if "importers check the proof again", you thought proofs travel with the file. If you picked "checked inside the module", you applied the rule for every other proof to its one exception: a term-`rfl` theorem is also an unfolding rule for importers.

A file that starts with `module` keeps its declarations to itself unless it says otherwise:

```lean
/--
info: private def ModulePrivate.step : Nat → Nat :=
fun n => n + 1
-/
#guard_msgs in
#print step
```

`step` was written with a plain `def`, and `#print` calls it `private`. `twoSteps`, in the same file, was written `public def`, and prints without the word. `public section` makes every declaration up to its `end` public.

Public exports a declaration's type. A definition's body crosses only when it is exposed. A theorem's proof never crosses, with one consequence commit a tested: a theorem proved by the bare term `rfl` is offered to clients for unfolding, so it may unfold only exposed definitions. Read the line in reverse and it is a promise to clients: whatever the module does not expose, its authors may change. The reference manual's [Modules and Visibility](https://lean-lang.org/doc/reference/4.36.0/Source-Files-and-Modules/#module-scopes) section adds a practical gain: changes to what a module does not export do not trigger rebuilds of the files that import it.

:::lean src=chapters/42-proof-engineering/demos/ModuleExpose.lean
A public theorem exports its statement; its proof is checked in the module and stays there. Only a proof written as the term `rfl` must hold with exported bodies alone.
:::

Who reads the boundary depends on who imports. A `module` file that imports this one sees the names and types, the bodies of exposed definitions only, and no proofs. A plain file stands outside the module system: it still sees the public definitions' bodies, and only the private names are hidden from it. The grader holds evidence of the second half: it accepts a proof of `42-03-ex1` that unfolds `charge` from a plain file against version 2, a `module` file whose `charge` is public and not exposed.

:::figure I4254 caption="What you're looking at: what a module importer sees of one module file. Types cross; a body crosses only when exposed; a proof never does; a term-rfl theorem may unfold only exposed bodies. A plain importer sees more." misread="public means everything in the declaration is visible to importers"

This is {{lesson 42-02}}'s seal, at the size of a file, with one difference. `@[irreducible]` changes what tactics unfold by default, and the body is still there for `unfold`. A body that a `module` file does not expose is not there at all for the `module` files that import it.

Commit b was the same line, seen from the imports:

:::read-the-error 42-proof-engineering/demos/PublicImport
- Lean underlines `Std.HashMap` in the type of `counts`, on line {{fact 42-proof-engineering/demos/PublicImport first_error_line}}: the import line is not where the problem shows.
- "Unknown identifier" is the message for a name Lean cannot resolve, yet the note says the declaration exists. Both are true: it exists, and this exported type may not use it.
- "Imported privately": in a `module` file, a plain `import` makes names usable in proofs and private declarations only.
- The fix is the note's: `public import Std.Data.HashMap.Basic`, so every file that imports this module receives `Std.HashMap` with it.
:::

One more import form exists. `import all` gives the importing file the imported module's private declarations and bodies too, for example to a test file that must look inside. A package's lakefile setting `allowImportAll` (default `false`) declares whether other packages may `import all` its modules; Lake on this pin does not enforce it yet: the check is commented out, with the remark "We've decided to disable this check for now", in Lake's source (`src/lean/lake/Lake/Build/Module.lean`). No single-file demo can show `import all`, since it needs two modules; the manual's [section on modules](https://lean-lang.org/doc/reference/4.36.0/Source-Files-and-Modules/#module-scopes) defines it.

The exercises of this lesson are ordinary files, not `module` files (the course's grader cannot yet check a learner file that starts with `module`). Each runs against two versions of a library: version 1 an ordinary file, version 2 a `module` file whose internals differ, a renamed or private helper and a different way of computing. As plain importers, your files could still unfold version 2's public definitions; what catches a proof that depends on a body is that the two bodies differ. A proof that stays with the API passes against both.

### Import graphs

Draw each file as a box and each import as an arrow to the file it imports, and you have the project's **import graph**. Two costs follow from its shape.

:::figure I120 caption="What you're looking at: a small project's files as boxes and its imports as arrows; an edit to one file, and which files may be rebuilt; then what one import line brings in." misread="imports are free"

:::two-handed code name="the quota files"
Split the quota library into the files `QuotaKit.Basic` (the quota and `remaining`) and `QuotaKit.Events` (events and `replay`, importing `QuotaKit.Basic`). `Billing` imports `QuotaKit.Events`; `Reports` imports only `QuotaKit.Basic`. Edit `QuotaKit.Events` and Lake may have to rebuild it and `Billing`, never `Reports`, `QuotaKit.Basic` or anything below. Had `Reports` imported the whole library to save typing one line, every edit anywhere would reach it. The cheap import is the narrow one.
:::

:::two-handed math name="the import bill"
Every theorem has a bill: the modules its statement and proof need. Mathlib's `#min_imports in`, in front of a declaration, elaborates it and prints the fewest modules whose imports would be enough. `math/chapters/42-proof-engineering/demos/MinImports.lean` pins three bills. Gauss's sum, doubled so that no division appears, costs one module. `range n` is the finite set `{0, 1, …, n − 1}`, and `∑ i ∈ range n, i` is the sum of its elements; pairing `i` with `n − 1 − i` gives `n − 1` for each of the `n` pairs, so twice the sum is `n(n − 1)`:

```lean
/-- info: public import Mathlib.Algebra.BigOperators.Intervals -/
#guard_msgs in
#min_imports in
/-- Gauss's sum, doubled so that no division appears: `0 + 1 + ⋯ + (n - 1)`, times 2. -/
theorem sum_range_doubled (n : ℕ) : (∑ i ∈ range n, i) * 2 = n * (n - 1) :=
  sum_range_id_mul_two n
```

"Every prime is at least 2" costs `Mathlib.Data.Nat.Prime.Defs`. And "a common divisor of two numbers divides their sum", whose proof is the core lemma `Nat.dvd_add`, still costs `Mathlib.Data.Nat.Notation`: the statement writes `ℕ`, and that symbol is Mathlib notation for `Nat`.
:::

Both hands show the same thing: a file's imports are what it can see, and what it pays for. `import Mathlib` pays for the whole library on every build of the file, which is why the course's math files import narrow modules.

:::paper
A client fact through the API: what remains is at most the limit (`remaining_le_limit` in `demos/ClientInternals.lean`). Let `q` be a quota. The library states that what remains is the limit minus what is used, where subtraction stops at 0 (`remaining_eq`). A difference of natural numbers that stops at 0 is never more than the number subtracted from, so what remains is at most the limit. Nothing in this argument says how `remaining` is computed, so it holds for every version of the library that keeps its statement of `remaining_eq`.
:::

:::not-proved
A green `lake build` says every file elaborated. It does not say no `sorry` is left: Lean reports `sorry` as a warning, not an error, so a build can succeed with one inside. It does not list the axioms a theorem uses (`#print axioms` does), and it says nothing about code that no test runs. A test driver checks the cases someone wrote. `lake check`, from {{lesson 41-05}}, is the rung that replays the project's proofs through the kernel in a sandbox. And a module boundary hides internals from clients; it does not make the exported statements say what you meant.
:::

:::from-code
`public` versus private-by-default is Rust's `pub` versus private items, and `public import` is close to `pub use`, which re-exports a name to your own users. An unexposed definition is a function defined in a `.cpp` file: callers see its signature in the header, never its body, so they cannot depend on how it works. `@[expose]` is moving the body into the header, with the same cost: every change to it now reaches every caller.
:::

:::from-math
Mathlib itself is written as `module` files, which is why `math/lakefile.toml` sets `allowNonModules` for the course's plain files. A habit from Mathlib's own files is to import the narrowest modules that give the names you use. To find them for a theorem of yours, put `#min_imports in` on the line before it in a file of the math package, read the module it prints, and replace `import Mathlib` with it; the file should still build. `lake shake` does the same check for a whole project's import lines.
:::

## IN YOUR EDITOR

Open `chapters/42-proof-engineering/demos/ClientInternals.lean`: a teammate's client proof against a copy of the quota library's version 1, which this lesson's read-the-state item asks you to judge. Put the cursor at the start of line {{fact 42-proof-engineering/demos/ClientInternals#c1 line}}, the first tactic line of `charge_exhausts`. The Infoview shows:

:::state 42-proof-engineering/demos/ClientInternals@c1 before

Every name in that goal is in the library's API. Step through the next lines yourself and watch for the first goal that is not. To check the teammate's file on its own, run `./prove check chapters/42-proof-engineering/demos/ClientInternals.lean`. You should see:

:::expected 42-proof-engineering/demos/ClientInternals

<!-- lint-allow: number reason="Step 1" to "Step 5" name the steps of the walk; they are not counts -->
**Your own `module` file (ungraded).** The grader cannot check a learner `module` file yet, so this walk runs in a project of your own, with Lake. Each step was run on the pinned toolchain while this lesson was written. The two messages it mentions are pinned in the course's demos; the rest of Lake's output is not quoted, because the course has no generated copy of it.

**Step 1.** Run `./prove my-proofs init` if you have no `my-proofs/` folder, then `./prove my-proofs export ../quota-project` from the repository root, and `cd ../quota-project`.

<!-- lint-allow: number reason="Step 2" names a step of the walk; it is not a count -->
**Step 2.** Create `MyProofs/QuotaApi.lean` with the text below (`demos/QuotaApi.lean`), but leave out the word `@[expose]` in front of `def remaining`:

```lean src=chapters/42-proof-engineering/demos/QuotaApi.lean lines=3-25
```

Run `lake build MyProofs.QuotaApi`. The build fails at `remaining_eq`, with the message the LAB quoted from `ModuleExpose.lean`: "Not a definitional equality", and the note that every definition the theorem unfolds must be exposed.

<!-- lint-allow: number reason="Step 3" names a step of the walk; it is not a count -->
**Step 3.** Put `@[expose]` in front of `def remaining`, as printed, and build again: it succeeds.

<!-- lint-allow: number reason="Step 4" names a step of the walk; it is not a count -->
**Step 4.** Create `Tests.lean` next to `lakefile.toml`, with three lines, `import MyProofs.QuotaApi`, `open QuotaApi` and `#guard remaining ⟨2, 5⟩ == 3`, and a fourth, `#guard remaining ⟨7, 5⟩ == 0`. In `lakefile.toml`, add the line `testDriver = "Tests"` directly under `defaultTargets` (it must sit above the first `[[lean_lib]]`), and at the end a second library, `[[lean_lib]]` with `name = "Tests"`.

<!-- lint-allow: number reason="Step 5" names a step of the walk; it is not a count -->
**Step 5.** Run `lake test`: it builds `Tests` and succeeds. Change the expected value `3` to `4` and run it again: the build fails at that `#guard`, with the message `demos/QuotaGuards.lean` pins for the same check:

```lean src=chapters/42-proof-engineering/demos/QuotaGuards.lean lines=21-25
```

Then check this lesson's exercises from the repository root:

```sh
./prove check 42-03
```

## PRACTICE

Each item imports a small library, and the grader checks your file against two versions of it. Your editor cannot load these libraries, since they exist only in the grader's workspace. Work without the Infoview as in {{lesson 42-01}}: read the API table in the item's README, put `trace_state` on a line of its own and run `./prove check` to see the goal there, and read Lean's message before the line that names a version. A failure can name a version and have nothing to do with versions.

**Warm-up** (`42-03-ex1`, about 5 minutes): two facts a client of the quota library relies on, proved through its public API alone. Version 2 is a `module` file that computes `remaining` through a different, private helper.

**Core, code** (`42-03-ex2`, about 8 minutes): two facts about the end of a quota's history. The API lacks the lemma they need; state it in your own file and prove it from outside the library.

**Core, math** (`42-03-ex2m`, about 8 minutes): two facts about triangular numbers, from a law the API lacks. Version 1 defines `tri` by recursion; version 2 computes Gauss's closed form behind a private helper.

Do either Core variant; both count.

**Read the proof state** (`42-03-st`, off the clock): find the line where the teammate's proof in `demos/ClientInternals.lean` stops depending on the API, then prove the statement so that both versions accept it.

:::exercises

## EXPLAIN IT

Open `chapters/42-proof-engineering/NOTES.md` (run `./prove notes 42` first if it does not exist yet) and answer the three prompts under 42-03, about the Core exercise you did (`42-03-ex2` or `42-03-ex2m`).

Compare your answers with "42-03 check your explanation" in `chapters/42-proof-engineering/HINTS.md`.

## CARDS

```card
id: 42-03-a
q: In a `module` file, what does a public theorem export, and when must the definitions its proof unfolds be exposed?
a: Its statement; the proof stays in the module. Only when the proof is the bare term `rfl`: such a theorem is offered to clients for unfolding, so it may unfold only definitions tagged `@[expose]`.
```

```card
id: 42-03-b
q: When does a `module` file need `public import`?
a: When a public declaration's type mentions a name from that import.
```
