---
id: 05-01
title: Implication and conjunction
minutes: 41
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [obtain]
constructs: [h.1, h.2, ∧, And.intro, Nat.instDvd]
requires: []
lens: both
lab: proof-theater
lab_model: 05-connectives/examples/AndSwap
figures: [I9, I168]
recall: [04-03-a, 04-02-a, 03-02-a]
skills: [reading-goals, intent]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back from earlier lessons: what `apply` does to a goal, which goal a tactic acts on when several are open, and what a proof value is. Answer each one in your head before you turn it over. Recall is never required, and the site shows only the cards that are due for you.

## COMMIT

Two things wait at the end of this chapter. In {{lesson 05-05}} a theorem about the share policy builds with no error and no warning, and it says nothing at all, because its hypotheses can never hold together. In the chapter's review, a teammate's three-line proof leaves one goal open, because one `apply` asked for more than the teammate saw. Both traps are made of the connectives this chapter teaches, "implies", "and", "or" and "not". If you write specifications for code, these are the words they are made of.

This chapter takes every connective in turn and asks three questions about it. How do you **state** it: write it and read it aloud? How do you **prove** it, when it is the goal? How do you **use** it, when someone hands you a proof of it as a hypothesis? This lesson answers all three for the two connectives you met in {{lesson 03-02}}: implication and conjunction.

The code examples come from the share policy of a document-sharing service: the rules that decide who may view, edit or delete a document. Each fact about a request is a proposition, such as `signedIn` ("the user is signed in"), `editor` ("the user is an editor of this document") or `canEdit` ("the user may edit it"). Each rule of the policy is a hypothesis that connects them. The math examples use divisibility of natural numbers.

The symbols in this lesson, with the way to read them aloud and to type them:

| Symbol | Read it as | Type it |
|---|---|---|
| `→` | "implies" | `\to` |
| `∧` | "and" | `\and` |
| `⟨ ⟩` | "angle brackets": build a pair, or take one apart. They are not parentheses: `( )` builds a pair of data, and Lean refuses it here (REASON shows the message) | `\<` and `\>` |
| `∣` | "divides" (a vertical bar, not the key above Enter) | `\mid` |

Two predictions. You can answer both from chapters 03 and 04, or from everyday sense.

```commit
id: a
kind: choice
prompt: The share policy gives you `rule : signedIn ∧ editor → canEdit`. The goal is `canEdit`, and the context holds nothing else. You type `exact rule`. What happens?
choice: x | It closes the goal: the rule ends in `canEdit`, which is the goal. | misc=M14
choice: z | The goal becomes `signedIn ∧ editor`, the condition of the rule. | misc=M28
choice: y | A type mismatch: `rule` still needs a proof of `signedIn ∧ editor`. | correct
feedback: x | The rule is a function. It gives you `canEdit` only once you hand it a proof of `signedIn ∧ editor`, and nothing in this context proves that.
feedback: y | Right. `rule` is a function waiting for its argument, and `exact` wants a finished proof of `canEdit`.
feedback: z | That is what `apply` does. `exact` must close the goal now, with a term whose type is exactly the goal, and the type of `rule` is not `canEdit`.
```

```commit
id: b
kind: choice
prompt: The context holds `h : p ∧ q`, and the goal is `q`. Which first move makes progress?
choice: x | `constructor`, because a goal with `∧` in sight is split with `constructor`. | misc=prove-use-same
choice: y | Take the second half out of `h` (Lean writes it `h.2`) and hand it over. | correct
choice: z | `exact h`, because `h` already holds a proof of `q` inside it. | misc=and-one-side
feedback: x | `constructor` proves an `∧` that sits in the goal. Here the `∧` sits in a hypothesis, and the goal `q` has no `∧` at all, so there is nothing for `constructor` to split.
feedback: y | Right. A hypothesis is used with a different move from the one that proves it. You take the half you need out of the pair.
feedback: z | `h` is a proof of `p ∧ q`, a pair. The goal asks for a proof of `q`, one half. `exact` wants a term of exactly the goal's type, so you have to take the half out first.
```

