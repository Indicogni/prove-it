---
id: 12-03
title: Junk values
minutes: 39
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
lab: evaluation-stepper
lab_model: 12-honest-statements/demos/WithdrawFrames
figures: [I19b]
recall: [12-02-a, 05-05-a, 00-04-a]
skills: [intent, adversarial-inputs, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards: one from {{lesson 12-02}} on what a witness shows, one from {{lesson 05-05}} on a theorem whose hypotheses can never all hold, and one from 00-04 on what you check before you say "Lean accepted it". {{lesson 12-01}} showed a statement too weak to reject a wrong answer, and {{lesson 12-02}} showed hypotheses that describe nothing. This lesson shows a third way for a theorem that builds to say less than you meant.

## COMMIT

This lesson introduces no new tactic. It is about what Lean's arithmetic returns where paper arithmetic has no answer. Here is a withdrawal on account balances, from `demos/WithdrawJunk.lean`. Balances are natural numbers, `Nat`: 0, 1, 2 and upward, with no negative numbers. The caller pays out `amt` and stores `withdraw bal amt` as the new balance.

```lean
/-- Take `amt` from `bal`. -/
def withdraw (bal amt : Nat) : Nat := bal - amt
```

A reviewer asked for one property, "a withdrawal never makes the balance grow". Here it is as a theorem (`≤` is read "is at most", typed `\le`). It builds.

```lean
theorem withdraw_never_grows (bal amt : Nat) : withdraw bal amt ≤ bal := by
  unfold withdraw
  omega
```

```commit
id: a
kind: choice
prompt: A reviewer asked for "a withdrawal never makes the balance grow", and this theorem builds. Withdraw 100 from a balance of 20. What happens?
choice: x | The balance becomes −80, so the theorem fails here; Lean did not try this input. | misc=M51
choice: y | Lean refuses the call: you cannot subtract more than the balance. | misc=M52
choice: z | The balance becomes 0, 100 has left an account that held 20, and the theorem still holds. | correct
choice: w | The theorem must be false here, since the withdrawal is impossible. | misc=unguarded-always-false
feedback: x | A `Nat` has no −80. The theorem covers every pair of natural numbers, this one included, so it holds here; the question is what it leaves out.
feedback: y | `withdraw` is a function from two `Nat`s to a `Nat`, so every call returns a `Nat`. Nothing in the definition checks the balance, and Lean does not add a check of its own.
feedback: z | Right. The subtraction stops at 0, the theorem is true at this input, and the caller paid out money the account never held.
feedback: w | A theorem that builds is true at every input it covers, this one included. "Impossible" is your reading of a withdrawal; Lean computed `20 - 100` and got a natural number.
```

The second question is about division. `decide` (01-05) evaluates a closed statement and proves it when it is true.

```commit
id: b
kind: choice
prompt: Lean checks `theorem seven_div_zero : (7 : Nat) / 0 = 0 := by decide`. What happens?
choice: x | It fails with a division-by-zero error. | misc=M52
choice: y | It fails: only `#eval` can compute `7 / 0`. | misc=junk-only-at-runtime
choice: z | It fails: `7 / 0` has no real value. | misc=M67
choice: w | It builds, and the theorem holds. | correct
feedback: x | Division on `Nat` is a function that returns a `Nat` for every pair of inputs, the divisor 0 included. There is no error to raise.
feedback: y | What `#eval` prints is the value of the expression, and `decide` evaluates the same expression. A value Lean computes is a fact proofs can use.
feedback: z | `/` on `Nat` is not the division of real numbers. It returns a natural number for every pair of inputs: it rounds down, and it has a value for the divisor 0 too.
feedback: w | Right. `7 / 0` evaluates to 0, the equation is true, and `decide` proves it.
```

## LAB

:::lab evaluation-stepper model=12-honest-statements/demos/WithdrawFrames caption="What you're looking at: withdraw 20 100 + 100 and averageOf [], one rewrite per frame until a number is left; a junk value enters at one frame of each. Lean checked every pair of neighbouring frames."
Step through each trace. Before you press Next, say what the next frame will be. Then find the frame where a junk value enters: the step where Lean's answer and the paper answer part ways.
:::

:::reveal a
The balance becomes {{fact 12-honest-statements/demos/WithdrawJunk#leftOver eval}}. On `Nat`, `20 - 100` has no −80 to land on, so the subtraction stops at 0. The caller pays out 100 from an account that held 20. Add the 100 back to what is left, as the first trace of the lab does, and you get {{fact 12-honest-statements/demos/WithdrawJunk#moneyAfter eval}}, not the 20 the account held. And `withdraw_never_grows` still holds. Here the junk value is not the reason: on the integers the same subtraction gives {{fact 12-honest-statements/demos/WithdrawJunk#intOverdraft eval}}, which is at most 20 as well. What is wrong is what the theorem leaves out. It never mentions the money that left, so it cannot notice that 100 was paid from 20.
:::

:::misconception M51 src=chapters/12-honest-statements/demos/WithdrawJunk.lean
Subtraction on `Nat` is not the subtraction of paper arithmetic. When the second number is larger, the result is 0: not a negative number, and not an error. A statement about a `Nat` subtraction can say something different from its paper reading at exactly those inputs.
:::

:::reveal b
It builds. `demos/JunkValues.lean` holds this theorem and a second one, `zero_sub_one`, and the file builds with {{fact 12-honest-statements/demos/JunkValues errors}} errors and {{fact 12-honest-statements/demos/JunkValues warnings}} warnings. `(7 : Nat) / 0` evaluates to {{fact 12-honest-statements/demos/JunkValues#natDivZero eval}}, and `decide` checks that equation like any other.
:::

:::misconception M52 src=chapters/12-honest-statements/demos/JunkValues.lean
Division by zero is not an error in Lean. `/` is a total function: it returns a number for every input, and for a divisor of 0 that number is 0. Theorems that need division to mean what it means on paper carry a hypothesis, such as `0 < b` or `b ≠ 0` (`≠` is read "is not equal to", typed `\ne`).
:::

## REASON

If you picked "−80", you read `-` as paper subtraction. If you picked "Lean refuses" or "division by zero", you expected an error. If you picked "real division", you read `/` as real division. None of these happens, because of one design decision; this lesson is about its cost and its cures.

### Every function answers every input

A Lean function returns a value for every input of its type; such a function is **total** (01-02). Proofs need this: a theorem about `f x` must be about some value, for every `x`. So where paper has no answer, such as `7 / 0`, or `0 - 1` among natural numbers, Lean still returns one, fixed by convention. Chapter 01 called it a **junk value**: what a total function returns where mathematics has no answer. Subtraction on `Nat` is **truncated subtraction**: when the second number is larger, it stops at 0. The values you will meet most:

| Expression | Lean's value | On paper |
|---|---|---|
| `(7 : Nat) / 0` | {{fact 12-honest-statements/demos/JunkValues#natDivZero eval}} | undefined |
| `(7 : Nat) % 0` | {{fact 12-honest-statements/demos/JunkValues#natModZero eval}} | undefined |
| `(0 : Nat) - 1` | {{fact 12-honest-statements/demos/JunkValues#natZeroSubOne eval}} | −1, which is not a natural number |
| `(7 : Int) / 0` | {{fact 12-honest-statements/demos/JunkValues#intDivZero eval}} | undefined |
| `(7 : Nat) / 2` | {{fact 12-honest-statements/demos/JunkValues#natSevenHalf eval}} | 3 remainder 1 (division with remainder); 3.5 in the rationals ℚ |
| `(3 : Nat) - 5 + 5` | {{fact 12-honest-statements/demos/JunkValues#subThenAdd eval}} | 3 |

`%` is read "mod": the remainder. Only the `7 / 2` row is not a junk value: it is division with remainder, which paper arithmetic has too, and only the reading "3.5" is wrong. The last row is a junk value inside a larger expression: `3 - 5` hits truncated subtraction's 0 before 5 is added back, so a paper law, "subtract, then add back", fails.

:::familiar code
If you program, you know relatives of this. Integer division by zero throws or crashes in many languages, and unsigned subtraction wraps around to a huge number. Lean picks a third answer, a fixed value, so no expression can stop a proof halfway.
:::

### The design: total functions, guarded theorems

If `7 / 0` were an error, every expression with a division would have a second outcome, "or it failed", and every theorem about it would have to handle it. Lean puts the burden elsewhere: the function always returns a number, and a theorem that needs division to mean what it means on paper says so with a hypothesis. A hypothesis that keeps a statement on the inputs where it means what paper means is a **guard hypothesis**, or a **guard**. Lean's own library is written this way. `#check` prints the statement of a library theorem:

```lean
/-- info: Nat.div_self {n : Nat} (H : 0 < n) : n / n = 1 -/
#guard_msgs in
#check Nat.div_self
```

`(H : 0 < n)` is the guard. On paper, "a / a = 1" carries an unspoken "for a ≠ 0"; in Lean that clause is part of the statement, where you and a checker can see it. Proofs never meet an exception, and every theorem shows which inputs it covers. Without the guard the law is false, and `examples/GuardedStatements.lean` refutes it at the one input where paper has no answer:

```lean
theorem div_self_fails : ¬ ∀ a : Nat, a / a = 1 := by
  intro h -- @at s1
  have h0 := h 0 -- @at s2
  contradiction -- @at s3
```

`h0` is the law at 0, where `0 / 0` is the junk value; `contradiction` evaluates `h0`, finds it false, and closes the goal.

:::deeper
**Why not restrict the domain, as paper does?** On paper, division takes a nonzero divisor, and `7 / 0` is not an expression at all. Lean can do that too, with a type such as `{b : Nat // b ≠ 0}`, read "the `b` in `Nat` with `b ≠ 0`" (`demos/DomainRestricted.lean`, read only; the course has not introduced this type). Then every caller must supply a proof that its divisor is not 0, at every call. The library chose not to use this design: it keeps `/` total and puts the guard on the theorems instead, so the proof is owed only where a theorem needs it. Kevin Buzzard's [Division by zero in type theory: a FAQ](https://xenaproject.wordpress.com/2020/07/05/division-by-zero-in-type-theory-a-faq/) explains the trade.
:::

### The paper-reading rule

A missing guard matters only where a junk value changes what the statement says. To find those places, read the statement at each junk input next to its **paper reading**: the same claim in ordinary arithmetic, over the integers ℤ or the rationals ℚ, where `20 - 100` is −80; or, for a division by 0, the note "paper says nothing here". One of three things is true.

1. **False in Lean** at the junk input. A test that tries that input finds it. Add a guard.
2. **True in Lean only through the junk value**, while the paper reading is false. The statement is **misleading**: it builds, and says something its paper reading denies. Add a guard, or change the type so the junk value cannot occur.
3. **Harmless**: the paper reading is true there as well, or paper says nothing and the statement claims nothing false. No guard is needed.

This is the **paper-reading rule**. Here it is on three statements about `withdraw`, all at the overdraft, a balance of 20 and a withdrawal of 100.

**False: conservation.** "No money appears or disappears" is `withdraw bal amt + amt = bal`. At the overdraft the left side is {{fact 12-honest-statements/demos/WithdrawJunk#moneyAfter eval}}, and `withdraw_not_conserving` proves the law false. On the integers it holds, −80 + 100 = 20; truncated subtraction broke it. The guard `amt ≤ bal` keeps it on the withdrawals the account can pay:

```lean
theorem withdraw_conserves (bal amt : Nat) (h : amt ≤ bal) : withdraw bal amt + amt = bal := by
  unfold withdraw
  omega
```

**Misleading: an overdraft empties the account.** A second reviewer asked for "an overdraft empties the account", and this builds:

```lean
theorem withdraw_overdraft_empties (bal amt : Nat) (h : bal < amt) : withdraw bal amt = 0 := by
  unfold withdraw
  omega
```

At the overdraft, Lean computes the balance left as {{fact 12-honest-statements/demos/WithdrawJunk#leftOver eval}}, so the statement is true there. Its paper reading says that 20 − 100, which is {{fact 12-honest-statements/demos/WithdrawJunk#intOverdraft eval}} on the integers, is 0: false. It holds only because the junk value is 0; had truncated subtraction stopped anywhere else, the theorem would be false in Lean too. Read as "an overdraft empties the account", it hides the silent clamp: the caller paid out 100 from 20. A guard cannot cure it, because the statement is about exactly the inputs a guard `amt ≤ bal` would rule out. The cure is the type: `tryWithdraw` from {{lesson 12-01}} answers an overdraft with `none`, so no overdraft has a balance to call 0.

An aside: "the balance never drops below 0", written `0 ≤ withdraw bal amt`, is no better. It holds for every natural number by its type, whatever `withdraw` returns (`zero_le_any` in `demos/WithdrawJunk.lean`), so it cannot fail and cannot state "no account is ever overdrawn"; that claim needs `tryWithdraw`, or a statement that can fail, such as conservation.

**Harmless: never grows.** At the overdraft `withdraw_never_grows` says 0 is at most 20, and its paper reading says −80 is at most 20. Both are true, so it needs no guard. It is still weak: it never mentions the money paid out, and conservation is the statement that does.

:::figure I19b caption="What you're looking at: a / b on natural numbers; the b = 0 column holds the junk value, a fence marks the guarded inputs, and three boxes give the three outcomes of the paper-reading rule there." misread="Lean “allows dividing by zero” in theorems"

### The same rule in code and in mathematics

:::two-handed code name="the average of scores"
A report shows the average of a list of scores, rounded down. `∀ x ∈ xs` is read "for every x in xs".

```lean
/-- The sum of the scores divided by how many there are. -/
def averageOf (xs : List Nat) : Nat := xs.sum / xs.length
```

```lean
theorem floor_claim_fails : ¬ ∀ xs : List Nat, (∀ x ∈ xs, 5 ≤ x) → 5 ≤ averageOf xs := by
  intro h
  have h0 := h [] (by decide)
  contradiction
```

`averageOf []` is {{fact 12-honest-statements/demos/AverageJunk#avgEmpty eval}}: sum 0 over length 0. `h []` is the claim at the empty list, and it still needs a proof of its premise, "every score in `[]` is at least 5"; `(by decide)` supplies it, true vacuously because `[]` has no scores ({{lesson 12-02}}). The conclusion then meets the junk average, and `h0` is false: the first outcome. The guard is `xs ≠ []`.
:::

:::two-handed math name="a quotient at zero"
Paper's law: if `b` divides `a`, then `a / b · b = a`. At `b = 0` paper says nothing, since `a / 0` has no value. Here is the law at `b = 0` in Lean, from `demos/HalvingGuard.lean`:

```lean
theorem quotient_at_zero (a : Nat) (h : 0 ∣ a) : a / 0 * 0 = a := by
  omega
```

It builds. Apply the rule. Paper makes no claim here, so the question is whether Lean's statement claims anything false. Its hypothesis `0 ∣ a` (read "0 divides a", typed `\mid`) says that `a` is 0 times some number, so `a` is 0:

```lean
theorem zero_dvd_forces_zero (a : Nat) (h : 0 ∣ a) : a = 0 := by
  omega
```

So at `b = 0` the statement speaks only about `a = 0`, where it says `0 / 0 * 0 = 0`, and `0 / 0 * 0` evaluates to {{fact 12-honest-statements/demos/HalvingGuard#zeroQuotient eval}}. It claims nothing false: harmless, and its hypothesis already does the guarding.
:::

### Rounding needs a guard too

`/` on `Nat` rounds down, so a paper law that relies on exact halves fails too. Twice the average of `a` and `b` is `a + b` on paper. Here is `average` from 01-03, and the identity without and with a guard:

```lean
/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

theorem double_average_fails : ¬ ∀ a b : Nat, 2 * average a b = a + b := by
  intro h
  have h01 := h 0 1
  contradiction

theorem double_average (a b : Nat) (h : 2 ∣ a + b) : 2 * average a b = a + b := by
  unfold average
  omega
```

At a = 0 and b = 1 the half rounds down, and twice the half falls one short. The guard `2 ∣ a + b` keeps the identity where nothing is rounded away.

:::misconception M67 src=chapters/12-honest-statements/demos/HalvingGuard.lean
`n / 2` on `Nat` is not real division: it rounds down, so `(7 : Nat) / 2` is {{fact 12-honest-statements/demos/JunkValues#natSevenHalf eval}}. A paper identity that relies on exact halves holds in `Nat` only where nothing is rounded away, so it needs a guard such as `2 ∣ a + b`.
:::

Hand the unguarded identity to `omega` and read its answer.

:::read-the-error 12-honest-statements/demos/OmegaHalvingFails
- Lean underlines `omega`, on line {{fact 12-honest-statements/demos/OmegaHalvingFails first_error_line}}: "omega could not prove the goal". The statement is not proved.
- "A possible counterexample may satisfy the constraints" is followed by inequalities over letters. The `where` lines name each **atom**, an expression `omega` treats as an unknown number (`↑` is read "cast", the value as an integer): `c` is `b`, and `d` is `(a + b) / 2`, rounded down. `omega` has already added the negation of the goal, "twice the half is not `a + b`", and eliminated `a`. What is left still has solutions, such as `c = 1` and `d = 0`, so some input breaks the claim: here a = 0, b = 1, where twice the average is {{fact 12-honest-statements/demos/HalvingGuard#twiceHalf eval}}, not 1.
- The cause is that `/` rounds down. The tactic is not weak; the statement is false (`double_average_fails`).
- The fix is the guard `2 ∣ a + b`. When `omega` fails on a statement with `/`, `%` or `-`, look for a missing guard first.
:::

:::lean src=chapters/12-honest-statements/demos/JunkValues.lean
Junk values are theorems, not accidents of `#eval`: `seven_div_zero` and `zero_sub_one` prove `(7 : Nat) / 0 = 0` and `(0 : Nat) - 1 = 0` by `decide`. Proofs may use them like any other fact.
:::

### Audit row 4: junk

The audit checklist of {{lesson 12-06}} has one row from this lesson. **Junk: is every junk input guarded or harmless?** For every `/`, `%` or `-` in a statement, and every function that can meet `[]`, find the inputs that reach a junk value and apply the paper-reading rule there. False or misleading: cure it in one of two ways. Add a guard, as `withdraw_conserves` does. Or change the result type, as `tryWithdraw` does with `none`.

:::fold Write something before opening: a teammate states `∀ a b : Nat, a - b + b = a`. Which inputs hit a junk value, which outcome of the paper-reading rule is it, and which guard repairs it?
Every input with b larger than a: `a - b` stops at 0, and adding b gives b, not a. At those inputs the statement is false, so it is the first outcome; the table shows it at a = 3 and b = 5. The guard is `b ≤ a`. Lean's library states the law with exactly that guard:

```lean
/-- info: Nat.sub_add_cancel {n m : Nat} (h : m ≤ n) : n - m + m = n -/
#guard_msgs in
#check Nat.sub_add_cancel
```
:::

:::paper
Claim: if a + b is even, then twice the average of a and b, rounded down, is a + b. Proof. Since a + b is even, a + b = 2k for some natural number k. Half of 2k is k exactly, so rounding down changes nothing, and the average is k. Twice k is 2k, which is a + b. The hypothesis is used once, to write the sum as 2k. Without it, a + b = 2k + 1, the half rounds down to k, and 2k falls one short.
:::

:::not-proved
`withdraw_conserves` and `double_average` say nothing about the inputs their guards rule out; that is the design, not a gap. They describe `Nat` arithmetic, not a bank's ledger: no concurrent withdrawals, no audit trail, no rounding policy. The guard `amt ≤ bal` is an assumption about the caller, and nothing here shows that any caller checks it. The axiom list of `examples/GuardedStatements.lean` is {{fact 12-honest-statements/examples/GuardedStatements axioms}}, and each witness checks one input.
:::

:::from-code
Many languages answer "no answer" with a sentinel: `-1` from a search, `null` from a lookup, `NaN` from a floating-point division. A sentinel is a junk value the type cannot tell apart from a real answer. `Option`, the result type of `tryWithdraw` in {{lesson 12-01}}, puts the guard into the type instead: `tryWithdraw` returns `none` when the balance is short, so no caller can mistake a refusal for a balance of 0. The Core exercise `12-03-ex2` proves that it pays and refuses when it should.
:::

:::from-math
The mathematics library makes the same design choice for the real numbers: `x / 0` is `0`, so its law `x / x = 1` carries the hypothesis `x ≠ 0`, and the law without it is false at `x = 0`. The three facts, proved against Mathlib: {{live 12-honest-statements/live/RealQuotient}} Buzzard's FAQ, linked in "The design", explains why, and {{lesson 31-04}} works with it in the math package. The paper-reading rule carries over unchanged: at a zero divisor, compare what the statement says with what paper says.
:::

## IN YOUR EDITOR

Open `chapters/12-honest-statements/examples/GuardedStatements.lean` and put the cursor at the end of the line `have h0 := h 0` in `div_self_fails`, the refutation from "The design". The Infoview shows:

:::state 12-honest-statements/examples/GuardedStatements@s2 after

`h0` is the unguarded law at the input 0, where its left side is junk. Lean can evaluate `h0` and finds it false, so `contradiction` closes the goal on the next line. Now put the cursor at the end of the `unfold average` line in `double_average`:

:::state 12-honest-statements/examples/GuardedStatements@s6 after

The guard `h` sits in the context, above the goal, and `omega` uses it. Delete `(h : 2 ∣ a + b)` from the statement and `omega` fails as it did in the read-the-error block. The witness `double_average_witness` at the end of the file fails too, because it still passes a proof of the guard that the statement no longer asks for. Put the guard back before you go on.

Check the file, then this lesson's exercises, from the repository root:

```sh
./prove check chapters/12-honest-statements/examples/GuardedStatements.lean
./prove check 12-03
```

The file reports this:

:::expected 12-honest-statements/examples/GuardedStatements

## PRACTICE

**Warm-up** (`12-03-ex1`, 5 minutes): one more property of `withdraw`, first with its guard and then without it. A worked proof is your model. Browser version: {{live 12-honest-statements/exercises/03-ex1-guard-the-withdrawal/GuardedWithdraw}}

**Core**, in two lens variants; do either (8 minutes each).

- `12-03-ex2` (code): `tryWithdraw` keeps the guard in its result type. Prove that it pays when the balance is enough and refuses when it is not. Browser version: {{live 12-honest-statements/exercises/03-ex2-refuse-or-pay/TryWithdraw}}
- `12-03-ex2m` (math): the difference `a - b` on `Nat` is not a distance; the sum of the two truncated differences is. Prove which metric laws hold. Browser version: {{live 12-honest-statements/exercises/03-ex2m-a-distance-on-nat/NatDistance}}

**Off the clock.** `12-03-st` asks you to read the proof state of a teammate's attempt at the average claim on the empty list, and to name the junk value and the guard. The chapter's mixed item, `12-mx`, asks you to prove a property of the chapter's insertion sort for every list.

:::exercises

## EXPLAIN IT

Open `chapters/12-honest-statements/NOTES.md` (run `./prove notes 12` first if it does not exist yet) and answer the three prompts under 12-03, about the Core exercise you did (`12-03-ex2` or `12-03-ex2m`). For the second prompt, name the guard or the definition that, if removed, makes a statement false at a junk input.

Compare your answers with "12-03 check your explanation" in `chapters/12-honest-statements/HINTS.md`.

## CARDS

```card
id: 12-03-a
q: At a junk input, how does the paper-reading rule decide whether a statement needs a guard? Give an example of each outcome.
a: Compare what the statement says there with its paper reading (over ℤ or ℚ, or "paper says nothing"). False in Lean: add a guard (`a / a = 1` at `a = 0`). True in Lean but false on paper: it holds only through the junk value and misleads; add a guard or change the type (`bal < amt → withdraw bal amt = 0`, where paper's 20 − 100 is −80, not 0; its cure is `tryWithdraw`). True on paper too, or paper says nothing and the statement claims nothing false: harmless (`withdraw bal amt ≤ bal`; `a / 0 * 0 = a` given `0 ∣ a`).
```

```card
id: 12-03-b
q: Why does Lean's `a / a = 1` need a hypothesis such as `0 < a` or `a ≠ 0`, and why is that guard a feature rather than a weakness?
a: Division is total, so `0 / 0` has a value, the junk value 0, and the law is false at 0. The guard removes only the inputs where paper says nothing, and it writes the unspoken "for a ≠ 0" into the statement, where you can see which inputs the theorem covers. In exchange, no proof ever meets an exception.
```
