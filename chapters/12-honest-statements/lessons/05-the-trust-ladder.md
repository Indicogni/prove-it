---
id: 12-05
title: The trust ladder
minutes: 40
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: plausible-proof
lab_model: 12-honest-statements/LadderClaim
figures: [I37, I60, I1206]
recall: [00-04-a, 00-04-b, 03-03-a]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 00-04}}: the three things you look for before you say "Lean accepted it", and what a tactic with a bug can and cannot do. From 03-03: what a `sorry` warning tells you, and what it leaves out. This lesson puts those checks in order and adds the ones a course exercise runs on top of them.

## COMMIT

This lesson introduces no new tactic. It is about which check tells you what. Proofs in a team arrive as **pull requests** (PRs): a pull request is a proposed change to a shared repository, with a short description by its author, and a reviewer decides whether it is merged. Most projects also run **CI** (continuous integration): a server that builds every pull request and runs the project's checks. A teammate opens a pull request: insertion sort keeps the length of its input. Here is the file, from `demos/SorryInHelper.lean`, without its last command:

```lean
/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- Insertion sort. -/
def insertionSort : List Nat → List Nat
  | [] => []
  | x :: xs => orderedInsert x (insertionSort xs)

theorem orderedInsert_length (x : Nat) (ys : List Nat) :
    (orderedInsert x ys).length = ys.length + 1 := by
  sorry

theorem insertionSort_length (xs : List Nat) : (insertionSort xs).length = xs.length := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [insertionSort, orderedInsert_length, ih, List.length_cons]
```

The pull request is about `insertionSort_length`. The helper `orderedInsert_length` says that inserting one value adds one to the length.

```commit
id: a
kind: choice
prompt: Lean prints one warning, at orderedInsert_length. Is insertionSort_length proved?
choice: x | No: it uses the helper, so it rests on the helper's sorry. | correct
choice: y | Yes: it has no warning of its own. | misc=no-warning-means-proved
choice: z | Yes, for now: the helper's `sorry` is a placeholder, and the main proof is complete. | misc=M7
choice: w | No: the build failed. | misc=sorry-fails-build
feedback: x | Right. The main proof rewrites with the helper's equation, and nobody proved that equation. The lesson shows which command makes this visible.
feedback: y | A warning sits where `sorry` is written, and only there. `insertionSort_length` contains no `sorry`, so it gets no warning, but its `simp only` line uses `orderedInsert_length`, whose proof is missing.
feedback: z | The main proof's own text is complete, and it rewrites with the helper's equation, which nobody proved. `sorry` is not a placeholder that waits harmlessly: it closes any goal, true or false, and every theorem that uses the helper inherits it. The warning does not say which theorems those are.
feedback: w | The file builds. `sorry` produces a warning, not an error, so that you can work on one proof while the rest of the file still checks. That is why it is easy to miss.
```

A second file, from `demos/AxiomHook.lean`, on the chapter's opening page:

```lean
/-- A basic principle, declared without proof. -/
axiom cheat : 1 = 2

theorem one_eq_two : 1 = 2 := cheat
```

`axiom` declares a name with a type and no proof; Lean accepts it as a basic principle, like the three standard ones from {{lesson 00-04}}.

