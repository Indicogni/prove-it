---
id: 11-02
title: Find the counterexample first
minutes: 34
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
lab: proof-theater
lab_model: 11-stuck/examples/RefundRefuted
figures: [I1101]
recall: [11-01-a, 11-01-b, 10-02-b]
skills: [evidence, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: two from {{lesson 11-01}}, on the four kinds of stuck and the order of the questions, and one from {{lesson 10-02}}, on what a `Decidable` instance carries. The first matters most. When a proof is stuck, the first question is "Is the theorem false?", and this lesson is about answering it fast.

## COMMIT

The ring buffer of {{lesson 11-01}} moves its cursor with `nextSlot cursor capacity`, defined as `(cursor + 1) % capacity`. `%` is read "mod": the remainder after division. {{lesson 11-01}} tried a ring with no slots at cursor 0. Try another cursor; {{lesson 01-02}} (or {{lesson 01-00}} on the fast lane) has what you need.

```commit
id: a
kind: number
prompt: What does `#eval nextSlot 6 0` print, where `nextSlot cursor capacity` is `(cursor + 1) % capacity`?
answer: {{fact 11-stuck/demos/StuckInputs#slotSixEmpty eval}}
band: exact | Right: `% 0` returns the number, so the slot after 6 in a ring of 0 slots is `6 + 1`, which is not below 0.
band: close | Close, but this is an exact computation: `6 + 1` first, then `% 0`.
band: low | If you said 0, you used the rule for `/`, where dividing by zero gives 0; `%` follows another rule. If you said 1, you reused 11-01's answer: that was for cursor 0. | misc=mod-zero-zero
band: high | Too high. `%` never makes a number larger than it was: compute `6 + 1`, then apply `% 0`. | misc=mod-zero-zero
band: other | If you expected an error, Lean's `%` on `Nat` is total: it returns a number for every input. | misc=mod-zero-zero
```

```commit
id: b
kind: choice
prompt: The refund of {{lesson 11-01}} again. `decide` reports that `∀ balance < 4, ∀ amount < 4, ∀ cap < 4, balance ≤ cap → refund balance amount cap ≤ cap` is false. What do you know now?
choice: x | Which input fails: the message names it. | misc=decide-names-input
choice: y | That some input in the box fails. | correct
choice: z | That most inputs below 4 fail, or `decide` would pass. | misc=refute-needs-many
choice: w | Nothing yet: `decide` gave up early. | misc=lean-is-wrong
feedback: x | `decide` evaluates the whole bounded claim to one answer, true or false, and its message repeats the claim. It keeps no record of which case came out false. You find that input yourself.
feedback: z | One input that keeps the hypothesis and breaks the conclusion is enough to make the claim false. `decide` says nothing about how many such inputs there are; there may be one.
feedback: w | "proved that the proposition … is false" is a result, not a failure to find a proof ({{lesson 10-02}}). `decide` computed the answer, and the answer is no. No tactic can prove this claim now.
```

## LAB

:::lab proof-theater model=11-stuck/examples/RefundRefuted caption="What you're looking at: a proof that the refund promise is false: assume it, apply it to one wallet, and let decide show both sides."
The theorem says: not every wallet that starts within its cap stays within it. Before you step past `have hBad := h 80 50 100 (by decide)`, write down what you expect in the context: the name of the new hypothesis and its type. Then step, and compare. Last, watch `exact absurd hBad (by decide)` close the goal `False`.
:::

:::reveal a
{{fact 11-stuck/demos/StuckInputs#slotSixEmpty eval}}. The rule ({{lesson 01-02}}, or {{lesson 01-00}} on the fast lane): on `Nat`, the remainder of dividing by zero is the number itself, so `7 % 0` evaluates to {{fact 01-values-types-functions/examples/Types#modZero eval}}, while `7 / 0` evaluates to {{fact 01-values-types-functions/examples/Types#divZero eval}}. `#eval nextSlot 6 0` evaluates `(6 + 1) % 0`, which is `6 + 1`. So the claim "the next slot is always below the capacity" fails at every cursor when the capacity is 0: a ring with no slots has no valid slot. REASON turns one such input into a proof that the claim is false (`examples/SlotRefuted`).
:::

:::reveal b
That some input below 4 breaks the claim, but not which one, and nothing about how many. Here is the whole message (`demos/RefundBoxed.lean`):

{{output 11-stuck/demos/RefundBoxed}}

It repeats the proposition and says it is false. No value of `balance`, `amount` or `cap` appears in it. REASON finds the input.
:::

## REASON

### `decide` checks a box; it does not hand you an input

If you picked "Lean's message names it", you expected `decide` to work like a test runner that prints the failing case. It does not. As {{lesson 10-02}} showed, `decide` turns the whole claim into one `Bool` and computes it: for a claim with a bound on every variable, a finite list of checks with one answer. When the answer is `false`, the message says so about the whole claim. Finding the input is a second job, and this lesson does it on purpose.

{{lesson 11-01}} put "Is the theorem false?" first among the questions of figure I58, and the input that breaks the theorem is also the evidence for the next question: on that input, does the code do what you meant? If not, the bug is in the code, kind (a). If it does, the statement asks for too much, kind (b).

A **counterexample to the theorem** is an input that meets every hypothesis and breaks the conclusion. One is enough: a claim about every input is false as soon as one input breaks it.

### Three tools, three coverages

Three tools look at three different sets of inputs.

:::figure I1101 caption="What you're looking at: one plane of inputs four times, with the same failing input in each; samples and a passing box miss it, two boxes trap it, and naming it settles the claim." misread="a bounded check that passes proves the claim for every input"

**`#eval` on inputs you choose** covers exactly those inputs. From `demos/StuckInputs.lean`:

```lean
/-- info: 130 -/
#guard_msgs in
#eval refund 80 50 100
```

A wallet at 80 with a cap of 100 receives 50 and ends at {{fact 11-stuck/demos/StuckInputs#refundBig eval}}, above the cap. That one line is a counterexample. Had you tried only `refund 80 150 100`, the answer would be {{fact 11-stuck/demos/StuckInputs#refundCapped eval}}, within the cap, and you would have learned nothing about 80 and 50.

**`decide` on a claim with a bound on every variable** covers every input in the box below the bounds, and nothing outside it. A pass says the claim holds in the box:

```lean
/-- The product of two consecutive numbers is even, for every `n` below 40. -/
theorem even_product_below : ∀ n < 40, 2 ∣ n * (n + 1) := by
  decide
```

`∣` is read "divides" and typed `\mid`. This theorem says nothing about `n = 40`. A failure says that some input in the box breaks the claim, as commit b showed, and not which one.

**A proof of `¬ claim`** (`¬` is read "not", typed `\not`) covers the claim for good. You met the pattern in {{lesson 06-06}}: assume the claim, apply it to one input, and show that the result is false. Here is the refund promise, refuted:

```lean
/-- The promise is false: not every wallet within the cap stays within it. -/
theorem not_refund_le_cap :
    ¬ ∀ balance amount cap : Nat, balance ≤ cap → refund balance amount cap ≤ cap := by
  intro h -- @at s1
  have hBad := h 80 50 100 (by decide) -- @at s2
  exact absurd hBad (by decide) -- @at s3
```

`intro h` assumes the claim; the goal becomes `False`. `h 80 50 100` applies it to one wallet, and `(by decide)` proves its hypothesis, `80 ≤ 100` (`≤` is read "at most"). What is left is a closed statement about three fixed numbers:

:::state 11-stuck/examples/RefundRefuted@s2 after

`refund 80 50 100` computes to {{fact 11-stuck/demos/StuckInputs#refundBig eval}}, so `hBad` claims something false. {{name absurd}} turns a fact and its negation into a proof of anything ({{lesson 05-03}}); its card, from `chapters/05-connectives/demos/PrintConnectives.lean`:

```lean
/-- info: absurd.{v} {a : Prop} {b : Sort v} (h₁ : a) (h₂ : ¬a) : b -/
#guard_msgs in
#check absurd
```

How does the second `by decide` know what to prove? Lean reads it off `absurd`'s type: the first argument, `hBad`, fixes `a` as `refund 80 50 100 ≤ 100`, so the second must have type `¬a`, the negation. `decide` computes that closed statement to `true`, and `b` is the goal, `False`.

A sample that passes is not a proof, and neither is a box that passes: "tests are almost a proof" is the belief M2. Only a proof covers every input, in either direction.

### Where to look

A search is only as good as the inputs it tries. Three places to start:

**Read the stuck goal's report.** In {{lesson 11-01}}, `omega` failed on the refund and printed its constraints:

{{output 11-stuck/demos/RefundStuck}}

An atom of `omega` ({{lesson 07-05}}; {{lesson 10-02}} maps what `omega` can read) is a piece it treats as an unknown number. When every atom is a plain variable, as here, the constraints are a recipe ({{lesson 11-01}} read them): `a` is the cap, `b` the balance, `c` the amount, and `a - b - c ≤ -1` says the new balance is above the cap. To find the smallest counterexample, start at cap 0. It does not work: then balance and amount are both 0, and their sum, 0, is not above the cap. Take the smallest cap that works, 1. Then balance and amount are each at most 1, and their sum is at least 2, so both are 1: `refund 1 1 1` is {{fact 11-stuck/demos/StuckInputs#refundSmall eval}}, above a cap of 1. (When an atom is a product, as in `↑(n * (n + 1))`, the recipe stops working: `omega` knows nothing about the atom, so values that satisfy its constraints may not come from any real `n`.)

**Try edge values first:** 0, 1, equal values, and the boundary of each hypothesis. {{lesson 11-01}} found the ring buffer's counterexample at cursor 0 and capacity 0, and commit a showed that every cursor fails at capacity 0: inputs few tests would try. The refutation:

```lean
/-- "The next slot is always a valid slot number" is false. -/
theorem not_nextSlot_lt :
    ¬ ∀ cursor capacity : Nat, nextSlot cursor capacity < capacity := by
  intro h -- @at s1
  exact absurd (h 0 0) (by decide) -- @at s2
```

**Narrow a failing box.** When `decide` fails on a box, lower the bounds until it passes; a counterexample sits in between. With every value below 2, the refund box still fails (`demos/RefundNarrowed.lean` pins the message):

```lean
/--
error: Tactic `decide` proved that the proposition
  ∀ (balance : Nat),
    balance < 2 →
      ∀ (amount : Nat), amount < 2 → ∀ (cap : Nat), cap < 2 → balance ≤ cap → refund balance amount cap ≤ cap
is false
-/
#guard_msgs in
/-- The promise, for every input below 2. -/
theorem refund_le_cap_below_two :
    ∀ balance < 2, ∀ amount < 2, ∀ cap < 2, balance ≤ cap → refund balance amount cap ≤ cap := by
  decide
```

With every value below 1 it passes:

```lean
/-- The promise, for every input below 1: only balance 0, amount 0, cap 0. -/
theorem refund_le_cap_below_one :
    ∀ balance < 1, ∀ amount < 1, ∀ cap < 1, balance ≤ cap → refund balance amount cap ≤ cap := by
  decide
```

So some counterexample has every value at most 1, and not all of them 0: each of the three values is 0 or 1, which gives 2 × 2 × 2 = 8 inputs, minus the one that is all zeros, so seven candidates, few enough to `#eval`.

:::fold Write something before opening: decide passed for every n below 40. What would make you trust the claim for n = 1000?
Nothing about 40 or 1000 follows from the box. Only a proof covers them: `even_product` in `examples/EvenProduct.lean` proves the claim for every `n` ({{lesson 11-01}}). A box can stand in for a proof only when you can argue that it is the whole domain, for example when the claim depends on `n` only through `n % 2`, so that 0 and 1 cover every case. That argument is itself a proof, and it is the one you should write.
:::

### Two refutations, two different repairs

:::two-handed math name="the product that fools a divisor"
"If `a` divides `b * c`, then `a` divides `b` or `a` divides `c`." It sounds like school arithmetic. `decide` on the box below 5 says no:

{{output 11-stuck/demos/EuclidBoxed}}

Edge values find the input: let `b` and `c` be equal, and `a` their product. With `a = 4`, `b = 2`, `c = 2`, `4` divides `2 * 2` and divides neither factor:

```lean
/-- Not every divisor of a product divides one of its factors. -/
theorem not_dvd_mul_split :
    ¬ ∀ a b c : Nat, a ∣ b * c → a ∣ b ∨ a ∣ c := by
  intro h -- @at s1
  have hBad := h 4 2 2 (by decide) -- @at s2
  exact absurd hBad (by decide) -- @at s3
```

Multiplication does what you mean here; the statement asked for too much. That is kind (b), and the repair is a hypothesis: when `a` is prime, the claim is Euclid's lemma, which chapter 33 proves.
:::

:::two-handed code name="the refund refuted"
`not_refund_le_cap` refutes the refund promise at a wallet of 80, a cap of 100 and a refund of 50. Now ask the next question: on that input, does the code do what you meant? A wallet with a cap of 100 should never hold {{fact 11-stuck/demos/StuckInputs#refundBig eval}}. The guard `amount ≤ cap` tests the refund alone, not the new balance. That is kind (a): fix the code and keep the statement, as `refundFixed` does in {{lesson 11-01}}.
:::

The two refutations have the same three lines. What differs is the answer to the question that follows them, and only you can give it.

:::read-the-error 11-stuck/demos/RefundBoxed
- Lean underlines `decide` itself, on line {{fact 11-stuck/demos/RefundBoxed first_error_line}}: the tactic ran to the end and computed an answer.
- "proved that the proposition … is false" means `decide` evaluated the bounded claim, every case in the box, to `false`. It is a refutation of the box, not a search that ran out.
- The proposition is printed with each bound as an arrow (`balance < 4 → …`). No input appears anywhere in the message.
- The next step: narrow the box or try edge values to find the input, then write the refutation with that input.
:::

:::paper
Claim: for all natural numbers balance, amount and cap with balance ≤ cap, refund(balance, amount, cap) ≤ cap. This is false. Take balance 80, amount 50, cap 100. Then 80 ≤ 100, so the hypothesis holds. The guard 50 ≤ 100 holds, so refund returns 80 + 50 = 130, and 130 > 100. So the conclusion fails at an input that meets the hypothesis, and the claim is false.
:::

:::not-proved
`not_refund_le_cap` proves that the statement, as written, is false for this definition of `refund`. It does not say which repair is right: the same counterexample is evidence for a bug in the code and for a statement that asks too much, and choosing between them is your call (Q2 of figure I58). It says nothing about the deployed wallet service. Axioms: {{fact 11-stuck/examples/RefundRefuted axioms}}; the divisor refutation uses {{fact 11-stuck/examples/EuclidRefuted axioms}}, through `decide` on divisibility.
:::

:::from-code
Property-based testing tools (QuickCheck, Hypothesis, fast-check) generate random inputs and then shrink a failure to a small one; that is `#eval` at scale. A bounded `decide` is closer to exhaustive testing: every input in the box, none outside. Both are tests, and a pass from either is evidence, not a proof (M2). A failure from either is a real bug report, and a proof of `¬ claim` turns it into a fact the kernel checked.
:::

:::from-math
What Lean adds to "find a counterexample": the counterexample becomes a proof. `not_dvd_mul_split` is a checked proof of `¬ ∀`, not a remark in the margin, and a later lemma can cite it. `decide` makes "check the small cases" mechanical, and also bounded: Euler's polynomial `n * n + n + 41` ({{lesson 00-01}}) is prime at the forty inputs that lesson tried, and the next input gives {{fact 00-the-claim-that-held/examples/Euler#at40 eval}}, which is not prime, so a box over those inputs would have passed. Counterexamples also point to the missing hypothesis: 4, 2, 2 shows where primality enters Euclid's lemma.
:::

## IN YOUR EDITOR

Open `chapters/11-stuck/examples/RefundRefuted.lean` and put the cursor at the end of line {{fact 11-stuck/examples/RefundRefuted#s2 line}}, the `have hBad := h 80 50 100 (by decide)` line. The Infoview shows the closed statement `decide` will refute:

:::state 11-stuck/examples/RefundRefuted@s2 after

What if you pick a wallet that keeps the promise? `demos/RefundWrongWallet.lean` has the same proof with `80 10 100`, and Lean stops at the last line:

{{output 11-stuck/demos/RefundWrongWallet}}

The refund is within the cap there, so `hBad` is true, and `decide` refutes its negation instead. Choose the input before you write the proof. Then check this lesson's exercises from the repository root:

```sh
./prove check 11-02
```

To check the worked file on its own, run `./prove check chapters/11-stuck/examples/RefundRefuted.lean`. You should see:

:::expected 11-stuck/examples/RefundRefuted

## PRACTICE

**Warm-up** (`11-02-ex1`, about 5 minutes): two claims from school algebra that fail on `Nat`, where subtraction stops at 0 and division rounds down. Refute each with one input. In the browser: {{live 11-stuck/exercises/02-ex1-one-input-is-enough/OneInput}}

**Core, code** (`11-02-ex2`, about 8 minutes): three claims about `refundFixed`, each with its negation. Look for a counterexample first, then prove the true statement of each pair. In the browser: {{live 11-stuck/exercises/02-ex2-prove-or-refute-the-refund/RefundClaims}}

**Core, math** (`11-02-ex2m`, about 8 minutes): the same task with three claims about divisibility. In the browser: {{live 11-stuck/exercises/02-ex2m-prove-or-refute-divisibility/DivisorClaims}}

Do either Core variant; both count.

**Read the proof state** (`11-02-st`, off the clock): a teammate checked `n * n < 3 * n + 10` in three boxes. Read their results and find where the box was too small.

:::exercises

## EXPLAIN IT

Open `chapters/11-stuck/NOTES.md` (run `./prove notes 11` first if it does not exist yet) and answer the three prompts under 11-02, about the Core exercise you did (`11-02-ex2` or `11-02-ex2m`). For a pair you refuted, "what I proved" is that the claim is false, and the counterexample is the reason.

Compare your answers with "11-02 check your explanation" in `chapters/11-stuck/HINTS.md`.

## CARDS

```card
id: 11-02-a
q: `decide` refutes a bounded claim. What do you know, and what don't you?
a: Some input below the bounds breaks it; not which one, and nothing about inputs above the bounds.
```

```card
id: 11-02-b
q: How many inputs does a proof of `¬ ∀ x, P x` need?
a: One, an input where P fails. Write `intro h`, apply `h` to it, and refute the result.
```
