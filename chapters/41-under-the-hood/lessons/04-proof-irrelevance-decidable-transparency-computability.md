---
id: 41-04
title: Proof irrelevance, `Decidable`, transparency, computability
minutes: 40
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [with_reducible]
constructs: [proof_irrel, isTrue, isFalse, Bool.Reflects, attr-reducible, attr-irreducible]
requires: []
lens: both
lab: tactic-predictor
lab_model: 41-under-the-hood/examples/TransparencyMoves
figures: [I118, I157, I4105, I4108]
recall: [07-01-a, 03-01-a, 10-01-a]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why `rfl` proves `n + 0 = n` but not `0 + n = n` ({{lesson 07-01}}), why `decide` needs a `Decidable` instance it can run ({{lesson 03-01}}), and what `simp only [l]` rewrites with ({{lesson 10-01}}). All three are about the same question, which this lesson answers in full: when Lean compares two terms, how far is it allowed to compute, and what does it refuse to look at?

## COMMIT

Here is a definition, a hypothesis and a goal. `double n` is defined to be `n + n`; the hypothesis `h` says `n + n = 4`; the goal says `double n = 4`. On paper the goal is `h` with one definition unfolded. Lean has several moves that might see that, and they do not all agree.

```commit
id: a
kind: choice
prompt: `def double (n : Nat) : Nat := n + n`. With `h : n + n = 4`, which tactic closes the goal `double n = 4`?
choice: x | `rw [h]`: it replaces `n + n` by `4`, and `double n` is `n + n`. | misc=rw-unfolds
choice: y | `exact h`: once `double` is opened, its type is the goal. | correct
choice: z | `simp only [h]`: it rewrites with `h` wherever the definition lets it. | misc=rw-unfolds
choice: v | `rfl`: `double` is a definition Lean accepted, so both sides compute to the same value. | misc=M93
choice: w | None: the goal and `h` are different statements, so no tactic can match them. | misc=rfl-fails-different
feedback: x | `rw` looks for the left-hand side of `h`, the term `n + n`, in the goal as it is written. The goal is written `double n = 4`. Lean does not open `double` to look for `n + n` inside it, so `rw` finds nothing.
feedback: z | `simp only [h]` matches its pattern up to reducible definitions only, and `double` is an ordinary one, so it does not see `n + n` inside `double n`. With nothing to rewrite, it reports that it made no progress.
feedback: v | `rfl` may open `double`, so the left side becomes `n + n`. But `n` is unknown, so `n + n` never becomes `4`, and `rfl` does not read `h`. Even on fixed inputs, some definitions Lean accepted do not compute under `rfl`; REASON ends with one.
feedback: w | The statements look different and mean the same thing. `exact h` asks whether the type of `h` and the goal are the same term up to computation, and that computation may open `double`.
```

The second question is about proofs as values. `h₁` and `h₂` are two proofs of `3 ≠ 0` ("3 is not 0"): `h₁` comes from `decide`, `h₂` from the library lemma `Nat.succ_ne_zero 2`, which says `Nat.succ 2 ≠ 0` (and `Nat.succ 2` is 3).