```commit
id: b
kind: choice
prompt: The file builds with no error and no warning. Which check shows that one_eq_two rests on something nobody proved?
choice: x | `#print axioms one_eq_two`, or `./prove axioms` on the file. | correct
choice: y | `#check one_eq_two`: the axiom shows in the theorem's type. | misc=check-shows-axioms
choice: z | The kernel's check: it refuses `cheat` as a proof unless `1 = 2` holds. | misc=M8
choice: w | `lake build`: a theorem that rests on an unproved principle turns the build red. | misc=M1
feedback: x | Right. The axiom list names every principle the theorem rests on, and `cheat` is not one of the standard three.
feedback: y | `#check` prints a theorem's statement, here `1 = 2`. What the proof rests on is not part of the statement, so `#check` cannot show it.
feedback: z | The kernel checks every step against the axioms it is given and never asks where they came from. Given the axiom, `cheat` is a correct proof of `1 = 2`, and the kernel accepts it.
feedback: w | The prompt says the build is green, and that is the problem: a declared axiom never makes it red. A green build answers "are there errors?", and this file has none.
```

## LAB

:::lab plausible-proof model=12-honest-statements/LadderClaim caption="What you're looking at: an assistant's pull request claiming insertion sort keeps length. Mark every line you doubt, pick the tag for the flaw no build message shows, then read each tool's verdict."
Two lines carry a problem. Before you open the verdicts, say for each one which check would catch it: the build, its warnings, or the axiom list. The last tool runs the claim on one input; decide first what it can tell you.
:::

:::reveal a
No. `insertionSort_length` uses the helper, so it rests on the helper's `sorry`. The demo's last command asks Lean, and the reply is pinned in the file:

```lean
/-- info: 'SorryInHelper.insertionSort_length' depends on axioms: [propext, sorryAx] -/
#guard_msgs in
#print axioms insertionSort_length
```

`sorryAx` is the axiom behind every `sorry`. The build itself printed {{fact 12-honest-statements/demos/SorryInHelper warnings}} warning, at the helper:
:::

:::expected 12-honest-statements/demos/SorryInHelper

:::misconception M7 src=chapters/12-honest-statements/demos/SorryInHelper.lean
`sorry` is not a harmless placeholder. It is the axiom `sorryAx`, which proves any statement at all, and it reaches every theorem that uses the declaration it sits in. In 03-03 you watched it spread inside one file; in a pull request it spreads into the theorem the request is about, and the warning stays behind at the helper.
:::

:::reveal b
`#print axioms one_eq_two`, or `./prove axioms` on the file. The axiom list names {{fact 12-honest-statements/demos/AxiomHook axioms}}, which is not one of `propext`, `Quot.sound` and `Classical.choice`. The lab's fixture hid the same thing behind a friendlier name, `length_cons'`, and a docstring that calls it a standard fact.
:::

:::misconception M8 src=chapters/12-honest-statements/demos/AxiomHook.lean
Tactics build a proof and the kernel checks it, so a tactic with a bug cannot prove `1 = 2`. An axiom can. The kernel checks every step against the axioms it is given and never asks where they came from. A false axiom is not a bug in any tactic; it is a premise, and the axiom list is where premises show.
:::

## REASON

If you picked "it has no warning of its own", you read the warnings as a list of everything wrong with the file. If you picked "the green build" or "the tactics", you asked a check a question it never answers. Each check answers one question. In order, they form the **trust ladder**: the checks you run before you rely on a proof, each with one command, what it catches, and what it misses.

:::figure I60 caption="What you're looking at: the trust ladder, read from the bottom up: each rung has one command, what it catches and what it misses. Above the top rung sits a question no rung answers." misread="the top rung means “correct”"

### The first three rungs: build, warnings, axioms

**Green build.** No errors: every step Lean was asked to check went through. Lean refuses a wrong step at once. `demos/OneEqTwoRefused.lean` asks `decide` to check the hook's statement with no axiom to lean on:

:::read-the-error 12-honest-statements/demos/OneEqTwoRefused
- Lean underlines `decide`, on line {{fact 12-honest-statements/demos/OneEqTwoRefused first_error_line}}, the tactic asked to settle the goal.
- "proved that the proposition `1 = 2` is false": `decide` evaluated both sides, found two different numbers, and reports that the statement is false, not that it gave up.
- The cause is the statement. No step can prove it, so the build fails, as it should.
- Set this file beside `demos/AxiomHook.lean`. The only difference that matters is one line, `axiom cheat : 1 = 2`, and with it the file is green. Nothing in the build output, error or warning, mentions that line.
:::

**Warnings.** Read every one. A green build with a warning is not a clean build: the `sorry` warning means a proof is missing. It appears once, at the declaration whose text contains `sorry`, and nowhere else.

:::figure I1206 caption="What you're looking at: a sorry in a helper, the theorem that uses it, and a theorem above that; the warning stays at the helper, and each theorem above rests on the hole." misread="a theorem with no warning of its own is proved"

