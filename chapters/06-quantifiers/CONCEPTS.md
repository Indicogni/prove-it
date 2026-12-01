<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 06 · Quantifiers: ∀ is a function, ∃ is a sealed pair

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the step-by-step proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

Chapter 05 asked three questions of every connective: how do you **state** it, how do you **prove** it when it is the goal, and how do you **use** it when a hypothesis has it. This chapter asks them of `∀` and `∃`. The answer that matters most is in the brackets: who chooses the value. When you prove a `∀`, nobody chooses the value: it is arbitrary, and you must handle any value. When you use a `∀`, you choose. For `∃` it is the other way round. Figure I601 in 06-04 draws these rows next to the connectives of figure I10.

| Statement | Read it as | Prove it (goal) | Use it (hypothesis `h`) |
|---|---|---|---|
| `∀ x, P x`, typed `\forall` | "for all `x`, `P x`" | `intro x`: SAFE. `x` is arbitrary; you cannot choose it. | `h a`, a proof of `P a`: you choose `a`. `have ha := h a` keeps `h` (SAFE); `specialize h a` replaces it (CHOICE). |
| `∃ x, P x`, typed `\exists` | "there exists `x` with `P x`" | `exists w` or `refine ⟨w, ?_⟩`: CHOICE, you choose the witness `w`. `exact ⟨w, hw⟩`: SAFE, a wrong `w` fails on that line. | `obtain ⟨x, hx⟩ := h` or `rintro ⟨x, hx⟩`: SAFE. `x` is fixed but unknown; you only know `hx`. |
| `¬ ∀ x, P x` | "not every `x` has `P`" | `intro h`, then reach `False`, often by applying `h` to one counterexample. | `Classical.not_forall.mp h`, a proof of `∃ x, ¬ P x`: this direction is classical. |
| `¬ ∃ x, P x` | "no `x` has `P`" | `rintro ⟨x, hx⟩`, then reach `False`. | `h ⟨a, ha⟩` is a proof of `False`; `not_exists.mp h` is a proof of `∀ x, ¬ P x`. |

The order of quantifiers is part of the statement. In `∀ n, ∃ m, …` the witness `m` may depend on `n`; in `∃ m, ∀ n, …` one `m` must serve every `n` (figure I14 in 06-05).

## 06-01 · ∀ is a function

`∀ x : T, P x` is read "for all `x` of type `T`, `P x`". `T` is the **domain**, the type the quantifier ranges over, and `P x` is a statement about `x`. A proof of it is a function: give it any value `a` of type `T`, and it returns a proof of `P a`. One function covers every value at once. That is the difference from a test suite, which checks the values someone chose and stops somewhere.

**Proving a ∀.** `intro x` moves `x` into the context and leaves the goal `P x`. This `x` is **arbitrary**: you know only its type, and you cannot choose it. A proof that works for it works for every value. `intro` is SAFE. `decide` cannot help here: after `intro`, the goal mentions `x`, which has no value to compute with.

**Using a ∀.** Apply it. With `h : ∀ x, P x`, the term `h a` is a proof of `P a`, and here you choose `a`. `have ha := h a` adds that fact and keeps `h` (SAFE). `specialize h a` replaces `h` by `h a`, so the general fact is gone (CHOICE): a later goal about another value may become unprovable. Library lemmas are `∀` facts too: `Nat.lt_add_one 5` is a proof of `5 < 5 + 1`.

**An arrow is a ∀.** `p → q` is `∀ (_ : p), q`, a `∀` over proofs of `p` whose body does not mention the proof. Lean prints such a `∀` as an arrow. When the body does mention the bound name, the type of the result changes with the argument, which is why a proof of a `∀` is called a dependent function. Arguments in braces, such as `∀ {n m k : Nat}`, are the same `∀`; Lean fills them in.

**Shorthand.** `∀ n ≥ 5, P n` is `∀ n, n ≥ 5 → P n`, and `∀ x ∈ xs, P x` is `∀ x, x ∈ xs → P x`; `intro` takes two names for each. A `∀` over a written-out list is finite, so `decide` can settle it.

