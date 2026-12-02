<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 03 · A statement is a type, a proof is a value

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the labs and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

One rule runs through the whole chapter: **a statement is a type, and a proof is a value of that type.** `2 + 2 = 4` is a type in the same sense that `Nat` is; a proof of it is a value, as `3` is a value of `Nat`. A false statement such as `2 + 2 = 5` is still a type; it has no value. Everything else follows from asking, for each kind of statement, what its values look like. Figure I9 lays the answers side by side with the shapes of programs a programmer already knows.

![Figure I9: each program type beside the statement it matches and what a proof of that statement is. "and" is a pair, "implies" is a function; the dashed rows wait for chapters 05 and 06.](figures/I9-curry-howard-table.svg)

How to read what you see:

| You see | Read it aloud as | Lesson |
|---|---|---|
| `b : Bool` | "b is one of the two values `true` and `false`" | 03-01 |
| `P : Prop` | "P is a statement" (it may be false) | 03-01 |
| `h : P` | "h is a proof of P" | 03-01 |
| `p ∧ q` | "p and q": its proofs are pairs | 03-02 |
| `p → q` | "p implies q": its proofs are functions from proofs of `p` to proofs of `q` | 03-02 |
| `sorry` | "a hole": a value nobody built, which rests on the axiom `sorryAx` | 03-03 |
| `a ∣ b` (typed `\mid`) | "a divides b" | 03-04 |

Which value proves which goal, with what the chapter has so far:

| The goal is | A proof is | Lesson |
|---|---|---|
| an equation about fixed values whose two sides compute to the same value | `rfl` | 03-01 |
| a claim with a `Decidable` instance Lean can run (`5 ≤ 12`, or a Bool form `decide P = false`) | `decide` | 03-01 |
| `True`, or a statement you defined that unfolds to `True` (`IsEven 4`) | `trivial` | 03-02 |
| `p ∧ q` | a pair `⟨hp, hq⟩`, halves in the goal's order | 03-02 |
| `p → q` | a function `fun h => …` | 03-02 |
| a statement a hypothesis or a named theorem already proves | its name, or its name applied to what it needs (`even_add_two _ h`, `Nat.dvd_trans hab hbc`) | 03-03, 03-04 |

A **claim about fixed values** mentions no variables at all, only fixed values. Being about fixed values is neither needed nor enough for `decide`: what lets it settle a claim is a `Decidable` instance it can run. `IsEven 4` is about fixed values and has none; a claim about every `n` below a bound has one.

## 03-01 · Prop is not Bool

**The idea.** A `Bool` is the answer of a program that ran on one input; a claim can be about every input, and for some families of claims no single program answers every member correctly. So Lean has two kinds of "true". `Bool` is the type of the values `true` and `false`; `isEven` computes one of them, and `#eval` runs it. `Prop` is the type of statements, such as `2 + 2 = 5` or `IsEven 4`. In this course a statement holds when it has a proof, and a false statement is still a statement (`demos/PropOrBool.lean`). `=` (read "equals") builds a statement; `==` (read "test-equals", from the class `BEq`) computes a `Bool`.

![Figure I42: a Bool is a value a computation produces; a Prop is a statement that holds when it has a proof; decide crosses to a Bool, and back to a proof, only through a Decidable instance.](figures/I42-two-worlds-bool-computes-prop-states.svg)

The colon always means "has type": read `h : P` aloud as "h is a proof of P" (`demos/ColonHasType.lean`).

A **decision procedure** for `P` is an instance of `Decidable P`: a program that computes `true` or `false`, with a proof that the answer is right. The function `decide` turns `P` into a `Bool`; the tactic `decide` runs it and turns a `true` answer into a proof. The library has instances for `=`, `<` and `≤` on `Nat`; `IsEven 4` has none, because instance search does not unfold `IsEven` (`demos/NoDecisionForIsEven.lean`).

`rfl` proves an equation whose two sides compute to the same value. On `≤` it fails even for `5 ≤ 5`, because core Lean registers no reflexivity lemma for `≤` on `Nat`; inequalities need `decide`. A false claim about fixed values is shown false through its Bool form: `decide (2 + 2 = 5) = false` is provable.

