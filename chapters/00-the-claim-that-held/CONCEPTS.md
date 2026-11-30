<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 00 · The claim that held for forty cases

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the labs and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, the lesson's figures, one worked example that is not an exercise, the real surprises with Lean's real output (copied from the course's generated output on the pinned toolchain), and where to read more.

**Three words the whole course uses.**

| Word | Meaning | Example |
|---|---|---|
| claim | an everyday sentence that is true or false | "n² + n + 41 is prime for every natural number n" |
| statement | a claim written exactly, in Lean; it draws the fence around the inputs it talks about | the line after `theorem clamp_le_hi` |
| theorem | a statement with a proof Lean accepted | `clamp_le_hi` with the hypothesis `h : lo ≤ hi` |

A **natural number** is one of 0, 1, 2, … (Lean's `Nat`); an **integer** is one of …, −1, 0, 1, … (Lean's `Int`). Neither has a size limit in Lean, so nothing overflows.

## 00-01 · Forty tests and a counterexample

**The idea.** To evaluate a formula at an input is to put a number in and compute the value. A test evaluates code on inputs you chose and compares the result with what you expected. Each evaluation settles its own input and says nothing about any other input. So forty passing evaluations of "n² + n + 41 is prime", for n from 0 to 39, settle forty inputs. The claim is about every natural number, and it fails at n = 40, where the value is 41 ⋅ 41.

An argument about the shape of the formula does what no evaluation does: it settles inputs nobody ran. The question to ask is: which input makes every term share a factor? Write n² + n + 41 as n ⋅ (n + 1) + 41. Whenever 41 divides n or n + 1, it divides the whole value, and for n at least 1 the value is bigger than 41, so it is not prime. Written so that every step can be checked, an argument like this is a proof. A proof covers every input its statement allows; the statement draws the fence (figure I1), not the reader's intentions.

![Figure I1: tests mark the inputs they tried; a proof covers every input inside the fence its statement draws, and says nothing outside it.](figures/I1-tests-sample-proofs-cover.svg)

**For programmers.** A passing suite tells you about the inputs it generated. In `demos/ClampTests.lean`, a thousand random inputs pass and every branch of `clamp` runs, yet the generator always puts the smaller bound first, so one whole region of inputs never arrives. Branch coverage counts which branches ran, not which inputs reached them. Lesson 00-02 follows this up.

**For mathematicians.** You already know that examples prove nothing about the cases not examined. What is new is the distinction the course keeps from here on: an evaluation Lean ran, which settles one closed case, versus a proof Lean checked, which covers a statement with variables in it.

**Worked example: why n = 82 fails.** 82 is a multiple of 41 (82 = 2 ⋅ 41), so n ⋅ (n + 1) = 82 ⋅ 83 is a multiple of 41, and so is 82 ⋅ 83 + 41 = 41 ⋅ (2 ⋅ 83 + 1) = 41 ⋅ 167. Both factors are bigger than 1, so the value is not prime. No evaluation was needed; Lean's evaluations of `euler 82` and of `41 * 167` agree (generated facts `examples/Euler#at82` and `#product41167`). The same argument gives n = 40, 41 and 81; the input n = 0 is a multiple of 41 too, but its value is 41 itself, a prime, because the other factor is 1.

**The surprise.** In `examples/Euler.lean`, the line that evaluates all forty inputs at once answers yes, and `#eval isPrime (euler 40)` answers no. The same file lists every input below 100 where the value is not prime: 40, 41, 81 and 82 are there for the reason above; the others fail with other factors (at n = 44 the value is 43 ⋅ 47, facts `#at44` and `#product4347`).

**The real mistakes.**

- Trusting a pattern. The gaps between the first values grow by two each time (2, 4, 6, 8, …), and they keep doing so at n = 40. A regular pattern in checked values is evidence about those values only.
- Treating a failure as a one-off. A failure has a reason, and the reason repeats: the same factor 41 breaks n = 40, 41, 81 and 82.
- Concluding that tests are worthless. A test settles its input, and one failing evaluation refutes a claim about infinitely many numbers.

**Read more.** "Evaluating Expressions" in [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/Getting-to-Know-Lean/Evaluating-Expressions/), on what `#eval` does; chapter 01 of this course teaches it.

## 00-02 · A failed proof names the input nobody tested

**The idea.** A proof attempt that fails is not only a "no". For `clamp lo hi x ≤ hi`, the attempt does a case analysis on the first if of `clamp`. In the case where x is below lo, `clamp` returns lo, so the goal becomes "lo is at most hi", and nothing assumed says so. The tactic `omega` cannot close that case and prints a **possible counterexample**: conditions on the inputs, with letters mapped back to names in a `where` block. Here they read "lo is greater than x" and "lo is greater than hi". Pick numbers that fit both, such as lo = 10, hi = 5, x = 3, and evaluate: x is below lo, so `clamp` returns lo, which is above hi. The fix is to state what the tests assumed, the hypothesis `h : lo ≤ hi`; with it, the same steps close every case. The tactics: `unfold` arrives in 07-01, `omega` in 07-05, `split` in chapter 09.

![Figure I40: each point is a pair (lo, hi); every test pair has lo at most hi, and the failed proof points to the half where lo is greater than hi.](figures/I40-clamp-input-plane.svg)

A failed attempt is not always a false claim. `omega` handles linear arithmetic over the integers and natural numbers very well, but its own documentation says it is not yet a full decision procedure: a failure means only that it found no proof. Its constraints are conditions that every input breaking the claim must satisfy, as far as omega worked it out. If no numbers fit them, the claim is true; if numbers fit, evaluate the claim there, and only a failing evaluation settles it (for `clamp`, `clamp 10 5 3` did). A product of two unknowns becomes one new unknown, so omega fails on the true claim that x ⋅ x is never below zero (`demos/SquareOmega.lean`), with a constraint that asks for a square below zero, which no integer has.

**For programmers.** The hypothesis is a precondition. A test generator that builds a precondition into its inputs, here "smaller bound first", never tests what happens when it is broken, and branch coverage cannot show the gap: all three branches of `clamp` ran, never with lo greater than hi.

**For mathematicians.** Textbook statements often leave a hypothesis to context: "the number of integers from m to n is n − m + 1" means m ≤ n. Lean has no context beyond the statement, so the missing hypothesis appears as a stuck goal.

**Worked example: the count of an interval** (`demos/IntervalCount.lean`). `count m n = n − m + 1` is meant to be the number of integers from m to n. The claim `count_pos`, that it is always positive, fails. After `unfold count`, `omega` reports one constraint (`generated/out/00-the-claim-that-held/demos/IntervalCount.txt`):

```text
a possible counterexample may satisfy the constraints
  a - b ≤ -1
where
 a := n
 b := m
```

With a for n and b for m, it says n − m is at most −1: n is below m. Take m = 7 and n = 3: the count is 3 − 7 + 1, a negative number, while no integer lies from 7 up to 3. With the hypothesis `m ≤ n`, `count_pos_of_le` takes the same two steps and closes.

**The real mistakes.**

- Trying a huge x next. When x is above hi and not below lo, `clamp` returns hi; a huge x breaks the claim only when lo is larger still, so the failure needs a relation between the inputs, not a large value.
- Reading full branch coverage as full input coverage. A branch can run hundreds of times and never meet the combination that breaks the claim.
- Reading every failed proof as a false claim. Fit numbers to the constraints and evaluate; if none fit, the claim is true and the step was too weak.

**Read more.** "Tactics" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Tactics/), for what a tactic proof is; the `omega` entry in the tactic reference of the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/), for what `omega` can and cannot decide.

