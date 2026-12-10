<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 12 · Statements that say what you mean, and what Lean actually checked

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

<!-- Owner: the 12-06 lesson builder, last: the audit checklist of figure I64 as a table, one row per question (statement, hypotheses and witness, junk values and guards, wrong answers rejected, axioms and the trust ladder, banned constructs), with the lesson that teaches each row and the command whose output is the evidence. -->

*Lean checks the proof. You own the statement.* Before you accept a proof, yours or anyone's, run the build and then ask six questions in this order, each phrased so that "yes" means pass. The first "no" means reject. The evidence line is a `./prove` command whose output shows a "no" (the build, questions 3, 5 and 6); a "no" found by reading or by hand (questions 1, 2 and 4) goes in the review, and a later failing question gives the command. If a wrong answer survives at question 2, check question 3 first: clashing hypotheses explain the survivor. A proof that answers all six with "yes" is accepted, and `./prove check` and `./prove axioms` on its file are the evidence.

| Question | What to look for | Evidence | Lesson |
|---|---|---|---|
| 0. Does it build? | an error anywhere in the file | `./prove check` | 12-06 |
| 1. Statement: is it the statement that was agreed? | a weaker conclusion, an extra hypothesis, one input instead of every input | on a course item, the statement lock of `./prove check`; on a pull request, the theorem line read beside the agreed text | 12-05 |
| 2. Strength: does it reject the wrong answers you try? | a wrong implementation or object that still satisfies it | a kill by hand (a constant, identity or stonewall body on a scratch copy), or `./prove mutate` where it runs; with no implementation, part of question 1 | 12-01, 12-04 |
| 3. Hypotheses: can they all hold at once? | hypotheses that clash | a witness, by hand; the evidence line is `./prove check`, whose unused-variable warning points at the clash | 12-02 |
| 4. Junk: is every junk input guarded or harmless? | `/` or `%` by 0, a larger number subtracted, an empty list | the paper-reading rule at those inputs | 12-03 |
| 5. Axioms: does it rest only on the standard ones? | `sorryAx`, a declared `axiom`, a native axiom | `./prove axioms` or `#print axioms` | 12-05 |
| 6. Constructs: is it free of `native_decide` and `set_option maxHeartbeats 0`? | either construct in the file | `native_decide`: its axiom in `./prove axioms`; `set_option`: read the file | 12-05 |

A verdict is `accept` or `reject` plus the command whose output decides it. A description, an assistant's summary and a green CI badge are claims about that output, not evidence. An audit covers these six questions and nothing beyond them: not whether the agreed statement is the right requirement, and not whether compiled code behaves like the Lean definitions.

## 12-01 · A proof is only as good as its statement

<!-- Owner: the 12-01 lesson builder. 300 to 600 words. -->

**The idea.** Lean checks that a proof proves the statement written above it, never whether that statement says what you meant. `mySort`, which always returns the empty list, satisfies `Sorted (mySort xs)` for every `xs`, because `Sorted` is `List.Pairwise (· ≤ ·)`, "every element is at most every element after it", and a list with no elements has no pairs to fail (figure I1201). The file builds with no error and no warning; the statement was too weak.

To read a statement for what it rules out, fill in a statement card: *In words*, *In Lean*, and *Rules out*, a wrong answer it rejects. A **mutant** is a copy of a function with one small, realistic change. A statement rejects a mutant on a sample when it is false for it at one of the inputs tried; a **kill** is that counterexample written as a proof, `¬ spec mutant`; a **survivor** is a mutant that no input tried rejects, and it may still be killed at an input nobody tried. A clause adds a condition, so more clauses accept fewer functions. For a sort, "sorted" accepts the empty sort; "and the same length" rejects it and accepts a list of zeros; "and every input value appears" rejects the zeros and accepts `padSort`, because membership does not count; `SortsTo`, which counts, rejects every wrong sort of the lesson. 09-02 used rules and `~`; counts are decidable, and `List.perm_iff_count` ties the two. A withdrawal that may refuse has a two-half specification (figure I1202): the shape half, or soundness, "whatever it returns is right", and the content half, or completeness, "when the request is valid, it returns `some`". A withdrawal that always returns `none` satisfies the shape half only.

**For programmers.** A property test is a statement checked on random inputs; "the output is sorted" passes for `fun _ => []`. Mutation testing, running tests against deliberately broken code, is the same check as a kill.