**For programmers.** A `Prop` is closer to an interface than to a boolean: a proof implements it, and some have no implementation. A `Decidable` instance is a `check()` that ships with a certificate.

**For mathematicians.** "Holds" here means "has a proof term" (the Curry–Howard and BHK reading), not truth in the standard model. Decidability is not about having no variables: `decide` proves `∀ n : Nat, n < 3 → n * n < 9` (`demos/DecideBounded.lean`). Mathlib gives ℝ only a classical equality instance, so `decide` has nothing to run on an equation between reals, and Mathlib proves one by reasoning about numerals; behind that design, no algorithm decides equality of real numbers.

**Worked example** (`examples/TwoWorlds.lean`): `rfl` compares the two sides of `2 ≤ 10`, which differ; and even when they agree, core Lean has no reflexivity lemma for `≤` on `Nat`. The decision procedure settles it.

```lean
theorem two_le_ten : 2 ≤ 10 := by
  decide -- @at w2 -- @safe
```

**The real mistakes.**

- Using `rfl` on an inequality: it compares the two sides, which differ, and even `5 ≤ 5` fails because core Lean has no reflexivity lemma for `≤` on `Nat` (`demos/RflOrDecide.lean`):

```text
error: Tactic `rfl` failed: The left-hand side
  2
is not definitionally equal to the right-hand side
  10
```

- Asking `decide` to prove a false claim (`demos/DecideFalse.lean`); prove the Bool form instead:

```text
error: Tactic `decide` proved that the proposition
  2 + 2 = 5
is false
```

- Expecting `decide`, `#eval` or `if` to work on a statement you defined (`demos/NoDecisionForIsEven.lean`):

```text
error: failed to synthesize
  Decidable (IsEven 4)
```

**More from the lesson.** `#print Decidable` (`demos/PrintDecidable.lean`, version-scoped) shows an instance's two fields: the answer, and a proof that it reflects the statement, which the kernel checks. Beside `&&` or in an `if`, Lean inserts `decide` for you (`demos/SilentDecide.lean`). With `open Classical`, every statement gets an instance, but `decide` cannot run it (`demos/ClassicalDecidable.lean`).