## 00-03 · Your first proof, step by step

**The idea.** A proof works toward a goal: one thing still to be shown. Between steps Lean shows a proof state, a card with what you may assume above the line and the goal after `⊢`, read "the goal is". The colon reads "is a …": `p q : Prop` says p and q are statements, `h : p ∧ q` says h is a proof of p and q. Each step is a tactic. The proof of "p and q implies q and p" (`examples/FirstProof.lean`) has three steps (figure I170): `intro h` assumes "p and q" and names it `h`; `obtain ⟨hp, hq⟩ := h` takes it apart into `hp : p` and `hq : q`; `exact ⟨hq, hp⟩` builds "q and p" from the two pieces, q first. After the unpacking step there is still one goal: holding the pieces is not the same as having built the goal, and a goal "q and p" is one card, not two, until a step splits it. You write these tactics yourself in 04-03 (`intro`), 05-01 (`obtain`) and 03-02 (`exact`).

![Figure I170: the swap in four stages, each with what you may assume above a line and what you must show below it; the goal q and p stays the same until the last move closes it.](figures/I170-swap-assume-unpack-rebuild.svg)

The proof never looks at what p and q say. It uses only the shape "p and q", so the one proof covers every pair of statements.

**For programmers.** A proof state is a debugger paused between lines: the names in scope above, what you still owe below. The same three moves prove that a refactor keeps a contract: assume the precondition, unpack it, rebuild the postcondition.

