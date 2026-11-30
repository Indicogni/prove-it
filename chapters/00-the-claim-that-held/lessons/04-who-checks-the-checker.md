---
id: 00-04
title: Who checks the checker
minutes: 25
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: []
requires: []
lens: both
lab: none
figures: [I2, I3]
recall: [00-03-a, 00-02-b, 00-01-a]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, one from each earlier lesson of this chapter: reading a proof step by step ({{lesson 00-03}}), why the tests of `clamp` missed its failure ({{lesson 00-02}}), and what forty passing evaluations do and do not tell you ({{lesson 00-01}}). This lesson asks what you know when a proof goes through.

## COMMIT

In {{lesson 00-02}} the proof that `clamp lo hi x` is never above `hi` failed. Lean's message described inputs where `lo` is greater than `hi`. With one added assumption, `h : lo ≤ hi` (read "lo is at most hi"), the same steps went through, and the course's check printed "goal met: pass". This lesson pins down what such an acceptance tells you: by its end, "Lean accepted it" will mean three things you can see. Before you look at anything new, decide what you think it tells you.

```commit
id: a
kind: choice
prompt: In lesson 00-02, Lean accepted the claim about clamp once the assumption lo ≤ hi was added: the check passed. Which statement is now established?
choice: x | clamp never returns more than hi, whatever the caller passes. | misc=M1
choice: y | For every input with lo at most hi, clamp's result is at most hi. | correct
choice: z | The tactic that finished each case raised no objection, and that tactic is what decides whether a proof is right. | misc=M8
feedback: y | Right. The statement covers every input it allows, and only those. The LAB evaluates `clamp` on one input it does not allow.
feedback: x | That is what you wanted from `clamp`, and it is more than the theorem says. The statement starts with an assumption, lo at most hi, and it promises nothing about inputs where the assumption fails. Nothing stops a caller from passing such an input.
feedback: z | The tactic `omega` did settle each case. But a tactic is a helper: it builds a proof and hands it on. Something else, much smaller, checks the finished proof. This lesson shows what that is, and why the split matters.
```

The second question is about a file you have not seen yet. Here is everything the course's checker printed for it. The last line is the course's note on its own demo file; set it aside for now.

:::expected 00-the-claim-that-held/demos/SorryBuilds

```commit
id: b
kind: choice
prompt: The file builds with no errors, and the one warning in the checker's output is Lean's only message about the theorem clamp_le_hi. Is clamp_le_hi proved?
choice: x | No: the theorem has no proof, and the warning is the only sign. | correct
choice: y | Yes: warnings are about style; a file that builds has its proofs checked. | misc=warning-is-style
choice: z | Yes: Lean checked the rest of the file, and the warning is about an unused placeholder name. | misc=sorry-unused-name
feedback: x | Right. The build went through, and the theorem has no proof. The warning is the one place that says so.
feedback: y | Many warnings are style notes, and that habit is why this one gets skipped. This warning says that a proof is missing: `sorry` stands in for it, and there was nothing to check.
feedback: z | `sorry` is not a name that went unused. It is the proof itself: a placeholder that closes the goal without any argument. Lean builds the file so that you can work on one proof while the rest still builds, and the warning is the only sign that this theorem has no proof.
```

## LAB

Two read-only files settle both predictions. Run them in the Lean playground, or read their output here.

- `demos/ProvedForSomeInputs.lean`: the guarded theorem of {{lesson 00-02}}, proved, then one evaluation of `clamp`. {{live 00-the-claim-that-held/demos/ProvedForSomeInputs}}
- `demos/SorryBuilds.lean`: the file whose output you read before commit b. Open it to see what its theorem's proof is. {{live 00-the-claim-that-held/demos/SorryBuilds}}

Here is the first file, checked with `./prove`, the course's checking command (lesson 00-05 sets it up on your machine):

:::expected 00-the-claim-that-held/demos/ProvedForSomeInputs

Read it one line at a time. "elaborated: no errors" means Lean read the whole file and found nothing wrong. "goal met: pass" is the course's verdict: this file was meant to pass, and it did. The brackets say there is no `sorry`, then list the basic principles the proof relied on, by their Lean names; a fold at the end of REASON says what they are.

