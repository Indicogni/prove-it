<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 11 · Stuck: triage a failing proof

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

A proof is stuck when a tactic cannot close the goal in front of it. That is a fact about the tactic and the goal, not yet about the theorem. Four different situations look the same on the screen, and each needs a different repair. Figure I58 in 11-01 draws the questions that tell them apart; here they are as a table.

| Kind | What is true | How you find out | What you change | Lesson |
|---|---|---|---|---|
| (a) a bug in the code | the theorem is false; the code does not do what you meant | a counterexample on which the code's answer is wrong | the code; the statement stays | 11-01, 11-02 |
| (b) a false statement | the theorem is false; the code does what you meant | a counterexample on which the code's answer is right | the statement: a missing hypothesis, a wrong bound | 11-02 |
| (c) what the proof carries (induction hypothesis or invariant) is too weak | no counterexample found: probably true; your carried statement allows a state no run reaches | a bad state: satisfies what you carry, breaks the stuck goal | what you prove: a stronger statement, invariant or generalized variable | 11-05 |
| (d) a missing lemma | no counterexample found: probably true; a term the tactic does not know blocks the step | no bad state; a paper argument for the step | nothing in the statement: find the lemma, or state and prove it | 11-03, 11-04 |

The order of the questions matters. Ask first whether the theorem is false (11-02): an hour spent proving a false statement is lost. If it is false, ask whether the code (or the definition) does what you meant on that input. If no counterexample turns up, the theorem is probably true, a working hypothesis until the proof closes: ask whether a state your carried statement allows breaks the stuck goal. If you stay stuck, search again for a counterexample. When the goal is too long to read, or you need help, shrink the problem first (11-06).