**For mathematicians.** "Assume P ∧ Q. Then P and Q. Hence Q ∧ P." Each Lean line is one of these sentences; `obtain` is one ∧-elimination that releases both halves at once (`And.casesOn`, printed in 00-04's deeper fold). Logicians call these rules natural deduction.

**Worked example** (`examples/FirstProof.lean`, read-only in chapter 00):

```lean
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by
  intro h -- @at s1
  obtain ⟨hp, hq⟩ := h -- @at s2
  exact ⟨hq, hp⟩ -- @at s3
```

Comments that start with `-- @` are labels the course's tools use; Lean ignores them. `./prove check chapters/00-the-claim-that-held/examples/FirstProof.lean` ends with this line (`generated/out/00-the-claim-that-held/examples/FirstProof.txt`):

```text
goal met: pass  (no sorry; axioms: none)
```

**The real mistakes.**

- Counting "q and p" as two goals. Lean shows one goal until a step splits it.
- Thinking the proof is done once `hp` and `hq` are in hand. One more step must build the goal from them.
- Reading "and" as "and then", or `→` as "hence". `∧` has no time in it, and `p → q` does not say that p holds. If the "if" part is false, an if-then claim makes no promise, so it counts as true; chapter 05 returns to this.

**The six readings** (figure I41b). `⊢` "the goal is", `∧` "and", `→` "implies" (or "if … then"), `∀` "for all", `∃` "there exists", `¬` "not". Typing them in the editor comes in 01-01.

![Figure I41b: six symbols from proof states, each with its spoken reading.](figures/I41b-spoken-reading-card-reading-only.svg)

**For students and self-learners.** The skill this lesson trains is reading: say each state aloud, then say in one sentence what the step changed.

**Read more.** "Propositions and Proofs" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/), the section on conjunction.

## 00-04 · Who checks the checker

**The idea.** A theorem has two parts. The statement says what is claimed, and for which inputs; the proof is the steps that show it. "Lean accepted it" means three things you can see: no errors; no warning that a proof is `sorry`; and an axiom list (in the `./prove check` pass line, or from `./prove axioms`) that holds only the standard basic principles (`propext`, `Quot.sound`, `Classical.choice`). For a file that runs no code of its own, when all three hold, you know one thing: the statement as written follows from the definitions as written, by a proof that a small checker accepted. You do not know that the statement is the one you meant, that the definitions model your system, that callers meet the assumptions, that the compiled program behaves like the definition, or that your tests pass (figure I3).

![Figure I3: a theorem as two parts, the statement (you audit) and the proof (Lean audits).](figures/I3-statement-versus-proof.svg)

A proof passes through two kinds of program. Large helpers (the part of Lean that reads your text and builds the statement from it, tactics such as `omega`, any AI assistant) build a finished proof. A small checker then checks it. A helper's bug cannot get a wrong proof accepted. Only code the file runs itself can: a file can add a basic principle (the word `axiom` is enough), which the axiom list shows (`demos/AxiomBuilds.lean`), and a file with `import Lean` can run code that skips the checker for a declaration, which nothing in its output shows (`demos/KernelBypass.lean` proves 1 = 2 and its axiom list is empty). So the three conditions settle it for a file that runs no code of its own and sets no `debug` option. Course exercises are safe either way: the graded check refuses `import Lean` there and replays every proof through the checker in a separate process. `./prove check` on a file of your own does not replay it. An `#eval` answer does not pass through the checker at all: it comes from compiled code (figure I2). The technical names: kernel (the checker), elaborator (the part that reads your text), term (the finished proof), axioms (the basic principles: `propext`, `Quot.sound`, `Classical.choice`), the de Bruijn criterion (the design).

