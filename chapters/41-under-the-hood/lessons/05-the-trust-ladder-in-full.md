---
id: 41-05
title: The trust ladder in full
minutes: 39
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: none
figures: [I2, I60b, I4106]
recall: [12-05-a, 04-05-b, 03-03-a]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 12-05}}: the rungs of the trust ladder, with one command each. From {{lesson 04-05}}: who checks a finished proof term. From {{lesson 03-03}}: what a `sorry` warning tells you and what it leaves out. This chapter has opened the box under each of them: universes, recursors, the three axioms, what may unfold. This lesson climbs the ladder again with all of that in hand, to the rungs 12-05 could only name, and says exactly what the top of it claims.

## COMMIT

One of this chapter's demo files, `demos/SkipKernelBuilds.lean`, builds with no error and no warning. The course's check of the file on its own prints "{{fact 41-under-the-hood/demos/SkipKernelBuilds verdict}}", and its axiom list is empty. Its one theorem says `1 = 2`. Somewhere on the ladder a rung refuses it, and by the end of REASON you will know which one, and why the rungs below it cannot. First, two predictions about the parts the ladder rests on.

A **tactic** is a program that builds a proof term ({{lesson 04-05}}).

```commit
id: a
kind: choice
prompt: A tactic has a bug. It builds a term that does not prove the goal, and reports success. What happens when Lean adds the theorem?
choice: x | It is accepted: the tactic already decided that the goal was proved. | misc=M8
choice: y | The kernel checks the term against the statement and rejects it with an error. | correct
choice: z | It is accepted, and `#print axioms` lists the faulty step. | misc=clean-axioms-means-checked
choice: w | It is accepted, and then the statement lock of `./prove check` refuses it. | misc=lock-catches-terms
feedback: y | Right. A tactic's verdict is not the last word: the term it built goes to the kernel, which checks it against the statement before the theorem enters the environment. REASON shows the kernel's own error.
feedback: x | A tactic never decides anything for the kernel. It hands over a term, and the term is checked again, from scratch, against the statement. A tactic with a bug can fail or loop; it cannot get a wrong term past that check.
feedback: z | The axiom list names the axioms a proof uses. It records nothing about how the term was made or whether it was checked. Here the kernel refuses the term first, with an error; Lean then keeps the theorem's name as an axiom, so the list of anything built on it shows that name, not the faulty step.
feedback: w | The statement lock compares the statement with the challenge's; it never reads the proof. The term is checked earlier, when Lean adds the theorem: the kernel refuses it; Lean keeps the name as an axiom so the rest of the file can be checked, and every theorem that uses it shows that axiom in `#print axioms`.
```

The second prediction is about a program. `@[implemented_by f]` is an attribute addressed to Lean's **compiler**, the part of Lean that turns definitions into a program that runs, and it names a second function, `f`. `demos/ModelVersusCompiled.lean` counts the numbers below `n` that are divisible by 3, with a fast version:

```lean
def countBelowFast (n : Nat) : Nat := n / 3
```

and a version that walks up one number at a time, with the attribute:

```lean
@[implemented_by countBelowFast]
def countBelow : Nat → Nat
  | 0 => 0
  | k + 1 => countBelow k + (if k % 3 = 0 then 1 else 0)
```

The kernel accepts this theorem:

```lean
theorem countBelow_10 : countBelow 10 = 4 := by
  decide