**A counterexample.** To refute `∀ n, P n`, assume it and apply it to one value where `P` fails. Each argument you give the assumption removes one layer of its type (`demos/ApplyStepByStep.lean`); when the result is a closed false fact, `absurd` with a `by decide` proof of its negation finishes (`not_all_below_fifty` in `examples/OddCounterexample.lean`).

**For programmers.** A `∀` proof is a generic function that nobody runs: Lean checks once that it has its type, and that check covers every argument. Here the `∀` ranges over values such as users and numbers; a `∀` over types is the generic parameter `{α}` of chapter 01.

**For proof writers.** `intro` is "let `n` be arbitrary" (∀-introduction). Its side condition, that the variable occurs free in no open assumption on which the derivation depends, holds because `intro` makes a new local, even when its display name repeats an old one (06-02's `x✝`). Applying `h` to `t` is ∀-elimination. On paper ∀ x ∈ S ranges over a set; in Lean the domain is a type, and `x ∈ S` becomes a hypothesis.

A worked example that is not an exercise, from `examples/BoundedForall.lean`: every number from 5 up is at least 3. `intro` names the number and its bound; `n ≥ 5` means `5 ≤ n`, and `Nat.le_trans` chains it after `3 ≤ 5`.

```lean
theorem at_least_three : ∀ n ≥ 5, n ≥ 3 := by
  intro n hn -- @at b1 -- @safe
  exact Nat.le_trans (by decide) hn -- @at b2 -- @safe
```

The mistakes, with Lean's messages:

- Handing over the function instead of a value of it (`exact everyone` for the goal `canView alice`):

```text
error: Type mismatch
  everyone
has type
  ∀ (u : User), canView u
but is expected to have type
  canView alice
```

- `decide` after `intro n`:

```text
error: Expected type must not contain free variables
  n < n + 1
```

- `specialize h alice` when the proof needs `h` again for `bob`: no error at the step, and later a goal `canEdit bob` with only `h : canEdit alice` in its context (`demos/SpecializeForgets.lean`).

Read more: "Quantifiers and Equality" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/); G. Gentzen, "Untersuchungen über das logische Schließen I", Mathematische Zeitschrift 39 (1935), for ∀-introduction and ∀-elimination.

## 06-02 · Bound and free names

**The idea.** A binder (`∀ x`, `∃ x`, `fun x =>`, or a parameter `(x : Nat)` before the colon) introduces a name and marks out its scope. Inside that scope the name is **bound**: it stands for whatever value the binder supplies. A name that no binder in the statement supplies is **free**, and must be bound outside it, by a parameter or a definition; otherwise Lean stops with "Unknown identifier" (`demos/NamesInScope.lean`). Two consequences. First, renaming a bound variable consistently changes nothing: `(∀ x : Nat, x < x + 1) = (∀ y : Nat, y < y + 1)` is proved by `rfl`, and the course's statement lock compares terms, so it ignores bound names too. Second, a binder may reuse a name already in scope. Then the inner variable **shadows** the outer one, and after `intro` both sit in the context; the state shows the older one with a dagger, `x✝`, a label you cannot type (figure I53).

**For programmers.** Shadowing is the inner `let x` that hides an outer `x`. A function's parameter is bound and the variables it captures are free. Lean, like most languages, allows shadowing; the proof state keeps the hidden variable visible.

**For mathematicians.** This is the bound index of ∑ i, the x of ∫ f(x) dx, and alpha-conversion. A lemma's letters are bound too: in `Nat.dvd_trans {a b c : Nat}`, the `a` is not yours, and Lean fills it at each use (`demos/BoundIndex.lean`).

**Worked example** (`examples/FreshNames.lean`): one statement, two proofs that differ only in a name.

```lean
theorem succ_above_same (n : Nat) (hn : 0 < n) : 0 < n ∧ ∀ n : Nat, n < n + 1 := by
  constructor -- @at t1 -- @safe
  · exact hn -- @at t2 -- @safe
  · intro n -- @at t3 -- @safe
    exact Nat.lt_add_one n -- @at t4 -- @safe
```