**Telling (c) from (d).** In (c) the thing that allows too much is your own carried statement, an induction hypothesis or an invariant, and the fix changes what you prove. In (d) it is a term the tactic does not know, an atom, and the fix supplies a fact about that term. A missing lemma may need its own induction, and the two kinds can occur in one step (11-05's sum of odd numbers has both).

## 11-01 · Four reasons a proof is stuck

A proof is stuck when a tactic cannot close the goal in front of it. That is a fact about one tactic and one goal. It is not yet a fact about the theorem, and the first job is to find out which of four situations you are in. (a) A bug in the code: the theorem is false because the code does not do what you meant. (b) A false statement: the code is right, and the statement claims too much. (c) What the proof carries is too weak: no counterexample turned up, so the theorem is probably true, but what the proof carries from step to step, such as an induction hypothesis, also allows a bad state, values no real run reaches that break the stuck goal. (d) A missing lemma: no counterexample turned up, and a step needs a fact about a term the tactic does not know.

The questions of figure I58 sort them, always in this order. Is the theorem false? Look for a counterexample to the theorem, inputs that meet every hypothesis and break the conclusion, before you look for a tactic. If you find one, does the code (or the definition) do what you meant on it? No means (a), yes means (b). If you find none, treat the theorem as probably true and ask whether what you carry admits a bad state: yes means (c), no means (d). If you stay stuck, look for a counterexample again.

**If you program:** a stuck proof is a red test. The code, the test or the harness may be wrong; here the code, the statement or the proof. Change none of them until you know which.

**If you write proofs:** each kind has a paper version: (a) a misdefinition caught when a small case comes out wrong; (b) a statement missing a hypothesis, such as "non-zero" or "prime"; (c) "load the induction"; (d) "by a standard lemma". A failed attempt is not a disproof, and Lean fails more attempts than paper does.

**Worked example.** The refund service adds `amount` to `balance` when `amount ≤ cap`, and the promise says a wallet at or under `cap` stays there. `omega` stops in the case where the guard holds. Its constraints name only the theorem's variables, so they describe inputs: balance 80, amount 50, cap 100 meet the hypothesis, and the refund fills the wallet past the cap. The theorem is false, and the code is at fault: a capped wallet should never pass its cap. Kind (a). The guard becomes `balance + amount ≤ cap`, the statement stays, and the same proof goes through (`examples/RefundFixed.lean`).

**Mistakes, with Lean's real messages.**

- Reading every `omega` failure as a counterexample. For the even product, `2 ∣ n * (n + 1)`, it prints:

  ```text
  a possible counterexample may satisfy the constraints
    a ≥ 0
  where
   a := ↑(n * (n + 1)) / 2
  ```

  `omega` names a quotient of the product as an unknown `a`, and the only fact it keeps about `a` is that `a` is not negative. Nothing ties `a` to `n`, so the report does not show the claim false. The claim is true; it is kind (d), and `examples/EvenProduct.lean` proves it with the lemma `two_dvd_or_succ`. Rule of thumb: if every atom in the `where` lines is your own variable, the constraints lead to a counterexample; if an atom is a product, a `%` or `/` by a variable, or a call to your own function, they say nothing about truth.
- Fixing the line Lean underlines. In the refund, the underline sits on the `omega` and the cause is the guard in `def refund` (M30, lesson 04-06).
- Changing the statement to fit the code. A promise weakened until buggy code meets it proves that the bug is there. Decide first what you meant.
- Calling every stuck induction (d). When `ih` admits a state no run reaches, as `ih : ticket k ≠ 7` admits a previous ticket of 5, the repair is to prove more (`examples/TicketStrong.lean`), not to look for a lemma.
- Calling a missing hypothesis (c). Adding a hypothesis to the statement changes the claim: that is (b).

**A scratch file of your own.** To try inputs with `#eval` without touching an exercise file (a line added outside its GAPs fails the check): run `./prove my-proofs init` once, copy the exercise file into `my-proofs/`, add the `#eval` lines above its last line, `end …`, so that the file's definitions are found by their short names, and run `./prove check my-proofs/<File>.lean`; each value prints as an `information:` line. In the browser, add the lines in the same place in the exercise's live link.

**Read more:** George Pólya, *How to Solve It* (1945), the section "Inventor's paradox", for kind (c); [Tactic Reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/) (`omega`) in the Lean language reference.

## 11-02 · Find the counterexample first

A claim about every input is false as soon as one input breaks it. So when a proof is stuck, the first question of figure I58 is "Is the theorem false?", and the fastest way to answer it is to look for a **counterexample to the theorem**: an input that meets every hypothesis and breaks the conclusion. It also answers the next question for you: on that input, does the code do what you meant? If not, the bug is in the code (kind a); if it does, the statement asks too much (kind b).

Three tools cover three different sets of inputs (figure I1101):

- **`#eval` on inputs you choose** covers exactly those inputs. `#eval refund 80 50 100` prints a balance above the cap of 100 (`demos/StuckInputs.lean` pins it): a counterexample in one line.
- **`decide` on a claim with a bound on every variable** covers the whole box below the bounds and nothing above them. A pass says nothing about the first input outside the box. A failure says that some input in the box breaks the claim, and never which one.
- **A proof of `¬ claim`** settles the claim for good: `intro h`, apply `h` to one input (proving its hypotheses with `by decide`), and refute the closed statement that comes back with `absurd` and `decide`.

Where to look: read `omega`'s constraints when every atom is a plain variable (they are a recipe for an input), try edge values first (0, 1, equal values, the boundary of each hypothesis), and narrow a failing box by lowering the bounds until `decide` passes; the counterexample sits between the two boxes.

**For readers who program:** property-based testing tools generate random inputs and shrink a failure; a bounded `decide` is exhaustive testing inside a box. Both are tests. A proof of the negation turns the failing input into a checked fact.

**For readers who write proofs:** this is refutation by counterexample, with one difference from paper: Lean checks the counterexample by evaluation, so the arithmetic cannot be wrong.

### Worked example: the ring buffer

`nextSlot cursor capacity` is `(cursor + 1) % capacity`. The claim "the next slot is always below the capacity" sounds right, and it is false at the edge: on `Nat`, `% 0` returns the number itself, so `nextSlot 0 0` is `0 + 1`, which is not below 0 (`demos/StuckInputs.lean` pins the value).

```lean
theorem not_nextSlot_lt :
    ¬ ∀ cursor capacity : Nat, nextSlot cursor capacity < capacity := by
  intro h -- @at s1
  exact absurd (h 0 0) (by decide) -- @at s2
```

The code does what `%` means; the statement forgot a hypothesis, `0 < capacity`. That is kind (b).

### Mistakes, with Lean's real messages

**Expecting `decide` to name the failing input.** On the refund promise with every value below 4, the whole report is:

```text
error: Tactic `decide` proved that the proposition
  ∀ (balance : Nat),
    balance < 4 →
      ∀ (amount : Nat), amount < 4 → ∀ (cap : Nat), cap < 4 → balance ≤ cap → refund balance amount cap ≤ cap
is false
```

No value appears. Narrow the box or try edge values.

**Refuting at an input where the claim holds.** With `h 80 10 100` the refund stays within the cap, so `hBad` is true, and the last step fails:

```text
error: Tactic `decide` proved that the proposition
  ¬refund 80 10 100 ≤ 100
is false
```

Choose the input first, by `#eval`, then write the proof.

**Trusting a box that passed.** `∀ n < 40, 2 ∣ n * (n + 1)` by `decide` covers 40 inputs. The claim for every `n` needs a proof (`examples/EvenProduct.lean`).

### Read more

- Imre Lakatos, *Proofs and Refutations* (Cambridge University Press, 1976): how counterexamples shape statements.
- Koen Claessen and John Hughes, "QuickCheck: a lightweight tool for random testing of Haskell programs", ICFP 2000.
- "Quantifiers and Equality" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/), on proving and using `∀` and `¬`.