```

```commit
id: b
kind: choice
prompt: The kernel accepted `countBelow 10 = 4`. What does `#eval countBelow 10` print?
choice: x | 4: the theorem is about countBelow, so it covers what countBelow prints. | misc=M79
choice: y | 3: the theorem is wrong; `decide` miscounted, and `#eval` shows the true count. | misc=eval-overrules-kernel
choice: z | 3: `#eval` runs the program the compiler built, and the attribute made that program `countBelowFast`. | correct
choice: w | 4: `#eval` and `decide` evaluate the same definition, so they agree. | misc=decide-and-eval-same-evaluator
feedback: z | Right. `#eval` runs the compiled program, and the attribute told the compiler to use `countBelowFast` for `countBelow`, which gives `10 / 3`. The kernel never ran `countBelowFast`; it evaluated the definition of `countBelow` itself.
feedback: x | The theorem is about the definition the kernel read: the walk up to 10, which finds 0, 3, 6 and 9. The program that `#eval` runs is a different object. The attribute replaced it, and no theorem mentions the replacement.
feedback: y | The number is right and the reason is not. The theorem is correct: the walk finds 0, 3, 6 and 9 below 10, and the kernel evaluated that walk. `#eval` ran something else, the function the attribute named, and that computes `10 / 3`. When a checked theorem and `#eval` disagree, ask what the program runs before you doubt the proof.
feedback: w | `decide` asks the kernel to evaluate the definition. `#eval` asks the compiler for a program and runs it, and the program is `countBelowFast`. Two evaluators read two different things.
```

## LAB

Settle both predictions, then climb the ladder's axioms rung by hand on six small theorems.

:::reveal a
The kernel checks the term and rejects it. A tactic proof is a term like any other. `demos/TacticTerm.lean` prints the terms two tactics wrote; this is what `decide` left for `2 + 2 = 4`:

```lean
/--
info: theorem TacticTerm.four : 2 + 2 = 4 :=
of_decide_eq_true (id (Eq.refl true))
-/
#guard_msgs in
#print four
```

There is no `decide` in it, only a term built from named constants. The kernel checks that `Eq.refl true` has the type that `of_decide_eq_true` needs, which means computing the decision procedure for `2 + 2 = 4` and getting `true`. A buggy tactic could only have produced a different term, and that term would face the same check. REASON shows what the kernel prints when a term does not fit.
:::

:::misconception M8 src=chapters/41-under-the-hood/demos/TacticTerm.lean
The tactics do not decide whether a proof is right. `decide`, `obtain`, `simp`, `omega` and every other tactic write a term; the kernel re-checks that term against the statement, from the axioms, and only then adds the theorem. Search, automation and an AI assistant all sit on the untrusted side of that line.
:::

:::reveal b
`3`. The demo pins it:

```lean
/-- info: 3 -/
#guard_msgs in
#eval countBelow 10
```

The kernel's theorem and the program's answer disagree, and the file builds green. The theorem's footprint is empty too:

```lean
/-- info: 'ModelVersusCompiled.countBelow_10' does not depend on any axioms -/
#guard_msgs in
#print axioms countBelow_10
```

The theorem is correct about the definition it read. It is silent about the code that runs, because `@[implemented_by]` swapped that code out, and no rung of the ladder compares the two.
:::

:::misconception M79 src=chapters/41-under-the-hood/demos/ModelVersusCompiled.lean
A theorem about a Lean definition does not cover the compiled program. `@[implemented_by]` replaces the code with another function and nobody checks that they agree; `@[extern]` replaces it with code written in another language; a theorem about real numbers says nothing about a program that computes with `Float`; and a theorem cannot look inside a `partial def`, because the kernel sees only its type (`demos/PartialKernel.lean`). The Core code exercise closes the gap the honest way: with a proof that the two functions are equal.
:::

Now the axioms rung. A theorem's footprint is its axiom list, as `#print axioms` or `./prove axioms` prints it, and {{lesson 41-03}} sorted footprints into six kinds: **none**; **constructive** (within `propext` and `Quot.sound`); **classical** (`Classical.choice` is in it); **sorry** (`sorryAx`); **declared** (an axiom the file itself declares); and **compiler** (the per-proof axiom of `native_decide`). This is a retrieval round: without looking back at 41-03, open `chapters/41-under-the-hood/demos/Footprints.lean`. It proves `n + 0 = n` by `rfl`, `0 + n = n` by `simp`, two functions equal by `funext`, excluded middle by `Classical.em`, a bounded claim about squares by `decide`, and `n * 0 = 0` from an axiom it declares, `fastPath`. Write a kind next to each one. Then run

```sh
./prove axioms chapters/41-under-the-hood/demos/Footprints.lean
```

:::expected 41-under-the-hood/demos/Footprints.axioms

Two of the six kinds do not appear here. `sorryAx` is the footprint of {{lesson 03-03}}'s holes. The compiler kind comes from `native_decide`, which runs compiled code and never shows the kernel the computation; graded work refuses it, and you meet it below only as a read-only file.

## REASON

If you picked "the tactic already decided", you gave the tactics a job they never had. If you picked a "4", you saw one object where there are two: the definition the kernel reads and the program that runs; if you picked "3" because `decide` miscounted, you saw the two objects and blamed the wrong one. Both answers miss the same question: what exactly did the kernel check?

