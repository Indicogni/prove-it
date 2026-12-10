<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 42 · Proof engineering at scale

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the proof states, the library versions and the exercises. Each section gives the idea from first principles, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## 42-01 · Stable and fast proofs

**The idea.** A proof depends on more than its statement: on which lemmas the library tags `@[simp]`, on lemma names, on the constructors of the types it splits, on names Lean invents, and on how much work Lean may spend. A **fragile** proof breaks when the library changes in a way its authors call compatible, or breaks far from the cause. A **stable** proof keeps passing, or fails at the line that names the change.

**The simp set.** A **terminal** `simp` closes its goal; a **non-terminal** one leaves a goal for the next tactic. What it leaves depends on every `@[simp]` lemma in scope, so a library that untags one lemma changes the goal the next line receives. `simp` itself reports nothing: it fails only when it makes no progress. The cure is a **pinned** `simp`: run `simp?` and paste the `simp only […]` it suggests. It reads no tags. It still breaks if a listed lemma is renamed, but at that line, by name.

**Names and cases.** Bullets match the goals of `cases` by position: when a type gains a constructor, they land on the wrong cases, and the leftover goal is reported at the end of the proof. Name hypotheses where they are made (`intro h`), not later with `rename_i`.

**One proof text for every case.** Two stable forms replace bullets. Named alternatives report a missing case at the `cases` line, by name (`demos/NamedAlternatives.lean`, against version 2 of `Event`):

```lean
/--
error: Alternative `refund` has not been provided
-/
#guard_msgs in
open V2 in
example (e : Event) (q : Quota) : (apply e q).limit = q.limit := by
  cases e with
  | charge n => rfl
  | reset => rfl
```

When every case has the same proof, `t <;> s` runs `s` on every goal `t` leaves, however many there are (`demos/UniformCases.lean`; the same text passes against both versions):

```lean
-- The same proof text against version 2: no message.
#guard_msgs in
open V2 in
theorem limit_le_apply_v2 (e : Event) (q : Quota) : q.limit ≤ (apply e q).limit := by
  cases e <;> exact Nat.le_refl q.limit
```

If a new case needs its own argument, the `<;>` form fails on that case.

**`repeat` and `iterate`.** `repeat t` runs `t` until it fails and never reports the failure, even when the failure is an unknown name; `iterate n t` runs `t` exactly `n` times and fails if a run fails (`demos/IterateCounts.lean`). Use `iterate` when the count is part of the design.

**Cost.** A heartbeat is a number of small memory allocations, in thousands, as Lean's own option declaration says; `maxHeartbeats` caps one declaration, `synthInstance.maxHeartbeats` one instance search (`demos/HeartbeatUnit.lean` prints the defaults). The same Lean, file, options and way of running give the same count on any machine; the editor and `./prove` can differ a little, so a budget needs a margin. The kernel, which checks the finished proof, is held to the same `maxHeartbeats` value but keeps its own count, started again at zero, and evaluates far more cheaply: `decide +kernel` sidesteps the elaborator's count, not every count (`demos/KernelOwnBudget.lean` shows the kernel passing one claim and running out on a larger one). `set_option diagnostics true` counts which lemmas fired, which definitions were unfolded and which instances were used: run the proof at two inputs, and look for the counter that grows with the input and names your own definition (`demos/WhereTheWorkWent.lean`). Instance search can be the cost (`demos/InstanceSearchCost.lean`); a local instance from a lemma for every `n` answers it in one step. `set_option profiler true` reports steps above `profiler.threshold` (100 ms by default), so set it to 0 on a small proof; `trace.profiler` shows the same work as a tree. Their times vary between runs. The fix for a slow proof is a lemma that covers every `n`, not a higher cap.

**For readers who program.** `simp only` from `simp?` is a lockfile for a search: the search ran once, and its result is written into the source. Heartbeats behave like a count of executed instructions, so two CI machines with the same toolchain agree on a budget.

**For readers who write proofs.** Nobody checks eighty cases by hand when a formula covers them; in Lean, checking every case is paid again on every build. Mathlib's `#count_heartbeats in` reports one declaration's count (`math/chapters/42-proof-engineering/demos/CountHeartbeatsTri.lean`).