**Axioms.** `#print axioms <name>` in the editor, or `./prove axioms <file>`, follows every name a theorem's statement and proof use, down through helpers and library proofs, and lists the axioms it reaches (figure I37, from 03-03). Beyond the standard three, three kinds of name can appear: `sorryAx`, the trace of a `sorry`; an axiom someone declared; and the axiom that `native_decide` adds.

`native_decide` is a tactic an assistant may suggest when `decide` gives up. It compiles the statement's decision procedure with Lean's **compiler** (the tool that turns source code into a program a machine can run) and runs it outside the kernel, interpreted or as native code, and believes the answer. The kernel never sees the computation. So Lean records the trust as an axiom made for that one use, and the axiom list is where it shows: you are now trusting the compiler, the interpreter and the runtime, which is far more code than the kernel. Graded work refuses it. The deeper fold at the end of REASON shows it on one sum.

:::figure I37 caption="What you're looking at: the layers a theorem rests on, from its hypotheses down to the kernel. The axioms of the definitions and library proofs it uses show up in its axiom list, the layer #print axioms reports." misread="no axioms means no assumptions at all"

:::lean src=chapters/12-honest-statements/demos/AxiomHook.lean
A declared `axiom` builds with no error and no warning, and so does every theorem proved from it. The axiom list is the only place it shows: for `one_eq_two` it is {{fact 12-honest-statements/demos/AxiomHook axioms}}.
:::

:::built-but 12-honest-statements/demos/AxiomProvesAnything prompt="This file declares the same axiom, then proves the full sorting statement SortsTo for the always-empty sort. It built green with no warning. What did the kernel check?"
That `absurd cheat (by decide)` proves `SortsTo xs (mySort xs)`. From `1 = 2` and a decided `1 ≠ 2`, {{name absurd}} from 05-03 proves any goal at all, so one false axiom makes every statement provable, the full spec of a sort included. The proof is correct, given the axiom. The axiom list, {{fact 12-honest-statements/demos/AxiomProvesAnything axioms}}, is the only sign.
:::

```lean
theorem mySort_sortsTo (xs : List Nat) : SortsTo xs (mySort xs) :=
  absurd cheat (by decide)
```