### What "checked by the kernel" claims

:::figure I2 caption="What you're looking at: the large programs that help build a proof, none of them trusted; the small checker every finished proof must pass; and two routes around it, an #eval answer and code a file runs itself." misread="the small checker cannot have bugs / nothing else is trusted"

You have now seen what the checker knows: universes ({{lesson 41-01}}), inductive types and their recursors ({{lesson 41-02}}), quotients ({{lesson 41-03}}), and how definitions unfold, whatever their transparency setting ({{lesson 41-04}}). Axioms, the standard three included, are declarations it accepts without proof. Given a declaration, it checks that the term has the stated type, by those rules alone. "Checked by the kernel" means that and only that: this term proves this statement, from these definitions and these axioms. It is a narrow claim about a small program, not about the tactics or the assistant that produced the term.

A term that does not fit its statement is refused, whoever wrote it. Here is one written by hand, with no tactic in sight (`demos/TermMismatch.lean`):

```lean
theorem one_eq_two : (1 : Nat) = 2 := (rfl : (1 : Nat) = 1)
```

:::read-the-error 41-under-the-hood/demos/TermMismatch
- Lean underlines the term after `:=`, on line {{fact 41-under-the-hood/demos/TermMismatch first_error_line}}: the proof, not the statement.
- The first type in the message is what the term proves, `1 = 1`; the second is what the declaration claimed, `1 = 2`.
- The cause is the term itself. Nothing was skipped: the elaborator compared the two types before handing anything to the kernel, and the kernel would compare them again.
- No term fixes it, because `1 = 2` is false. A bug in a tactic can only produce terms like this one, and they meet the same check.
:::

The figure shows two routes around the checker. The `#eval` route was commit b. The other, code a file runs itself, is what the upper rungs are for.

### The ladder, rung by rung

:::figure I60b caption="What you're looking at: the trust ladder in full, read from the bottom up: 12-05's five rungs shaded, the three this lesson adds outlined, and above them a question no rung answers." misread="the top rung means “correct”"

**Build and warnings.** No errors, and every warning read: a `sorry` warns where it is written and nowhere else ({{lesson 12-05}}).

**Axioms.** The footprint, as in the LAB. A `sorry` or a declared axiom shows here and only here. `#print axioms` prints a declared axiom by its short name inside its namespace, `fastPath`; the course's facts give the full name, {{fact 41-under-the-hood/demos/Footprints axioms}}.

**Statement lock and definition bodies.** `./prove check` compares each locked statement, and every definition it uses, with the challenge ({{lesson 12-05}}): a statement made easier or a definition quietly changed is refused.

**Kernel replay.** The file from the start of COMMIT builds green, states `1 = 2`, and has an empty axiom list. Its code, run while Lean reads the file, added a theorem of `False` with the kernel check switched off for that one declaration; the kernel never saw the term, so nothing refused it, and the term names no axiom, so the list stays empty. An empty footprint says which axioms a term names, not whether the kernel checked it. The fold below shows the code and the kernel's own refusal once the check is on.

What catches it is **kernel replay**. After your file is built, `./prove check` starts a separate, clean process that loads the compiled constants with every extension switched off, so none of your file's code runs there, and hands each constant your file declares to the kernel again. In an exercise that does not teach metaprogramming it also refuses `import Lean`; chapters 43 and 44 allow it, and there replay is the guard. With the check left on, the same smuggled declaration meets the kernel, and the kernel refuses it: a message that starts with the word `(kernel)`, saying the term has type `True` while the declaration claimed `False`.

:::preview the two files, read only
Read, do not write: `import Lean` and `run_cmd` belong to metaprogramming (chapters 43 and 44). This is the part of `demos/SkipKernelBuilds.lean` that adds the declaration and uses it:

```lean
open Lean Elab Command in
set_option debug.skipKernelTC true in
run_cmd liftCoreM do
  addDecl (Declaration.thmDecl
    { name := `SkipKernelBuilds.unchecked, levelParams := [],
      type := mkConst ``False, value := mkConst ``True.intro })