**Read more.** "Decidable Propositions" in the chapter "Type Classes" of [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Type-Classes/); "Propositional Equality" and "Basic Classes" in the Lean reference manual ([equality](https://lean-lang.org/doc/reference/4.36.0/Basic-Propositions/Propositional-Equality/), [`Decidable`](https://lean-lang.org/doc/reference/4.36.0/Type-Classes/Basic-Classes/)).

## 03-02 · A proof is a value

**The idea.** A proof of a statement is a value whose type is that statement, as `3` is a value of type `Nat`; the statement's own type is `Prop` (figure I306). A `theorem` is a `def` whose type must be a statement (`demos/TheoremNeedsProp.lean`). `True` has one proof, `trivial`, which also proves `IsEven 4`, because Lean computes both types before comparing. `rfl` proves that a value equals itself.

`p ∧ q` (read "p and q") is the structure `And` with two fields: **a proof of `p ∧ q` is a pair** `⟨hp, hq⟩`, a proof of `p` first and a proof of `q` second. `p → q` (read "p implies q"): **a proof of `p → q` is a function from proofs of `p` to proofs of `q`**, written with `fun` and used by applying it, `rule hp`. It does not say that `p` holds. The tactic `exact e` closes the goal when the type of `e` is the goal; after `by`, a value needs `exact` in front of it (`demos/ValueAfterBy.lean`). The tactic `trivial` tries a few closing steps.

![Figure I301: a proof of p ∧ q fills both slots of a pair, in order; a proof of p → q turns any proof of p into a proof of q.](figures/I301-pair-and-machine.svg)

**For programmers.** A statement is a type that states a specification; a proof is a value that meets it. `∧` is a pair type and `→` a function type, but nobody runs a proof: Lean checks once that it has its type. A `Bool` that is `true` is data, not evidence.

**For mathematicians.** `⟨hp, hq⟩` is ∧-introduction and `fun h => …` is →-introduction (Gentzen, 1935). Any two proofs of one proposition are definitionally equal (proof irrelevance), so only inhabitation matters.

**Worked example** (`examples/ProofValues.lean`, the even step): the identity function proves that adding 2 keeps a number even, because Lean computes `IsEven (n + 2)` to `IsEven n`.

```lean
theorem even_step (n : Nat) : IsEven n → IsEven (n + 2) := by
  exact fun h => h -- @at p3 -- @safe
```

**The real mistakes.**

- Building the pair in the wrong order (`demos/PairOrder.lean`, `⟨hq, hp⟩` for `p ∧ q`):

```text
error: Application type mismatch: The argument
  hq
has type
  q
but is expected to have type
  p
in the application
  And.intro hq
```

- Offering a `Bool` as a proof (`demos/BoolIsNotProof.lean`, where `fourIsEven` is `isEven 4`):

```text
error: Type mismatch
  fourIsEven
has type
  Bool
of sort `Type` but is expected to have type
  IsEven 4
of sort `Prop`
```

- Reading a proof of `p → q` as a proof of `p`. `even_step` holds at `n = 3` too, and gives no proof that 3 is even.

**More from the lesson.** `fun h => h` does not prove `IsEven n → IsEven (2 + n)` (`demos/EvenStep.lean`): addition recurses on its right argument, so `2 + n` is stuck on the variable `n`, and commutativity is a theorem (chapter 07).

**Read more.** "Propositions and Proofs" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/); "Logical Connectives" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Basic-Propositions/Logical-Connectives/); Philip Wadler, "Propositions as Types", Communications of the ACM 58(12), 2015 ([doi:10.1145/2699407](https://doi.org/10.1145/2699407)); Gerhard Gentzen, "Untersuchungen über das logische Schließen I", Mathematische Zeitschrift 39, 1935 ([doi:10.1007/BF01201353](https://doi.org/10.1007/BF01201353)).

## 03-03 · Holes and what they cost

**The idea.** Behind `sorry` stands `sorryAx`, an **axiom**: a constant the kernel accepts without a proof, whose type promises a value of any type (`demos/SorryAxiom.lean`). So `sorry` "proves" any statement, `2 + 2 = 5` among them (`demos/TwoPlusTwo.lean`). The file builds, with a warning at each declaration whose text contains the word.

A hole spreads. A theorem that uses a theorem proved by `sorry` rests on `sorryAx` too, and gets no warning of its own (`demos/SorrySpreads.lean`, `demos/StatusGap.lean`). `#print axioms <name>` follows a proof and every name it uses, and lists the axioms at the bottom; `./prove axioms <file>` does it for every declaration in a file. Read the list, do not predict it: `propext`, `Quot.sound` and `Classical.choice` are accepted principles, and any definition or library proof the theorem uses can bring them in (`demos/AxiomsFromDefinitions.lean`); `Classical.choice` alone marks a proof as classical; `sorryAx` is a hole.

![Figure I302: even_ten, whose proof is sorry, gets a warning; even_twelve, built on it, gets none, and #print axioms even_twelve walks from it through every name it uses to the hole.](figures/I302-a-hole-spreads.svg)

An empty list does not mean "no assumptions": hypotheses, definitions, library facts and the kernel are still trusted. Figure I37 draws those layers.

![Figure I37: the layers a theorem rests on, from its hypotheses down to the kernel; the axioms of the definitions and library proofs it uses show up in its axiom list.](figures/I37-what-a-theorem-rests-on.svg)

`_` is a hole that Lean fills by unification: it matches types piece by piece and takes the value that makes them agree (`IsEven ?n` against `IsEven 10` gives 10). When nothing forces the value, it reports the hole and the type it needs.

The workflow: state the theorem, write `sorry`, build on it, come back. You are done when the build has no `sorry` warning and the axiom list of the theorem you care about has no `sorryAx`.

**For programmers.** `sorry` is a TODO the type checker accepts, and nothing ever runs it. Put `./prove axioms` in CI, the checks a project runs on every change.

**For mathematicians.** `sorry` is "left as an exercise" in a text that later cites the exercise. `#print axioms` is a referee's dependency audit, done by the machine.

**Worked example** (`examples/HoleRepaired.lean`): the even chain with its hole filled, and a number left for Lean.

```lean
theorem even_twelve : IsEven 12 := even_add_two _ even_ten
```

**The real mistakes.**

- Trusting a green build. The warning appears only where `sorry` is written (`demos/SorrySpreads.lean`); the theorem built on it is silent:

```text
warning: declaration uses `sorry`
```

- Expecting `_` to find a proof in the context. It fills only what the term forces (`demos/HoleNamesItsType.lean`, pinned):

```lean
/--
error: don't know how to synthesize placeholder for argument `right`
context:
p q : Prop
hp : p
hq : q
⊢ q
-/
#guard_msgs in
theorem pair_hole (p q : Prop) (hp : p) (hq : q) : p ∧ q := ⟨hp, _⟩
```

**More from the lesson.** On a numeral, `IsEven` unfolds all the way to `True`, so Lean accepts `even_add_two 4 even_ten : IsEven 12`, or `even_ten` alone (`demos/NumeralsUnfold.lean`). The lesson's exercises add `attribute [irreducible] IsEven` after their base facts, so only the steps prove the claims.

**Read more.** "Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/); "Axioms" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Axioms/).

## 03-04 · What counts as a proof

**The idea.** A **proof** is a finite list of statements, each a hypothesis, a definition unpacked, a named fact applied, or a step by a rule of logic; the last is the claim. An example is not a step. For paper exercises the course grades with four questions (assumptions stated, definitions unpacked, each step justified, the claim reached); unpacking is the course's standard, not a law, since citing a known fact is a valid step. Lean checks steps and the final claim mechanically and accepts a cited lemma such as `Nat.dvd_trans hab hbc`.

`a ∣ b` is read "a divides b" and typed `\mid`: on `Nat`, there is a `c` with `b = a * c` (`demos/DvdDefinition.lean`). The keyboard bar `|` starts a `match` case (`demos/AsciiBar.lean`). `Nat.dvd_trans` takes the link from `a` first (`demos/DvdCards.lean`).

One claim in three languages: "for all" becomes binders before the colon, each "if" a named hypothesis, "then" the type after the colon. `A → B → C` groups as `A → (B → C)` and says the same as `A ∧ B → C` (`demos/CurriedArrows.lean`).

![Figure I303: the divisibility chain in prose, logic and Lean; lines join the parts that say the same thing, and notes say what changed form.](figures/I303-one-claim-three-languages.svg)

Every proof in chapter 03 is **direct**. To prove ¬P, assume P and reach False; **contradiction** proves P by assuming ¬P; **contrapositive** proves "not Q implies not P" in place of "P implies Q", and getting back needs excluded middle (chapter 05).

![Figure I149: proof patterns beside their Lean moves; solid cards are usable now, dashed ones come later.](figures/I149-proof-patterns-map.svg)

**For programmers.** A specification lives in three languages too: the ticket, the predicate, the type signature; only the last is checked.

**For mathematicians.** Lean's `∣` on `Nat` is the textbook definition: every number divides 0, and 0 divides only 0 (`demos/DvdCards.lean`).

**Worked example** (`examples/DivisibilityChain.lean`): the divisibility chain, one step.

```lean
theorem dvd_chain (a b c : Nat) (hab : a ∣ b) (hbc : b ∣ c) : a ∣ c := by
  exact Nat.dvd_trans hab hbc -- @at d2 -- @safe
```

**The real mistakes.**

- Giving the links in the wrong order (`demos/ChainWrongOrder.lean`):

```text
error: Application type mismatch: The argument
  hab
has type
  a ∣ b
but is expected to have type
  ?m.1 ∣ c
```

- Typing the keyboard bar in place of `∣` (`demos/AsciiBar.lean`):

```text
error: unexpected token ':='; expected '=>'
```

- Asking `decide` for a claim about every `a`, `b` and `c`: `decide` computes, so it needs numbers. The message is locked in `demos/DecideNeedsNumbers.lean`.

**More from the lesson.** The paper proof writes `b = a · k` and `c = b · m` with two letters; one letter for both proves a narrower claim. In `Nat.dvd_trans` the factors and the regrouping are inside the library's proof.

**Read more.** Daniel J. Velleman, *How to Prove It: A Structured Approach*, 3rd ed., Cambridge University Press, 2019, chapter 3, "Proofs"; "Propositions and Proofs" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/).