Graded work accepts exactly `propext`, `Quot.sound` and `Classical.choice`. Why not refuse a list of bad names instead? Such a **deny-list** cannot foresee a new name: anyone can declare an axiom under any name, as the lab's `length_cons'` did. An **allow-list**, the names to accept, refuses every name it does not know, including names nobody has invented yet.

:::familiar math
If you write proofs, you already work this way. ZFC is an allow-list of axioms, and a paper that needs one more says so in its statement: "assuming the Riemann hypothesis". The three names sit on top of Lean's logic itself, a dependent type theory with universes. Lean 3's version of it, with exactly these three axioms, is equiconsistent with ZFC + {there are n inaccessible cardinals | n < ω}; sources and the Lean 4 caveat are in the box below. The list shows the additions, not the foundation. Lean's standard three hold in ordinary mathematics; any other name in the list is a hypothesis the theorem's statement does not show.
:::

:::deeper
**How strong is Lean's logic?** Mario Carneiro, *The Type Theory of Lean* (MSc thesis, Carnegie Mellon University, 2019), builds a set-theoretic model of Lean 3's type theory with `propext`, `Quot.sound` and `Classical.choice` in ZFC + {there are n inaccessible cardinals | n < ω} (Corollary 6.8). Werner's model of set theory in type theory gives the converse, so the two theories are equiconsistent (§1.2). Lean 4 keeps the same three axioms but adds kernel features, nested inductive types and eta for structures, that the thesis's proof does not cover directly (M. Carneiro, *Lean4Lean*, arXiv:2403.14064, 2024).
:::

### The upper rungs: what `./prove check` adds

The first three rungs work on any Lean file. A course exercise also has an agreed statement, the **challenge**, which the course reconstructs from its protected copy, and `./prove check` adds three checks against it.

**Statement lock.** For each locked theorem, the check compares your statement with the challenge's, structurally: the same expression, piece for piece, after Lean has read both. It catches a statement edited into an easier one: a hypothesis added, a conclusion weakened. It does not ask whether two statements mean the same thing: the Warm-up has you add ` + 0` to a statement, and the lock refuses it. Run it there and read the line that names the lock.

**Kernel replay.** Every constant your file declares is re-checked by the kernel in a separate, clean **process** (a separate running program, with its own memory), where no code from your file runs. It catches a proof the kernel never checked, which a file can arrange with code of its own ({{lesson 00-04}}; the deeper fold on replay).

**Comparator.** The top rung. `lake comparator` builds the challenge and your file in a **sandbox**, a process that cannot read or write files outside the ones it is given, and checks the same things again there. It catches a file that tampers with the check itself. `./prove check <ID> --sandbox` runs it after the ordinary check, on a Linux host with unprivileged user namespaces (`./prove doctor` says whether yours has them); otherwise the sandboxed verdict comes from the course's CI.

### The top rung is not "correct"

Climb every rung and you know this much: your proof proves the agreed statement, from the definitions as written, with only the standard axioms, and nothing interfered with the check. You still do not know whether the agreed statement says what anyone meant. `mySort_sorted` from {{lesson 12-01}} passes every rung. So does a theorem whose hypotheses can never hold ({{lesson 12-02}}) and one that is true only because of a junk value ({{lesson 12-03}}).

:::fold Write something before opening: a proof passes every rung. Name two ways it can still be the wrong result.
The statement can be weak: it accepts a wrong answer, as "sorted" accepts the empty list. Its hypotheses can clash, so it is about nobody. It can hit a junk value, as an unguarded withdrawal does. The definitions can model the wrong thing, and the compiled program is a different object from the definition the proof is about. The ladder checks the proof against the statement; {{lesson 12-01}} to {{lesson 12-03}}, and on the core paths {{lesson 12-04}}, check the statement against what was meant, and {{lesson 12-06}} puts both into one audit.
:::

### Two results that rest on nothing proved

The same shape, in code and in mathematics: a theorem that builds, and a premise nobody proved.

:::two-handed code name="the PR with a helper"
The commit's file, `demos/SorryInHelper.lean`: the theorem a reviewer reads, `insertionSort_length`, has no warning and a short, plausible proof. The hole is one declaration down, where the only warning sits. A reviewer who asks "does this theorem have a warning?" approves it; one who runs `#print axioms` on it sees `sorryAx`.
:::

:::two-handed math name="a lemma quoted without its hypothesis"
Euclid's lemma says: if a prime divides a product, it divides one of the factors. `demos/EuclidWithoutPrime.lean` declares it as an axiom and leaves out the word "prime":

```lean
axiom dvd_or_dvd_of_dvd_mul' : ∀ a b c : Nat, a ∣ b * c → a ∣ b ∨ a ∣ c
```

With `a = 4` and `b = c = 2`, the premise `4 ∣ 2 * 2` holds, and the axiom yields `4 ∣ 2`. The same file proves `¬ 4 ∣ 2` by `decide`. Both build, with no error and no warning; the axiom lists, pinned in the file, are where they differ:

```lean
/-- info: 'EuclidWithoutPrime.four_dvd_two' depends on axioms: [propext, dvd_or_dvd_of_dvd_mul'] -/
#guard_msgs in
#print axioms four_dvd_two
```

A declared axiom can be true and unproved, as in the Core math exercise `12-05-ex2m`, or false, as here. The axiom list flags both alike: it shows that nobody proved the principle, not whether it holds.
:::

### What each kind of evidence covers

The ladder is about proofs. Here is the course's table for the kinds of evidence this chapter uses.

| Method | What it covers | What it leaves |
|---|---|---|
| `#eval` / `#guard` tests | the inputs tried | every other input |
| `decide` | one closed decidable statement | nothing for that statement; free variables are out of reach |
| `native_decide` | the same, by running the compiled decision procedure outside the kernel | trusts the compiler, the interpreter and the runtime (an extra axiom) |
| A kernel-checked theorem | the statement as written, from the definitions and the listed axioms | whether the statement and definitions say what you meant; the compiled program |
| Mutation / kills | that the statement rejects the listed wrong objects | wrong objects nobody listed |

The lab's last tool was a test: the claim held on one input. That row says what it covers.

:::deeper
**Met later in the software branch: three more rows of the table.**

