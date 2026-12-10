---
id: 05-06
title: Contradiction, contrapositive and classical reasoning
minutes: 40
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [by_cases]
constructs: [Classical.em, Classical.byContradiction, mt, Classical.propDecidable, propext, Quot.sound, Classical.choice]
requires: []
lens: both
lab: proof-theater
lab_model: 05-connectives/examples/ClassicalMoves
figures: [I10, I51, I149, I166, I167]
recall: [05-05-a, 05-03-a, 03-04-a]
skills: [reading-goals, intent, evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back today: one from {{lesson 05-05}}, one from {{lesson 05-03}} and one from 03-04. Rate each one before you read on.

One fact from {{lesson 05-03}} carries most of this lesson, so here it is again. `¬p` (read "not p") is defined as `p → False`. A proof of "not p" is a function: give it a proof of `p`, and it returns a proof of `False`, the proposition that has no proofs at all.

## COMMIT

Every proof in this chapter so far has used the moves of {{lesson 05-01}} to {{lesson 05-05}}: take a hypothesis apart, build the goal piece by piece, split on how a hypothesis was made. Written mathematics uses two more arguments all the time. **Excluded middle** says that every proposition `p` holds or fails: `p ∨ ¬p`, read "p or not p". **Proof by contradiction** proves `p` by assuming `¬p` and reaching `False`. A proof is called **constructive** when it builds everything it claims from the pieces it was given, using excluded middle (or contradiction) only for propositions that a program can decide; a proof that uses them for any proposition is **classical**. Predict how Lean treats the two arguments.

```commit
id: a
kind: choice
prompt: Can Lean prove `p ∨ ¬p` (read "p or not p") for a proposition `p` it knows nothing about?
choice: x | No: Lean is constructive, so excluded middle is not allowed in it. | misc=M23
choice: z | Yes, by `decide`, because every proposition is true or false. | misc=M3
choice: y | Yes, with `Classical.em`; the axiom list then shows a classical axiom. | correct
feedback: x | Lean's core rules are constructive, but its library adds excluded middle as a theorem that rests on an axiom. Proof by contradiction is allowed. What you get in return is a record: the axiom shows up in the theorem's axiom list.
feedback: y | Right. The proof is one line, and `#print axioms` shows what it cost.
feedback: z | `decide` ({{lesson 01-05}}) needs a decision procedure for the proposition, a program that computes whether it holds ({{lesson 03-01}}). For a `p` Lean knows nothing about, there is no such program. "Every proposition is true or false" is the principle in question, not a computation.
```

```commit
id: b
kind: choice
prompt: `by_cases h : P` splits a proof into the case where `P` holds and the case where it does not. A proof splits on `3 ∣ n` (read "3 divides n") this way. Does it depend on a classical axiom?
choice: x | Yes: every case split on a proposition is classical. | misc=by-cases-always-classical
choice: y | No: whether 3 divides n can be computed, and `by_cases` uses that. | correct
choice: z | `by_cases` splits only on Boolean tests, not on statements like this. | misc=by-cases-only-bool
feedback: x | A split is classical only when nothing can compute which case holds. For divisibility of natural numbers, something can: the same decision procedure that lets `decide` check `3 ∣ 6`.
feedback: y | Right. The axiom list of such a proof has no `Classical.choice`.
feedback: z | A statement about numbers is a proposition like any other, and `by_cases` splits on any proposition. For this one it does not even need the classical axiom.
```

## LAB

:::lab proof-theater model=05-connectives/examples/ClassicalMoves caption="What you're looking at: four moves that look alike, each with Lean's goals: a case split, a proof by contradiction, modus tollens, and a proof by contraposition."
Step through all four theorems of `ClassicalMoves.lean`. At each step, note which hypotheses appear and what the goal becomes. For each theorem, ask one question: did the proof ever need to know which side of a proposition holds, without a way to compute it? IN YOUR EDITOR asks you to check your answer against the axiom lists.
:::

:::reveal a
Yes. The library proves excluded middle for every proposition. The `#check` card of {{name Classical.em}}, from `demos/PrintConnectives.lean`:

```lean
/-- info: Classical.em (p : Prop) : p ∨ ¬p -/
#guard_msgs in
#check Classical.em
```

A theorem that uses it, and what `#print axioms` says about that theorem (both from `demos/AxiomFootprint.lean`; `#guard_msgs` locks the output in):

```lean
theorem excluded_middle (p : Prop) : p ∨ ¬p :=
  Classical.em p
```

```lean
/-- info: 'AxiomFootprint.excluded_middle' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms excluded_middle
```

The proof is one line. The cost is the middle name in the list, `Classical.choice`, and Lean prints it whenever you ask.
:::

:::misconception M23 src=chapters/05-connectives/demos/AxiomFootprint.lean
"Proof by contradiction is not allowed in Lean" is false. Classical reasoning is available: excluded middle is a theorem whose proof uses the axiom `Classical.choice`, and `#print axioms` (or `./prove axioms`) shows every theorem that depends on it. What Lean will not do is hide that dependency. The second half of this misconception, that classical choices are free inside programs, comes back in 32-04 and 41-03.
:::

:::reveal b
No. Here is the same proof shape, a proof by contraposition with `by_cases`, about arbitrary propositions `p` and `q` (`demos/AxiomFootprint.lean`):

```lean
theorem of_contrapositive_by_cases (p q : Prop) (h : ¬q → ¬p) : p → q := by
  intro hp
  by_cases hq : q
  · exact hq
  · exact absurd hp (h hq)
```

The same file proves it, line for line, about `3 ∣ n` and `6 ∣ n` (`dvd_of_contrapositive`, which REASON shows as the decided split). Only the version about arbitrary propositions depends on `Classical.choice`:

```lean
/-- info: 'AxiomFootprint.dvd_of_contrapositive' depends on axioms: [propext] -/
#guard_msgs in
#print axioms dvd_of_contrapositive
```

```lean
/--
info: 'AxiomFootprint.of_contrapositive_by_cases' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms of_contrapositive_by_cases
```

The list names Lean's three standard axioms. `propext` says that two propositions that imply each other are equal; it appears in the divisibility proof because the library's proofs about `∣` use it, and it does not make a proof classical. `Quot.sound` is about quotient types (chapter 41). `Classical.choice` is the only one of the three that marks a proof as classical ({{lesson 03-03}}).
:::

## REASON

If you picked "No: Lean is constructive", you had half of the story. Lean also provides the axiom `Classical.choice`, and its library proves excluded middle with it: classical arguments are available, and they leave a mark. If you picked "every case split is classical", you merged two situations that this section separates.

### Four moves that look alike

:::figure I149 caption="What you're looking at: the proof-patterns map from 03-04; the cards marked 05-02, 05-03 and 05-06 are this chapter's moves; 06-06 brings back the map for the counterexample card, 08-01 for induction." misread="contradiction and contrapositive are the same move"

Here is each move with its card from `demos/PrintConnectives.lean`.

**Proof by cases on a proposition.** The tactic {{tactic by_cases}} takes a proposition and a name: `by_cases hp : p` reads "split on whether `p` holds, and call the evidence `hp`". It splits the goal into {{fact 05-connectives/examples/ClassicalMoves#s1 goals_after}} goals, one for each answer to that question:

:::state 05-connectives/examples/ClassicalMoves@s1 after

The case tagged `pos` has `hp : p`; the case tagged `neg` has `hp : ¬p`. The move is SAFE: each new goal is the old goal with one more hypothesis. It behaves like `rcases` ({{lesson 05-02}}) on a proof of `p ∨ ¬p`. Lean builds the split from a decision procedure for `p` when one exists, and otherwise from `Classical.propDecidable`, which rests on `Classical.choice`:

```lean
/-- info: Classical.propDecidable (a : Prop) : Decidable a -/
#guard_msgs in
#check Classical.propDecidable
```

Read the card as "every proposition `a` has a decision procedure", a claim the axiom makes and no program can carry out.

**Proof by contradiction.** To prove `p`, show that `¬p` leads to `False`:

```lean
/-- info: Classical.byContradiction {p : Prop} (h : ¬p → False) : p -/
#guard_msgs in
#check Classical.byContradiction
```

As a tactic step, `apply Classical.byContradiction` replaces the goal `p` with a function type:

:::state 05-connectives/examples/ClassicalMoves@s4 after

`apply Classical.byContradiction` is its own kind of move ({{lesson 04-03}}), and it is SAFE: its new goal `¬p → False` is provable whenever `p` is (from `hp`: `intro hnp; exact hnp hp`), so nothing is lost. Then `intro hnp` assumes `¬p`, and the rest of the proof has to reach `False`. Proof by contradiction rests on excluded middle (the next section shows why), so it costs the same classical axiom.

**Modus tollens.** From `a → b` and `¬b`, conclude `¬a`:

```lean
/-- info: mt {a b : Prop} (h₁ : a → b) (h₂ : ¬b) : ¬a -/
#guard_msgs in
#check mt
```

The name comes from *modus tollens*, the Latin name for this rule. You have seen its proof: `not_editor_of_not_edit` in {{lesson 05-03}}. The lab's `modus_tollens` is that proof with the names removed: `intro hp`, then `exact hnq (hpq hp)`. It proves a negation, so `intro` does the work, and it needs no axiom (`demos/ClassicalMovesAxioms.lean` copies the lab's four theorems and pins their axiom lists):

```lean
/-- info: 'ClassicalMovesAxioms.modus_tollens' does not depend on any axioms -/
#guard_msgs in
#print axioms modus_tollens
```

**Proof by contraposition.** To prove `p → q`, prove `¬q → ¬p` instead ("we prove the contrapositive"). Modus tollens goes from a rule to its contrapositive; contraposition goes back, and that direction is classical:

```lean
theorem of_contrapositive (p q : Prop) (h : ¬q → ¬p) : p → q := by
  intro hp -- @at s8 -- @safe
  apply Classical.byContradiction -- @at s9 -- @safe
  intro hnq -- @at s10 -- @safe
  exact h hnq hp -- @at s11 -- @safe
```

```lean
/--
info: 'ClassicalMovesAxioms.of_contrapositive' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms of_contrapositive
```

Without the classical step, `h` and `hp` take you only to `¬¬q`: `demos/AxiomFootprint.lean` proves `(¬q → ¬p) → p → ¬¬q` with no axiom (`not_not_of_contrapositive`). The last step, from `¬¬q` to `q`, is double negation elimination, which the next section explains.

### Assume the opposite: two different moves

Two arguments start with "assume the opposite". To prove `¬p`, you assume `p` and reach `False`. To prove `p` by contradiction, you assume `¬p` and reach `False`. They look like mirror images.

:::fold Write something before opening: both moves "assume the opposite". Why does one need an axiom and the other not?
`¬p` is `p → False`. So proving `¬p` means writing a function from proofs of `p` to proofs of `False`, and assuming `p` is what `intro` does. Nothing extra is needed. Proving `p` from `¬p → False` is different: that hypothesis can only turn a refutation of `p` into `False`. It contains no proof of `p` to hand over. To get one, you need "either `p` or `¬p`", and then rule out `¬p`. That "either" is excluded middle.
:::

:::figure I166 caption="What you're looking at: proving ¬p is an arrow goal, so intro needs no axiom; proving p from ¬p → False finds no arrow and needs a classical principle." misread="both ways of assuming the opposite cost a classical axiom"

Mathematicians know the second move as double negation elimination: from "not not p", conclude p.

:::familiar math
Classical mathematics accepts double negation elimination without comment. Lean accepts it too, and records it.
:::

:::from-code
A function of type `¬p → False` does not put a value of type `p` in your hands. Proving `¬p` by `intro` is ordinary function writing; proving `p` by contradiction needs a principle that is not a program.
:::

### The de Morgan square

The de Morgan laws relate "not" with "and" and "or". For two propositions there are four:

| Law | In Lean, and the proof idea |
|---|---|
| `¬(p ∨ q) → ¬p ∧ ¬q` | no axiom: split the goal; each half is a negation |
| `¬p ∧ ¬q → ¬(p ∨ q)` | no axiom: assume `p ∨ q`, then split it |
| `¬p ∨ ¬q → ¬(p ∧ q)` | no axiom: assume `p ∧ q`, then split the hypothesis |
| `¬(p ∧ q) → ¬p ∨ ¬q` | needs a classical principle: split on `p` first |

Gate 05 asks for all four, and for the iff built from the first two; only the classical law may use an axiom.

:::figure I51 caption="What you're looking at: the four de Morgan laws at the corners of a square; three are proved with the moves of 05-01 to 05-03 alone, and the fenced corner needs a classical principle." misread="all four laws need classical logic"

The constructive corners are the gate's work, so here is a constructive law of the same kind that is not on the gate: non-contradiction, `¬(p ∧ ¬p)`. The goal is a negation, so the proof starts with `intro`, then takes the pair apart:

```lean
theorem not_and_not_self (p : Prop) : ¬(p ∧ ¬p) := by
  intro h
  obtain ⟨hp, hnp⟩ := h
  exact hnp hp
```

```lean
/-- info: 'AxiomFootprint.not_and_not_self' does not depend on any axioms -/
#guard_msgs in
#print axioms not_and_not_self
```

The classical corner is `¬(p ∧ q) → ¬p ∨ ¬q`. Proving its disjunction means choosing a side ({{lesson 05-02}}), and `¬(p ∧ q)` does not say which of `p` and `q` fails, so there is no side to choose until you split on `p`.

Truth tables do not see this difference:

:::lab truth-table model=05-connectives/de-morgan caption="What you're looking at: the four de Morgan laws, non-contradiction, excluded middle, double negation, modus tollens and contraposition; every one is true in every row."
:::

A truth table assumes that each atom is true or false, and that assumption is excluded middle: a truth table judges classically. {{lesson 05-05}} gave one direction: anything Lean proves from these connectives, with or without the classical axiom, is a tautology (soundness). Without the axiom the converse fails: `p ∨ ¬p`, double negation elimination, contraposition and the classical corner are tautologies, and Lean proves each only with an axiom.

:::deeper
How strong is the classical corner? Over constructive logic it is equivalent to **weak excluded middle**, `¬p ∨ ¬¬p` for every `p`, and that it has no constructive proof is a theorem about intuitionistic logic, not the result of a failed attempt. `CONCEPTS.md` (05-06) gives the three-world Kripke model that proves it.
:::

### Choosing a side too early

`demos/ClassicalStuck.lean` attacks the classical corner with the moves of {{lesson 05-01}} to {{lesson 05-04}} only. It starts with `left`, then tries to prove `¬p`:

```lean
theorem not_and_split (p q : Prop) (h : ¬(p ∧ q)) : ¬p ∨ ¬q := by
  left
  intro hp
  apply h
  constructor
  · exact hp
```

:::read-the-error 05-connectives/demos/ClassicalStuck
- Lean reports the problem at `by` on the statement line: an unsolved goal is reported where the proof starts.
- The goal left over is `q`, with `hp : p` and `h` in context. After `apply h`, `constructor` split `p ∧ q`, and `exact hp` closed the left half. Nothing proves `q`.
- `case right` is the tag `constructor` puts on the second half of `p ∧ q` ({{lesson 05-01}}), not the tactic `right`.
- The real cause is the first line, `left`, which committed to `¬p` before anything was known about `p`. The fix is to split on `p` first, with `by_cases hp : p`, and choose a side in each case. That split is where excluded middle enters.
:::

### Same proof, two axiom lists

Proof by contraposition, twice: once about divisibility and once about the share policy. Both split with `by_cases` on the conclusion.

:::two-handed math name="the decided split"
From the contrapositive (when 3 does not divide `n`, 6 does not either), show that 6 dividing `n` makes 3 divide `n`. Split on whether `3 ∣ n`; if not, `h` clashes with `h6`.

```lean
theorem dvd_of_contrapositive (n : Nat) (h : ¬ 3 ∣ n → ¬ 6 ∣ n) : 6 ∣ n → 3 ∣ n := by
  intro h6 -- @at s1 -- @safe
  by_cases h3 : 3 ∣ n -- @at s2 -- @safe
  · exact h3 -- @at s3 -- @safe
  · exact absurd h6 (h h3) -- @at s4 -- @safe
```
:::

:::two-handed code name="the undecided split"
The policy file says a user who is not signed in cannot edit. Turned around: a user who can edit is signed in. Split on whether the user is signed in.

```lean
theorem signed_in_of_contrapositive (signedIn canEdit : Prop)
    (signInRule : ¬signedIn → ¬canEdit) : canEdit → signedIn := by
  intro hEdit -- @at s1 -- @safe
  by_cases hSigned : signedIn -- @at s2 -- @safe
  · exact hSigned -- @at s3 -- @safe
  · exact absurd hEdit (signInRule hSigned) -- @at s4 -- @safe
```
:::

The proofs have the same shape, line for line. The checks do not agree. The decided split:

:::expected 05-connectives/examples/DecidedSplit

The undecided split:

:::expected 05-connectives/examples/UndecidedSplit

:::lean src=chapters/05-connectives/demos/AxiomFootprint.lean
`by_cases` on a proposition with a decision procedure, such as `3 ∣ n`, splits with that procedure, and no `Classical.choice` appears. On an arbitrary proposition it falls back on `Classical.propDecidable`.
:::

### The contrapositive is not the inverse

A rule `p → q` has three relatives: its **converse** `q → p` swaps the sides, its **inverse** `¬p → ¬q` negates both, and its **contrapositive** `¬q → ¬p` does both. Only the contrapositive follows from the rule (by {{name mt}}, no axiom); the rule follows back from it only classically.

:::figure I167 caption="What you're looking at: the edit rule with its converse, inverse and contrapositive; only the contrapositive follows, and the inverse fails for an owner who is not an editor." misread="negating both sides of a rule gives a rule that follows from it"

For the edit rule `editor → canEdit`, the contrapositive `¬canEdit → ¬editor` says a user who cannot edit is not an editor. The inverse, `¬editor → ¬canEdit`, does not follow: the row that breaks it ({{lesson 05-05}}, commit b) is an owner who is not an editor and can still edit. The read-the-state item 05-06-st shows a teammate's attempt to prove the inverse.

### The whole grid

The chapter's grid, complete. `by_cases`, proof by contradiction and contraposition sit outside it: they are not the rule of any one connective, and each one costs `Classical.choice` on an arbitrary proposition.

:::figure I10 caption="What you're looking at: the complete grid; for each connective, the moves that prove it in the goal and the moves that use it in a hypothesis, with SAFE and CHOICE badges." misread="the use tactic is the same as the prove tactic"

### On paper

:::paper
The decided split. Assume that whenever 3 does not divide n, 6 does not divide n either, and assume that 6 divides n. We show that 3 divides n. Either 3 divides n or it does not, and computing `n % 3` tells which. If it does, we are done. If it does not, the first assumption says that 6 does not divide n, which contradicts the second, so this case cannot occur. So 3 divides n either way.

The words "either 3 divides n or it does not" are computed here, not assumed, so a constructive reader accepts the proof. In the undecided split of the share policy, "either the user is signed in or not" is excluded middle, since nothing computes it, and that is the only step a constructive reader would refuse.
:::

:::not-proved
The undecided split is kernel-checked, and its axiom list includes `Classical.choice`, so a reader who accepts only constructive proofs would not accept it; nothing here gives the policy's atoms a decision procedure. The decided split has no classical axiom, but it is about `3` and `6` only, and says nothing about any program that tests divisibility.
:::

:::from-math
Classical mathematics takes excluded middle for granted; constructive mathematics, from Brouwer to Bishop, drops it, and every existence proof then carries a way to find its object. Classical logic is complete for truth tables: every tautology has a classical proof. Mathlib's `by_contra` and `contrapose!` come in 30-01 and 32-04.
:::

:::deeper
Why an axiom about *choice* gives excluded middle is Diaconescu's result, told in `CONCEPTS.md` under 05-06. What a classical split costs in a program: in `demos/NoDecisionForProp.lean`, a definition that branches on an arbitrary proposition finds no decision procedure. With `Classical` open, `Classical.propDecidable` supplies one, and Lean accepts the definition but will not compile it, because the decision the axiom asserts has no code:

{{output 05-connectives/demos/NoDecisionForProp}}

In a proof, classical reasoning costs one line in the axiom list; in a program it is not available (the second half of M23; chapters 32 and 41).
:::

## IN YOUR EDITOR

Open `chapters/05-connectives/examples/ClassicalMoves.lean` and put the cursor at the end of the `by_cases` line of `cases_on_p`. The Infoview shows the two cases:

:::state 05-connectives/examples/ClassicalMoves@s1 after

Run the lesson's check from the repository root:

```sh
./prove check 05-06
```

The example file on its own gives one axiom list for the whole file:

:::expected 05-connectives/examples/ClassicalMoves

Before you go on, predict which of the file's four theorems list `Classical.choice`. Then ask for each theorem's axioms:

```sh
./prove axioms chapters/05-connectives/examples/ClassicalMoves.lean
```

:::fold Write something before opening: which of the four list Classical.choice, and why?
`cases_on_p`, `not_not_elim` and `of_contrapositive` do; `modus_tollens` does not. `demos/ClassicalMovesAxioms.lean` locks in each list:

```lean
/-- info: 'ClassicalMovesAxioms.cases_on_p' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms cases_on_p

/-- info: 'ClassicalMovesAxioms.not_not_elim' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms not_not_elim
```

`cases_on_p` splits on an arbitrary `p`, so `by_cases` uses `Classical.propDecidable`. `not_not_elim` and `of_contrapositive` call {{name Classical.byContradiction}}. `modus_tollens` proves a negation, so `intro` does all the work.
:::

Try the same command on `examples/DecidedSplit.lean` and `examples/UndecidedSplit.lean` and compare.

## PRACTICE

**Warm-up** (`05-06-ex1`, two classical moves, about 5 minutes): a worked proof by cases and a worked proof by contradiction, each followed by a faded proof of the same shape. In your browser: {{live 05-connectives/exercises/06-ex1-three-classical-moves/ClassicalBasics}}

**Core, code** (`05-06-ex2`, about 8 minutes): the edit rule as an "or". One direction needs a case split on `editor`; the other needs none, and `./prove axioms` shows it. In your browser: {{live 05-connectives/exercises/06-ex2-rules-as-alternatives/RuleAsOr}}

**Core, math** (`05-06-ex2m`, about 8 minutes): excluded middle for divisibility, graded with no classical axiom allowed. In your browser: {{live 05-connectives/exercises/06-ex2m-deciding-divisibility/DecidedDivisibility}}

Off the clock: **read the proof state** (`05-06-st`), the inverse of the edit rule; and **AI item** `05-ai1`, an assistant's proof that uses proof by contradiction "to be safe". Is it correct? Collect your evidence.

:::exercises

## EXPLAIN IT

Open `chapters/05-connectives/NOTES.md` (run `./prove notes 05` first if it does not exist yet) and answer the three prompts under 05-06, about the Core exercise you did (`05-06-ex2` or `05-06-ex2m`).

Compare your answers with "05-06 check your explanation" in `chapters/05-connectives/HINTS.md`.

## CARDS

```card
id: 05-06-a
q: Proving `¬p` and proving `p` by contradiction both "assume the opposite". Which needs a classical axiom?
a: Proving `p` from `¬p → False` (`Classical.byContradiction`). Proving `¬p` is `intro`, with no axiom.
```

```card
id: 05-06-b
q: From `editor → canEdit`, which follows: `¬canEdit → ¬editor` or `¬editor → ¬canEdit`? And which direction of "rule versus contrapositive" is classical?
a: The contrapositive `¬canEdit → ¬editor` follows, by `mt`, with no axiom; the other is the inverse and can be false. Getting the rule back from its contrapositive (proof by contraposition) is classical.
```
