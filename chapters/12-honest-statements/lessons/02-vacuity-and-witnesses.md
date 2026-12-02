---
id: 12-02
title: Vacuity and witnesses
minutes: 36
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
lab_model: 12-honest-statements/examples/LimiterClash
figures: [I1203]
recall: [05-05-a, 05-05-b, 12-01-b]
skills: [intent, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards: two from {{lesson 05-05}}, on theorems whose hypotheses cannot all hold and on how a witness checks them, and one from {{lesson 12-01}}. This lesson builds on the first two.

## COMMIT

This lesson introduces no new tactic. It is about one question you ask of every theorem: can its hypotheses all hold at once?

:::familiar code
A rate limiter protects a service from too many requests. It has two settings: `rate`, how many requests a second it lets through on average, and `burst`, how many it accepts at once when a crowd arrives.
:::

A teammate wrote three rules for the settings: the rate is at least 50 (`hMin`), the burst is at least twice the rate (`hBurst`), and the burst is at most 80 (`hCap`). The symbol `≤` is read "is at most" (type `\le`). From the rules they proved two theorems with the same one-line proof, {{tactic omega}}, the arithmetic tactic from chapter 07:

```lean
theorem burst_is_huge (rate burst : Nat) (hMin : 50 ≤ rate) (hBurst : 2 * rate ≤ burst)
    (hCap : burst ≤ 80) : burst = 1000 := by
  omega

theorem burst_is_zero (rate burst : Nat) (hMin : 50 ≤ rate) (hBurst : 2 * rate ≤ burst)
    (hCap : burst ≤ 80) : burst = 0 := by
  omega
```

```commit
id: a
kind: choice
prompt: Lean checks both theorems. What happens?
choice: x | Both build, with no error and no warning. | correct
choice: y | Both build, each with a warning that the hypotheses contradict each other. | misc=linter-checks-clash
choice: z | The second fails: a burst cannot be both 1000 and 0. | misc=M20
choice: w | `omega` fails: it cannot prove an equation from inequalities. | misc=omega-needs-a-reason
feedback: x | Right. Both theorems are true, both proofs are correct, and Lean says nothing. The lesson is about why two "facts" that contradict each other can both be proved.
feedback: y | Lean has no such warning. It checks that each proof proves its statement; it never checks that the hypotheses can hold together. You saw the same silence in 05-05, with propositions instead of numbers.
feedback: z | Each theorem is checked on its own, and each is true: no rate and burst meet the three rules, so "every rate and burst that meet them" is nobody, and anything holds of nobody. Lean has no reason to refuse either one.
feedback: w | `omega` does not look for a reason why the burst is 1000. It assumes the goal is false and looks for a clash among everything it knows. Here the rules clash on their own, so it finds one whatever the goal says.
```

The second file holds a payout rule for small claims: the amount is below 5 (`hLow`), above 10 (`hHigh`), and the payment is twice the amount (`hPaid`). The symbol `<` is read "is less than". The theorem says the payment is at most 3.

```lean
theorem payout_small (amount paid : Nat) (hLow : amount < 5) (hHigh : 10 < amount)
    (hPaid : paid = 2 * amount) : paid ≤ 3 := by
  omega
```

```commit
id: b
kind: number
prompt: It builds. How many of `payout_small`'s hypotheses does Lean name in a warning?
answer: {{fact 12-honest-statements/demos/UnusedHypothesisLinter warnings}}
band: exact | Right: Lean names `hPaid` and no other. The proof never needed the payment. REASON explains what that tells you, and what it does not.
band: close | Count again: Lean names exactly the hypotheses the finished proof never mentions.
band: low | Lean is silent about the clash, as in the first file. But a different check, the unused-variable linter, looks at each hypothesis and asks whether the proof used it. | misc=hypotheses-never-checked
band: high | Lean does not flag the whole theorem. It names only hypotheses the proof never used, and an unused hypothesis is not a wrong one. | misc=unused-means-false
band: other | If you said two, you expected `hLow` and `hHigh`, the pair that clashes. Lean has no check for a clash; the linter names the hypothesis the proof did not use, and the clash is the reason `omega` never needed it. | misc=linter-checks-clash
```

## LAB

:::lab proof-theater model=12-honest-statements/examples/LimiterClash caption="What you're looking at: the limiter's rules checked one tactic at a time, with Lean's own goals: a proof that they clash, a witness for the fixed rules, and a theorem under the fixed rules."
Step through `limiter_clash` first. Before each step, say what the goal will be. Watch what the goal becomes after `intro`, and ask what `omega` has to work with. Then step through `rate_in_range`, which has the same first two rules and a cap of 500.
:::

:::reveal a
Both build, with {{fact 12-honest-statements/demos/VacuousLimiter errors}} errors and {{fact 12-honest-statements/demos/VacuousLimiter warnings}} warnings. One proof shows the burst is 1000, the other that it is 0, and Lean accepts both. Neither says anything about any real limiter: no rate and burst meet all three rules, so both theorems are about nobody. The lab's `limiter_clash` proves exactly that.
:::

:::misconception M20 src=chapters/12-honest-statements/demos/VacuousLimiter.lean
A theorem whose hypotheses cannot all hold is **vacuous**: true, and about nothing. Lean is right to accept it. In 05-05 the clash was between named facts you could read side by side. Here it is hidden in arithmetic: no single rule is wrong, and the contradiction only appears when you combine all three.
:::

:::reveal b
Lean names {{fact 12-honest-statements/demos/UnusedHypothesisLinter warnings}} hypothesis, `hPaid`. `omega` closed the goal from `hLow` and `hHigh`, which cannot both hold, and never looked at the payment. REASON shows the full warning.
:::

## REASON

If you picked a warning, you expected Lean to notice the clash. If you picked a failure, you expected one of two contradictory conclusions to be refused. Lean does neither, and {{lesson 05-05}} said why: a proof of `p → q` is a function, and a function that can never be called may promise anything. A vacuous theorem is true and says nothing; a witness, one case in which every hypothesis holds, is the check.

### The clash hides in arithmetic

In 05-05 the hypotheses were whole propositions, and the clash was a fact next to its negation. Here each hypothesis is an inequality between numbers, and each one alone is reasonable.

:::familiar code
Follow them together. `hMin` says the rate is at least 50, so twice the rate is at least 100. `hBurst` says the burst is at least twice the rate, so the burst is at least 100. `hCap` says the burst is at most 80. No number is at least 100 and at most 80.
:::

:::familiar math
On paper this is the clash of an odd multiple of four, the math example of "Two theorems about nobody": `4 ∣ n` makes `n` even, `n % 2 = 1` makes it odd, and each condition alone has solutions while together they have none. In the limiter's numbers the chain is 100 ≤ 2 · rate ≤ burst ≤ 80, and 100 ≤ 80 is false.
:::

:::figure I1203 caption="What you're looking at: each rule as a bar on the line of possible bursts. At cap 80 the bars leave a gap, so no burst meets every rule; at cap 500 they overlap, and the witness sits in both." misread="a witness for each hypothesis separately is enough"

Look at the gap in the top panel. Every rule has values that satisfy it: a burst of 0 meets the cap, and a rate of 50 with a burst of 100 meets the other two. None of that helps. A witness is one choice of values that satisfies every hypothesis at the same time.

Now the proofs. `omega` works by contradiction: it assumes the goal is false, adds that to the hypotheses, and searches for a clash among them. For `burst_is_huge` it assumes the burst is not 1000. That assumption plays no part: the three rules clash without it, so `omega` succeeds. The same search succeeds for `burst = 0`, and for any goal `omega` can read.

### Two theorems about nobody

The same shape turns up in mathematics and in code.

:::two-handed math name="the odd multiple of four"
`odd_multiple_of_four` concludes that `n = 7` from two facts about `n`. `4 ∣ n` is read "4 divides n" (type `\mid`), and `n % 2 = 1` is read "n mod 2 is 1": dividing `n` by 2 leaves remainder 1, so `n` is odd.

```lean
theorem odd_multiple_of_four (n : Nat) (h4 : 4 ∣ n) (hOdd : n % 2 = 1) : n = 7 := by
  omega
```

A multiple of 4 is even, so no `n` meets both hypotheses, and the lemma is about no number. In a long argument this happens when two hypotheses come from different lemmas, each reasonable where it was stated.
:::

:::two-handed code name="the rate limiter"
`burst_is_zero` concludes that the burst is 0 from the three rules of the COMMIT.

```lean
theorem burst_is_zero (rate burst : Nat) (hMin : 50 ≤ rate) (hBurst : 2 * rate ≤ burst)
    (hCap : burst ≤ 80) : burst = 0 := by
  omega
```

In a real service the three rules come from different places: a minimum from the product team, a ratio from a capacity guide, a cap from the memory budget. Each is reasonable alone, and together they describe a configuration that cannot exist.
:::

:::lean src=chapters/12-honest-statements/demos/VacuousLimiter.lean
Lean does not check that a theorem's hypotheses can all hold. `demos/VacuousLimiter.lean` builds with {{fact 12-honest-statements/demos/VacuousLimiter warnings}} warnings, and `demos/OddMultipleOfFour.lean` with {{fact 12-honest-statements/demos/OddMultipleOfFour warnings}}, though no values satisfy the hypotheses of any theorem in them.
:::

### The witness, written with `∃`

In 05-05 you wrote a witness by applying the theorem to chosen values. Chapter 06 gave you a shorter form. `∃` is read "there exists" (type `\exists`), and you prove an `∃` statement by naming the values and proving the rest at them (06-04). So before you trust any theorem with the fixed limiter rules, you write:

```lean
theorem limiter_witness :
    ∃ rate burst : Nat, 50 ≤ rate ∧ 2 * rate ≤ burst ∧ burst ≤ 500 :=
  ⟨50, 100, by decide⟩
```

The angle brackets (type `\<` and `\>`) supply the rate, 50, then the burst, 100, then a proof of the three rules at those values. With the values in place, the rules are a closed statement with no variables left, and `decide` evaluates it. If it builds, the rules have at least one real configuration, and theorems about them are about something.

How do you choose values to try? Start at the edge the rules push you toward. The rate has a floor, and every extra unit of rate raises the smallest burst `hBurst` allows, so the best chance is the smallest rate, 50, with the smallest burst that rule then allows, 100. If they fail the cap, every other choice that meets the first two rules has a burst at least as large, and fails the cap too. That is how a failed attempt can point at the rules and not at your choice: the attempt that had the best chance failed.

Here is the same attempt for the original rules, with the cap at 80:

:::read-the-error 12-honest-statements/demos/LimiterWitnessFails
- Lean underlines `decide` inside the angle brackets, on line {{fact 12-honest-statements/demos/LimiterWitnessFails first_error_line}}. The values were accepted; the proof at those values failed.
- "proved that the proposition … is false" means `decide` put 50 and 100 into the three rules, evaluated the whole conjunction, and found it false. The last part, a burst of 100 at most 80, is the one that fails.
- The real cause is the rules, not the values. A burst of 80 fails `hBurst`, and any rate of 50 or more needs a burst of 100 or more. Every choice fails one rule.
- When every attempt fails, stop searching and prove `False` from the rules, as `limiter_clash` in the lab does. A proof of `False` settles it: the rules are vacuous.
:::

:::fold Write something before opening: why does one witness settle the question, when a test of one input settles almost nothing?
Because the question is about existence. "Can the hypotheses all hold?" asks for one case, and one case answers it. If the hypotheses implied `False`, putting the witness's values into them would give a proof of `False` from nothing. Assuming Lean's logic is consistent, as it is believed to be (it has a model in set theory), there is no such proof. A test of one input asks a different question, whether a claim holds for every input; one case cannot settle that.
:::

`limiter_clash` states the clash for every rate and burst:

```lean
theorem limiter_clash :
    ∀ rate burst : Nat, 50 ≤ rate → 2 * rate ≤ burst → burst ≤ 80 → False := by
  intro rate burst hMin hBurst hCap -- @at s1
  omega -- @at s2
```

After `intro` the goal is `False`. `omega` gets the three rules and nothing else to work with, and they are enough.

### What the unused-hypothesis warning says

Here is what Lean prints for `payout_small`:

:::expected 12-honest-statements/demos/UnusedHypothesisLinter

This is the **unused-variable linter**. A linter is an extra check that Lean runs on each declaration after **elaborating** it, that is, after turning the text you wrote into a term the kernel can check, and it reports by a warning, not an error. This one names each variable the finished proof never refers to. Here it named `hPaid`, the only hypothesis about the payment. The conclusion is about the payment, so a proof that never looked at it reached the goal some other way, and here that way is the clash between `hLow` and `hHigh`.

Read the warning for what it is. It says the proof did not use `hPaid`. It does not say the theorem is wrong, and it does not check the hypotheses for a clash: in `burst_is_huge` every rule is used, and there is no warning. It can also be silenced. The warning's hint offers a name that starts with `_`, and a proof can mention the hypothesis with `have _ := hPaid` without using it; `demos/LinterSilenced.lean` does both and builds with {{fact 12-honest-statements/demos/LinterSilenced warnings}} warnings. `./prove check` gives the same advice in its own words. In graded items it is advice, not a failure, because a proof that needs less than it was given has not failed.

So the warning is a clue to follow, never a proof of consistency: it sends you to try a witness. If a witness exists, the unused hypothesis is only a note, "the theorem holds without it". In {{lesson 12-06}} this lesson becomes one question of the audit checklist, **Hypotheses: can they all hold at once?**, answered by a witness, with the linter's warning as a clue to look for one.

:::paper
Suppose the rate is at least 50, the burst is at least twice the rate, and the burst is at most 80. Twice the rate is at least 100, so the burst is at least 100. But the burst is at most 80, and 100 is more than 80, which is a contradiction. So no rate and burst satisfy all three rules, and every statement about "a limiter that meets the rules" is vacuously true. With the cap raised to 500, the rate 50 and the burst 100 satisfy all three rules, so the fixed rules describe at least one configuration.
:::

:::not-proved
`limiter_witness` shows that the fixed rules can all hold for one rate and one burst. It does not show they are the rules you meant: a cap of 5,000,000 would have a witness too. `decide` checks the witness by the kernel's evaluation of one closed statement, and the proofs in `examples/LimiterClash.lean` use {{fact 12-honest-statements/examples/LimiterClash axioms}}. A missing unused-hypothesis warning shows nothing about consistency; a present one shows only that the proof did not need that hypothesis.
:::

:::from-code
A test whose setup no input can reach passes without checking anything: a fixture built under two feature flags that exclude each other, or a property test whose generator discards every input it makes. Many property-test tools report how many inputs they discarded; a witness is the same question asked of a theorem.
:::

:::from-math
A witness is a satisfying assignment in the standard natural numbers: values that make every hypothesis true at once. By the soundness of the logic, in the logician's sense (whatever it proves is true under every such assignment), hypotheses with a satisfying assignment cannot prove a contradiction, so the theorems built on them are not vacuous. Proving `False` instead shows there is no such assignment. You make the same check when you confirm that a definition's conditions are satisfiable before proving things about it.
:::

:::deeper
Why does Lean not warn? To do so it would have to decide, for every theorem, whether `False` follows from the hypotheses, and that is itself theorem proving. Once hypotheses may multiply variables (polynomial equations, where the negative answer to Hilbert's tenth problem by Matiyasevich, Robinson, Davis and Putnam applies; Matiyasevich completed it in 1970), or use arbitrary defined functions, no algorithm decides it for every input. Linear arithmetic over the natural numbers is a different matter, even with quantifiers. Presburger showed in 1929 that it is decidable. `omega` decides the quantifier-free part, goals whose variables are all universally quantified, and its documentation, shown when you hover over it, says it is not yet complete even there. So a tool could look for clashes in limiter-style rules, but no tool catches every clash, and the course makes the witness a habit instead. Where an exercise lists a witness in its `check.toml`, `./prove check` requires it. <!-- lint-allow: number reason=publication years, not counts -->
:::

## IN YOUR EDITOR

Open `chapters/12-honest-statements/examples/LimiterClash.lean` and put the cursor at the end of the `intro rate burst hMin hBurst hCap` line in `limiter_clash`. The Infoview shows:

:::state 12-honest-statements/examples/LimiterClash@s1 after

The goal is `False`, and the three rules are the only hypotheses. Then put the cursor at the end of `by decide` in `limiter_witness`: no goal is left, because the three rules held at 50 and 100.

Check this lesson's exercises from the repository root:

```sh
./prove check 12-02
```

Before you start, the Warm-up's part of the output reads:

:::expected 12-honest-statements/exercises/02-ex1-find-a-witness/Witnesses

## PRACTICE

**Warm-up** (`12-02-ex1`, 5 minutes): after two worked checks on the limiter, find a witness for a second service's rules and prove that a variant of them clashes. Browser version: {{live 12-honest-statements/exercises/02-ex1-find-a-witness/Witnesses}}

**Core**, in two lens variants; do either (8 minutes each). Each asks you to prove a clash, prove the corrected theorem, and then write its witness.

- `12-02-ex2` (code): three rules for a worker pool. Browser version: {{live 12-honest-statements/exercises/02-ex2-worker-pool/WorkerPool}}
- `12-02-ex2m` (math): a multiple of 3 with the wrong remainder on division by 15. Browser version: {{live 12-honest-statements/exercises/02-ex2m-remainders-that-clash/Remainders}}

**Off the clock.** `12-02-st` asks you to read the proof state of a refund theorem about nobody, where `exfalso` is a CHOICE (04-03: a creative step where a wrong pick can strand you; its partner, SAFE, is a step that can never make a provable goal unprovable) that is harmless here, and to predict which hypothesis the linter names. `12-02-ex3` is the chapter's Stretch: the limiter's rules become a structure whose fields include proofs, and you show that the original structure has no values at all.

:::exercises

## EXPLAIN IT

Open `chapters/12-honest-statements/NOTES.md` (run `./prove notes 12` first if it does not exist yet) and answer the three prompts under 12-02, about the Core exercise you did (`12-02-ex2` or `12-02-ex2m`). For the third prompt, say what the witness covers and what it leaves out.

Compare your answers with "12-02 check your explanation" in `chapters/12-honest-statements/HINTS.md`.

## CARDS

```card
id: 12-02-a
q: A theorem's hypotheses are `50 ≤ rate`, `2 * rate ≤ burst` and `burst ≤ 80`. It builds with no warning. What single check exposes the problem?
a: A witness attempt: no rate and burst satisfy all three at once (the rate forces a burst of at least 100). When every attempt fails, prove `False` from the hypotheses; the theorem is vacuous.
```

```card
id: 12-02-b
q: What does "Variable name `h` is not explicitly referenced" tell you about a proof?
a: The proof never used `h`. Either the theorem holds without it, or the proof reached the goal another way, often through a clash among the other hypotheses. It is never a check that the hypotheses can hold together.
```