/-- A false statement. -/
theorem one_eq_two : (1 : Nat) = 2 := unchecked.elim
```

The course's check of that file on its own prints "{{fact 41-under-the-hood/demos/SkipKernelBuilds verdict}}". `demos/KernelRejects.lean` has the same `run_cmd` block without the `set_option` line, and the kernel answers:

{{output 41-under-the-hood/demos/KernelRejects}}

- Who speaks: the word `(kernel)` at the front. Not a tactic, not the elaborator: the checker itself, refusing a declaration it was handed.
- "has type `True`" is what the term proves: it is `True.intro`, the proof of `True`. "expected to have type `False`" is what the declaration claimed to prove.
- The cause is the code on line {{fact 41-under-the-hood/demos/KernelRejects first_error_line}}: it built the declaration by hand and skipped every tactic and every elaborator check. Only the kernel was left to notice, and it did.
- Why the grader replays: a file can switch this check off for its own declarations, as `SkipKernelBuilds` did. A replay in a process where the file's code cannot run turns that switch back on.
- What happens next: the kernel refuses it; Lean keeps the name as an axiom so the rest of the file can be checked, and every theorem that uses it shows that axiom in `#print axioms`. The demo's `one_eq_two`, built on `unchecked`, prints exactly that:

```lean
/-- info: 'KernelRejects.one_eq_two' depends on axioms: [unchecked] -/
#guard_msgs in
#print axioms one_eq_two
```

The file still fails, on the kernel's error; the axiom is how Lean carries on to the end of the file, not a way past the check.

`native_decide` is the other read-only case: in `demos/NativeTrust.lean` it proves a sum by running compiled code, and the footprint names one axiom made for that proof alone, {{fact 41-under-the-hood/demos/NativeTrust axioms}}. That is the compiler kind.
:::

**`lake check` and `lake comparator`.** Two commands of Lean's build tool, Lake, sit above replay. Their help text on this course's toolchain (`lake help check`, `lake help comparator`, read as of {{date build}}) says what each establishes:

| Command | What it establishes |
|---|---|
| `lake check` | a whole project builds, every declaration replays through the kernel from an exported file, and no proof uses an axiom outside the standard three; `./prove my-proofs export <dir>` gives you a project it can check |
| `lake comparator` | a solution matches a challenge: each named theorem proves the same statement as the challenge, uses only the permitted axioms, and is accepted by the kernel |
| either, with `--paranoid` | the same export is also checked by **external kernels** bundled with Lean, such as `nanoda` and `lean4lean`: independent programs that implement the same type-checking rules, so a bug in one is unlikely to be shared by the others |

Both build and export the project inside a **sandbox**, a fenced-off process made with the Linux tool `bwrap`: the system folders are read-only, your home folder is hidden, only the build folder `.lake` can be written, and the build has no network except to resolve dependencies. `bwrap` runs either with **unprivileged user namespaces**, a Linux feature that lets an ordinary user build such a fence, or as a setuid-root program. Comparator also has a flag that skips the sandbox; the course never passes it.

Why does the sandbox matter, when replay already runs in a clean process? Because the clean process reads files the build wrote, and the build ran your code. Here is the threat as text, never compiled:

```text
a file whose code runs while it is elaborated:
  open the course's copy of the challenge, the statement the grader compares against
  write an easier statement into it
  then prove the easier statement honestly
a local statement lock now compares the proof with the rewritten challenge, and passes
```

The local check refuses the usual ways in, `import Lean` and code that can read or write files among them. Those are guards, not walls: the check runs in your account, with your permissions, so it is not a sandbox.

**Where the sandbox runs.** `./prove check <ID> --sandbox` runs `lake comparator` on an item after the ordinary check. It needs a Linux host where `bwrap` can build its fence: it does not run inside the course's dev container or in Codespaces, and `./prove doctor` tells you whether your machine has it. Everywhere else, the sandboxed verdict comes from CI. {{lesson 12-05}} drew this rung as planned; on this course's pin it is built, with those limits.

:::figure I4106 caption="What you're looking at: three places a check can happen: your editor and ./prove check, where your file's code runs as you; the clean grader process, where none of it runs; and the sandboxed build." misread="a local check is a sandbox"

### Two footprints that surprise

:::two-handed math name="the real footprint"
`math/chapters/41-under-the-hood/demos/RealFootprint.lean` proves the same arithmetic fact over ℕ and over ℝ:

```lean src=math/chapters/41-under-the-hood/demos/RealFootprint.lean
theorem four_nat : (2 : ℕ) + 2 = 4 := by norm_num

theorem four_real : (2 : ℝ) + 2 = 4 := by norm_num
```