After `intro n` the parameter is shown as `n✝`, and `hn` is about `n✝`; `n` now names the new, arbitrary number, so `Nat.lt_add_one n` is about the right one. `succ_above_fresh` writes `intro m` instead, and its state has no dagger. Both proofs are the same to the kernel. The reused name matters when the proof must type the parameter after the `intro`: the text `n` then reaches only the new number, so `Nat.le_refl n` is a mismatch on `n✝` (`demos/ReusedNameFails.lean`), while a fresh name, or a `_` that unification fills, reaches the parameter (`param_needed_same`).

**The real mistakes.**

- Treating two variables with one name as one. In `demos/ShadowedName.lean` a parameter `x` with `h : x > 5` sits under the statement `∀ x : Nat, x > 5`; after `intro x`, `exact h` fails:

```text
error: Type mismatch
  h
has type
  x✝ > 5
but is expected to have type
  x > 5
```

- Fixing the proof when the statement is wrong. Rename the bound variable and the statement above reads "every natural number is greater than 5", which is false; no tactic helps. State what you meant, for example `∀ y : Nat, y ≥ x → y ≥ 5`. The same slip with a request limit is `demos/LimitHid.lean`.
- Expecting `rfl` to equate any two true statements. It checks that the two sides are definitionally equal, the same term after unfolding and computing (03-01); `demos/TrueButDifferent.lean` shows it refusing `∀ x : Nat, x < x + 1` against `∀ x : Nat, 0 ≤ x`, and accepting `∀ x : Nat, x > 0` against `∀ x : Nat, 0 < x`, since `>` unfolds to `<`. Two true propositions are equal in Lean by `propext` (05-06), which takes an argument for each direction, not `rfl`.

**Read more.** "Dependent Type Theory" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Dependent-Type-Theory/), on function abstraction, where expressions that differ only by a renaming of bound variables are called alpha equivalent; "Quantifiers and Equality" in the same book for `∀` as a binder; N. G. de Bruijn, "Lambda calculus notation with nameless dummies" (1972), for how a term can refer to a bound variable without a name.

## 06-03 · ∃ is a sealed box

**The idea.** `∃ n, P n`, read "there exists an `n` with `P n`", is an inductive proposition with one constructor (`demos/PrintQuantifiers.lean`):

```lean
/-- info: Exists.intro.{u} {α : Sort u} {p : α → Prop} (w : α) (h : p w) : Exists p -/
#guard_msgs in
#check Exists.intro
```

So a proof of it is a pair: a *witness* `w` from the domain and a proof of `P w`. Figure I13 draws it as a sealed box. To **use** `h : ∃ n, P n`, open it: `obtain ⟨n, hn⟩ := h`. Afterwards `n` is fixed but unknown, and `hn : P n` is all you know about it; you do not get to choose it. The move is SAFE: `⟨n, hn⟩` would rebuild `h`. When the goal assumes the box, as in `¬ ∃ n, P n`, `rintro ⟨n, hn⟩` introduces and opens it in one line. No line may mention `n` before the line that opens the box.

Divisibility on `Nat` is a box too: `obtain ⟨c, hc⟩ := h` on `h : a ∣ b` gives `hc : b = a * c` (`demos/OpenDivides.lean`). The shorthand `∃ x > 0, P x` means `∃ x, x > 0 ∧ P x`, and `obtain ⟨x, hx0, hx⟩ := h` opens both layers.

The seal: `obtain` and `cases` open an `∃` only while proving a proposition ("eliminate into `Prop`": use it only to build a proof). They cannot hand a program the witness. `Classical.choose` gives some witness by the axiom of choice, at a price: Lean cannot run it, and `Classical.choice` joins the axiom list (`demos/ChooseWitness.lean`). Propositions whose proofs carry no hidden data, such as `False`, `And` and `Eq`, are exempt from the seal.

**For programmers.** Think of a value behind an interface that you may use through what it promises but never inspect, except that opening the box hands the value to proofs only. Values that carry evidence a program may read are subtypes (chapter 21).

**For mathematicians.** This is ∃-elimination: from ∃x P(x) and a proof of C from P(a), for a fresh a not in C or other assumptions, conclude C. "Fresh" is "fixed but unknown". On paper every C is a statement anyway; Lean also builds data, and to get an object out of an ∃, paper and Lean alike use the axiom of choice.

**Worked example** (`demos/WitnessNotData.lean`): a positive number exists, so not every number fails to be positive.

