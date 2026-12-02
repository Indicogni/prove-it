---
id: 04-04
title: Working forward: have, show and suffices
minutes: 37
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [have, show, suffices]
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 04-the-proof-state/examples/PayoutRelease
figures: [I11, I11b]
recall: [04-03-a, 04-02-b, 03-04-b]
skills: [reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back from earlier lessons: what `intro` and what `apply` each do to a goal ({{lesson 04-03}}), what the focus dot `·` does when several goals are open ({{lesson 04-02}}), and the divisibility card from {{lesson 03-04}}, which reads a chain built with {{name Nat.dvd_trans}} aloud and asks in what order its links go. This lesson leans on the first card most, because it runs the other way. Answer each card in your head before you turn it over. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

{{lesson 04-03}} worked **backward**: from the goal toward what you have. `apply rule` replaced the goal by the rule's conditions, and the proof went on from there. This lesson works **forward**: from what you have toward the goal. You build new facts out of the hypotheses, give each one a name, and stop when a fact you hold is the goal. Three moves do it: `have` names a fact, `show` writes down the goal you think you have, and `suffices` states the last step first.

The code example is the payout release of an escrow service, which holds a buyer's money until a sale completes and then pays the seller, keeping a fee. Four atoms describe one release, `feeCapped` (the fee rate is capped), `feeFits` (the fee is at most the money held), `sumsMatch` (the payout plus the fee equals the money held) and `releaseOk` (the release may go ahead), and three rules connect them: `capFits : feeCapped → feeFits`, `fitsSums : feeFits → sumsMatch` and `releaseRule : sumsMatch → feeFits → releaseOk`, with `hCap : feeCapped` saying that the cap holds. The math example bounds a common divisor of two natural numbers by their sum.

The three new moves, read aloud:

| You write | Read it as |
|---|---|
| `have h : t := e` | "have h, a proof of t, given by e" |
| `show t` | "show t": the goal, as I read it, is t |
| `suffices h : t by tac` | "it suffices to show t": assuming h, the block `tac` finishes the goal |

Two predictions. The first needs {{lesson 04-01}} (the context against the goal) and the plain meaning of "have"; the second needs the plain meaning of "it suffices to show" and the CHOICE of {{lesson 04-03}}.

```commit
id: a
kind: choice
prompt: The goal is `releaseOk`. The context holds the three rules and `hCap : feeCapped`. You write `have hFits : feeFits := capFits hCap`. What has changed after that line?
choice: x | The goal is now `feeFits`; `releaseOk` comes back once `feeFits` is proved. | misc=have-changes-goal
choice: y | The context has a new hypothesis, `hFits : feeFits`; the goal is still `releaseOk`. | correct
choice: z | The goal `releaseOk` is closed, because a fee that fits is what the release needs. | misc=fact-closes-goal
feedback: x | Replacing the goal is what backward moves do. `have` leaves the goal alone: its fact is proved on the spot, by the term after `:=`, so nothing new is owed.
feedback: y | Right. `have` works on the context. It checks the proof after `:=` against the statement after the colon, then adds the fact under the name you chose.
feedback: z | `feeFits` is one condition of `releaseRule`, not the release itself. A goal closes only when a step hands it a term whose type is the goal, and `hFits` has type `feeFits`, not `releaseOk`.
```

```commit
id: b
kind: choice
prompt: The goal is `releaseOk`. The context holds `capFits : feeCapped → feeFits`, `fitsSums : feeFits → sumsMatch`, `releaseRule : sumsMatch → feeFits → releaseOk`, `manualRule : approvedByHand → releaseOk` and `hCap : feeCapped`. A proof starts `suffices hHand : approvedByHand by exact manualRule hHand`. Right after that line and its block, which is true?
choice: x | The goal is now `approvedByHand`, and it can be proved: `suffices` only says what would be enough, so a provable goal stays provable. | misc=suffices-safe
choice: y | The goal is now `approvedByHand`, and nothing in the context proves it. | correct
choice: z | Two goals are open: `approvedByHand`, and `releaseOk` from before. | misc=suffices-two-goals
feedback: x | "It suffices to show X" is a choice of X. If X does not follow from what you have, the new goal cannot be proved, even though the old one could. That is the CHOICE of {{lesson 04-03}}, in a new form.
feedback: y | Right. The block proved `releaseOk` from an assumed `hHand`, so `releaseOk` is done; what is left is the debt, `approvedByHand`, and no hypothesis gives it.
feedback: z | The block after `by` has already proved `releaseOk` from `hHand`. Only the statement you said was enough is left.
```

## LAB

:::lab proof-theater model=04-the-proof-state/examples/PayoutRelease caption="What you're looking at: the payout release proved three ways (forward with have, backward with apply, and with suffices), with Lean's own state and a badge on each step. Step with Next and Previous (or the arrow keys)."
Turn on predict mode. Before each step, commit to the number of goals Lean will show after it, then step and compare. In `release_ok`, watch which line each `have` adds to the context, and whether the line after the turnstile changes. Then step through `release_ok_backward` and count how often `capFits` is applied. Which fact does each `apply capFits` line rebuild?
:::

Every step of `release_ok` carries the badge SAFE, drawn as a circle. In `release_ok_backward` each `apply` is a CHOICE, drawn as a diamond: you pick the rule, and a rule whose conditions the context cannot prove would leave a goal nothing closes. Here each rule fits, so each is a CHOICE that is harmless here. The `suffices` line of `release_ok_suffices` is a CHOICE too, and REASON says why. The theater shows the block after `by` as its own step, right after the `suffices` line: in that step the context holds `hFits`, and the goal is the old one, `releaseOk`. After the block, count the goals: only `feeFits` is left.

:::reveal a
A new hypothesis appears, `hFits : feeFits`, and the goal is still `releaseOk`. `have` works on the context, not on the goal: Lean checks that `capFits hCap` proves `feeFits`, then adds that fact under the name you chose. Here is the state before and after the line, generated from the file:
:::

:::state 04-the-proof-state/examples/PayoutRelease@p1 both

:::reveal b
The goal is now `approvedByHand`, and nothing in the context proves it. `demos/SufficesDeadEnd.lean` is that attempt; here is the state after the `suffices` line and its block:
:::

:::state 04-the-proof-state/demos/SufficesDeadEnd@d2 after

## REASON

### `have` names a fact and keeps the goal

If you picked "the goal is now `feeFits`", you expected `have` to replace the goal, as the backward moves of {{lesson 04-03}} do. If you picked "the goal is closed", you counted a fact on the way to the goal as the goal itself. Neither happens.

`have hFits : feeFits := capFits hCap` has three parts. It names a fact (`hFits`), states it (`feeFits`, after the colon) and proves it (`capFits hCap`, after `:=`). Lean checks the proof against the statement, then adds `hFits : feeFits` to the context. The goal stays as it was. That is **working forward**: from the hypotheses toward the goal, one named fact at a time. Here is the forward proof of the payout release in full:

```lean
theorem release_ok (feeCapped feeFits sumsMatch releaseOk : Prop)
    (capFits : feeCapped → feeFits) (fitsSums : feeFits → sumsMatch)
    (releaseRule : sumsMatch → feeFits → releaseOk) (hCap : feeCapped) : releaseOk := by
  have hFits : feeFits := capFits hCap -- @at p1 -- @safe
  have hSums : sumsMatch := fitsSums hFits -- @at p2 -- @safe
  exact releaseRule hSums hFits -- @at p3 -- @safe
```

Each `have` builds on the facts before it: `hSums` is made from `hFits`. The last line hands both named facts to `releaseRule`, and `exact` closes the goal.

`have` is SAFE. It adds a fact and takes nothing away, so any proof of the goal that worked before the line still works after it. A `have` you never use costs a line, never the proof.

Give each fact its own name. A dagger also appears when a new hypothesis reuses a name: the older one stays, but its name can no longer be typed. `demos/DaggerOnReuse.lean` names two facts `hFits`, and after the second `have` its state lists the first one as `hFits✝ : feeFits`.

:::lean src=chapters/04-the-proof-state/examples/PayoutRelease.lean
`have h : t := e` checks that `e` has type `t`, then adds `h : t` to the context. The goal does not change.
:::

:::familiar code
Naming a fact is extracting a variable: `const fits = checkFee(cap)`, computed once, read twice, so the reader sees what each intermediate result means. The difference is that the value here is a proof, and nobody runs it.
:::

### One fact, two uses

Why name a fact at all? Prove the same statement backward and look for what repeats. The payout release and the bounded sum show it, one in each lens.

:::two-handed code name="the payout release"
`release_ok_backward` proves the same statement backward, from the goal down:

```lean
  apply releaseRule -- @at b1 -- @choice
  · apply fitsSums -- @at b2 -- @choice
    apply capFits -- @at b3 -- @choice
    exact hCap -- @at b4 -- @safe
  · apply capFits -- @at b5 -- @choice
    exact hCap -- @at b6 -- @safe
```

After `apply releaseRule` the goals are {{goals 04-the-proof-state/examples/PayoutRelease@b1}}, one per condition of the rule. Both need `feeFits`: the first through `fitsSums`, the second directly. So `apply capFits` and `exact hCap` appear twice, once under each bullet. The forward proof `release_ok` builds the fact once, names it `hFits`, and hands the name to both `fitsSums` and `releaseRule`. Here each derivation is one line. In the real service, `feeFits` is a claim about the arithmetic of a payout function, and proving it is real work; a proof that rebuilds it in every branch pays for that work again each time.
:::

:::two-handed math name="the bounded sum"
A common divisor `d` of `a` and `b` divides `a + b` ({{name Nat.dvd_add}}, {{lesson 04-03}}), and a divisor of a positive number is at most that number ({{name Nat.le_of_dvd}}, {{lesson 04-01}}). So when `a + b` is positive, `d` divides it and is at most it. The fact `d ∣ a + b` is needed twice, so `have` names it first:

```lean
theorem sum_bound (d a b : Nat) (hpos : 0 < a + b) (hda : d ∣ a) (hdb : d ∣ b) :
    d ∣ a + b ∧ d ≤ a + b := by
  have hsum : d ∣ a + b := Nat.dvd_add hda hdb -- @at q1 -- @safe
  show d ∣ a + b ∧ d ≤ a + b -- @at q2 -- @safe
  exact ⟨hsum, Nat.le_of_dvd hpos hsum⟩ -- @at q3 -- @safe
```

The `have` line builds `hsum : d ∣ a + b` once, and the last line hands it to both halves of the pair: as the first half itself, and as the divisibility condition of {{name Nat.le_of_dvd}}. Backward, with `constructor`, each half would rebuild `Nat.dvd_add hda hdb`. The `show` line in the middle changes nothing in the state; the next section says why it is there. On paper you would write "d divides a + b; so d divides a + b, and d is at most a + b": the named fact is the first clause of that sentence.
:::

:::figure I11b caption="What you're looking at: the same proof, with placeholder statements, done backward and done forward. Backward, the shared fact B is derived in two branches; forward, it is named once and used twice." misread="the backward proof is wrong because it repeats a step"

### `show` writes the goal down

`show t` says: the goal is `t`. Lean compares `t` with the goal, after unfolding definitions and computing ({{lesson 04-01}}). If they match, the proof goes on, and the statement now stands in your proof where a reader can see it. In the bounded sum, the state before and after the `show` line is the same:

:::state 04-the-proof-state/examples/SumBoundForward@q2 both

Two details, both in `demos/ShowPicksGoal.lean`. When your `t` equals the goal only after computing, `show` replaces the goal on display with your form: on the goal `2 ∣ 1 + 1`, `show 2 ∣ 2` leaves the goal written as {{goals 04-the-proof-state/demos/ShowPicksGoal@s5}}. And with several goals open, `show t` picks the first goal that matches and moves it to the front. It is the one move of this chapter that looks past the first goal:

:::state 04-the-proof-state/demos/ShowPicksGoal@s2 both

Unlike the moves of {{lesson 04-02}}, `show` looks for its goal; you write the goal you mean, so the search is not hidden.

If no goal matches, `show` stops the proof. A teammate read the goal `signedIn ∧ verified` of the share service the wrong way round (`demos/ShowChecksTheGoal.lean`):

```lean
/--
error: `show` tactic failed, pattern
  verified ∧ signedIn
is not definitionally equal to target
  signedIn ∧ verified
-/
#guard_msgs in
theorem share_ready_misread (signedIn verified : Prop) (hSigned : signedIn) (hVerified : verified) :
    signedIn ∧ verified := by
  show verified ∧ signedIn
```

The **pattern** is the statement you wrote after `show`; the **target** is the goal. **Definitionally equal** is Lean's word for "the same after unfolding definitions and computing"; chapter 07 says more. `verified ∧ signedIn` and `signedIn ∧ verified` say the same thing to a person, but no computation turns one into the other, so `show` refuses. The same file has the version with `show signedIn ∧ verified`, which passes.

So `show` proves nothing new: in the term it leaves only `id`, which does nothing ({{lesson 04-05}}). Read it as a checkpoint: a line where you say what you believe the goal is, and Lean tells you at once if you are wrong. It is SAFE: what it leaves is the goal it started from, in your words. Put one after a step whose result you are unsure of, or wherever a reader would lose track.

### `suffices` states the last step first

Sometimes you know the last step before you know how to reach it. In the payout release, a proof of `feeFits` would be enough: `releaseRule (fitsSums hFits) hFits` turns it into `releaseOk`. `suffices` writes that down:

```lean
  suffices hFits : feeFits by -- @at u1 -- @choice
    exact releaseRule (fitsSums hFits) hFits -- @at u2 -- @safe
  exact capFits hCap -- @at u3 -- @safe
```

Read the first line as "it suffices to show `feeFits`". The block after `by` proves the old goal, `releaseOk`, from an assumed `hFits : feeFits`. After that, the goal is {{goals 04-the-proof-state/examples/PayoutRelease@u1}}, and the rest of the proof owes only that. If you answered "two goals are open" in commit b, you counted the old goal as still open; the block has already closed it. In place of `by` and a block you may write `from` and a term: `sum_le_from` in `examples/SumBoundForward.lean` does it for the bound `d ≤ a + b` alone.

:::familiar math
This is the line "It suffices to show that d divides a + b" in a written proof that d ≤ a + b: you reduce the claim to a smaller one and argue the reduction at once (a divisor of a positive number is at most that number). The proof of the smaller claim comes after. `sum_le_suffices` in `examples/SumBoundForward.lean` is that proof.
:::

`have` and `suffices` are mirror images. `have` proves a fact first and uses it afterwards; `suffices` uses a fact first and proves it afterwards. {{lesson 04-05}} shows that the two build the same term.

`have` is SAFE; `suffices` is a CHOICE. You choose the statement, and the goal becomes that statement. If it does not follow from the context, the new goal is unprovable, though the old one was provable. That is commit b: `demos/SufficesDeadEnd.lean` chose `approvedByHand`, and its block is correct. The state after it is in reveal b.

:::fold Write something before opening: how do you show that no tactic can close the goal approvedByHand?
Use the check of {{lesson 04-03}}: find a situation where every hypothesis is true and the goal `approvedByHand` is false. Let `approvedByHand` be false and every other atom true. Each rule holds (`manualRule` has a false condition, and a rule with a false condition promises nothing), `hCap` holds, and `approvedByHand` is false. So no proof of it exists in this context. The `suffices` step chose a statement the context cannot reach. The read-the-state item 04-04-st gives you another teammate's `suffices` to read the same way.
:::

### Read the error

`have` makes a promise after its colon and keeps it after `:=`. When the two disagree, Lean reports it on the `have` line (`demos/HaveWrongTerm.lean`, a bounded sum whose `have` line offers `hda` as the proof of `d ∣ a + b`):

:::read-the-error 04-the-proof-state/demos/HaveWrongTerm
- Lean underlines `hda`, the term after `:=` on the `have` line, line {{fact 04-the-proof-state/demos/HaveWrongTerm first_error_line}} of the demo.
- "has type `d ∣ a`" is the term you gave: `hda` proves that d divides a.
- "is expected to have type `d ∣ a + b`" is the statement you promised after the colon. For `have`, the expected type comes from your own statement, not from the goal.
- The cause is a missing step: `hda` covers one term of the sum, and `d ∣ a + b` needs both. The fix is `have hsum : d ∣ a + b := Nat.dvd_add hda hdb`, as in the bounded sum.
:::

### Which way to go

:::figure I11 caption="What you're looking at: the goal at one end and the context at the other. Backward moves (apply, intro) grow from the goal; forward moves (have) grow from the context; the proof is finished where the two meet." misread="one direction is the correct one"

Now both arrows have their moves. Go backward when the goal is the conclusion of a rule you hold. Go forward when facts combine into something new, or when one fact is needed twice. Most proofs mix the two: `release_ok_suffices` starts backward, with a stated last step, and ends with a forward term. {{lesson 04-03}} corrected the belief that proofs are found forward only; the other half is that backward is not the only way either. Neither direction is the right one.

:::paper
Let d, a and b be natural numbers with a + b > 0, and assume that d divides a and d divides b. We show that d divides a + b and that d ≤ a + b. Write a = d · k and b = d · l. Then a + b = d · (k + l), so d divides a + b; call this fact (1). Since a + b > 0 and a + b = d · (k + l), the factor k + l is not 0, so a + b ≥ d. Fact (1) is used twice: once as the first claim, and once, through its factor k + l, inside the second.
:::

:::not-proved
`release_ok` shows that the release may go ahead whenever the three rules and the cap hold. All four are hypotheses. Nothing here is proved about the code of a payout function: the fee cap is assumed, not checked, and the atoms are bare propositions, not statements about numbers. Whether the real function makes `capFits` and `fitsSums` true is a separate theorem about arithmetic, for chapter 07. Axioms of the payout release: {{fact 04-the-proof-state/examples/PayoutRelease axioms}}. The bounded sum is about `Nat` only and rests on the library lemmas {{name Nat.dvd_add}} and {{name Nat.le_of_dvd}}; its axioms: {{fact 04-the-proof-state/examples/SumBoundForward axioms}}.
:::

:::from-code
The payout facts describe a real function, `splitPayout` in `demos/SplitPayout.lean`: of `locked` units held, a fee goes to the platform and the rest to the seller, with the fee rate in **basis points** (hundredths of a percent, so 10000 is the whole amount). It returns the seller payout and the fee:

```lean
def splitPayout (locked feeBps : Nat) : Nat × Nat :=
  let fee := locked * feeBps / 10000
  (locked - fee, fee)
```

Its pinned results show why the facts need saying. The fee rounds down, and the seller gets the rest, so the parts still add up to the 999 held:

```lean
/-- info: (997, 2) -/
#guard_msgs in
#eval splitPayout 999 25
```

A rate above 10000 basis points takes more than is held. `Nat` subtraction then stops at 0, and the two parts no longer add up to the 100 held:

```lean
/-- info: (0, 150) -/
#guard_msgs in
#eval splitPayout 100 15000
```

`feeCapped` is the fact that rules this case out, and a `have` that names it is like a `let` that binds a proven fact: named once, checked once, used as often as you like.
:::

:::from-math
`have` is "We first show that a divides c", and `suffices` is "It suffices to show that a divides c". `show` is the line "We must show that a divides d" at the head of a case. On paper these lines are optional signposts; in Lean each one is checked, so a signpost that points the wrong way stops the proof.
:::

## IN YOUR EDITOR

Open `chapters/04-the-proof-state/examples/PayoutRelease.lean` and put the cursor at the end of the first `have` line, `have hFits : feeFits := capFits hCap`. The Infoview shows this (the box names the line):

:::state 04-the-proof-state/examples/PayoutRelease@p1 after

Check this lesson's exercises from the repository root:

```sh
./prove check 04-04
```

Before you fill any GAP, each exercise reports "starter state": the file is as shipped. An exercise turns into "goal met: pass" only when you have filled every GAP and every check passes. For the example file itself, `./prove check chapters/04-the-proof-state/examples/PayoutRelease.lean` prints:

:::expected 04-the-proof-state/examples/PayoutRelease

## PRACTICE

The **Warm-up** gives you a worked chain of divisors, then a longer one with the last named fact left to you. The **Core** comes in two variants of the same skill, naming facts with `have` and stating the last step first with `suffices`: the code variant works on the share service, the math variant on divisibility, and each asks for one `show` checkpoint. Do either; both count. The grader checks what each proof proves; whether you used `have`, `suffices` and `show` as asked is up to you. The **read the proof state** item is off the clock: a different teammate's `suffices` on the payout release, read step by step. Each Core exercise ends with supplied witnesses, as in {{lesson 04-01}}.

Open them in your browser, without installing anything:

- Warm-up: {{live 04-the-proof-state/exercises/04-ex1-name-the-middle/NameTheMiddle}}
- Core, code: {{live 04-the-proof-state/exercises/04-ex2-share-forward/ShareForward}}
- Core, math: {{live 04-the-proof-state/exercises/04-ex2m-a-fact-used-twice/FactUsedTwice}}

:::exercises

## EXPLAIN IT

Run `./prove notes 04` once. It writes `chapters/04-the-proof-state/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. Open that file and answer the three prompts under 04-04, about the Core exercise you did (`04-04-ex2` or `04-04-ex2m`).

Compare your answers with "04-04 check your explanation" in `chapters/04-the-proof-state/HINTS.md`.

## CARDS

```card
id: 04-04-a
q: What does `have h : t := e` change in the proof state?
a: It adds `h : t` to the context; the goal does not change. Lean first checks that `e` has type `t`.
```

```card
id: 04-04-b
q: What is left after `suffices h : t by tac`, and why is it a CHOICE?
a: Only `t`: `tac` has already proved the old goal from `h`. If `t` does not follow from the context, the new goal is unprovable.
```