```commit
id: b
kind: choice
prompt: `h₁ h₂ : 3 ≠ 0`, one proved by `decide`, the other by a library lemma. Does `rfl` prove `h₁ = h₂`?
choice: x | No: the two proofs were built differently, so they are different terms. | misc=proofs-distinguishable
choice: y | Only with an axiom: equality of proofs is an extra assumption Lean must add. | misc=proof-irrel-is-axiom
choice: z | Yes: Lean treats any two proofs of the same proposition as equal. | correct
choice: w | The question does not make sense: proofs are not values, so they cannot be compared. | misc=proofs-not-values
feedback: x | They are different as written, as `2 + 2` and `4` are. But Lean's notion of "the same term" for proofs ignores how they were built: any two proofs of one proposition count as the same. REASON shows the one-line theorem.
feedback: y | The rule is built into the type theory: it is not one of the axioms `#print axioms` reports. REASON prints what `#print axioms` says about the theorem that states it.
feedback: z | Right. The rule has a name, definitional proof irrelevance: two proofs of the same proposition count as the same term, so `rfl` proves `h₁ = h₂`. REASON states it for every proposition as `proofs_equal`, finds the library's `proof_irrel`, and prints the axioms the theorem needs.
feedback: w | A proof is a value whose type is a proposition ({{lesson 03-01}}: `h : P` reads "h is a proof of P"). Two values of one type can always be compared with `=`; here the comparison is true.
```

## LAB

The lab ran six moves on one goal shape, `double n = 4` with `h : n + n = 4`, at three settings of the definition: ordinary (`double`), marked `@[reducible]` (`doubleR`) and sealed with `@[irreducible]` (`doubleI`). Each result is what Lean did on the pinned toolchain.

:::lab tactic-predictor model=41-under-the-hood/examples/TransparencyMoves caption="What you're looking at: one goal, double n = 4 from h : n + n = 4, at three settings of the definition, and six moves Lean ran on each; every move shows the new goal or Lean's message."
Start with the ordinary `double` and your answer to commit a. Then predict each move on `doubleR` and on `doubleI` before you open it. Which moves change their answer when the definition is marked?
:::

:::reveal a
`exact h`. On `double n = 4` it closes the goal and `unfold double` makes progress, while `rw [h]`, `simp only [h]`, `rfl` and `decide` each fail with their own message. `rw` reports that it found no `n + n`; `simp only` that it made no progress; `rfl` that `double n` and `4` are not definitionally equal; `decide` that the goal has a free variable. The lab shows that marking the definition moves the line: `simp only [h]` closes the reducible `doubleR`, and on the sealed `doubleI` even `exact h` fails. REASON builds the table that explains every cell.
:::

:::reveal b
Yes. `rfl` proves that any two proofs of any proposition are equal (`demos/ProofIrrelevance.lean`), and REASON prints what `#print axioms` says about it. This is called **proof irrelevance**, and it is the first topic of REASON.
:::

## REASON

### Two proofs of one statement are one proof

If you picked "they were built differently", you treated a proof like data, a value whose shape you could inspect. Lean's type checker does not. Its rule of **definitional proof irrelevance** says: two terms whose type is the same proposition count as the same term. The demo states it for every proposition and asks for the axioms:

```lean
theorem proofs_equal (p : Prop) (h₁ h₂ : p) : h₁ = h₂ := rfl

/-- info: 'ProofIrrelevance.proofs_equal' does not depend on any axioms -/
#guard_msgs in
#print axioms proofs_equal
```

The library calls it `proof_irrel`:

```lean
/-- info: proof_irrel {a : Prop} (h₁ h₂ : a) : h₁ = h₂ -/
#guard_msgs in
#check proof_irrel
```

A proof tells you *that* a claim holds, never *which* way. Values of `Nat` are the opposite: `3` and `4` stay different.

:::figure I118 caption="What you're looking at: three ways of proving 3 ≠ 0 arriving at one point, the numbers 3 and 4 staying apart, and pairs of a number and a proof that are equal when their numbers are." misread="two proofs of the same `Prop` can be told apart"

A **subtype** `{n : Nat // n ≠ 0}` ("the n of type Nat such that n is not 0") holds pairs of a number and a proof about it; two pairs with the same number are equal whatever the proofs. Two proofs that 3 is not 0 (`demos/ProofIrrelevance.lean`):

```lean
/-- Two proofs that 3 is not 0, built in different ways. -/
theorem three_ne_zero₁ : (3 : Nat) ≠ 0 := by decide
theorem three_ne_zero₂ : (3 : Nat) ≠ 0 := Nat.succ_ne_zero 2
```

:::two-handed math name="numbers with proofs"
The two proofs give the same element of the nonzero numbers:

```lean
/-- The same number with different proofs: the same value of the subtype. -/
theorem same_value :
    (⟨3, three_ne_zero₁⟩ : {n : Nat // n ≠ 0}) = ⟨3, three_ne_zero₂⟩ := rfl
```

On paper this is "the subset of nonzero numbers". In Lean an element of the subtype is not a number but a pair, and `x.val` (printed `↑x`) returns the number. Since proofs never tell two elements apart, there is one element per nonzero number, as in the subset.
:::

:::two-handed code name="the checked port"
A port is a number below 65536, and every value of `Port` carries the proof. Two parts of a program build port 8080, proving the bound differently (`examples/CheckedPort.lean`):