| Method | What it covers | What it leaves |
|---|---|---|
| `bv_decide` | fixed-width bit-vector statements: a SAT solver searches, and its answer comes with a certificate (an LRAT proof) that a verified checker, run as compiled code, checks | the width is fixed; the model of the code is yours; the checker runs as compiled code, so the proof carries a native axiom, the same kind of trust as `native_decide` |
| Differential testing against a Lean model | the inputs sampled | everything else; the gap between model and code |
| `lake comparator` (`--sandbox`, or CI) | the solution proves the challenge statement with permitted axioms, built in a sandbox | whether the challenge statement is the right one |

Chapter 23 measures what `bv_decide` trusts on the course's pin, and chapter 25 builds the differential tests.
:::

:::paper
Claim: insertion sort keeps the length of its input. By induction on the list. The empty list sorts to the empty list, and both have length 0. For `x :: xs`, the sort is `orderedInsert x (insertionSort xs)`. By the helper, inserting one value adds one to the length, so its length is the length of `insertionSort xs` plus one; by the induction hypothesis, that is the length of `xs` plus one, the length of `x :: xs`. The argument is complete only once the helper is proved, by its own induction on the list it inserts into, with one case for each branch of its `if`.
:::

:::not-proved
A proof that climbs every rung rests on the kernel, a small program that is trusted, not proved, and on `propext`, `Quot.sound` and `Classical.choice`. It says nothing about the compiled program: the kernel checks the definition, never the compiler. Kernel replay and the statement lock read what your file's build wrote, and code the file runs while it builds could tamper with that; comparator's sandbox guards against that, on the hosts and in the CI runs where it runs. And no rung checks the statement against what was meant: that is the work of {{lesson 12-01}} to {{lesson 12-03}}, and on the core paths of {{lesson 12-04}}.
:::

:::from-code
A CI pipeline is a ladder of gates: compile, lint, tests, then signed artifacts from a reproducible build. Each gate answers one question, and a green pipeline means every question asked was answered. Nobody treats "it compiled" as "it shipped", or a passing pipeline as a correct requirement. The statement is the requirement here.
:::

:::from-math
"Assume the Riemann hypothesis" in a paper is an axiom stated in the open, and readers weigh the result accordingly. The dangerous case is the unproved lemma that is not announced: cited from a preprint, or "well known". Lean's axiom list is the place where every such premise must show, by name.
:::

:::deeper
**Why `decide` gave up, and what `native_decide` trusts.** `decide` first evaluates the statement's decision procedure while Lean elaborates the proof, before the kernel sees anything. On a big computation that evaluation can run out of recursion depth; here it is pinned in `demos/DecideRecursionLimit.lean`:

```lean
/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
theorem big_sum : (List.range 1000).sum = 499500 := by
  decide
```

The limit is the elaborator's, not the kernel's. `decide +kernel` skips that first evaluation and hands the whole check to the kernel, which proves the sum with no axiom at all. Read, do not write: `demos/DecideKernelSum.lean` pins it, and {{lesson 23-05}} introduces it.

```lean
theorem big_sum : (List.range 1000).sum = 499500 := by
  decide +kernel

/-- info: 'DecideKernelSum.big_sum' does not depend on any axioms -/
#guard_msgs in
#print axioms big_sum
```

At this point an assistant may suggest `native_decide` instead. `demos/NativeDecideAxiom.lean` proves the same sum with it:

```lean
theorem big_sum : (List.range 1000).sum = 499500 := by
  native_decide
```

It runs the compiled decision procedure outside the kernel and believes the answer. `./prove axioms` names the axiom it adds {{fact 12-honest-statements/demos/NativeDecideAxiom axioms}}; your editor may print a slightly different suffix. Graded work refuses it, by the allow-list. A mathematician would take a third route: prove the closed form, the sum of `0` to `n - 1` is `n * (n - 1) / 2`, for every `n` by induction (chapter 08), then use it at `n = 1000`; no large evaluation is needed at all.
:::

