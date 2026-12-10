---
id: 11-01
title: Four reasons a proof is stuck
minutes: 39
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [ite_eq_left, ite_eq_right, Nat.dvd_mul_left]
requires: []
lens: both
lab: proof-theater
lab_model: 11-stuck/demos/FourStuck
figures: [I58]
recall: [10-02-a, 08-04-a, 04-06-a]
skills: [reading-goals, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `omega` can and cannot see ({{lesson 10-02}}), what to do when an induction hypothesis is too weak ({{lesson 08-04}}), and where Lean puts its underline ({{lesson 04-06}}). All three meet in this lesson. A proof stops, and you have to decide why before you change anything.

## COMMIT

In this chapter a proof is **stuck** when a tactic cannot close the goal in front of it; that goal is **the stuck goal**. Two stuck proofs come first.

The first is a fact from school: of two numbers in a row, one is even, so their product is even. On `Nat` it reads `2 ∣ n * (n + 1)`. The symbol `∣` is read "divides" and typed `\mid`; it is not the key `|`. A proof that hands the claim to `omega` alone stops.

```commit
id: a
kind: choice
prompt: `omega` stops on `2 ∣ n * (n + 1)`, "the product of two consecutive numbers is even", and prints "a possible counterexample may satisfy the constraints". What does this tell you about the claim?
choice: y | Nothing yet: `omega` reads linear arithmetic only. | correct
choice: x | The claim is false: `omega` found a counterexample. | misc=M72
choice: z | The claim is true, so the message is a mistake in Lean or in `omega`. | misc=lean-is-wrong
feedback: x | `omega` treats `n * (n + 1)` as one unknown number, as {{lesson 10-02}} showed for products. Its values are for that unknown, not for `n`. The reveal checks what such a value would have to be.
feedback: y | Right. A failed tactic is a statement about the tactic and the goal; the claim may still be true. The reveal shows what `omega` was looking at, and REASON finishes the proof.
feedback: z | The message is accurate about what `omega` could see: it found no proof among the facts it can read. It is not a verdict on the claim, true or false.
```

The second is the chapter's opening. A refund adds credits to a wallet that may never hold more than `cap` credits:

```lean
def refund (balance amount cap : Nat) : Nat :=
  if amount ≤ cap then balance + amount else cap
```

The symbol `≤` is read "is at most" and typed `\le`. The condition of the `if`, here `amount ≤ cap`, is its **guard**: it decides which branch runs. The promise `refund_le_cap` says that a wallet that starts at or under the cap is still at or under it after a refund. Its proof splits on the `if` and ends each case with `omega`.

```commit
id: b
kind: choice
prompt: In the refund proof, Lean underlines the `omega` of the case where the guard holds. A wallet holds 80 credits under a cap of 100, and 50 credits are refunded. Where is the mistake?
choice: x | In that line: `omega` is the wrong tactic there, and another one would close the case. | misc=M30
choice: y | In `def refund`: its guard tests the wrong thing. | correct
choice: z | In the theorem: a refund may take a wallet past the cap, so the promise is too strict. | misc=fix-statement-to-fit
feedback: x | The underline marks where Lean noticed, not where the mistake is ({{lesson 04-06}}). Try the numbers in the prompt: no tactic can close a case that is false for them.
feedback: y | Right. Run the numbers: the guard asks whether 50 is at most 100. It is, so the whole refund goes in and the wallet ends past the cap. The guard should test the new balance.
feedback: z | The cap is the reason the wallet exists. Changing the promise to fit the code would prove that the bug is there. Decide first what you meant; the code has to follow.
```

## LAB

:::reveal a
Here is the whole message:

{{output 11-stuck/demos/EvenProductStuck}}

Read the `where` line. `↑` is read "cast": `omega` works over the integers, and `↑` marks a natural number seen as an integer. The message shows how `omega` read `2 ∣ n * (n + 1)`: through the quotient `↑(n * (n + 1)) / 2`, which it made a new unknown, `a`. The only fact it keeps about `a` is that `a` is not negative. Nothing ties `a` to `n`, so the report does not show the claim false; it shows only what `omega` could not use. The claim holds on every input tried so far: `even_product_below` in `demos/BoundedChecks.lean`, which checks every `n` below 40 with `decide`, has the verdict {{fact 11-stuck/demos/BoundedChecks verdict}}. REASON proves it for every `n`.
:::

:::misconception M72 src=chapters/11-stuck/examples/EvenProduct.lean
A stuck proof does not mean the theorem is false. It may be a bug in the code, a false statement, what the proof carries being too weak, or a missing lemma, and two of those four are true theorems. The even product is true: `examples/EvenProduct.lean` proves it.
:::

:::reveal b
In `def refund`. The guard asks whether the refund, 50, is at most the cap, 100. It is, so `refund 80 50 100` evaluates to {{fact 11-stuck/demos/StuckInputs#refundBig eval}}, past the cap. The wallet started at 80, under the cap, so the input meets the hypothesis of the promise and breaks its conclusion. The cap is meant for the balance, so the guard should test the new balance. Lean underlined the `omega` on line {{fact 11-stuck/demos/RefundStuck first_error_line}} of `demos/RefundStuck.lean`; the cause sits lines above it, in the definition.
:::

:::misconception M30 src=chapters/11-stuck/demos/RefundStuck.lean
The underline marks where Lean noticed a problem, not where the problem is. Here it sits on an `omega` that could not do the impossible, and the mistake is in the code the theorem is about.
:::

:::lab proof-theater model=11-stuck/demos/FourStuck caption="What you're looking at: four proofs that each stop at an omega that fails. Step to each failed step and read the goal above it."
The file holds four proofs: the refund, a ring buffer, a ticket machine and the even product. Step through each one to its failed `omega`. Before you read on, write one guess for each: is the claim false, or is the proof missing something?

After a failed step the theater may show the later frames of the same theorem without any goals. That does not mean the theorem was proved: every one of these four theorems is unproved.
:::

## REASON

A stuck proof is often the first sign that the code or the claim is wrong. Before you change anything, decide why it is stuck: the reason decides what you change.

:::figure I58 caption="What you're looking at: the questions that sort a stuck proof into four kinds, asked in this order; the first is always whether the theorem is false, and you come back to it when you stay stuck." misread="stuck means false"

An everyday picture: a cake that will not rise. (a) The oven runs cold: fix the oven. (b) The recipe promises too much: fix the recipe. (c) Your note to the next step leaves out what it needs: write a fuller note. (d) You lack a known technique: look it up.

If you picked "`omega` found a counterexample", you read a failed tactic as a verdict on the theorem. It is a verdict on one step. The lab's four proofs stopped the same way and need four different repairs.

### Four stuck goals

#### (a) A bug in the code: the refund

:::state 11-stuck/demos/FourStuck@a3 before

`⊢` is read "the goal is"; `case pos` is the case of `by_cases hc : amount ≤ cap` ({{lesson 05-06}}) where the guard holds. `rw [refund, ite_eq_left hc]` unfolded `refund` and replaced the `if` by its first branch: `ite` is Lean's name for `if … then … else`, and `ite_eq_left hc` reads "given `hc`, the `if` equals its first branch": {{name ite_eq_left}}, with {{name ite_eq_right}} giving the second when the guard fails.

:::deeper
The two library facts, with the types Lean prints for them (`demos/CheckCards.lean`):

```lean
/-- info: ite_eq_left.{u} {c : Prop} {h : Decidable c} (hc : c) {α : Sort u} {t e : α} : (if c then t else e) = t -/
#guard_msgs in
#check ite_eq_left
```

```lean
/-- info: ite_eq_right.{u} {c : Prop} {h : Decidable c} (hnc : ¬c) {α : Sort u} {t e : α} : (if c then t else e) = e -/
#guard_msgs in
#check ite_eq_right
```

Read them aloud: given a proof `hc` that the condition `c` holds, `if c then t else e` equals `t`; given a proof that it fails (`¬` is read "not"), it equals `e`. The parts `.{u}`, `Decidable` and `Sort u` say that the facts work for any type of branches and any condition Lean can decide; you can ignore them here.
:::

The question: is the stuck goal false for some values? Here is what `omega` reported:

:::read-the-error 11-stuck/demos/RefundStuck
- Lean underlines the `omega` in the first case, line {{fact 11-stuck/demos/RefundStuck first_error_line}}, where the guard holds. The second case closes.
- "A possible counterexample may satisfy the constraints" lists conditions `omega` could not rule out. The `where` lines name the letters: `a` the cap, `b` the balance, `c` the amount.
- The cause is not on that line: if real values meet every constraint, the stuck goal is false there.
- The fix starts from such values (the table) and the second question.
:::

Read the constraints as a recipe, at cap 100, balance 80, amount 50:

| Constraint | Read aloud | At 100, 80, 50 |
|---|---|---|
| `a ≥ 0`, `b ≥ 0`, `c ≥ 0` | only that each value is a natural number | yes |
| `a - b ≥ 0` | the cap is at least the balance (`h`) | 100 − 80 ≥ 0, yes |
| `a - c ≥ 0` | the cap is at least the amount (`hc`) | 100 − 50 ≥ 0, yes |
| `a - b - c ≤ -1` | the cap is below balance plus amount | 100 − 130 ≤ −1, yes |

:::lean src=chapters/11-stuck/demos/RefundStuck.lean
`omega` works over `Int`, so its messages print each natural number with `↑` (read "cast").
:::

So evaluate there: `refund 80 50 100` is {{fact 11-stuck/demos/StuckInputs#refundBig eval}}. These values meet the hypothesis and break the conclusion: **a counterexample to the theorem**. Second question: does the code do what you meant there? No, so fix the code and keep the statement; the guard should test the new balance:

```lean
def refundFixed (balance amount cap : Nat) : Nat :=
  if balance + amount ≤ cap then balance + amount else cap
```

`examples/RefundFixed.lean` proves the promise with the same steps. Where the new guard holds, the guard is the goal itself:

:::state 11-stuck/examples/RefundFixed@s3 before

#### (b) A false statement: the ring buffer

A ring buffer moves its cursor one slot on, wrapping round to slot 0: `nextSlot cursor capacity` is `(cursor + 1) % capacity` (`%` is read "mod"). The promise `nextSlot_lt`: the next slot is below `capacity`.

:::state 11-stuck/demos/FourStuck@b2 before

Is there a counterexample? Try the edge, capacity 0. On `Nat`, `n % 0` is `n` ({{lesson 01-02}}, or {{lesson 01-00}} on the fast lane), so `nextSlot 0 0` is {{fact 11-stuck/demos/StuckInputs#slotEmpty eval}}, not below 0. Does the code do what you meant there? Yes: a ring with no slots is no ring, and the statement forgot to say so. Add the hypothesis `(h : 0 < capacity)` and keep the code; changing the claim is (b), not (c).

#### (c) What the proof carries is too weak: the ticket machine

`ticket n` is the `n`-th ticket a machine prints:

```lean src=chapters/11-stuck/demos/FourStuck.lean
/-- The `n`-th ticket a machine prints: it starts at 0 and adds 2 each time. -/
def ticket : Nat → Nat
  | 0 => 0
  | n + 1 => ticket n + 2
```

The claim is that it never prints 7 (`≠` is read "is not equal to" and typed `\ne`). The proof is an induction ({{lesson 08-01}}), and its step is stuck:

:::state 11-stuck/demos/FourStuck@c4 before

Is the theorem false? Not on any input tried (`ticket_ne_seven_below` in `demos/BoundedChecks.lean`). So ask the third question. An induction carries one fact from each step to the next, the induction hypothesis `ih`. The goal needs `ticket k ≠ 5`, but `ih` says only `ticket k ≠ 7`, which a previous ticket of 5 satisfies. That is **a bad state**: values that what the proof carries allows, that break the stuck goal, and that no real run reaches. No run prints 5.

:::deeper
Here `omega`'s message is all advice (`demos/TicketStuck.lean`):

{{output 11-stuck/demos/TicketStuck}}

The advice is generic: unfolding `ticket k` adds nothing, because the missing fact is about every earlier ticket.
:::

The verdict: carry more. Prove what the machine prints at every step; `show` restates the goal by one step of the definition ({{lesson 04-04}}):

```lean
theorem ticket_eq (n : Nat) : ticket n = 2 * n := by
  induction n with -- @at s1
  | zero => rfl -- @at s2
  | succ k ih =>
    show ticket k + 2 = 2 * (k + 1) -- @at s3
    omega -- @at s4
```

Now `omega` closes the step:

:::state 11-stuck/examples/TicketStrong@s3 after

`ticket_ne_seven` then follows in two lines (`examples/TicketStrong.lean`).

#### (d) A missing lemma: the even product

:::state 11-stuck/demos/FourStuck@d1 before

Is there a counterexample? No: `even_product_below` passed. Nothing is carried from step to step, so there is no bad state. On paper, one of `n` and `n + 1` is even, and a product with an even factor is even; `omega` cannot take the product step. So supply the missing facts. "One of two consecutive numbers is even" is linear, so `omega` proves it as a lemma; then one divisibility fact per case:

```lean
theorem two_dvd_or_succ (n : Nat) : 2 ∣ n ∨ 2 ∣ n + 1 := by
  omega -- @at h1
```

```lean
theorem even_product (n : Nat) : 2 ∣ n * (n + 1) := by
  rcases two_dvd_or_succ n with h | h -- @at s1
  · exact Nat.dvd_trans h (Nat.dvd_mul_right n (n + 1)) -- @at s2
  · exact Nat.dvd_trans h (Nat.dvd_mul_left (n + 1) n) -- @at s3
```

After `rcases`, each case holds the fact it needs:

:::state 11-stuck/examples/EvenProduct@s1 after

:::deeper
How the two cases close. Two library facts say that a number divides any product it is a factor of (`demos/CheckCards.lean`):

```lean
/-- info: Nat.dvd_mul_right (a b : Nat) : a ∣ a * b -/
#guard_msgs in
#check Nat.dvd_mul_right
```

```lean
/-- info: Nat.dvd_mul_left (a b : Nat) : a ∣ b * a -/
#guard_msgs in
#check Nat.dvd_mul_left
```

In these names, `_right` and `_left` say where the new (other) factor of the product sits:

| Name | Conclusion | The new factor sits |
|---|---|---|
| `Nat.dvd_mul_right a b` | `a ∣ a * b` | on the right (`b`) |
| `Nat.dvd_mul_left a b` | `a ∣ b * a` | on the left (`b`) |
| `Nat.dvd_mul_right_of_dvd h c` ({{lesson 11-03}}) | `a ∣ b * c`, from `h : a ∣ b` | on the right (`c`) |

{{name Nat.dvd_trans}} ({{lesson 03-04}}) chains two divisibilities: `2 ∣ n` and `n ∣ n * (n + 1)` give `2 ∣ n * (n + 1)`.
:::

### The questions, in order

Look for a counterexample before you look for a tactic (figure I58). (a) and (b) are false theorems; no tactic proves them. In (c) and (d) no counterexample turned up, so you work on the proof, a working hypothesis until the proof closes. Still stuck? Search again ({{lesson 11-02}}).

**Telling (c) from (d).** Ask where the thing that allows too much lives. In (c) it is your own carried statement (an induction hypothesis or invariant), and the fix changes what you prove. In (d) it is a term the tactic does not know, such as `n * (n + 1)`, and the fix supplies a fact about it. Both can occur in one step.

:::fold Write something before opening: why ask Q1 before anything else?
Because an hour spent proving a false statement is lost, and a counterexample is quick to look for when one exists. It also answers more than Q1: on the input you found, you can run the code and ask Q2 at once. Without a counterexample you cannot tell (a) from (b), and you may spend that hour on (c) or (d) for a claim that was never true.
:::

:::familiar math
If you write proofs, each kind has a paper version: (a) a misdefinition, caught when a small case comes out wrong; (b) a statement missing a hypothesis such as "non-zero"; (c) "load the induction"; (d) "by a standard lemma", whose name you must now find.
:::

### Same message, two verdicts

The refund and the even product printed the same words; one theorem is false and the other true. The `where` lines differ.

:::two-handed code name="the refund cap"
Every letter is a variable of the theorem (`a := ↑cap`, …), so the constraints describe inputs you can try, and the table in (a) found a real counterexample.
:::

:::two-handed math name="the even product"
`a` stands for `↑(n * (n + 1)) / 2`, a quotient built from the product, and the only constraint is `a ≥ 0`. Nothing ties `a` to `n`, so the report says nothing about the claim, which (d) proved.
:::

So read the `where` lines first. If every atom is your own variable, the constraints are a lead to a counterexample ({{lesson 00-02}}). If an atom is a product, a `/` or `%` (by a variable or by a number), or a call to your own function, it hides facts, and the report says nothing about truth: check small inputs with `#eval` or `decide`, or unfold. The ring buffer of (b) is false and has such an atom (`demos/SlotStuck.lean`):

{{output 11-stuck/demos/SlotStuck}}

:::paper
The even product. Let n be a natural number. One of n and n + 1 is even. If n is even, then n divides n(n + 1), so 2 does too; if n + 1 is even, the same holds with n + 1. Either way, n(n + 1) is even.
:::

:::not-proved
`refundFixed_le_cap` says a wallet at or under the cap stays there after a refund. Its warning, "Variable name `h` is not explicitly referenced", is a syntactic check, not a proof that `h` is unneeded (exercise `11-02-ex2`, claim 1, is). A wallet of 150 becomes {{fact 11-stuck/demos/StuckInputs#refundDown eval}} after a refund of 10: the statement never asks whether a refund may lower a balance (chapter 12). Axioms: {{fact 11-stuck/examples/RefundFixed axioms}}.
:::

:::from-code
The statement is a test oracle: it says what every output must satisfy. A counterexample is a failing test case: keep it in your tests before you fix the code.
:::

:::from-math
Kind (c) is Pólya's inventor's paradox (*How to Solve It*, 1945): the more ambitious claim can be easier to prove, because in an induction it is also the hypothesis you get back. {{lesson 11-05}} on the core paths develops it.
:::

:::preview
The chapter's opening proof, with `split` ({{lesson 09-01}}, which the Essentials path skips), stops at the same goal: `omega` fails in the branch where the guard holds.

```lean
theorem refund_le_cap (balance amount cap : Nat) (h : balance ≤ cap) :
    refund balance amount cap ≤ cap := by
  unfold refund
  split <;> omega
```
:::

## IN YOUR EDITOR

Open `chapters/11-stuck/demos/FourStuck.lean` and put the cursor at the end of line {{fact 11-stuck/demos/FourStuck#a2 line}}, the line `rw [refund, ite_eq_left hc]`. The Infoview shows the stuck goal of the refund:

:::state 11-stuck/demos/FourStuck@a2 after

Move down to the `omega` line to see Lean's message there.

**A scratch file of your own.** This chapter's exercises ask you to try inputs with `#eval` before you prove anything, and a line you add to an exercise file outside its GAPs fails the check. So try them in a copy. Once, run `./prove my-proofs init`: it makes the folder `my-proofs/`, which stays on your machine. Copy the exercise file there, add your `#eval` lines above its last line, `end …` (inside the file's namespace, so that its definitions, such as `refundFixed`, are found by their short names), and run `./prove check my-proofs/<File>.lean`. Each `#eval` prints its value as an `information:` line. In the browser, open the exercise's live link and add the lines in the same place.

Then check this lesson's exercises from the repository root:

```sh
./prove check 11-01
```

To check the corrected refund on its own, run `./prove check chapters/11-stuck/examples/RefundFixed.lean`. You should see:

:::expected 11-stuck/examples/RefundFixed

## PRACTICE

Each item hands you code that someone else wrote, and a promise it does not keep. Ask the questions of figure I58 before you change anything.

**Warm-up** (`11-01-ex1`, about 8 minutes): a retry backoff that doubles its wait but must never pass a ceiling. Find the input that breaks the promise and fix what is wrong. In the browser: {{live 11-stuck/exercises/01-ex1-fix-the-backoff/BackoffGuard}}

**Core, code** (`11-01-ex2`, about 8 minutes): a wallet that refuses a purchase it can afford. In the browser: {{live 11-stuck/exercises/01-ex2-spend-the-whole-balance/SpendBoundary}}

**Core, math** (`11-01-ex2m`, about 8 minutes): triangular numbers with an off-by-one. In the browser: {{live 11-stuck/exercises/01-ex2m-the-triangle-off-by-one/TriangleOffByOne}}

Do either Core variant; both count.

**Read the proof state** (`11-01-st`, off the clock): four new stuck proofs. Name the kind of each, from the proof states alone.

:::exercises

## EXPLAIN IT

Open `chapters/11-stuck/NOTES.md` (run `./prove notes 11` first if it does not exist yet) and answer the three prompts under 11-01, about the Core exercise you did (`11-01-ex2` or `11-01-ex2m`).

Compare your answers with "11-01 check your explanation" in `chapters/11-stuck/HINTS.md`.

## CARDS

```card
id: 11-01-a
q: Name the four kinds of stuck. Which two mean the theorem is false, and what do the other two mean?
a: (a) a bug in the code and (b) a false statement: the theorem is false. (c) what the proof carries is too weak and (d) a missing lemma: no counterexample turned up, so the theorem is probably true and the proof is what changes. That is a working hypothesis until the proof closes.
```

```card
id: 11-01-b
q: `omega` fails on `theorem even_product (n : Nat) : 2 ∣ n * (n + 1)`, and its where-line names a product. An assistant summarises: "omega found that n * (n + 1) can be odd, so the theorem is false." Is the summary accurate?
a: No. A where-line that names a product stands for an unknown `omega` cannot link to `n`; the report says nothing about truth. The claim is true, and `examples/EvenProduct.lean` proves it.
```