**Worked example.** The quota library's version 2 untags `remaining_charge`. The two-charge bound, proved by `simp` then `omega`, passes against version 1 and fails against version 2, at `omega` (`demos/BrittleOnV2.lean`):

```text
omega could not prove the goal:
a possible counterexample may satisfy the constraints
  f ≥ 0
  e ≥ 0
  d ≥ 0
  c ≥ 0
  c - d - e - f ≥ 1
where
 c := ↑(remaining q)
 d := ↑(remaining (charge (a + b) q))
```

`d` still mentions `charge`, so `omega` treats it as an unknown unrelated to `c`. The pinned proof `simp only [charge_charge, remaining_charge]` then `omega` passes against both versions (`demos/SimpQuestion.lean`).

**Real mistakes.** Fixing the underlined line instead of the line above it. Reading a broken build as a false theorem. Raising `maxHeartbeats` instead of finding the work; `./prove` flags a cap of 0 because it "removes the time limit that stops a looping proof" (`demos/HeartbeatsOff.lean`).

**Read more.** The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) on tactics and the simplifier. Mathlib's ["flexible" linter](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Tactic/Linter/FlexibleLinter.html), which warns when a tactic acts on the output of a non-terminal `simp`.

## 42-02 · Designing a lemma API

**The idea.** A library's lemmas are its interface for proofs. Clients cite lemma names, rely on `@[simp]` and `@[grind]` tags, and sometimes unfold definitions; each is a dependency the library can break. Designing a lemma API means choosing which of these clients may depend on. Three tools do most of the work. A **simp normal form** is the one shape a library wants every goal to end in; tag a lemma `@[simp]` only if it rewrites toward that shape, and check that no tagged lemma rewrites part of another tagged lemma's left side, because `simp` rewrites the inside of a term first and the second lemma then never fires. **Push lemmas** (`remaining_charge`: what `remaining` does after `charge`) keep the library's words and are the ones to tag; **unfolding lemmas** (`charge_def`, `remaining_eq`) stay named and untagged. A **characterizing lemma** states once what a definition means (`remaining_eq : q.remaining = q.limit - q.used`); after it, the definition can be sealed with `@[irreducible]`. The seal is a hint to the elaborator: `rfl` and `decide` stop at the definition by default, while the lemmas, `unfold` and `simp only [f]` by name, and the kernel (`decide +kernel`, `demos/SealedKernel.lean`) still see the body. It is a convention that lets the library change the body later, not a lock. `grind` has its own lemma set: tag the characterizing and field lemmas `@[grind =]` so that it can see through a sealed definition. Mathlib's `irreducible_def` is stronger: it hides the body behind an opaque wrapper and generates the defining equation as `<name>_def`, the only way to the body; `unfold` and `decide +kernel` no longer reach it (`math/chapters/42-proof-engineering/demos/IrreducibleDefTri.lean`). A characterizing lemma you state yourself, such as Gauss's formula, often says more of what clients want. A library can tag the characterizing lemma for `simp` too, and get a consistent normal form in fields and arithmetic instead of its own words; it must pick one.

**For readers who program.** The lemma set is a public interface; a tagged simp lemma behaves like an event handler, so two handlers on the same event can fight. Sealing is a private field behind a getter whose contract is public.

**For readers who write proofs.** Choosing a normal form is orienting the equations of a rewriting system so that terms of each kind end in one agreed shape; a characterizing lemma is the property you would quote instead of the construction, as you quote Gauss's formula instead of the sum.

**Worked example.** `demos/TriNormalForm.lean` tags Gauss's formula `two_mul_tri : 2 * tri n = n * (n + 1)` next to `tri_succ`. On `2 * tri (n + 1)`, `simp?` prints `simp only [tri_succ]`: the inner `tri (n + 1)` is rewritten first and the formula's pattern is gone. On `tri n + tri n` the tag does nothing:

```lean
/-- error: `simp` made no progress -/
#guard_msgs in
example (n : Nat) : tri n + tri n = n * (n + 1) := by
  simp
```

Named, the formula proves it: `have h := two_mul_tri n` and `omega`.