## 11-03 · Find the lemma: hover, `#check`, the naming convention, `exact?`, Loogle

**The idea.** A proof is often stuck on a step that is true and already in the library as a lemma. Finding it is a skill with a ladder of tools, cheapest first (figure I28): hover a name in the editor to see its type, or jump to its definition; guess the name from the statement and check it with `#check`; ask `exact?` for one lemma that closes the goal; ask `apply?` for lemmas that leave something to prove, or `rw?` for equations to rewrite with; search by pattern on Loogle; read the documentation for a namespace, or ask.

Names follow a convention. An equation's name spells its left side, a statement's name spells its conclusion, from the outside in, one word per symbol: `dvd` for `∣`, `mod` for `%`, `lt` and `le` for `<` and `≤`, `add`, `mul`, `append`, `length`. In a name about a product, `_right` and `_left` name where the new (other) factor sits: `Nat.dvd_mul_right a b : a ∣ a * b`, `Nat.dvd_mul_left a b : a ∣ b * a`. `_of_` introduces a hypothesis. So `Nat.dvd_mul_right_of_dvd` is "from `a ∣ b`, `a` divides `b * c`", with the new factor `c` on the right.

A search that succeeds prints `Try this:` and a line. Replace the call by that line: the file then names its lemma, and it does not search again on every check. Then read the lemma's statement: the search found it, and the explanation of why it fits is still yours. `show_term` prints the term any tactic block built, so you can read that too.

A search that fails means one thing only: no single lemma, with your hypotheses, closes the goal as it is shown. Two common reasons: the goal is folded behind your own definition (unfold it), or it needs two steps (split it, or state the missing fact with `have`). It never means the claim is false.

**For programmers.** This is an IDE's go-to-definition plus search by type signature, as Hoogle does for Haskell: a Lean statement is a type.

**For mathematicians.** "By a standard lemma" on paper becomes a name you look up. In Mathlib (30-03) the library is far larger and the same ladder applies.

**Worked example** (`demos/SearchTactics.lean`): the ring buffer's next slot is a real slot. After `unfold`, the goal is a remainder, and the search finds the lemma about remainders:

```lean
/--
info: Try this:
  [apply] exact Nat.mod_lt (cursor + 1) h
-/
#guard_msgs in
theorem nextSlot_lt (cursor capacity : Nat) (h : 0 < capacity) :
    nextSlot cursor capacity < capacity := by
  unfold nextSlot
  exact?
```

