---
id: 05-05
title: Vacuous truth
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
lab: truth-table
lab_model: 05-connectives/vacuous-truth
figures: [I48]
recall: [05-03-b, 05-04-a, 03-03-a]
skills: [reading-goals, intent, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards: one from {{lesson 05-03}} on what a proof of `False` lets you do, one from {{lesson 05-04}} on the two directions inside an "if and only if", and one from 03-03 on what a green build with a `sorry` warning does and does not tell you. This lesson needs the first and the last of these most.

## COMMIT

This lesson introduces no new tactic. It is about what a green check means. Here is a theorem about the share policy, the running example of this chapter. A user is suspended (`hSuspended`), can edit (`hEdit`), and suspended users cannot edit (`suspendRule`). The theorem concludes that the user can delete. The symbol `¬` is read "not" (type `\not`).

```lean
theorem suspended_can_delete (suspended canEdit canDelete : Prop)
    (hSuspended : suspended) (hEdit : canEdit)
    (suspendRule : suspended → ¬canEdit) : canDelete := by
  exact absurd hEdit (suspendRule hSuspended)
```

```commit
id: a
kind: choice
prompt: Lean checks this file. What happens?
choice: x | It builds, with no error and no warning at all. | correct
choice: y | An error: nothing in the proof is about deletion. | misc=M20
choice: z | It builds, with a warning that the hypotheses clash. | misc=lean-warns-on-clash
feedback: x | Right. The proof is correct, and the theorem is true. The lesson is about why that is less good news than it sounds.
feedback: y | Look at the proof again: `absurd` from 05-03 takes a proof of `canEdit` and a proof of `¬canEdit` and returns a proof of any goal at all. Nothing about deletion is needed, and Lean asks for nothing more.
feedback: z | Lean never checks that hypotheses can hold together. It checks that the proof proves the statement as written. Whether the statement describes anything that can exist is your check, not Lean's.
```

```commit
id: b
kind: choice
prompt: You know a rule `p → q`. Which formula is true however `p` and `q` are chosen: A, `(p → q) ∧ ¬q → ¬p` ("q fails, so p fails"), or B, `(p → q) ∧ ¬p → ¬q` ("p fails, so q fails")?
choice: y | B only: without p the rule never fires, so q cannot hold. | misc=contrapositive-is-inverse
choice: z | Both: each one negates the two sides of the rule. | misc=contrapositive-is-inverse
choice: x | A only: if q fails, p cannot hold, or the rule would give q. | correct
choice: w | Neither: a rule says nothing once a side is false. | misc=M20
feedback: x | Right. The lab shows A true in every row and B false in one: p false, q true.
feedback: y | "The rule never fires" is right, and it is the reason B fails: when p is false the rule says nothing about q, so q may still be true. The row p false, q true breaks B.
feedback: z | Negating both sides is not enough; A also swaps them. B keeps the order and breaks in the row p false, q true. {{lesson 05-06}} names the two: A uses the contrapositive, B is the inverse.
feedback: w | A false side does not switch a formula off. Every row gets a value, and in rows where p is false, `p → q` is true; that is this lesson's subject.
```

## LAB

:::lab truth-table model=05-connectives/vacuous-truth caption="What you're looking at: truth tables of implications, computed in your browser; each verdict is re-checked in Lean by decide on Booleans."
Read the formulas one at a time. For each, cover the last column and predict it from the premise column first. Three formulas are not true in every row: find the row that breaks each, and keep the last one, the inverse, for 05-06.
:::

:::reveal a
It builds, with {{fact 05-connectives/demos/Vacuous errors}} errors and {{fact 05-connectives/demos/Vacuous warnings}} warnings. The file `demos/Vacuous.lean` holds this theorem and two more like it. Here is the output of `./prove check` on that file:
:::

:::built-but 05-connectives/demos/Vacuous prompt="The file built green with no warning. What does that tell you about suspended users and deletion?"
Nothing. The hypotheses say that this user is suspended, that this user can edit, and that suspended users cannot edit. No user satisfies all three, so the theorem describes nobody. Its conclusion was never needed: {{name absurd}} turned the clash into a proof of `canDelete`, and it would have turned it into a proof of `¬canDelete` equally well. A green build tells you the proof proves the statement. It does not tell you the statement is about anything.
:::

:::misconception M20 src=chapters/05-connectives/demos/Vacuous.lean
A theorem whose hypotheses can never all hold is called **vacuous**, and it is true. That is correct logic, not a corner Lean gets wrong. The defence is not a smarter checker; it is a habit you run yourself: find one concrete case in which every hypothesis holds.
:::

:::reveal b
A only. In the lab, `(p → q) ∧ ¬q → ¬p` is true in every row. `(p → q) ∧ ¬p → ¬q` is false in one row, p false and q true: the rule holds (its premise is false), `¬p` holds, and `¬q` fails. In the share policy, with `p` as "editor" and `q` as "can edit", that row is an owner who is not an editor and can still edit.
:::

## REASON

If you picked "an error", you expected Lean to notice that the proof says nothing about deletion. If you picked "a warning", you expected Lean to notice that the hypotheses clash. Both are reasonable hopes, and Lean does neither. To see why, build the idea from what you already know.

A proof of `p → q` is a function: give it a proof of `p` and it returns a proof of `q` (03-02). In {{lesson 05-03}} you met `False`, a proposition with no constructors: there is no way to build a proof of it. So a function from proofs of `False` can never be called, and it may promise to return anything. {{name False.elim}} is that function: it turns `h : False` into a proof of any goal.

:::familiar code
If you program, this is a function whose argument type has no values: the type checker accepts any return type, because the body can never run.
:::

Here is the smallest case: from `False`, conclude `1 = 2`.

```lean
theorem false_implies_one_eq_two : False → 1 = 2 := by
  intro h -- @at s1 -- @safe
  exact False.elim h -- @at s2 -- @safe
```

After {{tactic intro}}, the context holds `h : False` and the goal is `1 = 2`. Nobody will ever supply that `h`, and {{tactic exact}} uses it anyway. Both steps are SAFE. The theorem is true, and it tells you nothing about `1` or `2`: to use it you would have to hand it a proof of `False`.

:::lab proof-theater model=05-connectives/examples/VacuousTruth caption="What you're looking at: the proof from False, one tactic at a time, with Lean's own goals; then the edit rule from 05-02 and the witness for it."
:::

The same thing happens whenever hypotheses clash, even when none of them is `False` on its own. In `suspended_can_delete`, `suspendRule hSuspended` is a proof of `¬canEdit`, which is `canEdit → False`, and `hEdit` is a proof of `canEdit`. Feed one to the other and you have a proof of `False`. From there, {{name absurd}} or {{name False.elim}} finishes any goal.

### Truth tables: what the arrow promises

A **truth table** judges a formula by trying every way to make its letters true or false and computing the formula's value in each row. A formula that is true in every row is a **tautology**. The lab at the top of this lesson is one.

Read the rows of `p → q`. It is false in one row only: p true and q false. That is the one way to break the promise "if p, then q": a promise is broken only when its condition is met and its result is not delivered, and when p is false the promise is never called on. Now read `(p → q) → q`, "if the rule holds, then q". It is not a tautology: in the row where p and q are both false, the rule holds and q does not. That row is the demo of {{lesson 05-01}} with nobody signed in.

:::familiar math
Why that convention? Take a theorem you believe: for every natural number `n`, if `4 ∣ n` then `2 ∣ n`. At `n = 3` the premise `4 ∣ 3` is false. If that instance counted as false, the theorem would be false, and so would every "for all `n`, if … then …" with an `n` that misses its premise. Vacuous truth is what lets a conditional theorem be true.
:::

Keep the two tools apart. A truth table judges a formula about the values true and false; Lean checks a proof. (Lean also re-checks each verdict of the lab by `decide` on the Booleans, but that checks the table, not a proof about propositions.) Anything Lean proves from these connectives, with or without the classical axiom, is a tautology (soundness); without the axiom, the converse fails, and {{lesson 05-06}} shows where: `p ∨ ¬p`.

:::figure I48 caption="What you're looking at: the truth table of False → q beside a picture of its proof, one function from the empty box; the proof builds a term the kernel checks." misread="a truth table is a Lean proof"

```lean
theorem false_implies (q : Prop) : False → q := by
  intro h
  exact False.elim h
```

The table checks two rows of values. The proof, `false_implies` from `demos/Vacuous.lean`, builds one term whose type is `False → q`, and the kernel checks it once, for every proposition `q`, including statements about every natural number that no table can evaluate. The tactic that checks rows is `decide` ({{lesson 01-05}}, or {{lesson 01-00}} on the fast lane); decision procedures in general are {{lesson 03-01}}'s subject, with more in chapter 10.

### Two theorems about nobody

The same shape appears in code and in mathematics: a clash among hypotheses proves a conclusion that has nothing to do with them.

:::two-handed code name="the suspended deleter"
`suspended_can_delete` from `demos/Vacuous.lean` concludes `canDelete` from three facts about editing.

```lean
theorem suspended_can_delete (suspended canEdit canDelete : Prop)
    (hSuspended : suspended) (hEdit : canEdit)
    (suspendRule : suspended → ¬canEdit) : canDelete := by
  exact absurd hEdit (suspendRule hSuspended)
```

In a real system these facts come from different places: a session table says the user is suspended, a cached permission says they can edit, and the policy file says suspended users cannot. Together they describe a user who does not exist, so every theorem about "this user" goes through.
:::

:::two-handed math name="the parity clash"
`parity_clash` from the same file concludes `n = 7` from "`n` is even" and "`n` is not even".

```lean
theorem parity_clash (n : Nat) (hEven : 2 ∣ n) (hNotEven : ¬ 2 ∣ n) : n = 7 := by
  exact absurd hEven hNotEven
```

No natural number is both even and not even, so the theorem is about no number at all; the same proof gives `n = 8`. In a long argument the clash hides in a hypothesis inherited from a lemma three pages back.
:::

:::lean src=chapters/05-connectives/demos/Vacuous.lean
Lean does not check that a theorem's hypotheses can all hold. `demos/Vacuous.lean` builds with {{fact 05-connectives/demos/Vacuous warnings}} warnings, even though no case satisfies the hypotheses of any of its theorems.
:::

A specification is a list of assumptions and a conclusion. If the assumptions contradict each other, every proof about it passes and none promises anything. Chapter 12 returns to this, and this lesson's AI item shows an assistant's "safety proof" with exactly this flaw.

### The witness

The defence is a **witness**: one concrete case in which every hypothesis holds. Why does one case settle it? If the hypotheses together implied `False`, then putting the witness's values into the theorem would give a proof of `False` with nothing assumed, and no such proof exists. So a theorem with a witness is about at least one real case.

In this chapter the theorems are about **atoms**: letters such as `owner` or `p` that stand for a whole proposition the proof never looks inside. You build a witness by choosing a proposition for each atom, `True` or `False`, and a number for each numeric variable, and then applying the theorem to those values. Lean puts the values into every hypothesis, and you prove each hypothesis at those values; for these closed statements, `decide` evaluates it. Here is the witness for `edit_of_role` from {{lesson 05-02}}, with `owner := True`, `editor := False` and `canEdit := True`:

```lean
theorem edit_of_role_witness : True :=
  edit_of_role True False True (by decide) (by decide) (by decide)
```

The three `(by decide)` are the three hypotheses, in order, after the substitution:

| Hypothesis | After the substitution | Holds? |
|---|---|---|
| `ownerRule : owner → canEdit` | `True → True` | yes |
| `editorRule : editor → canEdit` | `False → True` | yes |
| `h : owner ∨ editor` | `True ∨ False` | yes |

The witness's own statement is the theorem's conclusion after the same substitution: `canEdit` becomes `True`, so the witness is stated `: True`.

So `edit_of_role` describes at least one assignment of the roles: an owner who is not an editor and can edit. That is not a proof that the policy is right; it is evidence that the theorem is about something. Every graded item in this chapter whose hypotheses can hold has a witness, and the check proves it. In the exercises, the witness applies the theorem at the values, and each hypothesis that remains is proved there (in this lesson's Core, by you). The gate's hidden witness proves the shared hypotheses at the values directly, because it covers several laws at once. Chapter 06 writes the same check with `∃`.

:::fold Write something before opening: a teammate's theorem has five hypotheses and it builds. What one check would you run before you trust it?
Look for a witness: values for its variables that make all five hypotheses true at once. If you find one, the theorem says something about at least that case. If every attempt fails, stop looking for values and try to prove `False` from the hypotheses instead. A proof of `False` settles it: the theorem is vacuous.
:::

Here is the witness hunt for both theorems of the pair, and what Lean said.

:::read-the-error 05-connectives/demos/WitnessFails
- Each witness applies one vacuous theorem to chosen values, with one `decide` per hypothesis. Lean underlines the `(by decide)` that fails, and the message names the hypothesis after the substitution.
- What you gave: for the suspended deleter, every condition `True`; for the parity clash, `n = 4`. What Lean found: it evaluated that hypothesis and decided it is false.
- Which hypothesis broke: with every condition `True`, the rule becomes `True → ¬True`, which is false. With `n = 4`, `¬ 2 ∣ 4` is false.
- The real cause is not the values. Any other choice fails too. `hSuspended` and `hEdit` force `suspended` and `canEdit` to be `True`, and then the rule fails; for any `n`, one of `2 ∣ n` and `¬ 2 ∣ n` is false. When every witness attempt fails, the next move is to prove `False` from the hypotheses, as the Core exercise asks.
:::

:::lean src=chapters/05-connectives/demos/WitnessFails.lean
`decide` evaluates a closed statement built from `True`, `False`, `∧`, `→`, `¬` and divisibility between numerals. When the statement is false, it reports so, and the theorem fails to build.
:::

:::paper
Assume `n` is even and `n` is not even. These two assumptions contradict each other, so together they give a proof of a contradiction, and from a contradiction any statement follows, including `n = 7`. This is correct logic. It is useless as a fact about `n`, because no number satisfies the assumptions.
:::

:::not-proved
`parity_clash` proves nothing about any number, because no `n` satisfies both `hEven` and `hNotEven`; `suspended_can_delete` proves nothing about any user. A green build does not show that a theorem's hypotheses can hold together; a witness does, cheaply. This lesson's witnesses each check one case, by `decide` on closed statements, so they trust the kernel's evaluation of those. A witness shows the hypotheses are consistent, not that they are the rules you meant.
:::

:::from-code
A test whose setup requires an impossible state, or a property test whose precondition rejects every input, passes without checking anything. A witness is the habit of asking for one input that reaches the assertion.
:::

:::from-math
"Every natural number `n` with `n < 0` is prime" is true for the same reason: no `n` meets the premise, so the statement says nothing. You already check that a definition's hypotheses are satisfiable. A witness is a model of the hypotheses, and by soundness a theory with a model proves no contradiction; Lean makes that check explicit.
:::

:::deeper
Could Lean warn about vacuous hypotheses? It would have to decide, for each theorem, whether `False` follows from them, which is itself theorem proving and, once hypotheses quantify over numbers, undecidable (`CONCEPTS.md`, 05-05). So the course makes the check a habit. Where an exercise lists a witness in its `check.toml`, `./prove check` requires it to be proved; the supplied `apply` line ties it to the theorem.
:::

## IN YOUR EDITOR

Open `chapters/05-connectives/examples/VacuousTruth.lean` and put the cursor at the end of the `intro h` line of `false_implies_one_eq_two`. The Infoview shows:

:::state 05-connectives/examples/VacuousTruth@s1 after

The goal is `1 = 2`, and the only hypothesis is `h : False`. Nothing here can prove `1 = 2` directly, and nothing needs to. Then hover over each `(by decide)` in `edit_of_role_witness` to see which hypothesis it proves.

Check this lesson's exercises from the repository root:

```sh
./prove check 05-05
```

A passing file reports this:

:::expected 05-connectives/examples/VacuousTruth

## PRACTICE

**Warm-up** (`05-05-ex1`, 5 minutes): two proofs from hypotheses that clash, after one worked for you. Browser version: {{live 05-connectives/exercises/05-ex1-proofs-from-nothing/FromNothing}}

**Core**, in two lens variants; do either (8 minutes each). Each asks you to prove a clash and then finish the witness for a corrected theorem: the check applies the theorem at the values, and you prove each hypothesis that remains.

- `05-05-ex2` (code): four facts about a locked account in the share policy. Browser version: {{live 05-connectives/exercises/05-ex2-catch-the-clash/PolicyClash}}
- `05-05-ex2m` (math): two facts about a divisor of 3; the corrected statement drops the parity demand, lets the multiple vary and bounds the divisor. Browser version: {{live 05-connectives/exercises/05-ex2m-a-hidden-divisor-clash/DivisorClash}}

**Off the clock.** `05-05-st` asks you to read the proof state of `demos/HiddenClash.lean`, where `exfalso` is a CHOICE that is harmless here, and then prove the clash it hides. The AI item `05-ai2` (in `ai/2-vacuous/`) gives you an assistant's "proof" that a suspended session can never write, and asks for a verdict with evidence; its second step is a witness hunt in the shape of this lesson's.

:::exercises

## EXPLAIN IT

Open `chapters/05-connectives/NOTES.md` (run `./prove notes 05` first if it does not exist yet) and answer the three prompts under 05-05, about the Core exercise you did (`05-05-ex2` or `05-05-ex2m`). For the third prompt, say what the witness covers and what it leaves out.

Compare your answers with "05-05 check your explanation" in `chapters/05-connectives/HINTS.md`.

## CARDS

```card
id: 05-05-a
q: A theorem with contradictory hypotheses builds. Is that a Lean bug?
a: No. The theorem is vacuously true: it is correct and it says nothing. A witness, a case in which every hypothesis holds, is the cheap way to show that the hypotheses can hold.
```

```card
id: 05-05-b
q: How do you write a witness for `thm (p q : Prop) (h1 : …) (h2 : …) : …` in this chapter, and what is its statement?
a: Apply the theorem to chosen values, `thm True False (by decide) (by decide)`: Lean substitutes the values into every hypothesis, and each `decide` proves one of them. State the witness as the theorem's conclusion with your values put in.
```