## LAB

<!-- lint-allow: steps-no-theater reason=the demo fails on purpose to show the message; the page's Proof Theater steps through AndSwap, a different proof -->
:::steps 05-connectives/demos/ArrowIsNotHence
Commit a, as Lean ran it (`demos/ArrowIsNotHence.lean`): the goal before `exact rule`, and the message Lean attaches to that step. Which part of the message names what you gave, and which names what the goal wanted?
:::

:::lab proof-theater model=05-connectives/examples/AndSwap caption="What you're looking at: and_swap one tactic at a time, with Lean's own goals and a badge on each step. Step with Next and Previous (or the arrow keys)."
Turn on predict mode. Before each step, commit to the number of goals Lean will show after it, then step and compare. Watch what each step does to the context (the hypotheses above the line) and what it does to the goal (the target below it). After `obtain`, how is the half `q` used?
:::

Every step of `and_swap` carries SAFE, the circle; {{lesson 04-03}} defines it and the other badge, CHOICE, the diamond.

:::from-math
Proof theory calls a rule *invertible* when its premises follow from its conclusion, so applying it backwards never loses provability; SAFE moves are the invertible ones. Patrick Massot asks students to classify proof steps the same way, into "safe reversible steps that require no initiative and risky irreversible steps that require some creativity" (*Teaching Mathematics Using Lean and Controlled Natural Language*, ITP 2024, LIPIcs 309, §2, [doi:10.4230/LIPIcs.ITP.2024.27](https://doi.org/10.4230/LIPIcs.ITP.2024.27)).
:::

:::fold Write something before opening: every step of and_swap is safe. Is apply always safe?
No. `apply rule` replaces the goal by the rule's condition, and you pick the rule. In a state where that condition does not hold, the new goal is unprovable even though the old one was provable. So `apply` with a rule or a lemma is usually a CHOICE. Taking a conjunction apart loses nothing in any state, so it is SAFE.
:::

:::reveal a
Lean refuses `exact rule` with a type mismatch. It prints this (the file is `demos/ArrowIsNotHence.lean`):

{{output 05-connectives/demos/ArrowIsNotHence}}

REASON reads this message line by line.
:::

:::misconception M14 src=chapters/05-connectives/demos/ArrowIsNotHence.lean
A proof of `A → B` asserts neither `A` nor `B`. It is a promise: hand it a proof of `A` and it hands back a proof of `B`. In the demo nobody hands `rule` a proof of `signedIn ∧ editor`, so the promise is never called on, and `canEdit` stays out of reach.
:::

:::reveal b
Take the half out. In `and_swap`, after `obtain` the halves have names, and the line `exact hq` hands the half `q` to the goal `q`. `constructor` appears too, but on the goal `q ∧ p`: it proves a pair. It does nothing to a pair that sits in a hypothesis. Here is the state before and after `obtain`, generated from the file:
:::

:::state 05-connectives/examples/AndSwap@s2 both

## REASON

### An arrow is a statement, not "hence"

If you picked "it closes the goal", you read `→` as "hence". In written mathematics, "A, hence B" asserts A and then concludes B. The arrow does neither. `A → B`, read "A implies B", is one statement: give me a proof of A, and I will give you a proof of B. It says nothing about whether A holds.

The trap in Lean is visual. A hypothesis `h : A → B` sits in the context beside plain facts such as `hSigned : signedIn`, and it looks like one more fact. It is a fact of a different kind: a conditional still waiting for its condition.

:::familiar math
You know this from conditional theorems. "If n is even, then n squared is even" holds for every natural number n, odd ones included, and for an odd n it tells you nothing. Nobody reads it as "n is even".
:::

{{lesson 03-02}} gave the rule that makes this precise: a proof of `A → B` is a **function** from proofs of A to proofs of B. So `rule : signedIn ∧ editor → canEdit` is a function. Its input type is `signedIn ∧ editor` and its output type is `canEdit`. Writing `exact rule` offers the function itself where Lean wants its output. Calling the function on an argument gives the output: if `hBoth` proves `signedIn ∧ editor`, then `rule hBoth` proves `canEdit`.

:::figure I9 caption="What you're looking at: the Curry–Howard table from 03-02; this chapter fills in the ∨, ¬ and ↔ rows." misread="`∃` in `Prop` is data you can extract"

The honest version of the demo adds the two hypotheses the rule needs:

```lean
theorem edit_of_signed_editor (signedIn editor canEdit : Prop)
    (rule : signedIn ∧ editor → canEdit)
    (hSigned : signedIn) (hEditor : editor) : canEdit := by
  apply rule -- @at e3 -- @choice
  exact ⟨hSigned, hEditor⟩ -- @at e4 -- @safe
```

On this page each line carries a badge. In the file, the line ends in a course label, a comment that Lean ignores: `@at e3` names the line, so the page can show the proof state there, and `@choice` or `@safe` gives the badge. `apply rule` works backwards: it replaces the goal `canEdit` by the rule's condition.

:::state 05-connectives/examples/EditCheck@e3 both

This step is labelled CHOICE: with a different rule, `apply` could leave a goal that nothing in the context proves (the read-the-state item 05-01-st has one). Here the condition is provable, so the choice is harmless, and `exact ⟨hSigned, hEditor⟩` builds the pair and closes the goal.

:::read-the-error 05-connectives/demos/ArrowIsNotHence
- Lean underlines the whole `exact rule` line, line {{fact 05-connectives/demos/ArrowIsNotHence first_error_line}} of the demo; the message names `rule`, the term it could not use.
- "has type `signedIn ∧ editor → canEdit`" is what you gave: the rule itself, a function.
- "is expected to have type `canEdit`" is what the goal wants: a proof of the conclusion.
- The real cause is not the tactic but the statement. Swap `exact` for `apply` and the goal becomes `signedIn ∧ editor`, as at the line `apply rule` above; but this demo has no `hSigned` or `hEditor`, so nothing proves it. A stuck proof can mean a wrong statement; the course comes back to this often.
:::

How can you be sure no tactic proves the demo's statement? Find a case where its hypotheses hold and its conclusion fails: nobody is signed in and nobody may edit. The rule holds, since it speaks only about signed-in editors, and `canEdit` is false. {{lesson 05-05}} explains why a false condition makes the rule hold.

### The state, prove, use grid

:::figure I168 caption="What you're looking at: the chapter's map, with this lesson's two blocks filled: the moves that prove each connective in the goal, and the moves that use it in a hypothesis." misread="the use tactic is the same as the prove tactic"

The grid is this chapter's map. This lesson fills the first two blocks; the dotted blocks name the lesson that fills each, and {{lesson 05-06}} shows the grid complete. To **prove** `p → q`, use `intro hp`: assume p under the name `hp`, then prove q. To **use** `h : p → q`, give it a proof of p, `h hp`, or work backwards with `apply h`. To prove `p ∧ q`, give both halves: `constructor`, `⟨hp, hq⟩` or {{name And.intro}}. To use `h : p ∧ q`, take the halves out: `h.1` and `h.2`, or {{tactic obtain}}. Nothing you type to prove a conjunction takes one apart.

### A conjunction is a pair

What is a proof of `p ∧ q`? Lean answers with `#print`, in `demos/PrintConnectives.lean`:

```lean
/--
info: structure And (a b : Prop) : Prop
number of parameters: 2
fields:
  And.left : a
  And.right : b
constructor:
  And.intro {a b : Prop} (left : a) (right : b) : a ∧ b
-/
#guard_msgs in
#print And
```

`#print And` asks Lean what `And` is. The comment between `/--` and `-/` is what Lean printed, and `#guard_msgs in` locks it in: the build fails if Lean ever prints something else. Every Lean output this course quotes is recorded that way or generated.

`And` is a **structure**: a type whose values each hold a fixed list of named parts, its **fields**. A value of `p ∧ q` holds a proof of `p` in the field `left` and a proof of `q` in the field `right`. The only way to build one is the **constructor** {{name And.intro}}, which takes both. There is no constructor that takes one half, so there is no way to build `p ∧ q` from `p` alone.

:::familiar code
A structure is a record, like a struct with two members; the fields are its members. Here the members are proofs.
:::

For a mathematician, the printout is a definition: a proof of `p ∧ q` is a proof of p together with a proof of q. Logicians call building one ∧-introduction ({{name And.intro}}) and taking it apart the two ∧-eliminations (the fields `left` and `right`). Nothing here is new mathematics; what is new is that Lean needs each step named.

The `#check` cards for the two library names this lesson uses:

```lean
/-- info: And.intro {a b : Prop} (left : a) (right : b) : a ∧ b -/
#guard_msgs in
#check And.intro

/-- info: And.left {a b : Prop} (self : a ∧ b) : a -/
#guard_msgs in
#check And.left
```

Read the first card as: give a proof of `a` and a proof of `b`, and get a proof of `a ∧ b`. The angle brackets `⟨hp, hq⟩` are shorthand for `And.intro hp hq`. Read the second as: from a proof of `a ∧ b`, get a proof of `a`. You write it `h.1`, read "the first half of h"; `h.2` is the second half. Functions that take one field out of a structure are called **projections**.

:::fold Write something before opening: you type exact (hp, hq) for the goal p ∧ q, with round brackets. What does Lean say?
Round brackets build a pair of data, the kind a program stores, so Lean asks for types where you gave proofs (`demos/ParensNotBrackets.lean`):

```lean
/--
error: Application type mismatch: The argument
  hq
has type
  q
of sort `Prop` but is expected to have type
  ?m.3
of sort `Type ?u.6` in the application
  (?m.4, hq)
-/
#guard_msgs in
theorem pair_with_parens (p q : Prop) (hp : p) (hq : q) : p ∧ q := by
  exact (hp, hq)
```

When a message says "of sort `Prop`" where it expected "of sort `Type`", look for round brackets. In a pattern they only group, so `obtain (hp, hq) := h` does not parse:

{{output 05-connectives/demos/ParensNotBrackets}}
:::

:::lean src=chapters/05-connectives/demos/PrintConnectives.lean
A conjunction is a structure with two fields, so `h.1` and `h.2` are its projections: `h.1` is the first field, `And.left`, and `h.2` is the second, `And.right`.
:::

:::math src=https://doi.org/10.1007/BF01201353
Natural deduction gives `∧` one introduction rule (from A and B, conclude A ∧ B) and two elimination rules (from A ∧ B, conclude A; from A ∧ B, conclude B). {{name And.intro}}, `h.1` and `h.2` are those three rules. Source: G. Gentzen, "Untersuchungen über das logische Schließen I", Mathematische Zeitschrift 39 (1935).
:::

### `obtain` takes the pair apart

`h.1` and `h.2` reach into the pair each time you need a half. {{tactic obtain}} takes the pair apart once and names both halves: `obtain ⟨hp, hq⟩ := h` removes `h : p ∧ q` from the context and adds `hp : p` and `hq : q`.

`obtain` on a conjunction is SAFE: in every state the two halves say exactly what `h` said, and `⟨hp, hq⟩` rebuilds it. After `obtain`, `constructor` splits the goal into its two halves and the two `exact` lines close them. Here is the state before and after `constructor`:

:::state 05-connectives/examples/AndSwap@s3 both

The tags `left` and `right` above the two goals are the names of the constructor's two arguments. Then Lean's own tree of goals for the whole proof. The small line under a goal lists the hypotheses its step added (+) and removed (−), so the `obtain` step shows the two halves arriving and `h` leaving:

:::tree 05-connectives/examples/AndSwap
:::

The same file proves `and_swap` twice more, as terms: `fun h => ⟨h.2, h.1⟩`, and `And.intro h.2 h.1` with `h` as a named hypothesis. A term proof has no steps, so it has no badges.

### One rule, two shapes

A rule with two conditions can be written with one paired condition, `p ∧ q → r`, or as two arrows, `p → q → r`, which takes the conditions one at a time. Programmers call the second form **curried**, after the logician Haskell Curry, and turning it back **uncurrying**. The edit check and the divisor chain show the idea, one in each lens.

:::two-handed code name="the edit check"
From the edit rule with one paired condition, prove the edit rule as two arrows:

```lean
theorem edit_curried (signedIn editor canEdit : Prop)
    (rule : signedIn ∧ editor → canEdit) :
    signedIn → editor → canEdit := by
  intro hSigned hEditor -- @at e1 -- @safe
  exact rule ⟨hSigned, hEditor⟩ -- @at e2 -- @safe
```
:::

:::two-handed math name="the mutual divisors"
Two natural numbers that divide each other are equal, written with one conjunction of hypotheses and then with two arrows. Both use the core lemma {{name Nat.dvd_antisymm}} of {{lesson 04-03}}. This is how a number theorist proves that two numbers are equal without computing either: show that each divides the other.

```lean
theorem eq_of_mutual (a b : Nat) : a ∣ b ∧ b ∣ a → a = b := by
  intro h -- @at d1 -- @safe
  obtain ⟨hab, hba⟩ := h -- @at d2 -- @safe
  exact Nat.dvd_antisymm hab hba -- @at d3 -- @safe

theorem eq_of_mutual_curried (a b : Nat) : a ∣ b → b ∣ a → a = b :=
  fun hab hba => Nat.dvd_antisymm hab hba
```

What does `a ∣ b` mean in Lean? On `Nat`, `a ∣ b` means "there is a `c` with `b = a * c`" (`∃` is read "there exists"; chapter 06 teaches it). The usual conventions at 0 follow: every number divides 0, and 0 divides only 0. `demos/PrintConnectives.lean` checks `5 ∣ 0`, `¬ 0 ∣ 5` and `0 ∣ 0` with `decide`, and the fold below shows the library's definition.
:::

:::deeper
The library's definition of `∣` on `Nat`, as `#print` shows it (`demos/PrintConnectives.lean`):

```lean
/--
info: @[instance_reducible] def Nat.instDvd : Dvd Nat :=
{ dvd := fun a b => ∃ c, b = a * c }
-/
#guard_msgs in
#print Nat.instDvd
```

Ignore the bracketed tag, the name `Nat.instDvd` and the wrapper `Dvd Nat`: they say how Lean attaches the symbol `∣` to `Nat`. What matters is the part after `dvd :=`, a function that takes `a` and `b` and returns the proposition "there is a `c` with `b = a * c`".
:::

Read `p → q → r` as "if p, then (if q, then r)". In the edit check, `intro hSigned hEditor` takes both conditions off the front of the goal, one after the other:

:::state 05-connectives/examples/EditCheck@e1 both

`p ∧ q → r` and `p → q → r` say the same thing. The edit check proves one direction of that for the edit rule, and both Core variants (05-01-ex2, 05-01-ex2m) prove the other. The mutual divisors prove one fact in both shapes with the same lemma. The paired form says "give me both at once"; the arrow form says "give me one, then the other".

:::lean src=chapters/05-connectives/examples/EditCheck.lean
`→` associates to the right: `p → q → r` is `p → (q → r)`. That is why `intro` can take the conditions one at a time, as the state at the line `intro hSigned hEditor` shows. `∧` and `∨` also associate to the right, so `p ∧ q ∧ r` is `p ∧ (q ∧ r)`; that is why a three-way "or" splits twice ({{lesson 05-03}}).
:::

:::paper
Let a and b be natural numbers that divide each other, say b = a · k and a = b · l. Then a = a · (k · l). If a = 0, then b = 0 · k = 0 = a. Otherwise k · l = 1, so k = 1 and b = a. The curried form is the same argument: assume a divides b; then assume b divides a; conclude as before.
:::

:::not-proved
`edit_curried` shows that the paired rule gives the curried rule, for any three propositions. It does not say that any user is signed in or is an editor, and it says nothing about the code of a real access check: here the atoms (the letters standing for whole propositions, such as `signedIn`) are bare propositions, not facts about a request. Its axioms: {{fact 05-connectives/examples/EditCheck axioms}}. `eq_of_mutual` is about `Nat` only: on `Int`, 2 and -2 divide each other and differ. It rests on the core library lemma {{name Nat.dvd_antisymm}}, and its axioms are {{fact 05-connectives/examples/MutualEqual axioms}}. That one comes with the library's divisibility, not from anything classical; {{lesson 05-06}} says why.
:::

:::from-code
A curried function `f : A → B → C` and a function of a pair `g : A × B → C` carry the same information; the edit check is one direction of that conversion, for proofs. `obtain ⟨hp, hq⟩ := h` is destructuring, like `const [hp, hq] = h`, except that the values are proofs and nobody runs them. In a real system the check is a function: the code Core of {{lesson 05-04}} proves theorems about one, `canEdit : Role → Status → Bool`, and `06-01-ex2` extends one to every user in a list.
:::

## IN YOUR EDITOR

Open `chapters/05-connectives/examples/AndSwap.lean` and put the cursor at the end of the `obtain` line. The Infoview shows this (the box names the line):

:::state 05-connectives/examples/AndSwap@s2 after

Check this lesson's exercises from the repository root:

```sh
./prove check 05-01
```

Before you fill any GAP, each exercise reports "starter state": the file is as shipped, which is what a new exercise should report, and the last line counts it under "in starter state", apart from "passed" and "not met". An exercise turns into "goal met: pass" only when you have filled every GAP and every check passes. Demo files that show an error report "as expected: error …": the error is the point of the demo, and Lean printed the error the demo promises.

For the example file itself, `./prove check chapters/05-connectives/examples/AndSwap.lean` prints:

:::expected 05-connectives/examples/AndSwap

The last line names the axioms the proofs depend on; here there are none. A file whose check passes is a green build: Lean checked every proof in it.

## PRACTICE

The **Warm-up** gives you a worked proof, then a faded one with one gap. The **Core** comes in two variants of the same skill, using a hypothesis that is a pair and building one: the code variant works on the share policy, the math variant on divisors of natural numbers. Do either; both count. The **read the proof state** item is off the clock: it shows the CHOICE from REASON going wrong. Each Core exercise ends with a supplied witness, a theorem that applies yours to concrete values; {{lesson 05-05}} explains why it is there.

Open them in your browser, without installing anything:

- Warm-up: {{live 05-connectives/exercises/01-ex1-take-a-conjunction-apart/AndPick}}
- Core, code: {{live 05-connectives/exercises/01-ex2-uncurry-the-edit-rule/EditRuleShapes}}
- Core, math: {{live 05-connectives/exercises/01-ex2m-paired-divisor-facts/PairedDivisorCore}}

:::exercises

## EXPLAIN IT

Run `./prove notes 05` once. It writes `chapters/05-connectives/NOTES.md` with the prompts for every lesson of this chapter, and it never overwrites your answers. Open that file and answer the three prompts under 05-01, about the Core exercise you did (`05-01-ex2` or `05-01-ex2m`).

Compare your answers with "05-01 check your explanation" in `chapters/05-connectives/HINTS.md`.

## CARDS

```card
id: 05-01-a
q: You have `h : p → q` and nothing else. Can you prove `q`?
a: No. `h` is a function waiting for a proof of `p`; without one, `q` is out of reach.
```

```card
id: 05-01-b
q: Two ways to take `h : p ∧ q` apart?
a: `h.1` and `h.2` (the first and the second half, called projections), or `obtain ⟨hp, hq⟩ := h`. Both are SAFE.
```
