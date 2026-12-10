---
id: 30-01
title: Setting up the math package, and what changes
minutes: 42
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [use, by_contra, push Not]
constructs: ["ℕ", "ℤ", "ℚ", "ℝ", Nat, "import Mathlib.…", "^"]
requires: []
lens: both
lab: tactic-predictor
lab_model: 30-meeting-mathlib/demos/UseLeavesAGoal
figures: [I68, I158, I158b, I3001]
recall: [06-04-a, 05-06-a, 01-06-a]
skills: [search, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: three ways to prove `∃ n : Nat, 3 < n` with the witness 4 ({{lesson 06-04}}), which way of "assuming the opposite" needs a classical axiom ({{lesson 05-06}}), and when a short name works without its namespace ({{lesson 01-06}}). The first matters most today: this lesson adds a fourth way, and it behaves differently from the three you know.

## COMMIT

This chapter opens with a question from school algebra. For any two real numbers `a` and `b`:

```lean
theorem two_squares (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by
  sorry
```

Mathlib, the community's library of formalized mathematics, already proves this fact under some name. Lesson {{lesson 30-02}} builds a guess at that name, and {{lesson 30-03}} finds it. First you need Mathlib running, and you need to know what changes in a file that uses it.

A file uses a library only if it says so on its first lines, with `import`. No file of chapters 00 to 12 writes `import Mathlib`. Mathlib brings a new tactic for existential goals, `use`.

```commit
id: a
kind: choice
prompt: A file imports Mathlib. Its goal is `∃ n : ℕ, 3 < n`, and you write `use 4`, with the witness 4 that `exists 4` used in chapter 06. What does Lean show after that line?
choice: x | No goals: `use` is core's `exists` under another name, and closes what is left. | misc=M82
choice: y | The goal `3 < 4`, still to prove. | correct
choice: w | An error: `4` is read as a `Nat`, and the goal asks for an `ℕ`. | misc=M95
choice: z | No goals: once the witness is right, `use` finishes the goal. | misc=use-closes-goal
feedback: x | `use` is not part of Lean 4 itself: Mathlib defines it, and a file without the import does not have it at all (REASON reads that message). It also behaves differently from `exists`: it tries only a few quick moves on what is left.
feedback: w | `ℕ` and `Nat` are the same type: `ℕ` is only another way to write `Nat`, and REASON shows Lean saying so. The witness fits.
feedback: y | Right. `use` puts 4 in place of `n` and tries a few quick moves on `3 < 4`; here they fail, so the goal stays for the next line.
feedback: z | The witness 4 is right, and the goal is still open: `use` tries only a few quick moves on what is left, and here they do not close it. The lab shows the goal it leaves.
```

The second question is about a name an assistant wrote. `push_neg` is a tactic name you will meet on many web pages.

```commit
id: b
kind: choice
prompt: An assistant's proof ends with the line `push_neg at h`. You run it in a file that imports this course's Mathlib. What happens?
choice: z | It runs, and Lean warns that `push_neg` is deprecated and names `push Not`. | correct
choice: x | It runs with no message: a tactic name an assistant writes is current. | misc=M83
choice: y | Lean stops: `push_neg` was removed, so it is an unknown tactic. | misc=deprecated-means-gone
choice: w | It runs with no message: a line that worked for its author works on any pin. | misc=M13
feedback: z | Right. The proof still works, and the warning tells you what to write instead.
feedback: x | An assistant learned from text written over several years, for several versions of Mathlib. Whether a name is current is a fact about one version: the one your project pins. Lean tells you, if you read its warnings.
feedback: y | "Deprecated" means "still here, but scheduled to go": the name works on this version and prints a warning that names what to write instead. Removal comes in a later release. That is why you should update the line now, while Lean still tells you the new name.
feedback: w | A proof depends on more than its own lines: on the Lean version, on the libraries the file imports and on their versions. Here the name still runs, but not silently: the version shows in a warning.
```

## LAB

:::lab tactic-predictor model=30-meeting-mathlib/demos/UseLeavesAGoal caption="What you're looking at: an existential goal about natural numbers, in a file that imports Mathlib, and several first moves. Lean ran each on that goal; the lab shows which closed it, which left a goal, and which failed."
Before each move, say which of three things happens: it closes the goal, it leaves a goal (write down which one), or it fails. Start with `use 4`, the line from commit a, then compare it with `exists 4` from {{lesson 06-04}}.
:::

:::reveal a
The goal {{goals 30-meeting-mathlib/demos/UseLeavesAGoal@u1}} is left. `use 4` put 4 in place of `n`, tried a few quick moves on what remained, and stopped. The lab shows the same move once more: core's `exists 4` closed the goal outright.
:::

:::misconception M82 src=math/chapters/30-meeting-mathlib/demos/NoMathlibNoUse.lean
`use`, `by_contra` and `push Not` are not part of Lean 4 itself. `use` and `push Not` are defined in Mathlib, and `by_contra` in Batteries, a smaller library that Mathlib builds on. In a file without `import Mathlib`, Lean answers "unknown tactic" for `use` and for `by_contra`, and the demo shows both. REASON reads that message.
:::

:::misconception M95 src=math/chapters/30-meeting-mathlib/demos/NatIsNat.lean
`ℕ` is not a new type. It is Mathlib's notation for `Nat`, the type you used from chapter 01 on, and Lean proves `ℕ = Nat` by `rfl`.
:::

:::reveal b
It runs, with a warning. On this pin `push_neg` still works; Lean says it is deprecated and names its replacement, `push Not`. The fold quotes the warning.
:::

:::deeper
The warning, pinned on this course's Mathlib by `demos/PushNegRetired.lean`, a read-only demo (the course itself writes `push Not`):

````lean
/--
warning: `push_neg` has been deprecated. Prefer using `push Not` instead.
If you'd rather continue using `push_neg` in your project, you can implement it as follows:
```
open Lean.Parser.Tactic in
macro "push_neg" cfg:optConfig loc:(location)? : tactic =>
  `(tactic| push $cfg:optConfig Not $[$loc]?)
```
-/
#guard_msgs in
example (x : ℝ) (h : ¬(x ≤ 0)) : 0 < x := by
  push_neg at h
  exact h
````

The first line is the part to act on. The rest offers a way to keep the old name in your own project by defining it yourself; in this course, write `push Not`.
:::

:::misconception M83 src=math/chapters/30-meeting-mathlib/demos/PushNegRetired.lean
A tactic name from the web or from an assistant may belong to another version. Check it against your pin: read Lean's warnings, and prefer the name the warning gives.
:::

:::misconception M13 src=math/chapters/30-meeting-mathlib/demos/OldNames.lean
A snippet is written for one version of Lean and Mathlib. On another version it can fail: Lean 3 syntax, a lemma that was renamed, a tactic from a library the file does not import. The demo checks names from older posts against this course's Mathlib: two are unknown here, and one fact now lives under a new name.
:::

## REASON

### Mathlib arrives once

The course has two Lean packages. The core package, at the repository root, needs nothing but Lean. The math package, in `math/`, holds the Mathematics path and depends on Mathlib, so a learner who never takes this path never downloads it.

Before a file can import Mathlib, every Mathlib file must be compiled: Lean reads each of its files and checks every proof in them, and Mathlib has a great many. On your machine that would take hours. Mathlib publishes the results of that check, the compiled files, for each version, so you download them instead. One command fetches them for the exact version this course fixes, its **pin**:

```sh
cd math && lake exe cache get
```

`lake` is Lean's build tool, and `lake exe cache get` runs a small download program that Mathlib ships. Run it once; `START.md` lists the disk space and memory it needs. Never build Mathlib from source, and never run `lake update` in the course: that moves the pin. Afterwards `./prove doctor` reports Mathlib's version and whether its compiled files are present, and `./prove check 30-01` checks items under `math/` through the math package with no setting from you.

In the editor, open the repository's root folder, as before. The first time a file that imports Mathlib opens, the Infoview shows a progress message while Lean loads Mathlib's compiled files into memory, and the goals appear only after that; later files open faster.

:::familiar code
The pin works like a lockfile: `lean-toolchain` and `lake-manifest.json` fix the exact versions, as `package-lock.json` or `Cargo.lock` do. `lake exe cache get` is a binary cache: it downloads build outputs that match the locked revision, so you never compile the dependency yourself.
:::

:::deeper
`math/lakefile.toml` is short. It names the package, requires Mathlib at the course's tag, turns `autoImplicit` off as the core package does, and sets one option, `allowNonModules`. Mathlib is written with Lean's module system, which arrives in chapter 42. A file that imports such a package without being a module itself makes Lake warn. The chapter files are plain files, not modules: the engine and the editor check each one on its own. The option tells Lake that this is intended.
:::

### Your own Mathlib project

For your own Mathlib work, `./prove my-proofs init --math` writes `math/my-proofs/`, a private folder (git ignores it) that uses the Mathlib you downloaded. `./prove my-proofs export --math <dir>` turns it into a standalone project, which Lake builds on its own: `cd <dir>`, then `lake exe cache get`, then `lake build`. The first figure, from {{lesson 09-06}} on the core paths, shows the files of an exported project.

:::figure I158 caption="What you're looking at: the files of an exported project and the tool that reads or writes each, and who writes lean-toolchain: lake new writes your default Lean, the course's export writes the course pin." misread="lake new picks the course's Lean"

A Mathlib project has the same files, and two of them carry Mathlib's versions:

:::figure I158b caption="What you're looking at: the files of a Mathlib project. lean-toolchain must name the Lean that Mathlib's version needs, the lakefile requires Mathlib at a tag, and the manifest records its exact commit." misread="any Lean version can build any Mathlib"

In such a project, `lean-toolchain` names Mathlib's Lean version, here {{version lean}}; `lakefile.toml` requires Mathlib at the course's version, {{version mathlib}}; and the manifest, `lake-manifest.json`, records the exact commit. `./prove doctor --project <dir>` checks the first two against the course's pins. After any `lake update`, run `lake exe cache get` again before you build.

:::deeper
**Starting a Mathlib project with Lake.** `lake new <name> math` writes a project from Mathlib's template: a `lakefile.toml` with a `[[require]]` block for Mathlib and a `lean-toolchain`. The block has the same three lines as the one in `math/lakefile.toml`: the name `mathlib`, where to fetch it, and `rev`, the Mathlib tag. Lake fills that tag and the toolchain from the Lean that ran the command, so run it with the Lean version you want and compare both files with `./prove doctor --project <name>`. Then `cd <name>`, `lake exe cache get`, and open the folder `<name>` itself in your editor.

**Why not update?** `lake update` moves Mathlib to a newer commit. Mathlib changes all the time: lemmas are renamed, old names are deprecated and later removed, tactics change their behaviour, and each Mathlib version needs a particular Lean version. A proof from this course can stop working after an update, and every goal and message on these pages belongs to the pin. Finish the Mathematics path on the pin. When you update your own project later, update `lean-toolchain` to the Lean version the new Mathlib names, run `lake exe cache get`, build, and read every deprecation warning: each one names the new spelling. Chapter 42 treats upgrades in full.
:::

### `ℕ` is a new way to write `Nat`

In a file that imports Mathlib, Lean prints natural numbers differently. `#check e` prints the type of `e`:

```lean
/-- info: 3 : ℕ -/
#guard_msgs in
#check (3 : Nat)

-- Does `rfl` accept this equation?
example : ℕ = Nat := rfl
```

`ℕ` is notation, a second spelling, for `Nat`; `rfl` accepts the equation because both sides are the same term. Core lemmas keep their names and are printed with the new symbol:

```lean
/-- info: Nat.lt_irrefl (n : ℕ) : ¬n < n -/
#guard_msgs in
#check Nat.lt_irrefl
```

:::familiar math
The other three number systems come the same way:

| Symbol | Read | Typed | Spelling for |
|---|---|---|---|
| `ℕ` | "N" | `\N` | `Nat`, the natural numbers 0, 1, 2, … |
| `ℤ` | "Z" | `\Z` | `Int`, the integers |
| `ℚ` | "Q" | `\Q` | `Rat`, the rational numbers |
| `ℝ` | "R" | `\R` | `Real`, the real numbers |
:::

Chapter 31 shows how they relate to each other. Powers are written with `^`, read "to the power" and typed `^`: `a ^ 2` is `a * a`, and the statements of this branch write their squares that way. Your own proof lines may write it too.

### Where a tactic comes from

A tactic belongs to a library, and a file reaches it through its imports.

:::figure I3001 caption="What you're looking at: three nested libraries, each with some of its tactics. A file with no import sees Lean core only; a file that imports Mathlib sees all three, because Mathlib brings Batteries and Lean core with it." misread="every tactic you see online is part of Lean"

Each tactic sits where the course's tactic registry records it on this pin. `by_contra` is the surprise: Batteries defines it, and a file reaches it through `import Mathlib`.

### Three Mathlib tactics

**`use w`** gives the witness `w` for an `∃` goal, then tries a few quick moves on what is left. On `∃ n : ℕ, 3 < n` those moves fail, and the goal stays:

:::state 30-meeting-mathlib/demos/UseLeavesAGoal@u1 after

{{fact 30-meeting-mathlib/demos/UseLeavesAGoal#u1 goals_after}} goal is left, under the case name `h`, and the next line of `exists_above_three` closes it with `decide`.

:::fold Write something before opening: a classmate says that once the witness is right, `use` finishes the goal. What did the lab show?
`use 4` left a goal open, although its witness is right. Core's `exists 4` closed the same goal, because it tries harder on what is left. With `use`, read the goal after the line, and close it yourself when it stays.
:::

Choosing the witness is a CHOICE, in the words of {{lesson 04-03}}: a kind of move that, in some state, turns a provable goal into one no tactic can prove. `use 3` is such a move on a goal that asks for a number between 3 and 10: in `demos/WrongWitness.lean` it leaves {{goals 30-meeting-mathlib/demos/WrongWitness@w1}}, which is false.

**`by_contra h`** proves a goal `p` by contradiction: it adds `h : ¬p` and makes the goal `False`. The lab ran it on the existential too, where it is not needed; it left {{goals 30-meeting-mathlib/demos/UseLeavesAGoal@c0}}, which `exact h ⟨4, by decide⟩` then closes. Here it is where it matters:

```lean
theorem of_not_not_prop (p : Prop) (h : ¬¬p) : p := by
  by_contra hp -- @at c1
  exact h hp -- @at c2
```

:::state 30-meeting-mathlib/examples/ClassicalByContra@c1 after

{{lesson 05-06}} showed that proving `p` this way needs a classical axiom, and the axiom list says so: {{fact 30-meeting-mathlib/examples/ClassicalByContra axioms}}.

:::deeper
`by_contra` does not always use the classical step. When the goal is a negation `¬q`, it introduces `q`, as `intro` would. When Lean can decide the goal by computing, as with comparisons of natural numbers, it uses the decidable version of proof by contradiction. `demos/ByContraFootprint.lean` pins the difference:

```lean
theorem le_of_not_lt_nat (a b : ℕ) (h : ¬b < a) : a ≤ b := by
  by_contra hab
  omega

/-- info: 'ByContraFootprint.le_of_not_lt_nat' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms le_of_not_lt_nat
```

`Classical.choice` is missing from this list; it is on the list of `of_not_not_prop`. Over ℝ the difference rarely shows: `no_largest_real` below has no `by_contra` in it, and its list contains `Classical.choice` all the same.
:::

**`push Not`** moves a negation inward. `Not` is the definition behind `¬` ({{lesson 05-03}}), and `push` moves it past each symbol in turn: `¬∃ x, P x` becomes `∀ x, ¬P x`, `¬∀ x, P x` becomes `∃ x, ¬P x`, and `¬(x ≤ M)` becomes `M < x`. On the lab's goal there was no `¬` to move, and Lean said so:

```lean src=math/chapters/30-meeting-mathlib/demos/UseLeavesAGoal.lean
/-- error: `push Not` made no progress on the goal -/
#guard_msgs in
example : ∃ n : ℕ, 3 < n := by
  push Not
```

With `at h` it works on a hypothesis instead of the goal:

```lean
theorem pos_of_not_nonpos (x : ℝ) (h : ¬ x ≤ 0) : 0 < x := by
  push Not at h -- @at q1
  exact h -- @at q2
```

:::state 30-meeting-mathlib/examples/NoLargestReal@q1 both

The hypothesis now says `0 < x`, which is the goal. The move from `¬ x ≤ 0` to `0 < x` rests on a lemma about orders. Its partner for `<`, the iff between "not below" and "at least", is the card exercise 30-01-ex2 uses. A card is the line `#check` prints for a name, and this is your first Mathlib one, so here is how to read it. Read a card from its last colon: what follows it, `¬a < b ↔ b ≤ a`, is the statement, "`a` is not below `b` exactly when `b` is at most `a`". The parts in brackets before it say which types it works for: `{α : Type u_1}` with `[LinearOrder α]` means any type whose values stand in one line, smallest to largest, as ℕ and ℝ do, and `{a b : α}` are the two values compared. {{lesson 30-02}} reads the rest, `.{u_1}` included:

```lean src=math/chapters/30-meeting-mathlib/demos/SetupCards.lean
/-- info: not_lt.{u_1} {α : Type u_1} [LinearOrder α] {a b : α} : ¬a < b ↔ b ≤ a -/
#guard_msgs in
#check not_lt
```

`push Not` also moves `¬` past quantifiers. Past `∀` the step is classical: "not every `n` is below 5" becomes "some `n` is at least 5", a claim that a particular `n` exists, drawn from a claim about all infinitely many `n` that no computation can check one by one. That is why the axiom list shows `Classical.choice` even over the natural numbers, where each single comparison can be computed:

```lean src=math/chapters/30-meeting-mathlib/demos/ByContraFootprint.lean
theorem exists_ge_of_not_all_lt (h : ¬ ∀ n : ℕ, n < 5) : ∃ n : ℕ, 5 ≤ n := by
  push Not at h
  exact h

/--
info: 'ByContraFootprint.exists_ge_of_not_all_lt' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms exists_ge_of_not_all_lt
```

Past `∃` it is not: "no `n` has the property" already says, of each `n`, that it fails, and the same demo pins a proof with no classical axiom:

```lean src=math/chapters/30-meeting-mathlib/demos/ByContraFootprint.lean
theorem forall_not_of_not_exists (P : ℕ → Prop) (h : ¬ ∃ n, P n) : ∀ n, ¬ P n := by
  push Not at h
  exact h

/-- info: 'ByContraFootprint.forall_not_of_not_exists' depends on axioms: [propext] -/
#guard_msgs in
#print axioms forall_not_of_not_exists
```

Here are the new tactics next to what you knew, once on a buffer size and once on the real line:

:::two-handed code name="the buffer size"
A queue must accept more than 3 items, so some buffer size above 3 must exist. Core Lean proves it in one line with `exists`:

```lean
example : ∃ n : ℕ, 3 < n := by
  exists 4
```

Mathlib's `use` gives the same witness and leaves the comparison to you:

```lean
theorem exists_above_three : ∃ n : ℕ, 3 < n := by
  use 4 -- @at u1
  decide -- @at u2
```
:::
:::two-handed math name="no largest real"
No real number is at least every real number.

```lean
theorem no_largest_real : ¬ ∃ M : ℝ, ∀ x : ℝ, x ≤ M := by
  push Not -- @at p1
  intro M -- @at p2
  use M + 1 -- @at p3
  exact lt_add_one M -- @at p4
```
:::

After `push Not`, the negation is gone, and the statement reads "for every `M`, some `x` is larger":

:::state 30-meeting-mathlib/examples/NoLargestReal@p1 after

After `intro M` and `use M + 1`, the goal is the one fact the paper proof needs:

:::state 30-meeting-mathlib/examples/NoLargestReal@p3 after

`lt_add_one` closes it. Its card:

```lean
/--
info: lt_add_one.{u_1} {α : Type u_1} [One α] [AddZeroClass α] [PartialOrder α] [ZeroLEOneClass α] [NeZero 1]
  [AddLeftStrictMono α] (a : α) : a < a + 1
-/
#guard_msgs (whitespace := lax) in
#check lt_add_one
```

A card is long, and most of it is for later. The names in square brackets are conditions Lean checks for you about the type `α`, as a generic function in a programming language can require `T: Ord + Mul` of its type parameter; {{lesson 30-04}} reads them. For now, read past the last colon: for any `a`, `a < a + 1`.

### Version smells

Code from the web or an assistant fails on your pin in three typical ways, each with a message that confirms it.

:::figure I68 caption="What you're looking at: three kinds of snippet that do not fit this course's pin, each with the message that reveals it and the fix." misread="every snippet online fits your pin"

The first, Lean 3 syntax, you met in {{lesson 00-05}}. The second is a name this pin does not know:

```lean src=math/chapters/30-meeting-mathlib/demos/OldNames.lean
/-- error: Unknown identifier `lt_div_iff` -/
#guard_msgs in
#check lt_div_iff
```

An unknown name needs a search ({{lesson 30-03}}). A name the pin still knows but has retired runs with a warning that names its replacement, as `push_neg` did in commit b. The third smell is a tactic from a library the file does not import:

:::read-the-error 30-meeting-mathlib/demos/NoMathlibNoUse
- Lean underlines `use` itself, on line {{fact 30-meeting-mathlib/demos/NoMathlibNoUse first_error_line}}: the problem is the word, before any goal is looked at.
- "unknown tactic" comes from the parser, the part of Lean that reads your text and sorts it into commands, terms and tactics before anything is checked. It does not know this word as a tactic in this file. It says nothing about whether the proof idea is right.
- The second message follows from the first: the line did nothing, so the goal is still open. The same pair of messages appears for `by_contra`.
- The cause is the missing `import Mathlib`, which core files never write. The fix: in a core file, use core's own move, `exists 4`; or work in a file of the math package.
:::

:::paper
There is no largest real number. Suppose some real M were at least every real number. Then M + 1 ≤ M, so 1 ≤ 0, which is false. Put without contradiction: given any real M, the number M + 1 is larger than M, so M is not the largest.
:::

:::not-proved
A Mathlib proof trusts Mathlib's definitions and Lean's kernel, not the prose its authors wrote: `no_largest_real` is about Mathlib's `ℝ` and its order, as Lean defines them. Its axioms are {{fact 30-meeting-mathlib/examples/NoLargestReal axioms}}. `Classical.choice` comes from two sources here: the Mathlib facts about `ℝ` it uses, and `push Not`, which moves `¬` past `∀` (and turns `¬ x ≤ M` into `M < x` over ℝ) by classical steps; moving it past `∃` needs no classical axiom. `of_not_not_prop` gets it from `by_contra`: {{fact 30-meeting-mathlib/examples/ClassicalByContra axioms}}. When `use` leaves a goal, the proof is not done: what it leaves is yours to close.
:::

:::from-code
A tactic from an unimported library is like a function from a package you never installed: the name means nothing to the compiler until the dependency is declared. `exists` and `use` are two functions with the same purpose from two libraries, and they differ in what they do after the witness.
:::

:::from-math
Mathlib's `ℝ` is the real numbers, built from Cauchy sequences of rationals; you never need the construction, only the facts proved about it. A file that imports Mathlib is like a paper that cites a standard textbook: every result in it is available by name, and nothing else is.
:::

## IN YOUR EDITOR

Open `math/chapters/30-meeting-mathlib/demos/UseLeavesAGoal.lean` and put the cursor at the end of the `use 4` line of `exists_above_three` (line {{fact 30-meeting-mathlib/demos/UseLeavesAGoal#u1 line}}). The Infoview shows:

:::state 30-meeting-mathlib/demos/UseLeavesAGoal@u1 after

Move the cursor to the line before and compare: the `∃` is gone, and the witness has taken the place of `n`. Then check this lesson's exercises from the repository root:

```sh
./prove check 30-01
```

To check the worked file on its own, run `./prove check math/chapters/30-meeting-mathlib/examples/NoLargestReal.lean`. You should see:

:::expected 30-meeting-mathlib/examples/NoLargestReal

## PRACTICE

**Warm-up** (`30-01-ex1`): your first Mathlib file. Two existential statements, one over `ℕ` and one over `ℤ`; give each witness with `use`, then read and close the goal it leaves.

**Core** (`30-01-ex2`): two statements about real numbers with a negation in them: there is no smallest positive real number, and a real number at most every positive number is at most zero. `push Not`, `use` and `by_contra` each do their part. Both proofs need two facts about `ε / 2`: it is positive when `ε` is, and it is below `ε`. `exact?` may find them while you work; the finished file names them, because the check refuses the search tactics.

**Read the proof state** (`30-01-st`, off the clock): a teammate's `use` picks a witness that makes the goal false, and the next line fails. Find the step where the proof died, then prove the statement.

**AI** (`30-ai2`, off the clock): an assistant's proof that builds with a deprecation warning. Judge it, update it, and explain the change. It is checked on its own, with `./prove check 30-ai2`.

:::exercises

## EXPLAIN IT

Open `math/chapters/30-meeting-mathlib/NOTES.md` (run `./prove notes 30` first if it does not exist yet) and answer the three prompts under 30-01, about the Core exercise (`30-01-ex2`).

Compare your answers with "30-01 check your explanation" in `math/chapters/30-meeting-mathlib/HINTS.md`.

## CARDS

```card
id: 30-01-a
q: A file has no `import Mathlib`. Which of `exists`, `omega`, `use`, `by_contra` and `push Not` run in it, and what does Lean say about the others?
a: `exists` and `omega`: they are Lean core. `use` and `push Not` come from Mathlib and `by_contra` from Batteries; for each of those Lean reports "unknown tactic", and then that the goal was never proved.
```

```card
id: 30-01-b
q: Lean warns "`push_neg` has been deprecated. Prefer using `push Not` instead." An assistant summarises: "`push_neg` no longer works; delete the line." Is the summary accurate?
a: No. On this pin `push_neg` still runs; the warning says it is deprecated and names its replacement. Replace it with `push Not`; deleting the line loses a step of the proof.
```