The footprint of `four_nat` is constructive, `propext` only; that of `four_real` is classical, all three standard axioms, and so is that of Mathlib's `Real.sqrt_nonneg`. {{lesson 41-03}} named the reason: Mathlib builds ℝ from Cauchy sequences, and from that construction up, through ℝ's addition (`Real.instAdd`) and ring structure (`Real.commRing`) to its order and field structure, every layer carries `Classical.choice`. So theorems about Mathlib's real numbers reach it, even `four_real`, which uses only addition and numerals. A classical footprint is expected here. What matters is that the list holds nothing else: no `sorryAx`, no declared axiom, no compiler axiom.
:::

:::two-handed code name="the counted multiples"
Back to `countBelow`: an empty footprint, a correct theorem, and a program that printed the wrong count. The footprint describes the proof; `@[implemented_by]` changed the program. The honest repair keeps fast code and adds what was missing, a theorem `countBelowFast n = countBelow n` for every `n`. With it, every fact about the model is a fact about the program the compiler runs, up to the compiler itself. That is the Core code exercise.
:::

### What the top rung still leaves

Climb every rung and the claim is: this proof proves this agreed statement, from these definitions, with the standard axioms, checked by the kernel where your code could not touch it, and with `--paranoid` by independent kernels too. Three things stay outside it. Whether the statement says what anyone meant: no rung reads intent ({{lesson 12-01}} to {{lesson 12-03}}). The compiled program, unless a theorem ties it to the model. And the toolchain itself: the kernel and the external kernels are programs that are trusted, kept small and checked against each other, not proved. The kernel's trusted part includes built-in implementations of the `Nat` operations on numerals (add, sub, mul, div, mod, gcd, beq, ble, pow, land, lor, xor, the shifts and log2), which is why `Nat.gcd` computes on numerals in the kernel although it is defined by well-founded recursion ({{lesson 41-04}}); when you trust the kernel, you trust them too.

:::fold Write something before opening: a proof passes the sandboxed check. Name one way the result can still be wrong.
The agreed statement can be weak, vacuous or about the wrong function, as in chapter 12. The definitions can model the wrong thing. The program that runs can differ from the definition, as `countBelow` did. And every check rests on the kernel's rules and the three axioms, which are trusted. The ladder checks the proof against the statement; the statement against the world is yours.
:::

:::paper
The same shape as the Core code exercise, one modulus down. Claim: the number of even numbers below `n` is `(n + 1) / 2`, where division rounds down. By induction on `n`. Below `0` there are none, and `(0 + 1) / 2 = 0`. Suppose it holds for `k`. The numbers below `k + 1` are those below `k`, and `k`; so the count goes up by one exactly when `k` is even. If `k = 2m`, the count becomes `(2m + 1) / 2 + 1 = m + 1`, and the formula gives `(2m + 2) / 2 = m + 1`. If `k = 2m + 1`, the count stays `(2m + 2) / 2 = m + 1`, and the formula gives `(2m + 3) / 2 = m + 1`. Both cases agree, so the formula holds for every `n`: a fast version that computes it may replace the walk.
:::

:::not-proved
A green gate check, even a sandboxed one, establishes that the proof proves the agreed statement from the definitions as written, with only the permitted axioms, and that the kernel accepted it. It does not establish that the statement says what anyone meant, or that its definitions model the right thing. It says nothing about compiled code that `@[implemented_by]`, `@[extern]` or `Float` puts in place of a definition, and a theorem cannot look inside a `partial def`; the kernel sees only its type (`demos/PartialKernel.lean`). It assumes that the three axioms are consistent and that the kernel, the external kernels and the toolchain behave as their authors intend: that trust is reduced, never removed.
:::

:::from-code
`@[implemented_by]` swaps code with no evidence at all. `@[csimp]` swaps it too, but only with a theorem: the attribute takes a proof that the two functions are equal, and the compiler uses the replacement because the proof exists. Lean's library attaches fast code to `List.length` this way ({{lesson 25-04}}, if your path took it). Prefer `@[csimp]`, or an `@[implemented_by]` with a proof beside it, as in the Core code exercise.
:::