```lean
theorem not_all_zero (h : ∃ n : Nat, n > 0) : ¬ ∀ n : Nat, ¬ n > 0 := by
  intro hall
  obtain ⟨n, hn⟩ := h
  exact hall n hn
```

Open the box, then use the `∀` at the box's value. The same file shows the program version failing.

**The real mistakes.**

- Using the names before opening the box (`generated/out/06-quantifiers/demos/UnopenedBox.txt`):

```text
chapters/06-quantifiers/demos/UnopenedBox.lean:11:24: error: Unknown identifier `n`
chapters/06-quantifiers/demos/UnopenedBox.lean:11:26: error: Unknown identifier `hn`
```

- Using the `∀` at some other value before opening the box. In `demos/NotEveryoneEdits.lean`, `specialize hall admin` leaves `hall : canEdit admin`, which says nothing about the box's user `u`, and the goal `False` is out of reach.
- Asking a program for the witness. In `demos/WitnessNotData.lean` Lean refuses with "recursor `Exists.casesOn` can only eliminate into `Prop`".

**Read more.** "Quantifiers and Equality" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/); "Inductive Types" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Inductive-Types/), on which propositions may be taken apart to build data; Gerhard Gentzen, "Untersuchungen über das logische Schließen I", Mathematische Zeitschrift 39, 1935 ([doi:10.1007/BF01201353](https://doi.org/10.1007/BF01201353)).

## 06-04 · Building witnesses

**The idea.** To prove `∃ x, P x` you build a pair: a **witness** `w`, and a proof that `P w` holds. The constructor is `Exists.intro w h`, written more briefly `⟨w, h⟩` (read "a witness and its proof"). The second part is about the first: change the witness and the fact you must prove changes with it. Lean never searches for a better witness and never repairs yours. It checks the one you gave.

There are three common ways to give it, and they differ in when a wrong choice shows up:

| Move | Badge | With a wrong witness |
|---|---|---|
| `exact ⟨w, hw⟩` | SAFE | fails on that line: the proof travels with the choice |
| `exists w` | CHOICE | leaves a false goal; `exists` then tries `trivial` on what is left |
| `refine ⟨w, ?_⟩` | CHOICE | leaves a false goal for the next line |

You may also delay the choice. `refine ⟨?_, ?_⟩` (SAFE) leaves the witness as a hole, a goal of its own whose type is the domain, such as `Nat`. When a later line proves the property with a lemma, Lean fills the hole by unification, matching the lemma's statement against the goal (03-03). The witness is still in the finished proof; nobody skipped it (figure I54). `refine` names its holes `refine_1` and `refine_2`, in order, and a hole inside another goal prints with a `?`. Because tactics act on the first goal, and the first goal is the witness, name the property goal with `case refine_2 =>`.

A witness may use anything in the context. In `∀ n, ∃ m, m > n`, after `intro n`, the witness `n + 1` depends on `n`. And open the boxes you hold before you choose: a witness chosen before `obtain` cannot use what the box contains.

The domain can be any type, propositions included. The check in 05-05 that the edit rule's three hypotheses can hold together is the statement `∃ owner editor canEdit : Prop, …`, and its witnesses are `True`, `False` and `True` (`edit_rule_can_apply` in `examples/Witnesses.lean`). Several `∃`s in a row take their witnesses in order inside one pair of brackets.

**For programmers.** A proof of `∃` is a search result with its evidence. The checker verifies the evidence and never sees how you found it.

**For mathematicians.** This is ∃-introduction: exhibit, then verify. Every proof in this lesson names its witness, the constructive reading; a classical proof of an `∃` need not (06-06). Naming the witness does not keep `Classical.choice` off the axiom list when a library check needs it: deciding `∈` on a list does, while deciding a comparison does not (`demos/MemberAxioms.lean`).

**Worked example** (`examples/Witnesses.lean`, statement A of the chapter):

```lean
theorem above_every : ∀ n : Nat, ∃ m, m > n := by
  intro n -- @at a1 -- @safe
  exact ⟨n + 1, Nat.lt_add_one n⟩ -- @at a2 -- @safe
```

**The real mistakes.**

- A witness without the property. `exists 2` for `∃ n : Nat, 3 < n` leaves `3 < 2`, and the report points at the `by` (`generated/out/06-quantifiers/demos/WrongWitness.txt`):

```text
chapters/06-quantifiers/demos/WrongWitness.lean:10:42: error: unsolved goals
⊢ 3 < 2
```

- The same wrong witness inside a pair fails on its own line, inside the pair (`demos/WitnessCheckedNow.lean`):

```text
error: Tactic `decide` proved that the proposition
  3 < 2
is false
```

- After `refine ⟨?_, ?_⟩`, writing the lemma on the next line without `case`: it lands on the witness goal, which asks for a number (`demos/HoleGoalFirst.lean`):

```text
error: Type mismatch
  Nat.lt_add_one 3
has type
  3 < 3 + 1
of sort `Prop` but is expected to have type
  Nat
of sort `Type`
```

**Read more.** "Quantifiers and Equality" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/) (the existential quantifier); the tactic reference in the [Lean language reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/) for `exists` and `refine`.

## 06-05 · Order matters

**The idea.** A quantified statement is a sequence of choices, read left to right. At each `∀` the sceptic chooses, and you must handle any value; at each `∃` you choose. A choice can use only what was chosen before it: **a witness may depend only on names written before it** (figure I14). So `∀ n, ∃ m, m > n` lets `m` be `n + 1`, a different `m` for each `n`, while `∃ m, ∀ n, m > n` asks for one `m` fixed before any `n` is named, and the `n` chosen afterwards can be `m` itself. The first is true on `Nat`; the second is false.

Order changes the meaning, not the truth value by any rule. `∃ m, ∀ n, n * m = 0` is true with `m = 0`. One direction always holds: `∃ m, ∀ n, P m n` implies `∀ n, ∃ m, P m n`, because the one `m` works for each `n`. The domain is the type a quantifier ranges over; a bound or membership hypothesis restricts it to a smaller **range**, and that restriction is part of the statement too: `∀ n, ∃ m, m > n` is false when every quantifier is restricted to the numbers below 5 (`A_below_five_fails` in `examples/QuantifierOrder.lean`).

Quantifiers with a condition pair with their own connective. "Some P is a Q" is `∃ x, P x ∧ Q x`; "every P is a Q" is `∀ x, P x → Q x`. The swapped forms are traps: `∃ x, P x → Q x` holds as soon as one `x` is not a P (`∃ n : Nat, n > 10 → n < 5` is proved with `n = 7`, which is neither above 10 nor below 5; figure I602), and `∀ x, P x ∧ Q x` says that everything is a P.

*If you program:* `∀ n, ∃ m` is a function from `n` to `m`; `∃ m, ∀ n` is a constant fixed before any caller arrives. *If you write proofs:* "for each `n`, choose `m(n)`" against "choose `m`, then let `n` be arbitrary"; continuity and uniform continuity differ in exactly this way. A rule `m(n)` is a Skolem function, and `∀ n, ∃ m, P n m` holds exactly when one exists (with choice, in general).

**A worked example that is not an exercise.** "There is a number that divides every number" is `∃ d : Nat, ∀ n : Nat, d ∣ n`, true with `d = 1` (each `n` is `1 * n`). Its swap, "every number has a divisor", `∀ n, ∃ d, d ∣ n`, is true too, with `d = n` or `d = 1`. Now ask for a divisor above 1: `∃ d, 1 < d ∧ ∀ n, d ∣ n` is false (no `d` above 1 divides 1), and `∀ n, 1 < n → ∃ d, 1 < d ∧ d ∣ n` is true (take `d = n`). The condition `1 < d` sits inside the `∃` with `∧`; the condition `1 < n` sits under the `∀` with `→`.

**Real mistakes.** Making the witness a hole before the variable it should depend on exists. `demos/WitnessTooEarly.lean` opens `∃ m, ∀ n, m > n` with `refine ⟨?m, ?h⟩`, introduces `n`, and offers `Nat.lt_add_one n`; Lean cannot put `n + 1` into a hole made before `n`:

```text
  Nat.lt_add_one n
has type
  n < n + 1
but is expected to have type
  ?m > n
```

Picking a constant witness for a statement whose witness must follow a variable: `demos/ConstantTimeout.lean` writes `exists 300` after `intro r`, and the goal left, `r ≤ 300`, is false at `r = 301`.

**Read more.** "Quantifiers and Equality" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/); the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) on the anonymous constructor and existential quantification.