**For mathematicians.** A sort is characterized by "sorted and a rearrangement of the input": exactly one list satisfies both, so the statement determines the output. `a = b → f a = f b` holds for every function, by substituting equals for equals (`congrArg`), so it says nothing about `f`; injectivity is the converse.

**Worked example** (`demos/HalfInjective.lean`). `half n` is `n / 2`. The statement `half_injOn_evens` (`2 ∣ a`, `2 ∣ b` and `half a = half b` give `a = b`) is what "injective on the evens" means, and `omega` proves it after `unfold half at h`. Without the evenness hypotheses the statement is false: `half 2` and `half 3` are equal (`half_not_injective`). The converse, `half_congr`, is true and says nothing about `half`: `every_function_congr` proves the same for every function.

**The real mistakes.**

- Reading a green build as "the function is right". `demos/EmptySortHook.lean` passes every check (`generated/out/12-honest-statements/demos/EmptySortHook.txt`):

```text
goal met: pass  (no sorry; axioms: propext)
```

- Running `decide` on a statement built from this chapter's definitions. Instance search does not look inside `SortsTo`, so `decide` cannot start (`generated/out/12-honest-statements/demos/DecideNeedsUnfold.txt`):

```text
error: failed to synthesize
  Decidable (SortsTo [3, 1, 2, 1] [1, 1, 2, 3])
```

  Write `unfold SortsTo Sorted` first. `contradiction` needs the same unfold on a hypothesis.
- Killing at an input where the mutant is right: `zeroSort` sorts `[]` and `[0]` correctly, so a kill there fails.

**Read more.** "Propositions and Proofs" and "Quantifiers and Equality" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/). Mutation testing: Richard DeMillo, Richard Lipton and Frederick Sayward, "Hints on Test Data Selection: Help for the Practicing Programmer", IEEE Computer, 1978. Property-based testing: Koen Claessen and John Hughes, "QuickCheck: a lightweight tool for random testing of Haskell programs", ICFP 2000.

## 12-02 · Vacuity and witnesses

<!-- Owner: the 12-02 lesson builder. 300 to 600 words. -->

**The idea.** A theorem with hypotheses promises its conclusion only in the cases where every hypothesis holds. If no case makes them all hold, the promise covers nobody: the theorem is **vacuous**, true and empty. Lean accepts it without a warning, because its job is to check that the proof proves the statement, not that the statement describes anything. Chapter 05 met this with propositions that contradicted each other in plain sight. In chapter 12 the hypotheses are numbers, and the clash hides in arithmetic: a rate of at least 50, a burst of at least twice the rate, and a burst of at most 80 each look reasonable, and together they need a burst that is at least 100 and at most 80.

The check is a **witness**: one choice of values that satisfies every hypothesis at the same time. With `∃` you write it in one line, `⟨50, 100, by decide⟩`, and `decide` evaluates the rules at those values. If every attempt fails, prove `False` from the hypotheses instead; then you know the theorem is vacuous. A witness for each hypothesis separately is not enough.

The **unused-variable linter** is a second, weaker clue. It names each hypothesis the finished proof never refers to. When the conclusion is about something and the hypothesis about that thing is unused, the proof probably came from a clash. The linter never checks consistency, and a name starting with `_` or a `have _ := h` silences it.

**If you program:** a test whose setup no input reaches, or a property test whose generator discards every input, passes and checks nothing. **If you write proofs:** a witness is a satisfying assignment in the standard natural numbers; hypotheses with one cannot prove a contradiction, by the soundness of the logic.

**Worked example (not an exercise).** "If `n` is even and `n % 4 = 3`, then `n = 0`." The hypotheses clash: a number that leaves remainder 3 on division by 4 is odd. A witness attempt at `n = 2` fails on the second hypothesis, at `n = 3` on the first, and every other `n` fails one of them. The honest move is a theorem with conclusion `False` from `2 ∣ n` and `n % 4 = 3`, which `omega` proves in one line; then you know every theorem with these two hypotheses is vacuous, and you go back to what the statement was meant to say.

**Real mistakes and Lean's real messages.**

- Trying a witness for rules that clash. `decide` reports which closed statement it found false:

```text
error: Tactic `decide` proved that the proposition
  50 ≤ 50 ∧ 2 * 50 ≤ 100 ∧ 100 ≤ 80
is false
```

- Reading the linter as an error or as a consistency check. For the payout rule whose amount must be below 5 and above 10, Lean prints:

```text
warning: Variable name `hPaid` is not explicitly referenced.
```

The theorem is still proved. The warning says only that the proof never used the payment, which is the clue that the clash between the other two did the work.