```lean
/-- A port number together with a proof that it fits in 16 bits. -/
def Port : Type := {p : Nat // p < 65536}

/-- Port 8080, with the bound checked by `decide`. -/
def fromConfig : Port := ⟨8080, by decide⟩

/-- Port 8080, with the bound proved by `omega`. -/
def fromDefault : Port := ⟨8080, by omega⟩

/-- The two ports are the same value. -/
theorem same_port : fromConfig = fromDefault := rfl
```

The number inside is read with `.val` (`demos/SubtypeVal.lean`):

```lean
/-- info: fromConfig.val : Nat -/
#guard_msgs in
#check fromConfig.val
```


:::

### What a proof cannot be used for

Proof irrelevance has a price. `whichSide`, from a fold of {{lesson 41-02}}, reads a proof of `p ∨ q` and returns `true` for the left side, `false` for the right (`demos/OrNoData.lean`):

```lean
def whichSide (p q : Prop) (h : p ∨ q) : Bool :=
  match h with
  | Or.inl _ => true
  | Or.inr _ => false
```

:::read-the-error 41-under-the-hood/demos/OrNoData
- Lean underlines the `match` on line {{fact 41-under-the-hood/demos/OrNoData first_error_line}}.
- "recursor `Or.casesOn` can only eliminate into `Prop`" is what matters: the `match` is built from `Or.casesOn`, which may produce only propositions, and `Bool` is data.
- You wrote a `match`, yet the message opens with the tactics `cases` and `induction`. The `match` compiler takes a value apart with the same case-splitting machinery those two tactics use, so their names appear in its message.
- The rest is the pattern matcher's own bookkeeping (`motive`, `h_1`, `h_2`, a floor `?u` still to be worked out). Read past it.
- The cause is the design: no data may depend on which side a proof took (the fold below shows why). Branch on data instead, a `Bool` or a `Decidable` instance.
:::

:::fold Write something before opening: suppose `whichSide` were allowed, and both `p` and `q` hold, with proofs `hp` and `hq`. Compare `whichSide (Or.inl hp)` and `whichSide (Or.inr hq)`.
`Or.inl hp` and `Or.inr hq` are two proofs of `p ∨ q`, so by proof irrelevance they are the same term. `whichSide` would then give one input two outputs, `true` and `false`, and Lean could prove `true = false`. The refusal is what keeps proof irrelevance consistent.
:::

The rule sits in the recursor's motive ({{lesson 41-02}}), the type a result of taking a value apart may have. `Or.rec`'s motive returns only `Prop`: a proof of `p ∨ q` may be used to prove things, case by case, never to compute data. `And.rec`'s may return anything in `Sort u`, because a proof of `p ∧ q` has one constructor and both its fields are proofs. One constructor is not enough: `Exists` has one, but its field `w`, the witness, is data, so `Exists.rec` returns only `Prop`, like `Or.rec`. A recursor whose motive may return data allows **large elimination**; the first deeper fold prints both cards.

:::figure I4105 caption="What you're looking at: three kinds of inductive type and what their recursors may return. Data types and proofs with nothing to pick may return data; Or (which side) and Exists (which witness) may return only propositions." misread="a proof can be inspected like data"

### What `decide` runs