## 06-06 · Negating quantified statements

**The idea.** To refute a statement is to prove its negation, and `¬ P` is `P → False`. A `¬` in front of a quantifier can be moved inward, one quantifier at a time, and each quantifier it passes flips: `¬ ∀ x, P x` becomes `∃ x, ¬ P x` (the law `Classical.not_forall`), and `¬ ∃ x, P x` becomes `∀ x, ¬ P x` (the law `not_exists`). So `¬ ∀ n, ∃ m, P n m` becomes `∃ n, ∀ m, ¬ P n m` (figure I150), and past an arrow, `¬ (p → q)` becomes `p ∧ ¬ q`. The moved-in form says what to find. Each law has two directions, four in all for the quantifiers. Three need no axiom; only "not every `x` has `P`, so some `x` lacks it" lists `Classical.choice`, because a proof of `∃` must name an `x` and "not every" names none (`demos/NegationAxioms.lean`). The arrow is the same story: `p ∧ ¬ q` refutes `p → q` with no axiom, while getting `p` back out of `¬ (p → q)` is classical (`demos/NegatedArrow.lean`). So when you refute, aim for the free direction: find the counterexample yourself, and use it against the claim. This gives the prove-or-refute workflow that Gate 06 uses: write the statement and its moved-in negation, test small cases until you believe one, then prove that one.