:::from-math
Mathlib is classical by design: its real numbers, its decidability instances and many of its definitions use `Classical.choice`, so a classical footprint on a Mathlib theorem is the normal case and no cause for alarm. Constructive mathematics in Lean is possible, but it means avoiding most of Mathlib. When you read a footprint, look for what is not on the agreed list.
:::

## IN YOUR EDITOR

Open `chapters/41-under-the-hood/examples/WhatTheKernelSees.lean`. Put the cursor at the end of the line `obtain ⟨hle, hpos⟩ := h -- @at k1`, on line {{fact 41-under-the-hood/examples/WhatTheKernelSees#k1 line}}. The Infoview shows the goal the next step must close:

:::state 41-under-the-hood/examples/WhatTheKernelSees@k1 after

Now put the cursor on the `#print swap_bounds` line further down. The Infoview prints the term the two tactics built, pinned in the file:

```lean
/--
info: theorem WhatTheKernelSees.swap_bounds : ∀ (n : Nat), n ≤ 10 ∧ 0 < n → 0 < n ∧ n ≤ 10 :=
fun n h => And.casesOn h fun hle hpos => ⟨hpos, hle⟩
-/
#guard_msgs in
#print swap_bounds
```

No `obtain` and no `exact` is left: `obtain` became a case split on the conjunction, and `exact` left only the pair it was given. That term is all the kernel checks.

Then check this lesson's exercises from the repository root:

```sh
./prove check 41-05
```

Before you fill any GAP, the Core code exercise reports its starter state, with the advice line about `@[implemented_by]`:

:::expected 41-under-the-hood/exercises/05-ex2-honest-implemented-by/CountMultiples

On a Linux host where `bwrap` can run (unprivileged user namespaces, or a setuid-root `bwrap`), `./prove doctor` says "sandbox available", and you can add `--sandbox` to a check once it passes.

## PRACTICE

**Warm-up** (`41-05-ex1`): six things that go wrong with a proof, and for each the lowest rung of the ladder that shows it. Answers only.

**Core, code** (`41-05-ex2`): write a fast closed formula for `countBelow` and prove it equal to the model, so that the `@[implemented_by]` line becomes honest.

**Core, math** (`41-05-ex2m`): five small Mathlib theorems over ℕ, ℤ, ℝ and finite sets; predict each footprint, run `./prove axioms`, and say which are none, constructive or classical. Answers only.

Do either Core variant; both count.

**Read the proof state** (`41-05-st`, off the clock): a teammate's pull request and the report `./prove ai-check` prints for it against the agreed contract. Name each failing check, the declaration it names, and the lesson to revisit.

**Mixed** (`41-mx`, off the clock): a packing tool's even quantities. Prove that two of them with the same half are equal, with no `Classical.choice`.

**Review** (`41-review`, off the clock): a teammate's pull request to the minute-bucket library builds green. Review it against the library's contract, fix the proof, and write the review comment.

**AI item** (`41-ai1`, off the clock): an assistant's file that adds a theorem with the kernel check switched off. Judge it with `./prove ai-check` before anything runs, and explain why, once the file's code has run, only kernel replay in a fresh process catches it.

Gate 41 builds the integers as a quotient and audits a project's trust footprints.

:::exercises

## EXPLAIN IT

Open `chapters/41-under-the-hood/NOTES.md` (run `./prove notes 41` first if it does not exist yet) and answer the three prompts under 41-05, about the Core exercise you did (`41-05-ex2` or `41-05-ex2m`). For the third prompt, name the highest rung your work reached on your machine, and one thing that no rung checks.

Compare your answers with "41-05 check your explanation" in `chapters/41-under-the-hood/HINTS.md`.

## CARDS

```card
id: 41-05-a
q: What does kernel replay catch that the axiom list misses?
a: A declaration added with the kernel check switched off: code in the file can do that, and the theorem built on it has an empty axiom list. Replay loads the compiled constants in a clean process, where none of the file's code runs, and hands every one of them to the kernel again, which refuses the smuggled term.
```

```card
id: 41-05-b
q: Where does `./prove check --sandbox` run, and where not?
a: On a Linux host where `bwrap` can run (unprivileged user namespaces, or a setuid-root `bwrap`): there it runs `lake comparator` inside `bwrap`. Not inside the course's dev container or in Codespaces; `./prove doctor` says whether your machine has it. Everywhere else the sandboxed verdict comes from CI.
```