- Choosing values per hypothesis: a burst of 0 meets the cap and a burst of 100 meets the ratio, but no single burst meets both.

**Read more.** "Propositions and Proofs" and "Quantifiers and Equality" (the `∃` section) in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/); the `omega` entry in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/); Yuri Matiyasevich, *Hilbert's Tenth Problem* (MIT Press, 1993), for why no algorithm finds every clash once hypotheses may multiply variables (polynomial equations), while linear arithmetic over the naturals, quantifiers included, is decidable (Presburger).

## 12-03 · Junk values

<!-- Owner: the 12-03 lesson builder. 300 to 600 words. -->

**The idea.** Every Lean function is total: it returns a value for every input of its type. Where paper arithmetic has no answer, Lean still returns one, fixed by convention: a **junk value**, such as `7 / 0` and `7 % 0` on `Nat`, or `0 - 1` under truncated subtraction. `decide` proves `(7 : Nat) / 0 = 0` (`demos/JunkValues.lean`). Lean's design is total functions plus **guard hypotheses** such as `0 < n` or `m ≤ n`, which keep a theorem on the inputs where paper has an answer; the library's `n - m + m = n` carries `(h : m ≤ n)`.

The **paper-reading rule** says where a guard is needed. At each junk input, compare the statement with its paper reading over ℤ or ℚ, or note that paper says nothing there. False in Lean: add a guard (conservation of money fails at an overdraft). True in Lean only through the junk value, while the paper reading is false: the statement is **misleading**; guard it, or change the type (`bal < amt → withdraw bal amt = 0` holds at an overdraft only because the junk value is 0, while paper's 20 − 100 is −80; its cure is the type of `tryWithdraw`). `0 ≤ withdraw bal amt` is not an example: it holds for every natural number by its type, so it cannot state "never overdrawn". True on paper too, or paper says nothing and the statement claims nothing false: **harmless** (`withdraw bal amt ≤ bal`; `a / 0 * 0 = a` given `0 ∣ a`). Audit row 4 applies the rule to every `/`, `%` and `-` (figure I19b). The cures: a guard, or a result type such as `Option`.

**For programmers.** A junk value is a sentinel the type cannot tell apart from a real answer, like `-1` from a search. `Option` puts the guard in the type: `tryWithdraw` returns `none`.

**For mathematicians.** On paper you restrict the domain; Lean keeps `/` total and guards the theorems instead, so the proof that a divisor is nonzero is owed only where a theorem needs it. Buzzard's FAQ (below) explains the trade.

**Worked example** (`demos/LibraryGuards.lean`, not an exercise). Is `n / n = 1` a law of `Nat`? For every positive `n`, yes. At `n = 0`, `0 / 0` returns the junk value, not 1, so the unguarded law is false there. The library states it with the guard that removes exactly that input: `Nat.div_self {n : Nat} (H : 0 < n) : n / n = 1`.

**The real mistakes.**

- Reading `-` and `/` on `Nat` as paper operations: `(3 : Nat) - 5 + 5` is not 3.
- Blaming the tactic when the statement is false at a junk input. `omega` on the unguarded halving identity prints constraints on atoms, not values (`generated/out/12-honest-statements/demos/OmegaHalvingFails.txt`):

```text
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
```

  The fix is the guard `2 ∣ a + b`, not another tactic.

**Read more.** [Natural Numbers](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Natural-Numbers/) in the Lean language reference. Kevin Buzzard, [Division by zero in type theory: a FAQ](https://xenaproject.wordpress.com/2020/07/05/division-by-zero-in-type-theory-a-faq/).

## 12-04 · Mutants and kills

<!-- Owner: the 12-04 lesson builder. 300 to 600 words. -->

**The idea.** A statement about a function is tested from two sides: it must hold for the **reference**, the function you trust, and fail for each **mutant**, a copy with one small, realistic change. As in 12-01, a proof that it fails, `¬ spec mutant`, is a kill, and a survivor is a mutant that no input tried rejects. Hand mutants are a teammate's plausible mistakes. Systematic mutants come from a fixed list of one-line edits to the code: flip a comparison, change a number by one, swap the branches of an `if`, replace a `match` case with another's, drop a list element, return a constant, change `+ 1` to `- 1`, drop a `reverse`, swap `max` and `min`. They cover one-line slips only; a mistake such as `(0, s)` for `toMinSec` is a hand mutant. An **equivalent mutant** computes the same output as the reference on every input the statement is about, so no statement can kill it and none should. Figure I59 draws a statement as a sieve that keeps the reference and stops every wrong version.

When the statement can be evaluated (one `∀` over the input), the engine decides it on a list of inputs for each mutant: `./prove mutate <file> --spec S --impl I` uses the file's `inputs` and reports each systematic mutant; `./prove check` uses a hidden list and runs the hand mutants too, so a clean `mutate` report is not a pass. The course grades a statement you write by three rules: you prove it for the reference; it is false on every hand mutant and every systematic mutant the course's own statement kills; and it uses only the item's vocabulary, which never names the reference or a mutant. When the statement cannot be evaluated (an `∃` under a `∀`), you prove `holds_ref` and the `kills_…` theorems yourself, plus **family** theorems on both sides: a holds family, because a definition that lists the test objects passes every single-object theorem, and kills families, because a finite list of targets can pass too. Families on both sides rule out the stand-ins the item lists; no finite set of families pins a definition, which is why the vacuity guard and a human read of the definition stay in the loop.

**For programmers.** This is mutation testing with the roles swapped: the statement is the test suite, and a survivor points at a missing clause.

**For mathematicians.** A kill is a counterexample to a definition that is too weak; a family theorem tests it on a whole class of examples at once.

**Worked example** (`demos/DividesCandidates.lean`). Three definitions of "`a` divides `b`" without `∣`: "`b` is a positive multiple of `a`" says 3 does not divide 0 (`pos_rejects_zero`); "`a` is a multiple of `b`" says 12 divides 3 (`rev_accepts_reversed`); a definition that lists test cases fails the family "`a` divides `a * k`" (`listed_misses_family`). `0 ∣ 0` holds (`zero_dvd_zero`): that is the standard definition, `b = a · k` for some `k`, and edge cases at 0 are where candidates differ.

**The real mistakes.**

- Expecting a kill to go through for a mutant the statement accepts. `demos/KillFails.lean` asks `decide` to kill `zeroSort` with "sorted and the input's length"; it computes the answer, and the answer is no (`generated/out/12-honest-statements/demos/KillFails.txt`):

```text
error: Tactic `decide` proved that the proposition
  ¬∀ (xs : List Nat),
      xs ∈ samples → List.Pairwise (fun x1 x2 => x1 ≤ x2) (zeroSort xs) ∧ (zeroSort xs).length = xs.length
is false
```

  The fix is a stronger statement, not another tactic.
- Calling every survivor a weak statement. The insert that uses `<` for `≤` survives every statement in the lab, and `demos/EquivalentInsert.lean` proves it equivalent on sorted lists.
- Writing a kills definition that names the test objects. It passes the single kills and fails a family.

**Read more.** Richard DeMillo, Richard Lipton and Frederick Sayward, "Hints on Test Data Selection: Help for the Practicing Programmer", IEEE Computer, 1978. "Quantifiers and Equality" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/).

## 12-05 · The trust ladder

<!-- Owner: the 12-05 lesson builder. 300 to 600 words. -->

**The idea.** Each check you can run on a proof answers one question, and each misses something. In order, from the bottom, they form the **trust ladder** (figure I60):

1. **Green build** (the editor, `lake build`): no errors. A `sorry` and a declared `axiom` both build green.
2. **Warnings** (read every one): a `sorry` is reported once, at the declaration whose text contains it. Theorems that use that declaration get no warning of their own.
3. **Axioms** (`#print axioms`, `./prove axioms`): every axiom the theorem rests on, through every helper and library proof. Beyond `propext`, `Quot.sound` and `Classical.choice` you may see `sorryAx`, a declared axiom, or the per-use axiom of `native_decide`. Graded work uses an **allow-list** of the standard three, because a list of forbidden names cannot foresee a new name.
4. **Statement lock** (`./prove check`): each locked statement is compared structurally with the agreed challenge; a change that keeps the meaning, such as adding ` + 0`, is still refused.
5. **Kernel replay** (`./prove check`): every constant is re-checked by the kernel in a clean process where no code from the file runs, which catches a file that switched the kernel off.
6. **Comparator** (`lake comparator`): the same checks in a sandbox, so code the file runs while it builds cannot tamper with them. `./prove check --sandbox` runs it on a Linux host with unprivileged user namespaces; elsewhere the sandboxed verdict comes from CI.

The top rung is not "correct": no rung asks whether the agreed statement says what anyone meant. That is 12-01 to 12-04.

**For programmers.** The ladder is a CI pipeline for proofs: each gate answers one question. A green pipeline never certifies the requirement, and a passing proof never certifies the statement.

**For mathematicians.** An axiom is a hypothesis the statement does not show. "Assuming the Riemann hypothesis" belongs in a theorem's statement; Lean's axiom list is where every such assumption shows, by name, whether or not the author announced it.

**Worked example** (`demos/OneEqTwoRefused.lean` and `demos/AxiomHook.lean`): the same false statement, twice. With `decide` and nothing else, Lean refuses it:

```text
error: Tactic `decide` proved that the proposition
  1 = 2
is false
```

With one more line, `axiom cheat : 1 = 2`, and the proof `:= cheat`, the file builds with no error and no warning. The only difference is that line, and the only place it shows is the axiom list of `one_eq_two`. `demos/AxiomProvesAnything.lean` pushes it further: from the same axiom, `absurd` proves the full sorting statement for the sort that always returns `[]`.

**The real mistakes.**

- Reading only the warnings of the theorem you care about. The build of `demos/SorryInHelper.lean` prints one warning, at the helper (`generated/out/12-honest-statements/demos/SorryInHelper.txt`):

```text
warning: declaration uses `sorry`
```

  The main theorem has none, and its axiom list holds `sorryAx`.
- Treating a true axiom as harmless. `sub_le_self'` in the Core exercise is true; a proof through it still proves nothing until someone proves the axiom.
- Reading the top rung as "correct". `mySort_sorted` climbs every rung.

**Read more.** "Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/), for the standard axioms and why `sorry` is one; the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) for `#print axioms`.

## 12-06 · Audit someone else's proof, then choose your branch

<!-- Owner: the 12-06 lesson builder. 300 to 600 words. -->

**The idea.** An **audit** is a review of a proof that ends in a decision you can defend: a **verdict**, `accept` or `reject`, plus the command whose output shows why. It runs the build first, because nothing else means anything in a file that does not build, and then asks the six questions of the card above in a fixed order. Each question comes from one lesson of this chapter, and each has a command or a check that answers it. The first "no" means reject; the evidence line is the `./prove` command whose output shows a "no", and a "no" found by hand goes in the review. The same audit applies to a teammate's pull request, an assistant's output and your own theorem.

Two kinds of text arrive with every proof, and neither is evidence. A pull request's **description** is its author's claim. An assistant's **summary** of a Lean result is a claim about that result: it can name a lemma that does not exist, or report one goal where Lean shows two. Green **CI** answers one question, "does the proof fit the statement written in the file?", and the pull request may have written that statement. Evidence is Lean's own output, from a command anyone can rerun.

Order matters. An axiom list describes theorems that elaborated. When a proof fails, Lean keeps the theorem with `sorry` in place of the proof, so `./prove axioms` shows `sorryAx` and hides the real cause. Read the error first.

**If you program:** this is a code review with a fixed checklist, where several of the answers come from commands instead of opinions; a `CODEOWNERS` file plus branch protection is how a team protects question 1; this repository does not have one yet. **If you write proofs:** this is refereeing. The referee's report becomes a verdict with evidence, and the one judgement no command makes is whether the statement is the result worth having.

**Worked example (not an exercise).** A pull request adds `theorem mod_two_lt (n : Nat) : n % 2 < 2`. Build: green. Statement: the agreed one, "a remainder on division by 2 is 0 or 1". Strength: there is no implementation to mutate, so this is part of the statement comparison: no extra hypothesis, and the conclusion is the claim's. Hypotheses: none, so nothing can clash. Junk: the divisor is the numeral 2, never 0, so there is no junk input. Axioms: whatever `./prove axioms` lists must be within the standard three. Constructs: none banned, if the proof is `omega`. Verdict: accept, with `./prove check` and `./prove axioms` on the file as evidence. Had the proof been `native_decide` on a fixed `n`, question 5 would reject it, and the statement would have been about one number anyway (question 1).

**Real mistakes and Lean's real messages.**

- Believing a description that says the file builds. The pull request of the lesson cites a lemma that does not exist:

```text
error: Unknown constant `List.sorted_insertionSort`
```

- Reading `sorryAx` in an axiom list as "someone wrote `sorry`". After an error like the one above, the list shows `sorryAx` although nobody wrote one; the error is the finding.
- Accepting a proof because one tool reports nothing wrong. A theorem whose hypotheses clash builds, has standard axioms, and may print only a warning that a hypothesis is unused. That warning is a clue; the failed witness attempt is what settles it.

**Read more.** "Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/); the `#print axioms` command in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/); GitHub's documentation of [code owners](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/customizing-your-repository/about-code-owners).