**For programmers.** A failing test is a proof of `¬ ∀`: one input breaks the spec. Proving that no input fails is the `∀` side, and only a proof covers an unbounded input type. `decide` settles a closed statement over a bounded range, such as three logged requests, but not one about every natural number.

**For mathematicians.** These are de Morgan's laws for quantifiers. Lean proves the classical direction and records the axiom; a constructive reader accepts the other three.

**Worked example** (`examples/PushNegation.lean`): the hook's false statement B, `∃ m, ∀ n, m > n`, has the moved-in negation "every bound is beaten somewhere", proved with `n := m`; that proof then refutes B through the free direction.

```lean
theorem every_bound_fails : ∀ m : Nat, ∃ n : Nat, ¬ m > n := by
  intro m -- @at s1 -- @safe
  exact ⟨m, Nat.lt_irrefl m⟩ -- @at s2 -- @safe
```

```lean
theorem no_largest_from_push : ¬ ∃ m : Nat, ∀ n : Nat, m > n := by
  rintro ⟨m, hm⟩ -- @at s3 -- @safe
  obtain ⟨n, hn⟩ := every_bound_fails m -- @at s4 -- @safe
  exact hn (hm n) -- @at s5 -- @safe
```

**The real mistakes.**

- Moving the negation in your head and handing Lean the witness. The goal is still `¬ ∀`, a function, so `exact ⟨9, by decide⟩` fails (`demos/NotForallIsNotPair.lean`). Start with `intro h` and use `h` at the counterexample, or prove the moved-in `∃` first:

```text
error: Invalid `⟨...⟩` notation: The expected type
  (∀ (n : Nat), n % 2 = 1 → n % 3 ≠ 0) → False
is not an inductive type
```

- Asking `decide` about `¬ IsPrime 9` (`demos/PrimeNotDecided.lean`). Two layers stop it: `decide` does not look inside the definition `IsPrime`, and once `show` has written it out, no procedure covers `∀ m, m ∣ 9 → …`, a shape Lean does not recognise (it does recognise `∀ i, i < k → …`). Assume `IsPrime 9`, keep its `∀` half, and use it at the divisor 3:

```text
error: failed to synthesize
  Decidable ¬IsPrime 9
```

- Switching to `False` too soon. From `h : ¬ ∀ n, P n`, `exfalso` leaves a goal that `h` cannot reach, because `h` can be true (`demos/ExfalsoOnNotForall.lean`). Keep the goal and use the classical law, or proof by contradiction.

**Read more.** "Quantifiers and Equality" and "Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/); Dirk van Dalen, *Logic and Structure*, chapter 5 (intuitionistic logic), for which quantifier laws hold without excluded middle.