![Figure I2: large untrusted helpers, including the one that builds the statement from your text, feed a small trusted checker; an #eval answer and code a file runs itself go around it.](figures/I2-small-checker-untrusted-helpers.svg)

**For programmers.** "It compiles" is not "it does what the ticket asked". The statement is the ticket, and reading it is your code review.

**For mathematicians.** Lean is a referee for one question only: does this proof prove this theorem as stated?

**Worked example** (`demos/CountProved.lean`): n − m + 1 counts the integers from `m` to `n`, both ends included, when m is at most n.

```lean
def count (m n : Int) : Int := n - m + 1

/-- Proved: for every `m` and `n` with `m ≤ n`, the count is positive. -/
theorem count_pos_of_le (m n : Int) (h : m ≤ n) : 0 < count m n := by
  unfold count
  omega
```

The theorem is proved, and the same file evaluates `count 7 3` to a negative number. Both hold: the hypothesis fences the inputs the theorem talks about, and (7, 3) is outside the fence.

**The real mistakes.**

- Reading "Lean accepted it" as "my code is correct" (M1).
- Dropping the hypothesis when you retell the theorem.
- Reading a warning as a style note. A file with a missing proof builds (`generated/out/00-the-claim-that-held/demos/SorryBuilds.txt`):

```text
elaborated: no errors
chapters/00-the-claim-that-held/demos/SorryBuilds.lean:16:8: warning: declaration uses `sorry`
```

- Skipping the axiom list. A declared `axiom` builds with no error and no warning:

```text
elaborated: no errors
as expected: axioms AxiomBuilds.clamp_never_above
```

**Read more.** "Elaboration and Compilation" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Elaboration-and-Compilation/); H. Barendregt and F. Wiedijk, "The challenge of computer mathematics", *Phil. Trans. R. Soc. A* 363 (2005), [doi:10.1098/rsta.2005.1650](https://doi.org/10.1098/rsta.2005.1650). Lessons 12-05 and 41-05 return to the trusted base; 45-05 to what Lean, its library and AI tools can and cannot do.

## 00-05 · Your workbench and how this course works

**The idea.** Your workbench has three parts: Lean, pinned to one exact build; an editor that shows Lean's view of the line under your cursor (the Infoview); and `./prove`, which checks your work. You get it through Codespaces, the dev container or a local install (`START.md`), and `./prove doctor` confirms it. Before chapter 30 its Mathlib line says the cache is not downloaded; that is expected. Every goal and message on the course's pages comes from the pinned version, so material written for another version may fail.

**How the course works.** Every lesson runs one loop: RECALL old cards, COMMIT to a prediction and say how sure you are, settle it in the LAB, read the REASON, see it IN YOUR EDITOR, PRACTICE with `./prove check`, EXPLAIN IT in `NOTES.md`. Confidence is "guessing", 60, 75 or 90 %; the progress page shows how often each level was right, with a likely range, and never grades you: a confidence written down before the reveal separates "I knew that" from "I guessed that". Each exercise has four hints (the task restated, the idea, the first step, where the solution is); opening hint 3 or 4 marks the item "passed with help", on your machine only. Two cards per lesson join your review queue, which brings each back after 1, 3, 7 and then 21 days while you rate it "got it"; "missed" sends it back to the start. A path is the list of lessons you take: the spine (00–12) for everyone, then the software branch (20–26), the mathematics branch (30–36) or both, and Mastery (40–46) after a branch; `./prove path` and `./prove next` drive it. The lens (Code, Math, Both) reorders examples and opens side notes, and never hides text a lesson needs.

**For programmers.** `lean-toolchain` is a lockfile for the compiler; `tools.lock` adds the commit and a checksum, and `./prove doctor` compares the commit, not the version label.

**For mathematicians.** A Lean proof is like a proof in one journal's notation: the mathematics carries over, the text does not.

**Worked example.** `demos/Lean3Snippet.lean` is the swap from 00-03 in Lean 3 style. Lean 4 reads it as Lean 4 and takes `begin` for an unknown name (`generated/out/00-the-claim-that-held/demos/Lean3Snippet.txt`):

```text
chapters/00-the-claim-that-held/demos/Lean3Snippet.lean:13:0: error: Unknown identifier `begin`
chapters/00-the-claim-that-held/demos/Lean3Snippet.lean:14:9: error: unexpected token ','; expected command
```

**The editor workbench card** (VS Code with the Lean 4 extension; palette: Ctrl+Shift+P, Cmd+Shift+P on a Mac).

| What | How |
|---|---|
| The Infoview | beside a `.lean` file; **Lean 4: InfoView: Toggle InfoView** |
| Hover; go to definition | rest the mouse on a name; Ctrl-click (Cmd-click) or F12 |
| Restart File | **Lean 4: Server: Restart File**, when a note says imports are out of date |
| Pinning and filters | in the Infoview: the pin icon on a goal panel keeps that state in view; the filter menu in the goal header hides parts of long states |
| Documentation | [generated library pages](https://leanprover-community.github.io/mathlib4_docs/); [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) |
| Inspection commands | `#check` (01-02), `#synth` (02-05), `#print` (04-05), `#reduce` (07-01), `set_option pp.explicit true` (11-06) |

The community maintains Neovim and Emacs modes; the course does not test them.

**The real mistakes.**

- Pasting a snippet without asking which version it was written for (M13).
- Keeping your own proofs in a public fork. Use a private repository made with "Use this template"; from 01-05, `./prove my-proofs init` will add a git-ignored `my-proofs/` folder.
- Treating the dev container as a sandbox. It shares the repository with its `.git/` and forwarded credentials, and reaches the network; macros and `#eval` lines run while Lean reads a file: read code first.
- Letting an assistant write gate statements: then all you have practised is reading Lean's output.

**Read more.** `START.md`; the [VS Code Lean 4 extension](https://github.com/leanprover/vscode-lean4) and its manual (**Lean 4: Docs: Show Manual**).