Here is the `Decidable` instance `decide` needs ({{lesson 03-01}}), on this toolchain (`demos/PrintDecidable.lean`; for other versions, see the [release notes](https://lean-lang.org/doc/reference/latest/releases/)):

```lean
/--
info: class Decidable (p : Prop) : Type
number of parameters: 1
fields:
  Decidable.decide : Bool
  Decidable.reflects_decide : (decide p).Reflects p
constructor:
  Decidable.intro {p : Prop} (decide : Bool) (reflects_decide : decide.Reflects p) : Decidable p
-/
#guard_msgs in
#print Decidable
```

A value of `Decidable p` is a `Bool` plus evidence of type `b.Reflects p`: "if `b` is `true` then `p`, and if `b` is `false` then `¬p`". The same demo pins its definition:

```lean
/--
info: @[reducible] def Bool.Reflects : Bool → Prop → Prop :=
fun x x_1 =>
  match x, x_1 with
  | false, p => ¬p
  | true, p => p
-/
#guard_msgs in
#print Bool.Reflects
```

`Decidable` lives in `Type`, so the `Bool` is real data. `decide` asks instance search for such a value, computes its `Bool` by reduction (unfolding definitions until a constructor appears), and if it is `true`, the evidence proves the goal. {{lesson 03-01}}'s `isTrue` and `isFalse` are, on this toolchain, functions that build that structure from a proof of `p` or of `¬p`:

```lean
/-- info: @isTrue : {p : Prop} → p → Decidable p -/
#guard_msgs in
#check @isTrue
```

:::figure I4108 caption="What you're looking at: the decide pipeline, from a goal through instance search to a Bool computed by reduction; one path ends in true and a proof; three end without a proof: no instance, false, or stuck at Classical.choice." misread="decide can settle any true statement"

Two things can stop it. First, instance search may find no procedure. "Some `k` with `123 = 3 * k`", with no bound on `k`, is such a claim (`demos/DecideNeedsInstance.lean`):

:::read-the-error 41-under-the-hood/demos/DecideNeedsInstance
- Lean underlines `decide`, on line {{fact 41-under-the-hood/demos/DecideNeedsInstance first_error_line}}.
- "failed to synthesize `Decidable (∃ k, 123 = 3 * k)`": instance search, the step before any computing, found no value of that type.
- The cause is the statement's shape: no general procedure decides "some `k` with …" over all natural numbers, since a search for `k` might never stop, so core gives it no instance.
- The fix is a decidable form. Bounded, `∃ k, k ≤ 123 ∧ 123 = 3 * k` goes through `decide` (`demos/DecideBounded.lean`); or use one computation, `123 % 3 = 0`, which the Core math exercise proves equivalent.
:::

Second, the procedure may have no recipe. {{name Classical.propDecidable}} ({{lesson 05-06}}) makes every proposition decidable through {{name Classical.choice}}, which promises a value without building it ({{lesson 41-03}}).

:::fold Write something before opening: `decide` is asked to evaluate the procedure `Classical.propDecidable` gives for `True`. What happens?
It gets stuck, though `True` is true: reduction reaches `Classical.choice`, an axiom with no definition, and stops. The message below shows where.
:::

`decide` cannot compute with a promise, and Lean says so (`demos/ChoiceDecideStuck.lean`):

:::read-the-error 41-under-the-hood/demos/ChoiceDecideStuck
- Lean underlines `decide`, on line {{fact 41-under-the-hood/demos/ChoiceDecideStuck first_error_line}}.
- "failed to reduce … to `true` or `false`": the procedure was found, but computing it did not finish.
- "reduction got stuck at `Classical.choice ⋯`": the unfolding went through `Classical.propDecidable` to the axiom, which has no body. The hint says the same in words.
- The fix is a procedure that computes, such as core's instances for equations of numbers.
:::

That is computability from the inside: `decide` can use what reduction computes, never what choice only promises, as a program built on choice must be `noncomputable` ({{lesson 41-03}}).

### Transparency: how far each tactic may unfold

To **unfold** a definition is to replace its name by its body: `double n` becomes `n + n`. A definition's **transparency level** says which tactics and steps of elaboration may unfold it. Three can be set:

- **reducible** (`@[reducible]`): unfolded even by cheap comparisons, such as `simp`'s pattern matching.
- **default**, an ordinary `def`: unfolded when Lean compares terms up to computation, as `exact` and `rfl` do.
- **irreducible** (`@[irreducible]`): unfolded only when you name it.

Transparency binds the tactics and the elaborator, not the kernel, which unfolds any definition that has a body: not an axiom, an `opaque` constant or a `partial def` (both deeper folds). In the table, a failing move names the demo where Lean refuses it; `demos/Transparency.lean` holds every success.

| Goal, with `h : n + n = 4` | Move | Lean's answer | In plain words |
|---|---|---|---|
| `double n = 4` | `exact h` | closes; goals left: {{fact 41-under-the-hood/demos/Transparency#t1 goals_after}} | unfolds `double`, then the goal is `h`'s type |
| `double n = 4` | `rw [h]` | fails (`RwNoUnfold.lean`) | no `n + n` in the goal as written |
| `double n = 4` | `simp only [h]` | fails (`SimpNoUnfold.lean`) | matching does not open an ordinary definition |
| `doubleR n = 4` | `simp only [h]` | closes; goals left: {{fact 41-under-the-hood/demos/Transparency#t4 goals_after}} | matching opens a reducible definition |
| `double n = n + n` (no `h`) | `with_reducible rfl` | fails (`WithReducibleRfl.lean`) | at the reducible level `double` stays shut |
| `doubleR n = n + n` (no `h`) | `with_reducible rfl` | closes; goals left: {{fact 41-under-the-hood/demos/Transparency#t5 goals_after}} | the reducible level opens `doubleR` |
| `doubleI n = 4` | `exact h` | fails (`IrreducibleExact.lean`) | the seal holds against `exact` |
| `doubleI n = 4` | `unfold doubleI`, then `exact h` | closes; goals left: {{fact 41-under-the-hood/demos/Transparency#t6 goals_after}} | naming the definition opens it |

:::fold Write something before opening: what do `rfl` and `decide` do at each level, and does `@[reducible]` help `rw`?
| Goal | Move | Lean's answer | In plain words |
|---|---|---|---|
| `double n = n + n` | `rfl` | closes; goals left: {{fact 41-under-the-hood/demos/Transparency#t2 goals_after}} | unfolds `double`, both sides match |
| `double 2 = 4` | `rfl` | closes; goals left: {{fact 41-under-the-hood/demos/Transparency#t8 goals_after}} | unfolds and computes on a closed input |
| `double 2 = 4` | `decide` | closes; goals left: {{fact 41-under-the-hood/demos/Transparency#t7 goals_after}} | runs the decision procedure through `double` |
| `doubleR n = 4`, with `h` | `rw [h]` | fails (`RwReducible.lean`) | still no `n + n` as written |
| `doubleI n = n + n` | `rfl` | fails (`IrreducibleRfl.lean`) | the seal holds against `rfl` |
| `doubleI 2 = 4` | `decide` | fails (`IrreducibleDecide.lean`) | reduction stops at the seal |
:::

Read it by rows. `exact`, `rfl` and `decide` unfold up to default: through `double`, not `doubleI`. `simp only` matches up to reducible definitions and `with_reducible rfl` compares at that level: through `doubleR`, not `double`. `rw` finds its pattern only as written, up to instances, so `@[reducible]` does not help it find `n + n` inside `doubleR n` (the fold's fourth row). After it rewrites, though, `rw` tries `rfl` at the reducible level, which the next fold tries out. `unfold` opens one definition by name at any level.

:::fold Write something before opening: with `h : a = 2`, does `rw [h]` alone prove `doubleR a = 2 + 2`? And `double a = 2 + 2`?
The first, yes; the second, no (`demos/RwClosesReducible.lean`). `rw [h]` turns each goal into one about `2`, then tries `rfl` at the reducible level. That `rfl` opens `doubleR`, so `doubleR 2 = 2 + 2` closes. It does not open `double`, so that goal stays open:

```lean
/--
error: unsolved goals
a : Nat
h : a = 2
⊢ double 2 = 2 + 2
-/
#guard_msgs in
example (a : Nat) (h : a = 2) : double a = 2 + 2 := by
  rw [h]
```
:::

:::figure I157 caption="What you're looking at: three nested levels of definitions, and how far each tactic may reach into them; rw matches only as written and then tries rfl at the reducible level, and unfold reaches any one definition you name." misread="if `rfl` fails the terms are different"

The same lesson, once for a helper function and once for a definition from number theory:

:::two-handed code name="the doubling helper"
In the lab file, the sealed helper opens only by name. After `unfold doubleI` the goal is {{goals 41-under-the-hood/examples/TransparencyMoves@i1}}, and `exact h` closes it.

```lean
/-- The sealed helper. Which moves still get in? -/
theorem doubleI_four (n : Nat) (h : n + n = 4) : doubleI n = 4 := by
  unfold doubleI -- @at i1
  exact h -- @at i2
```

Sealing a helper is a choice about its users: they work through the lemmas you publish, so you may change the body without breaking their proofs (chapter 42).
:::

:::two-handed math name="the divisor predicate"
`Divides 3 b` is defined as "some multiple of 3 is `b`". On paper, "by definition" is free. In Lean, the anonymous constructor `⟨k, rfl⟩` takes the step by itself, because elaboration unfolds the ordinary definition to find the `∃`:

```lean
/-- A multiple of 3 is divisible by 3: the anonymous constructor looks through the definition. -/
theorem dvd_mul (k : Nat) : Divides 3 (3 * k) := ⟨k, rfl⟩
```

`unfold Divides` shows the body instead: the goal becomes {{goals 41-under-the-hood/examples/DivisorByDefinition@d1}}.
:::

### Why `rfl` fails on `gcdSub`

Here is `gcdSub` ({{lesson 09-03}}, if your path took it); `euclid` of {{lesson 33-02}} has the same shape; each demo carries both:

```lean
/-- Subtract the smaller number from the larger until one of them is 0. -/
def gcdSub (a b : Nat) : Nat :=
  if a = 0 then b
  else if b = 0 then a
  else if a < b then gcdSub a (b - a)
  else gcdSub (a - b) b
termination_by a + b
decreasing_by all_goals omega
```

Lean accepted it only with a measure, `a + b`, proved to shrink at each call: **well-founded recursion**, which recurses on that proof, not on a constructor. Reducing it means taking the proof apart, which can get stuck at an axiom ({{lesson 41-03}}'s well-founded footprint) or cost a great deal of computation, so Lean marks it irreducible and publishes equation lemmas instead.

:::fold Write something before opening: `#guard gcdSub 12 18 == 6` passes. Does `rfl` prove `gcdSub 12 18 = 6`?
No (`demos/GcdSubStuck.lean`): the seal stops it, not the arithmetic.
:::

```lean
#guard gcdSub 12 18 == 6

example : gcdSub 12 18 = 6 := rfl
```

:::read-the-error 41-under-the-hood/demos/GcdSubStuck
- Lean underlines `rfl`, on line {{fact 41-under-the-hood/demos/GcdSubStuck first_error_line}}.
- "`rfl` has type `?m.1 = ?m.1`": `rfl` proves "something equals itself", and `?m.1` is a placeholder for that something, to be filled from the goal.
- "but is expected to have type `gcdSub 12 18 = 6`": to fill `?m.1`, the sides must be the same term up to unfolding. It reports a mismatch, not that the sides differ: `gcdSub` was not allowed to unfold.
- The fix is the published equation, as the fold below shows.
:::

:::fold Write something before opening: is it the arithmetic, or the seal? Try the smallest input, `gcdSub 0 6 = 6`, where nothing is left to compute.
The seal. `rfl` fails on `gcdSub 0 6 = 6` too, on line {{fact 41-under-the-hood/demos/GcdSubZeroStuck first_error_line}} of `demos/GcdSubZeroStuck.lean`, with a type mismatch of the same shape as the `gcdSub 12 18` message. Yet the two sides are equal: the kernel, which does not respect the seal, computes the same fact, with the footprint {{fact 41-under-the-hood/demos/GcdSubKernel axioms}} (`demos/GcdSubKernel.lean`, in the first deeper fold). So the failed `rfl` means "not allowed to unfold", not "different".
:::

:::fold Write something before opening: if `rfl` may not open `gcdSub`, what can?
The equation lemma. Lean publishes `gcdSub.eq_1`, the defining equation, as a lemma. One rewrite with it opens one step, and `rfl` finishes a small case (`demos/GcdSubByEquation.lean`):

```lean
/--
info: GcdSubByEquation.gcdSub.eq_1 (a b : Nat) :
  gcdSub a b = if a = 0 then b else if b = 0 then a else if a < b then gcdSub a (b - a) else gcdSub (a - b) b
-/
#guard_msgs in
#check gcdSub.eq_1

example : gcdSub 0 6 = 6 := by
  rw [gcdSub.eq_1] -- @at e1
  rfl -- @at e2
```

After the rewrite the goal is {{goals 41-under-the-hood/demos/GcdSubByEquation@e1}}, and `rfl` evaluates the `if` on a closed condition. Without the rewrite, `rfl` failed on the same goal (`demos/GcdSubZeroStuck.lean`): the rewrite opened the one step `rfl` was not allowed to open. The same file does it for `euclid`: `euclid.eq_1` states `euclid a b = if b = 0 then a else euclid b (a % b)`, and `rw [euclid.eq_1]` then `rfl` proves `euclid 6 0 = 6`, where `rfl` alone fails, as it does on `euclid 12 18 = 6` in `demos/GcdSubStuck.lean`.
:::

:::misconception M93 src=chapters/41-under-the-hood/demos/GcdSubStuck.lean
A definition Lean accepted does not always compute under the elaborator's `rfl` and `decide`. A definition by well-founded recursion is irreducible to them, so both fail even on closed inputs. Test it with `#guard`, which runs the compiled code, and prove facts about it with its equation lemmas. A failed `rfl` may mean "not allowed to unfold", not "different".
:::

:::paper
Let x and y be elements of the subtype of nonzero numbers, with the same number inside. Each is a pair: write x = (a, p) and y = (b, q), where p proves a ≠ 0 and q proves b ≠ 0. The hypothesis says a = b, so replace b by a: now q proves a ≠ 0, as p does. Any two proofs of one proposition are equal, so p = q. The two pairs agree in both parts, so x = y.
:::

:::not-proved
`proofs_equal` holds by a rule of the type checker: it says nothing about how a proof was found, how long it is, or whether its statement says what you meant. `same_port` is about one subtype and two values of it. Axioms of the lab file: {{fact 41-under-the-hood/examples/TransparencyMoves axioms}}; of the port example: {{fact 41-under-the-hood/examples/CheckedPort axioms}}.
:::

:::from-code
`@[reducible]` and `@[irreducible]` speak to tactics and the elaborator, not to the kernel and not to the compiler. `@[irreducible]` is close to an opaque type behind a module boundary: callers see the name and the published facts, never the body. `@[reducible]` is closer to a type alias that tools see through. Neither attribute is about the code that runs.
:::

:::from-math
Proof irrelevance is why a subtype behaves like a subset: membership is a fact, not extra structure, so `{n : Nat // n ≠ 0}` has one element for each nonzero number. In chapter 32's terms, an element of a subset carries no record of why it belongs. Transparency is Lean's version of "by definition": some tactics take that step on their own, others need it written.
:::

:::deeper
**The two cards** (`demos/ElimTargets.lean`):

```lean
/--
info: Or.rec {a b : Prop} {motive : a ∨ b → Prop} (inl : ∀ (h : a), motive ⋯) (inr : ∀ (h : b), motive ⋯) (t : a ∨ b) :
  motive t
-/
#guard_msgs in
#check Or.rec
```

```lean
/--
info: And.rec.{u} {a b : Prop} {motive : a ∧ b → Sort u} (intro : (left : a) → (right : b) → motive ⋯) (t : a ∧ b) : motive t
-/
#guard_msgs in
#check And.rec
```

**Subsingleton elimination.** Which inductive propositions may return data? The reference manual's rule ([subsingleton elimination](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Inductive-Types/#subsingleton-elimination)): a proposition with at most one constructor, each of whose arguments is a proposition, a parameter or an index. Such a type has at most one proof, so no answer depends on which. `And` and `False` qualify, and so does `Eq`, which is why `cases h` on an equation can change the types of data in {{lesson 40-03}}. `Or` has two constructors; `Exists` has a field `w : α` that is data. Both eliminate into `Prop` only.

**Equality of classes.** Decidability matters for equality of classes too ({{lesson 41-00}} or {{lesson 32-05}}). Core decides it whenever the relation itself is decidable, through `Quotient.decidableEq`, which asks for exactly that (`demos/QuotientCards.lean`):

```lean
/--
info: @Quotient.decidableEq : {α : Sort u_1} → {s : Setoid α} → [d : (a b : α) → Decidable (a ≈ b)] → DecidableEq (Quotient s)
-/
#guard_msgs in
#check @Quotient.decidableEq
```

A setoid that declares no such instance, as `minuteSetoid` does not, leaves `by_cases` on two buckets only the classical procedure.

**Instances.** `decide` unfolded `instDecidableEqNat` and `Nat.decEq` on its way to the stuck term (`demos/IrreducibleDecide.lean`). Between reducible and default sits one more level, for instances ([reducibility](https://lean-lang.org/doc/reference/4.36.0/Definitions/Recursive-Definitions/#reducibility)). `a + 0` reaches `Nat.add` only through the instances `instHAdd` and `instAddNat`, so `rfl` at the reducible level fails on `a + 0 = a`, and at the level that also opens instances it succeeds (`demos/InstanceReducible.lean`, read only; the tactic is not one of the course's):

```lean
#guard_msgs in
example (a : Nat) : a + 0 = a := by
  with_reducible_and_instances rfl
```

**The kernel ignores the seal.** `decide +kernel` hands the whole computation to the kernel. On the sealed `doubleI`, where plain `decide` got stuck, it succeeds, with no axiom (`demos/KernelIgnoresIrreducible.lean`, read only):

```lean
theorem doubleI_two : doubleI 2 = 4 := by
  decide +kernel

/-- info: 'KernelIgnoresIrreducible.doubleI_two' does not depend on any axioms -/
#guard_msgs in
#print axioms doubleI_two
```

The same holds for `gcdSub` (`demos/GcdSubKernel.lean`, read only):

```lean
theorem gcdSub_zero_six : gcdSub 0 6 = 6 := by
  decide +kernel

/-- info: 'GcdSubKernel.gcdSub_zero_six' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms gcdSub_zero_six
```

Its two axioms are the well-founded footprint of {{lesson 41-03}}.
:::

:::deeper Where the kernel stops
A `partial def` reaches the kernel as an `opaque` constant, a name and a type with no body, so the kernel has nothing to unfold (`demos/PartialKernel.lean`, read only):

```lean
partial def countDown (n : Nat) : Nat := if n = 0 then 0 else countDown (n - 1)

/--
error: Tactic `decide` failed to reduce
  @decide (countDown 3 = 0) (instDecidableEqNat (countDown 3) 0)
to `true` or `false`.

Reduction got stuck at
  (countDown 3).beq 0
-/
#guard_msgs in
example : countDown 3 = 0 := by
  decide +kernel
```

The demo shows the same stop at a constant declared `opaque`, `sealedThree.beq 3`; an axiom, which has no body either, stops it too, as `Classical.choice` stopped plain `decide` above.
:::

## IN YOUR EDITOR

Open `chapters/41-under-the-hood/examples/TransparencyMoves.lean` and put the cursor at the end of line {{fact 41-under-the-hood/examples/TransparencyMoves#i1 line}}, the `unfold doubleI` line. The Infoview shows:

:::state 41-under-the-hood/examples/TransparencyMoves@i1 after

Move the cursor to the start of the line and compare: before, the goal names `doubleI`; after, it shows the body. Then replace `unfold doubleI` with `exact h` and read the message. Check the worked file from the repository root:

```sh
./prove check chapters/41-under-the-hood/examples/TransparencyMoves.lean
```

:::expected 41-under-the-hood/examples/TransparencyMoves

Then check this lesson's exercises with `./prove check 41-04`.

## PRACTICE

**Warm-up** (`41-04-ex1`): two blank proofs about a supplied subtype of nonzero numbers: one number with two proofs gives one element, and two elements with the same number are equal.

**Core, code** (`41-04-ex2`): a storage helper `slots` is sealed with `@[irreducible]` and published with one equation. Prove three facts a caller needs through that equation; `unfold` and `decide` are turned off.

**Core, math** (`41-04-ex2m`): restate "3 divides b" as a remainder, then let `decide` settle three closed cases through the restatement.

Do either Core variant; both count.

**Read the proof state** (`41-04-st`, off the clock): five tactic and definition pairs on a fresh definition, `triple`, each "closes" or "fails", and the goal after a teammate's `unfold`. Then finish the teammate's proof.

:::exercises

## EXPLAIN IT

Open `chapters/41-under-the-hood/NOTES.md` (run `./prove notes 41` first if it does not exist yet) and answer the three prompts under 41-04, about the Core exercise you did (`41-04-ex2` or `41-04-ex2m`).

Compare your answers with "41-04 check your explanation" in `chapters/41-under-the-hood/HINTS.md`.

## CARDS

```card
id: 41-04-a
q: Which of `exact`, `rfl`, `decide`, `rw` and `simp only` may unfold an ordinary definition such as `double`?
a: `exact`, `rfl` and `decide`: they compare or compute up to default transparency. `rw` finds its pattern only as written (up to instances), then tries `rfl` at the reducible level, which does not open `double`. `simp only` matches up to definitions marked `@[reducible]`. `unfold double` opens it by name, at any level.
```

```card
id: 41-04-b
q: On the goal `double n = 4` with `h : n + n = 4`, `rw [h]` fails, and Lean prints "Tactic `rewrite` failed: Did not find an occurrence of the pattern" with the pattern `n + n` and the target `double n = 4` (`demos/RwNoUnfold.lean`). An assistant summarises: "The rewrite failed because `n + n = 4` is false." Is the summary accurate?
a: No. The message never judges `h`. It says the text `n + n` does not occur in the goal as written, because it hides inside `double`. `exact h` closes the same goal, and `unfold double` followed by `rw [h]` works.
```