The same file evaluates `clamp 10 5 3`: lo is 10, hi is 5 and x is 3. Lean prints {{fact 00-the-claim-that-held/demos/ProvedForSomeInputs#outside eval}}. That is above hi.

:::lean src=chapters/00-the-claim-that-held/demos/SorryBuilds.lean
In the second file, the theorem's proof is the single word `sorry`. `sorry` closes any goal without a proof. Lean still builds the file, and warns at the theorem's name that the declaration uses `sorry`. The theorem in `demos/SorryBuilds.lean` is the claim without the assumption, which has counterexamples, as {{lesson 00-02}} found; with `sorry`, the file builds anyway.
:::

:::reveal a
"For every input with lo at most hi, clamp's result is at most hi." Both outputs of the first file hold at once: the theorem passed, and `clamp 10 5 3` is {{fact 00-the-claim-that-held/demos/ProvedForSomeInputs#outside eval}}, above hi. They do not disagree. In (10, 5, 3) lo is above hi, so this input is outside what the statement allows, and the theorem says nothing about it. "clamp never returns more than hi, whatever the caller passes" is false, and the LAB printed a counterexample. "The tactic decides whether a proof is right" is the subject of REASON.
:::

:::reveal b
"No: the theorem has no proof, and the warning is the only sign." The file built with no error, and its only message was the warning on the `theorem clamp_le_hi` line. That warning means: this theorem has no proof. Any line below it could use the theorem as if it were proved. So one of the conditions for "Lean accepted it" is a thing you have to look for: no warning that a proof is `sorry`. REASON adds the third.
:::

## REASON

The M1 callout quotes the course's register of misconceptions. Its line "What Lean does" uses the word *vacuous*: a statement whose assumptions can never all hold, so it says nothing about any input (chapter 05 returns to it).

:::misconception M1 src=chapters/00-the-claim-that-held/demos/ProvedForSomeInputs.lean
If you picked "clamp never returns more than hi, whatever the caller passes", you read "Lean accepted it" as "my code is correct". Lean checked a proof of the statement as written, and that statement has an assumption. A theorem can be proved and still say less than you wanted; lesson 12-01 returns to this.
:::

In the M8 callout's line "What Lean does", the **kernel** is Lean's small checker, which this lesson describes, and a **term** is the finished proof it checks; the fold at the end of REASON says more.

:::misconception M8 src=chapters/00-the-claim-that-held/demos/TacticsBuildTerms.lean
If you picked "the tactic decides", you gave the tactic the last word. A tactic such as `omega` builds the proof; it is not the judge. A separate small checker reads the finished proof and accepts or rejects it, so a tactic with a bug that builds a wrong proof gets an error, not a proved theorem.
:::

### What Lean checked

Read the guarded theorem's statement aloud, the way you read the swap in {{lesson 00-03}}. It is the `theorem clamp_le_hi` line of `demos/ProvedForSomeInputs.lean`: *for all lo, hi and x, if lo is at most hi, then clamp lo hi x is at most hi.*

:::preview
The definition and the theorem, as the file has them. The lines after `:= by` are the proof; you write its tactics yourself later (`unfold` in 07-01, `omega` in 07-05, `split` in chapter 09).

```lean
/-- Force `x` into the range from `lo` to `hi`. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

/-- Proved: for every input with `lo ≤ hi`, the result is never above `hi`. -/
theorem clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := by
  unfold clamp
  split
  · omega
  · split
    · omega
    · omega
```

`Int` is the integers. `(h : lo ≤ hi)` is the assumption: a hypothesis named `h`.
:::

Both facts hold: the theorem is proved, and `clamp 10 5 3` is {{fact 00-the-claim-that-held/demos/ProvedForSomeInputs#outside eval}}, above hi. There is no contradiction, because the assumption draws a fence around the inputs the statement talks about, as in figure I1 of {{lesson 00-01}}. Inside the fence, lo is at most hi, and the theorem covers every one of those inputs: infinitely many, almost none of them ever evaluated. Outside the fence the theorem says nothing at all. It does not say `clamp` fails there, and it does not say `clamp` works there.

So a theorem has two parts. The **statement** says what is claimed, and for which inputs. The **proof** is the steps that show it. Lean checks the proof against the statement. Nobody checks the statement against what you meant, except you.

:::figure I3 caption="What you're looking at: a theorem as two parts: the statement, which you check says what you meant, and the proof, which Lean checks against that statement." misread="a checked proof makes the statement right"

:::fold Write something before opening: the guarded theorem is proved. What would you still have to check before telling a teammate that clamp is safe to use?
Three things at least. First, that every caller passes lo at most hi, or else that `clamp` is changed to handle lo above hi (swap the bounds, or reject the call). Second, what "safe" means to your teammate: the theorem is about the upper bound only, and says nothing about the result being at least lo. Third, that the `clamp` your program runs is the one in the file. Lean answered none of these questions, because nobody asked them in the statement.
:::

### The same in mathematics

:::two-handed math name="the count example"
`count m n` is n − m + 1, meant as the number of integers from m to n. The claim that it is always positive failed in {{lesson 00-02}}; with the assumption m at most n it went through. `demos/CountProved.lean` holds that guarded theorem, `count_pos_of_le`, and the course's verdict on the file is "{{fact 00-the-claim-that-held/demos/CountProved verdict}}". The same file evaluates `count 7 3`: {{fact 00-the-claim-that-held/demos/CountProved#outside eval}}. That is a negative "number of integers". The theorem never said the formula counts anything when m is above n.
:::

:::two-handed code name="the clamp example"
`clamp_le_hi`, with the assumption lo at most hi, is proved. `clamp 10 5 3` is {{fact 00-the-claim-that-held/demos/ProvedForSomeInputs#outside eval}}, above hi. The input has lo above hi, so it is outside the fence, and the theorem says nothing about it.
:::

Both examples have the same shape: a proved statement with an assumption, and an input outside it where the formula gives an answer nobody wanted. A mathematician calls the assumption a hypothesis; a programmer calls it a precondition. Either way, the proof covers the inputs inside the fence and no others.

### Who does the checking

Inside, "Lean" is two kinds of program.

When Lean processes your file, large **helpers** do most of the work. One reads your text and builds the statement from it, so reading the statement Lean displays (hover over the theorem's name, or use `#check`, which chapter 01 teaches) is part of your job. Tactics such as `omega` work out steps, and other automation fills in details you left out. Together they produce a finished proof, with every step written out. Then a small **checker**, a program whose only job is to check proofs, confirms step by step that the finished proof proves the statement.

Why two parts? The helpers are large and change with every release of Lean, so they have bugs, and the design does not trust them. If a helper builds a wrong proof, the small checker rejects it and you get an error. A helper's bug can make Lean fail to find a proof, or refuse a true theorem. It cannot make the small checker accept a wrong proof, and no ordinary tactic can either.

A file can do more than a tactic. It can add a basic principle of its own, which the list of basic principles shows (the third condition in the next section). It can also run code of its own while Lean reads it (to reach Lean's internals, it needs the line `import Lean` at its top), and that code can switch the checker off for one declaration, which nothing in the output shows. `demos/KernelBypass.lean` does it, then uses the unchecked declaration to prove that 1 = 2. The course's check of that file on its own prints:

:::expected 00-the-claim-that-held/demos/KernelBypass

No error, no warning, no basic principle: a check of a file on its own does not re-check its proofs. The graded check of a course exercise does. It refuses `import Lean` there, and it replays every finished proof through the small checker in a separate process, where no code from the file runs. Lessons 41-05 and 45-04 show how to re-check a file you did not write.

Beyond the file's own code, a wrong acceptance could come only from a bug in the small checker or a wrong standard basic principle. Those are trusted, not proved. Keeping them small makes the trust reasonable: people can read a small program, and independent programs can repeat its checks. Lesson 12-05 returns to this.

:::figure I2 caption="What you're looking at: the large programs that help build a proof, none of them trusted; the small checker every finished proof must pass; and two routes around it, an #eval answer and code a file runs itself." misread="the small checker cannot have bugs / nothing else is trusted"

:::lean src=chapters/00-the-claim-that-held/demos/TacticsBuildTerms.lean
The tactic lines of the swap in {{lesson 00-03}} check as they go, but those checks are not the ones Lean trusts: they build a finished proof, and the small checker re-checks it on its own. The fold at the end of REASON prints that finished proof.
:::

:::fold Write something before opening: a tactic has a bug, and it builds a wrong proof of a false claim. What do you see in your editor?
An error on that theorem. The finished proof goes to the small checker like every other proof, the checker finds a step that does not follow, and Lean reports the theorem as failed. The message may look strange, because it does not come from the tactic. But you are not told that the false claim is proved.
:::

Not everything Lean prints passes through the small checker. An `#eval` answer, such as the forty evaluations of {{lesson 00-01}}, is a computation Lean ran, not a proof the small checker checked: compiled code, which the checker never reads, ran `isPrime` as the file defines it. Chapter 23 shows a step that has the small checker itself do a computation, which turns it into a proof.

AI assistants sit with the helpers, outside Lean. A proof an assistant writes goes through the same small checker as yours. A statement an assistant writes is checked by nobody except you. So "an AI wrote a proof, and Lean accepted it" tells you what "Lean accepted it" tells you, and no more.

### What "Lean accepted it" means

Three conditions you can see:

1. No errors.
2. No warning that a proof is `sorry`: a build can finish while a theorem has no proof (`demos/SorryBuilds.lean`).
3. The list of basic principles holds only the standard ones: `propext`, `Quot.sound` and `Classical.choice`. Any other name, such as one a file declared with `axiom`, or `sorryAx`, which means a `sorry`, is a principle someone added or a gap. The course's check prints the list in its pass line (`./prove axioms` prints it on its own); for the guarded `clamp` proof it is {{fact 00-the-claim-that-held/demos/ProvedForSomeInputs axioms}}.

The third condition is there because a file can declare a new basic principle of its own with the word `axiom`, and Lean accepts it without proof. `demos/AxiomBuilds.lean` declares the unguarded claim about `clamp`, the one with counterexamples, as such a principle, and proves its theorem from it. The file builds with no error and no warning:

:::expected 00-the-claim-that-held/demos/AxiomBuilds

The course's note says the demo uses the extra principle `AxiomBuilds.clamp_never_above`; in an exercise, that principle would fail the check. Nothing else in Lean's output flags it.

:::preview
The declared principle and the command that lists what the theorem relies on, from `demos/AxiomBuilds.lean`; the comment above `#guard_msgs` is what Lean printed.

```lean
/-- A new basic principle, declared without proof: the unguarded claim itself. -/
axiom clamp_never_above : ∀ lo hi x : Int, clamp lo hi x ≤ hi

/-- The unguarded claim, "proved" from the declared principle. -/
theorem clamp_le_hi (lo hi x : Int) : clamp lo hi x ≤ hi :=
  clamp_never_above lo hi x

/-- info: 'AxiomBuilds.clamp_le_hi' depends on axioms: [clamp_never_above] -/
#guard_msgs in
#print axioms clamp_le_hi
```
:::

For a file that runs no code of its own and switches no check off (no `import Lean` line, no `set_option debug` line), when all three conditions hold, you know one thing: **the statement as written follows from the definitions as written**, by a proof the small checker accepted, using only the standard basic principles. For a course exercise, the graded check covers the file's own code too.

You do not know:

- that the statement is the one you meant (the clamp example has an input nobody wanted);
- that the definitions model your system (the theorem is about the `clamp` in the file);
- that callers meet the assumptions (nothing in Lean stops a call with lo above hi);
- that the compiled code behaves like the definition (the small checker does not check the compiler);
- that your tests pass (Lean did not run them, and a proof about the upper bound says nothing about a test of the lower bound).

:::not-proved
`clamp_le_hi` in `demos/ProvedForSomeInputs.lean` says nothing about inputs with lo above hi; `clamp 10 5 3` is one. It does not show that any caller passes lo at most hi. It covers one property, the upper bound, and says nothing about others, such as the result being at least lo. It is about the definition in the file, not about the compiled program that runs. And it rests on the small checker and the basic principles it trusts (Lean names them {{fact 00-the-claim-that-held/demos/ProvedForSomeInputs axioms}}), which are trusted, not proved.
:::

:::from-code
"It compiles" and "it does what the ticket asked" are different claims. A type checker confirms that every call fits the declared types; it never reads the ticket. Code review is where someone asks whether this is the right code at all. Lean's small checker plays the type checker's part for proofs. The statement is where the ticket lives, so reviewing the statement is your code review.
:::

:::from-math
A referee checks that a paper's proof proves its theorem as stated. Whether that theorem is the one the field needed, or whether its hypotheses are too strong to be useful, is a separate judgement. Lean is a referee for the first part only, and a literal one: it accepts no step it cannot check. The second part stays with you.
:::

### The sentence

The whole course hangs on one sentence. Its short form:

**Lean checks the proof. You own the statement.**

In plain words: Lean's small checker confirms only that the proof proves the statement as written. Whether the statement says what you meant is your job. Lesson 45-05 returns to this with what Lean, its library and AI tools can and cannot do.

:::deeper
The technical names. The small checker is Lean's **kernel**. The helpers include the **elaborator**, which turns your text and tactics into the finished proof, a proof **term**. Barendregt and Wiedijk ("The challenge of computer mathematics", *Phil. Trans. R. Soc. A* 363, 2005, [doi:10.1098/rsta.2005.1650](https://doi.org/10.1098/rsta.2005.1650)) say a proof assistant whose proofs can be checked independently by a small program satisfies the **de Bruijn criterion**.

The long form of the course's sentence uses these words: *A statement is a type, a proof is a value of that type, and Lean's small kernel checks only that the value fits the type. Whether the statement says what you meant is your job.* A **type** is a kind of thing, such as "integer" or "list of names"; a **value** of that type is one such thing. Lean treats each statement as a type whose values are its proofs; lesson 03-02 develops this.

The term the tactic lines of {{lesson 00-03}} built, as `#print` shows it, and its axiom list:

```lean
/--
info: theorem TacticsBuildTerms.and_swap : ∀ (p q : Prop), p ∧ q → q ∧ p :=
fun p q h => And.casesOn h fun hp hq => ⟨hq, hp⟩
-/
#guard_msgs in
#print and_swap

/-- info: 'TacticsBuildTerms.and_swap' does not depend on any axioms -/
#guard_msgs in
#print axioms and_swap
```

The tactic lines are gone. The kernel sees only this term, and that is the answer to M8: tactics build, the kernel checks.

**Axioms** are the basic principles the kernel trusts without proof. `propext` says that two propositions that imply each other are equal. `Quot.sound` says that quotients behave like the quotient sets of ordinary mathematics. `Classical.choice` is the axiom of choice, and, together with the other two, it gives the law of excluded middle (Diaconescu's theorem). All three hold in ordinary (ZFC) mathematics. The swap uses none; the guarded `clamp` proof relies on {{fact 00-the-claim-that-held/demos/ProvedForSomeInputs axioms}}, which `split` and `omega` reach through library lemmas they use.

Code a file runs while Lean reads it is a **metaprogram**. The one in `demos/KernelBypass.lean` sets `debug.skipKernelTC`, so the kernel skips a "proof" of `False` named `unchecked`. Then:

```lean
/-- A false statement: 1 = 2. -/
theorem one_eq_two : (1 : Nat) = 2 := unchecked.elim

/-- info: 'KernelBypass.one_eq_two' does not depend on any axioms -/
#guard_msgs in
#print axioms one_eq_two
```

The axiom list is empty: the three conditions cannot catch this, so they are stated for files that run no code of their own. The graded check replays every exercise in a clean process and catches it.
:::

## IN YOUR EDITOR

Once your workbench is set up (lesson 00-05), open `chapters/00-the-claim-that-held/demos/SorryBuilds.lean`. The name `clamp_le_hi` on the `theorem` line carries a yellow underline: that is the warning. Hover over it to read the message. Then run this from the repository root:

```sh
./prove check chapters/00-the-claim-that-held/demos/SorryBuilds.lean
```

You should see:

:::expected 00-the-claim-that-held/demos/SorryBuilds

"as expected: sorry" is the course's verdict on its own demo: this file is meant to contain the gap, so the check reports that it found what the file expects. On an exercise of yours, a `sorry` means the item is not done.

Until your workbench is ready, open the same file in the Lean playground: {{live 00-the-claim-that-held/demos/SorryBuilds}}

## PRACTICE

This lesson has no exercise to fill in. Off the clock, try the AI item `00-ai1`: an assistant's claim about Euler's polynomial, with a Lean theorem that builds. Your task is to judge it: read what the theorem states, and decide whether that is the claim. The files are in `chapters/00-the-claim-that-held/ai/1-forty-tests/`; once your workbench is set up, check your verdict with `./prove check 00-ai1`. In the browser: {{live 00-the-claim-that-held/ai/1-forty-tests/EulerClaim}}

## EXPLAIN IT

Answer the three EXPLAIN IT prompts about `demos/ProvedForSomeInputs.lean`, under 00-04 in your notes, in the order of the prompts. In the third, set what a test of `clamp` can tell you beside what the theorem `clamp_le_hi` tells you. Until your workbench is set up ({{lesson 00-05}}), a text file of your own works as well.

Then open "Check your explanation" below; it is also "00-04 check your explanation" in `chapters/00-the-claim-that-held/HINTS.md`.

## CARDS

```card
id: 00-04-a
q: What three things do you look for before you say "Lean accepted it", and what is still your job after that?
a: No errors, no `sorry` warning, and only the standard basic principles in the axiom list: `propext`, `Quot.sound` and `Classical.choice`. Then, in a file that runs no code of its own, the proof proves the statement as written; whether the statement says what you meant is your job.
```

```card
id: 00-04-b
q: A tactic has a bug and builds a wrong proof. What happens?
a: The small checker rejects it and you get an error. A helper's bug cannot get a wrong proof accepted. Only code the file runs itself can: by adding an axiom (the list shows it) or by skipping the checker (only a replay catches that).
```