`Nat.mod_lt` says that for a positive `y`, `x % y < y`; `h` supplies the positive `capacity`.

**The real mistakes.**

- Guessing a name inside out. `#check List.append_length` fails (`demos/WrongGuess.lean`, message below): the conclusion starts with the length of an append, so the name is `List.length_append`.
- Reading a failed search as "no such lemma". On the folded goal `nextSlot cursor capacity < capacity`, `exact?` fails, yet `exact Nat.mod_lt _ h` closes the same goal, and `exact?` succeeds after `unfold nextSlot` (`demos/SearchFails.lean`). On `2 ∣ n * (n + 1)` it fails because the proof needs a case split first.
- Keeping `exact?` in a finished proof, or pasting its line without reading the lemma.

```text
Unknown constant `List.append_length`
```

**Read more.** Theorem Proving in Lean 4, [Tactics](https://lean-lang.org/theorem_proving_in_lean4/Tactics/); the Lean reference manual, [Tactic Reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/); the Mathlib [naming conventions](https://leanprover-community.github.io/contribute/naming.html); [Loogle](https://loogle.lean-lang.org/).

### More from the lesson: asking for help with a minimal working example

When the ladder runs out, ask someone, with a **minimal working example** (MWE): the smallest file that fails the same way as yours and runs on its own. A short recipe (lesson 11-06 on the core paths has the full one):

1. Copy the file; work on the copy.
2. Delete everything the failing step does not use, checking after each deletion that it still fails the same way.
3. State the stuck goal as an `example` with exactly the hypotheses the Infoview shows at the failing step.
4. Write down the Lean version and the full message, as text.

The stuck refund of 11-01, shrunk, is `demos/RefundMwe.lean`: no imports, no definitions, one `example`, and the same `omega` message. Open it in the browser: {{live 11-stuck/demos/RefundMwe}}. Ask on the [Lean Zulip](https://leanprover.zulipchat.com), and never paste code you may not share.


## 11-04 · Extract a lemma: top-down with `sorry`

**The idea.** Kind (d) is a missing lemma: no counterexample turned up, so you work on the proof, and the claim stays a working hypothesis until the proof closes. When the library does not have the step, you state it and prove it yourself. Do it top-down. Write the main theorem first, assembled from named lemmas whose proofs are `sorry`, and check the file. If it checks, every lemma's statement fits the place where it is used, so proving the lemmas will prove the theorem without touching the assembly. Then prove the lemmas one at a time. A plan that checks is not a proof: each `sorry` is the axiom `sorryAx`, which proves any statement, false ones included.

**Counting the holes.** Lean prints "declaration uses `sorry`" only at a declaration whose own text contains `sorry`. The main theorem of a plan contains none, so it gets no warning, yet `#print axioms` lists `sorryAx` for it (lesson 03-03). The warnings say where the holes are; the axiom list of the main theorem says whether you are done. In `demos/SixDvdPlan.lean` there is one warning per lemma, and the declarations resting on `sorry` are the lemmas and the main theorem.

**From `have` to lemma.** In the middle of a proof, write a stuck step as `have step : … := by sorry` and check that the rest closes around it. Make it a named lemma when it has a proof idea of its own, when you need it more than once, when you want to search for it or test it alone, or when the proof around it is too long to read. Give the lemma exactly the hypotheses its proof uses: inside a `have` the whole context is at hand, while a lemma sees only its statement, and every extra hypothesis is a cost to each caller.

**Worked example** (`examples/RefundAll.lean`): the step of an induction over a list of refunds needed one fact about a single refund. As a lemma, it needs no hypothesis at all:

```lean
theorem refundFixed_le_cap (balance amount cap : Nat) :
    refundFixed balance amount cap ≤ cap := by
```

The step of the induction is then `exact ih (refundFixed balance amount cap) (refundFixed_le_cap balance amount cap)`.

**The real mistakes.** A lemma stated a little wrong: the plan fails at the assembly before any proof is written (`demos/PlanMismatch.lean`). Fix the statement, not the assembly.

```text
error: Application type mismatch: The argument
  three_dvd_prod n
has type
  3 ∣ n * (n + 1)
but is expected to have type
  3 ∣ n * (n + 1) * (n + 2)
```

The same number written another way is a different statement: `n * (n + 1) * ((n + 2) * (n + 3))` does not fit where `n * (n + 1) * (n + 2) * (n + 3)` is needed (`demos/TwelvePlan.lean`). And a step that is true can still be too big for one tactic: "one of `n`, `n + 1`, `2 * n + 1` is a multiple of 3" holds for every `n`, yet `omega` does not prove it in one step (`demos/RemainderSplit.lean`):

```text
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
```

Split first on which of `n`, `n + 1`, `n + 2` is a multiple of 3, and `omega` closes each case.

**For programmers.** This is interface-first development with stubs, except that a `sorry` stub keeps the build green: make the axiom list part of your definition of done.

**For mathematicians.** This is the lemma-first structure of a written proof, with each citation checked. A blueprint (chapter 36) is the same plan for a whole project.

**Read more:** `have` in the [Lean reference manual's tactic reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/); "Tactics" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Tactics/); "Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/).

## 11-05 · Strengthen the statement

In a proof by induction, the statement you prove is also the hypothesis you get back at the next step. That is the whole trick of this lesson. A weak statement gives a weak hypothesis, and the step can be stuck although the theorem is true: the hypothesis allows a **bad state**, values that satisfy what the proof carries and break the stuck goal, though no real run reaches them. That is kind (c) of lesson 11-01: what the proof carries is too weak. The repair is to prove more, so that the hypothesis rules the bad state out, and then to derive the claim you wanted from the stronger one, usually in one step.

"More" comes in three forms: an exact value instead of a property (`ticket n = 2 * n` instead of `ticket n ≠ 7`), a stronger invariant (`completed + inFlight = submitted` instead of `completed ≤ submitted`), and a generalized variable (lesson 08-04's `induction … generalizing acc`). The test that tells (c) from the other kinds is to find the bad state. If the values you find come from a real input instead, the theorem is false: kind (a) or (b), and lesson 11-02 applies.

**If you program:** the stronger statement is a loop invariant. It must survive one iteration from every state it allows, not only from the states your tests reach. Chapter 26 calls a bad state a counterexample to induction.

**If you write proofs:** this is strengthening the induction hypothesis, Pólya's inventor's paradox: the more ambitious statement can be the easier one to prove.

**Worked example: the sum of odd numbers.** The claim is that 1 + 3 + ⋯ + (2n − 1) is a perfect square. By induction, the hypothesis says the sum up to `m` is some square `k * k`, with nothing that ties `k` to `m`. It allows a sum of 0 at `m = 1`, and 0 + 3 is no square, so no witness can finish the step. The stronger statement says which square: the sum is `n * n`. Its step is `rw [ih, Nat.add_mul, Nat.mul_add]` and `omega` (`examples/SumOddSquare.lean`), and the original claim takes `n` as its witness.

**Mistakes, with Lean's real messages.**

- Reading `omega`'s report on the weak claim as a counterexample to the theorem. For the tracker it prints:

  ```text
  a possible counterexample may satisfy the constraints
    b ≥ 1
    a ≥ 0
  where
   a := ↑(run es).completed
   b := ↑(run es).inFlight
  ```

  `submitted` does not appear in these constraints, so they do not name the bad state. Derive it from `ih`, `h` and the goal instead: as many completed as submitted, with something in flight. No run reaches that state, so the failure says nothing against the theorem; `examples/TrackerStrong.lean` proves it. The hypothesis is too weak (M40).
- Opening the record with `rw` instead of `simp only`. After `rw [step, ite_eq_left h]` the goal still reads fields out of a record literal, and `omega` gives each such field its own letter:

  ```text
   d := ↑{ submitted := s.submitted, completed := s.completed + 1, inFlight := s.inFlight - 1 }.completed
  ```

  `simp only [step, ite_eq_left h]` reduces the field to `s.completed + 1` (`demos/TrackerRw.lean`).
- Strengthening by ruling out the one bad state you found. A hypothesis that forbids it usually allows another: for the ticket machine, `ticket k ≠ 7 ∧ ticket k ≠ 5` still allows a previous ticket of 3. Carry what is true of every reachable state instead.

**Read more:** George Pólya, *How to Solve It* (1945), the section "Inventor's paradox"; [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/), the chapter on induction and recursion.

## 11-06 · Shrink the problem: long goals, fragile names and the minimal working example

**The idea.** Sometimes you cannot see what is stuck. Four tools make a failure small enough to read, or to share.

- **Restate a long goal.** A goal is long when you unfolded more than the step needs. `show t` replaces the goal by `t` after checking that the two are the same once definitions are unfolded; it never changes the claim, and it refuses a form that does. Restate at the level you need, then use a lemma about one layer (11-04) instead of reading every `if`.
- **Look at hidden arguments.** `set_option pp.explicit true in`, put before a command, prints every argument the printer hides. A fact about the list `[1, 2]` of natural numbers does not fit a goal about the same-looking list of integers; Lean's message marks the element types, and the explicit form shows `@Membership.mem Nat …` against `@Membership.mem Int …` (`demos/ExplicitView.lean`): the first argument that differs is the cause.
- **Name what has a dagger.** A name such as `a✝` is inaccessible: Lean made the hypothesis but you gave it no name, so no line can type it. Name it with `induction … with`, `case`, `next`, or `rename_i`, which names the last inaccessible hypotheses in the order the state lists them. `trace_state` puts the state into Lean's messages: the Infoview shows it, `#guard_msgs` pins it, and you can copy it into a question. `./prove check` does not echo it; `./prove goals <file>:<line>` prints the state at a line.
- **Limits are not fixes.** The recursion depth and the heartbeat budget stop runaway work, and their messages suggest raising them. A loop fails again at any limit: read the warnings above the error, which name the looping lemmas, and remove one rule. Finite but large work passes with a raised limit, but a general lemma usually needs no limit at all. `maxHeartbeats 0` turns the heartbeat cap off and does nothing for a loop that stops at the recursion limit (`demos/LoopLimits.lean` pins that); `set_option` is flagged in exercises and refused in gates.

When you need help, send a **minimal working example**: a file that fails the same way as yours, runs on its own, and contains only what the failing step needs, with the Lean version and the full message.

**For readers who program.** An MWE is a minimal bug reproduction. `trace_state` is logging the state where it fails.

**For readers who write proofs.** Ask about the one step you cannot do, with exactly the hypotheses you have there. Lean's state at the failing step is that question, already written.

**Worked example.** The stuck refund of 11-01, shrunk. Its failing `omega` saw `h : balance ≤ cap`, `hc : amount ≤ cap` and the goal `balance + amount ≤ cap`. As a standalone `example` with those hypotheses and no definitions (`demos/RefundMwe.lean`), it fails with the same constraints, and the cause is now plain: nothing bounds the sum.

**Real mistakes.** First, typing the name the Infoview shows. Lean reads `a`, then stops at the dagger (`demos/DaggerTyped.lean`):

```text
chapters/11-stuck/demos/DaggerTyped.lean:18:14: error: Unknown identifier `a`
chapters/11-stuck/demos/DaggerTyped.lean:18:15: error: expected token
```

Second, using `ih` after an induction without `with` (`demos/DaggerUnknown.lean`):

```text
chapters/11-stuck/demos/DaggerUnknown.lean:19:14: error: Unknown identifier `ih`
```

Third, raising a limit around a loop: `demos/LoopLimits.lean` gets the same recursion-depth error at the default and at `maxRecDepth 5000`.

**Read more.** The Lean community's page on [minimal working examples](https://leanprover-community.github.io/mwe.html); the [Lean Zulip](https://leanprover.zulipchat.com), where to ask; *Theorem Proving in Lean 4*, the chapter [Tactics](https://lean-lang.org/theorem_proving_in_lean4/Tactics/), on `show`, `case`, `next` and structuring a tactic proof.