**Real mistakes.** First, a tagged unfolding lemma next to a push lemma: in `demos/SimpNormalFormStuck.lean`, `simp` leaves `remaining` of a structure literal, and `simp?` names only `charge_def`. Remove the tag (`demos/SimpNormalFormFixed.lean`), or write `simp only [remaining_charge]`. Second, `rfl` or `decide` on a sealed definition (`demos/SealedRfl.lean`, `demos/SealedRemaining.lean`): go through the characterizing lemma. Third, a one-word `grind` on a sealed definition with nothing tagged: its report gives the sealed terms values no real input has (`demos/GrindApi.lean`).

**Read more.** The Lean reference manual on [simp normal forms](https://lean-lang.org/doc/reference/4.36.0/The-Simplifier/Simp-Normal-Forms/) and on [the `grind` tactic](https://lean-lang.org/doc/reference/4.36.0/The--grind--tactic/); the `simpNF` linter in [Batteries](https://github.com/leanprover-community/batteries/blob/b4b25a3886a16daacaf6615c2eea7170a6e8f458/Batteries/Tactic/Lint/Simp.lean); Mathlib's [naming conventions](https://mathlib.org/contribute/naming.html).

## 42-03 · Projects

**The idea.** A Lean project is a folder Lake can build. `lean-toolchain` names the Lean version; `lakefile.toml` describes the **package**: its **libraries** (modules built together), its executables, and its `[[require]]` dependencies, by Git address and revision or by Reservoir name; `lake-manifest.json` records the exact commit of every dependency. Every file is a module, named after its path. A file whose first word is `module` joins Lean's module system and decides what other files see. Its declarations are private unless written `public` or inside `public section`. A public declaration exports its type; a definition's body crosses only when tagged `@[expose]`, and a theorem's proof never does. One consequence: a theorem proved by the bare term `rfl` is offered to importers for unfolding, so it may unfold only exposed definitions. A `module` importer sees names, types and exposed bodies; a plain file that imports a module stands outside the system and still sees public bodies, with only private names hidden. A plain `import` is private to the file, so a name used in the type of a public declaration needs `public import`; `import all` hands an importer the private part as well, for example a test file. Lake adds checks beside the build: `lake test` runs the package's **test driver**, the target the lakefile names as `testDriver` (a library driver is only built, so a file of `#guard` lines is a test), `lake lint` its lint driver (a **linter** reports patterns in code without changing whether it builds), and `lake shake` reports imports that contribute nothing. The **import graph**, modules as boxes and imports as arrows, sets two costs: an edit can make Lake rebuild only the modules above it, and an import brings in everything below it.

**For readers who program.** Private-by-default with `public` is Rust's `pub`, and `public import` is close to `pub use`. An unexposed definition is a function whose body lives in a `.cpp` file: callers see the signature, never the body. `@[expose]` moves the body into the header, and every later change to it reaches every caller.

**For readers who write proofs.** Every theorem has an import bill. Mathlib's `#min_imports in` prints the fewest modules a declaration needs (`math/chapters/42-proof-engineering/demos/MinImports.lean`); `import Mathlib` pays for the whole library on every build of the file.

**Worked example (not an exercise).** In a `module` file, `remaining` is defined in `public section` without `@[expose]`. The theorem `remaining_eq : remaining q = q.limit - q.used` proved by the term `rfl` is refused: such a theorem is registered for unfolding by importers, who cannot see the body. The same statement proved `by rfl`, or by `unfold remaining` then `rfl`, is accepted, because those proofs stay in the module; and `remaining'`, the same definition tagged `@[expose]`, accepts the term `rfl` (`demos/ModuleExpose.lean`). For a client, the rule is the one lesson 42-02 gave for a sealed definition: use the library's lemmas, never its definitions' bodies.

**Real mistakes.**

- *"`public` exports the body"*, or *"an `rfl` proof is like any other"*. Lean's message, pinned in `demos/ModuleExpose.lean`, names the rule:

  ```lean
  /--
  error: Not a definitional equality: the left-hand side
    remaining q
  is not definitionally equal to the right-hand side
    q.limit - q.used

  Note: This theorem is exported from the current module. This requires that all definitions that need to be unfolded to prove this theorem must be exposed.
  -/
  ```

- *"Once a file imports a module, its names work anywhere in the file."* In a `module` file, not in an exported type (`demos/PublicImport.lean`):

  ```text
  Unknown identifier `Std.HashMap`

  Note: A public declaration `Std.HashMap` exists but is imported privately; consider adding `public import Std.Data.HashMap.Basic`.
  ```

- *"A proof that passes against the library is finished."* A plain client file that unfolds a public definition reaches its body, and then a helper the API leaves out; against the next version, whose internals differ, it breaks (`demos/ClientInternals.lean`, item 42-03-st).
- *"A green `lake build` shows the project is proved."* Lean reports `sorry` as a warning, so a build can succeed with one inside; `#print axioms` and `lake check` (lesson 41-05) answer different questions.

**Read more.** The Lean reference manual: [Source Files and Modules](https://lean-lang.org/doc/reference/4.36.0/Source-Files-and-Modules/), in particular [Modules and Visibility](https://lean-lang.org/doc/reference/4.36.0/Source-Files-and-Modules/#module-scopes); [Lake](https://lean-lang.org/doc/reference/4.36.0/Build-Tools-and-Distribution/Lake/) and its [test and lint drivers](https://lean-lang.org/doc/reference/4.36.0/Build-Tools-and-Distribution/Lake/#test-lint-drivers); [Reservoir](https://reservoir.lean-lang.org/), the package index.

## 42-04 · Upgrades

**The idea.** A proof is checked against particular versions of Lean and of its libraries, and three files pin them: `lean-toolchain` (the exact Lean, which elan runs), `lake-manifest.json` (the exact commit of every dependency, written by Lake, never edited by hand) and the `rev` of each `require` in `lakefile.toml` (what `lake update` may choose). Nothing moves until you move it, provided `rev` names a tag or a commit: a branch name lets the next `lake update` pick whatever the branch points to that day. An **upgrade** moves the pins on purpose, on a branch: bump `lean-toolchain`, run `lake update` (and `lake exe cache get` after Mathlib moves), build, read every warning, migrate, rebuild until no warning is left, merge through a pull request whose diff the reviewers read. A **release-candidate job** builds the project against each new Lean release candidate, on a schedule, so the warnings arrive early and block nobody; the course plans one for itself that is not running yet.

**Deprecations.** A library that renames a lemma usually keeps the old name for a while as an **alias**, marked `@[deprecated new (since := "date")]`. Every use of the old name still builds and prints a warning that names the new one: the warning is the migration guide, written once by the author. A later release deletes the alias, and the old name becomes an unknown identifier, whose message no longer says what to use instead. Migrate while the warning still talks. Lean's own library does this too: on the course's pin, `Nat.lt_succ` points to `Nat.lt_succ_iff` (`demos/CoreDeprecation.lean`), and on the Math lens Mathlib's `push_neg` points to `push Not` (`math/chapters/42-proof-engineering/demos/PushNegRetired.lean`). Both demos are version-scoped: they record facts about these pins.

**For readers who program.** The pins are a pinned compiler and a lockfile; `lake update` moves the lockfile; a deprecated alias is the usual way to rename a public function across one release. In Lean the interface is wider: names, `@[simp]` tags and tactic behaviour all count.

**For readers who write proofs.** A paper proof cites a lemma by its content; a formal proof cites it by name. Renames for clarity are common in a large library, so the old names live on, with warnings, long enough for everyone downstream to follow.

**Worked example.** `demos/DeprecatedRename.lean` renames `remaining_le` to `remaining_le_limit` and keeps the old name:

```lean
@[deprecated remaining_le_limit (since := "2026-12-01")]
theorem remaining_le (q : Quota) : remaining q ≤ q.limit := remaining_le_limit q
```

A client that still writes `remaining_le` builds, with a warning that names `remaining_le_limit` and a hint that shows the edit. The migrated client cites the new name and builds with no message.

**Real mistakes.** First, reading a deprecation warning as a failure, or ignoring it until the alias is deleted. Second, pasting code written for another version: Lean 3 names are not deprecated in Lean 4, they are unknown (`demos/Lean3Name.lean`):

```text
error: Unknown identifier `nat.le_succ`
```

The Lean 4 name is `Nat.le_succ` (`demos/Lean4Name.lean`). Third, finishing an upgrade by weakening statements until the proofs build; a statement lock, or a review that reads every statement diff, catches it (item 42-ai1).

**Read more.** [Lean's release notes and releases](https://github.com/leanprover/lean4/releases); the [Lake documentation](https://lean-lang.org/doc/reference/4.36.0/) in the reference manual for this course's Lean; [elan](https://github.com/leanprover/elan), the toolchain manager; Mathlib's [contributor guide](https://leanprover-community.github.io/contribute/index.html).

## 42-05 · Working at community scale

**The idea.** Large formalizations are written by many people at once. A **blueprint** is the plan they share: a graph whose **nodes** are definitions and theorems, each with a Lean statement, and whose **edges** say which node's statement or proof uses which. Each theorem is **proved** (nothing it uses, directly or not, has a `sorry`), **sorry** (`sorry` is written in its own proof) or **blocked** (no `sorry` of its own, but `sorryAx` reaches its axioms through a node it uses). Work goes **skeleton first**: state every lemma with `sorry`, check that the file builds, write the main proof from the statements, then prove the leaves. Lean never refuses to cite an unfinished lemma; it records the gap as `sorryAx` in the axiom list of everything downstream, and warns only where `sorry` is written. `./prove deps <file>` prints the graph; the final check must show no `sorryAx` anywhere.

**Asking for help** at this scale means a minimal working example built out of a project: the exact error, only the definitions the failing step mentions (copied, not imported), the steps before it replaced by the goal they left, lemmas it uses kept as statements with `sorry`, no imports beyond `Init` (or `Mathlib` for a Mathlib question), checked to fail the same way on its own and at live.lean-lang.org, with the Lean version.

**CI** runs, on every change: `lake build` with warnings shown, `lake test` and `lake lint` (drivers the lakefile configures), an axiom allow-list, `lake check` (kernel replay in a sandbox; it fails on any axiom beyond the standard ones) and a job against the next Lean. None of them checks that the statements are the right ones.

**For readers who program.** A blueprint is a build graph with a status per target; `sorry` is a stub whose callers still compile, with the difference that Lean tracks every caller. Lean's own repository takes pull requests only from its team and regular contributors; everyone else opens an issue. Std ships inside Lean. Reservoir lists packages automatically and reviews none.

**For readers who write proofs.** A blueprint is a paper's lemma structure with every citation written down and every statement typed before anyone proves it, so that many people can work on it without waiting for each other.

**Worked example.** The bound blueprint (`examples/TriBound.lean`): `two_mul_tri : 2 * tri n = n * (n + 1)` (a leaf, by induction), `tri_le : tri n ≤ n * n` (uses it), and `tri_between`, which uses both. At the middle stage (`examples/TriBoundLeaves.lean`) `tri_le` is `sorry`, and `tri_between`, with its final proof already written, is blocked; proving `tri_le` turns both proved.

**Real mistakes.** First, reading the `sorry` warning as the list of what is unfinished: `demos/SorryDownstream.lean` warns on `log_bound` only, while `#print axioms main_bound` lists `sorryAx`. Second, posting a project instead of a reproduction: `demos/HookMwe.lean` reproduces the hook's failure in a dozen lines, with the same message:

```text
a possible counterexample may satisfy the constraints
```

Third, keeping hypotheses the failing step does not need, or dropping one it does: `demos/DayEndStuck.lean` has a long context to strip (42-05-st).

**Read more.** Terence Tao's [tour of the PFR blueprint](https://terrytao.wordpress.com/2023/11/18/formalizing-the-proof-of-pfr-in-lean4-using-blueprint-a-short-tour/); Lean's [contribution guide](https://github.com/leanprover/lean4/blob/master/CONTRIBUTING.md); Reservoir's [inclusion criteria](https://reservoir.lean-lang.org/inclusion-criteria); the community's page on [minimal working examples](https://leanprover-community.github.io/mwe.html); Lake in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/).