:::deeper
**Replay and the sandbox.** {{lesson 00-04}}'s `demos/KernelBypass.lean` runs code while it builds that switches the kernel off for one declaration, then proves `1 = 2` from it. Checked on its own, that file reports {{fact 00-the-claim-that-held/demos/KernelBypass verdict}}, with {{fact 00-the-claim-that-held/demos/KernelBypass warnings}} warnings and no axiom outside the standard three. The axioms rung cannot see it. The graded check refuses `import Lean` in an exercise and replays every constant through the kernel in a separate process that loads the compiled file without running any of its code, and that replay fails.

Code a file runs at build time can also read and write files, including the challenge itself. A grader that runs in the same process as the file is not a sandbox. `lake comparator` builds the challenge and the solution in a sandbox and checks names, statements and axioms there. That is the top rung: `./prove check --sandbox` runs it on a Linux host with unprivileged user namespaces, and the course's CI runs it on the core package's reference solutions; only those runs may say "checked in a sandbox". {{lesson 41-05}} and {{lesson 45-04}} build on this.
:::

## IN YOUR EDITOR

Open `chapters/12-honest-statements/examples/LadderSteps.lean`. It holds the commit's proof written one rewrite per line. Put the cursor at the end of the line `rw [insertionSort] -- @at r3` in the `cons` case. The Infoview shows:

:::state 12-honest-statements/examples/LadderSteps@r3 after

Step down the next lines and watch which equation each rewrite uses. Then add a line `#print axioms insertionSort_length` directly above `end LadderSteps`, read what the Infoview prints for it, and delete the line again.

Check this lesson's exercises from the repository root:

```sh
./prove check 12-05
```

Before you fill any GAP, the warm-up reports its starter state:

:::expected 12-honest-statements/exercises/05-ex1-climb-the-ladder/ZeroSortLength

## PRACTICE

**Warm-up** (`12-05-ex1`, 5 minutes): prove a helper, and climb the ladder by hand: the axiom list before and after, then the statement lock on a change that keeps the meaning. Browser version: {{live 12-honest-statements/exercises/05-ex1-climb-the-ladder/ZeroSortLength}}

**Core**, in two lens variants; do either (8 minutes each). In both, a teammate declared a true lemma with `axiom`; you watch the axiom rung refuse a proof that uses it, then prove the theorems without it.

- `12-05-ex2` (code): a 10 % discount that never charges more than the price. Browser version: {{live 12-honest-statements/exercises/05-ex2-replace-the-axiom/Discount}}
- `12-05-ex2m` (math): divisible by 2 and by 3 gives divisible by 6. Browser version: {{live 12-honest-statements/exercises/05-ex2m-a-lemma-nobody-proved/SixDivides}}

**Off the clock.** `12-05-st` asks you to read the proof states of `examples/LadderSteps.lean`, name the step where the unproved helper enters, and say whether Lean warns there. The AI item `12-ai3` (in `ai/3-axiom-pr/`) is an assistant's pull request whose build is green; climb the ladder on it before you believe its description.

:::exercises

## EXPLAIN IT

Open `chapters/12-honest-statements/NOTES.md` (run `./prove notes 12` first if it does not exist yet) and answer the three prompts under 12-05, about the Core exercise you did (`12-05-ex2` or `12-05-ex2m`). For the third prompt, name the rungs your proof passed and one thing none of them checks.

Compare your answers with "12-05 check your explanation" in `chapters/12-honest-statements/HINTS.md`.

## CARDS

```card
id: 12-05-a
q: Name the rungs of the trust ladder, bottom to top, with one command for each.
a: Green build (the editor, or `lake build`): errors. Warnings (read every one): a `sorry` where it is written. Axioms (`#print axioms`, `./prove axioms`): `sorryAx`, declared axioms, the native axiom. Statement lock (`./prove check`): an edited statement. Kernel replay (`./prove check`): a proof the kernel skipped. Comparator (`./prove check --sandbox`, or CI): a file that tampers with the check. None of them checks that the statement says what you meant.
```

```card
id: 12-05-b
q: `native_decide` closes a goal that `decide` could not. What did you just trust?
a: The compiler, the interpreter and the runtime: the decision procedure was compiled and run outside the kernel, interpreted or as native code, and the kernel never saw the computation. Lean records that trust as an extra axiom for that one use, and graded work refuses it.
```
