<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 07 · Equality: computing versus proving

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the step-by-step proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

An equation `a = b` can be true for two different reasons. Either both sides **compute** to the same thing, using nothing but the definitions involved: then `rfl` proves it, and Lean calls the sides definitionally equal. Or the equation needs an **argument**: a proven equation used as a rewrite rule, a chain of such steps, or a tactic such as `omega` that searches for the argument itself. Every equation is a proposition, and those of the first kind have the proof `rfl`; most true equations do not, and `0 + n = n` is the standard example. When `rfl` refuses an equation, it has said "not by computation", never "false".

| You want to | Move | Lesson |
|---|---|---|
| check that both sides compute to the same thing | `rfl` | 07-01 |
| restate the goal as something it computes to, and have Lean check that | `change`, or `show` from 04-04 | 07-01 |
| see a definition's body in the goal | `unfold f` | 07-01 |
| replace one side of a proven equation by the other, in the goal | `rw [h]`, `rw [← h]` | 07-02 |
| turn an equation round | `symm`, or the term `Eq.symm h` | 07-02 |
| do the same inside a hypothesis | `rw [h] at hp`, `rwa [h] at hp` | 07-03 |
| prove that two functions are equal | `funext x`, then work on one `x` | 07-04 |
| chain equations, one reason per link | `calc` | 07-05 |
| close linear arithmetic over `Nat` and `Int` | `omega` | 07-05 |

## 07-01 · Why `n + 0` reduces and `0 + n` does not

**The idea.** `rfl` proves `a = a`. To accept `x = y`, Lean computes both sides with the defining equations of the functions in them, and checks that the results are the same term: the sides are **definitionally equal**. `+` on `Nat` is defined by two rows, and both look at the second number: `a + 0 = a` and `a + (b + 1) = (a + b) + 1` (`#check Nat.add.eq_def` in `demos/PrintAddition.lean`). With `0` on the right, the first row fires, so `n + 0` computes to `n` whatever `n` is. With a variable on the right, neither row fires, so `0 + n` is **stuck** (figure I16). The equation `0 + n = n` is still true for every `n`. It is true by an argument, not by computation. Every equation is a proposition (logicians call `=` propositional equality); some true equations are also definitionally equal, which `rfl`, `change`, `show` and `exact` see through, and the others need a proof. Computation never splits into cases: splitting `n` into `0` and `k + 1` by hand leaves `(0 + k) + 1 = k + 1`, the same question about `k`, which is why chapter 08's induction is needed.

Three tools make the computation visible. `#reduce e` computes `e` as far as it can and prints the rest, in Lean's internal form. `unfold f` replaces `f` in the goal by its definition; on Peano's `MyNat.add MyNat.zero n` it leaves the whole `match` waiting for `n`. `change t` replaces the goal by `t`, and Lean accepts only when `t` and the goal are definitionally equal, so it works as a probe.

**For programmers.** This is what an evaluator can do with unknown inputs: it takes a branch only when the value it branches on is known. `List` append is the mirror image of `+`: `++` takes apart its first list, so `[] ++ xs` computes to `xs` and `xs ++ []` is stuck.

**For mathematicians.** These are Peano's equations, with recursion on the second summand, as in Dedekind (1888) and Peano (1889). Martin-Löf's intensional type theory (1975) separates judgmental equality, which holds by computation, from the identity type, whose elements are proofs; Lean's "definitionally equal" is the first and `Eq` the second. Multiplication recurses on its second factor too, so `d * 0` computes to `0` and `d * 1` only to `0 + d`.

**Worked example** (`demos/AddFrames.lean`). With a known number on the right, every step applies, even with `0` on the left. The trailing `+ 1` of the second row is `Nat.succ`, the successor constructor. `0 + 3` reduces to `Nat.succ (0 + 2)`, then `Nat.succ (Nat.succ (0 + 1))`, then `Nat.succ (Nat.succ (Nat.succ (0 + 0)))`, then `Nat.succ (Nat.succ (Nat.succ 0))` by the first row, which is the number `3`. What blocks `0 + n` is the variable on the right, not the zero on the left. (For numerals `rfl` compares values, so it also accepts `0 + 3 = (0 + 1) + 2`; the traces with a variable are where the rows decide.)

**The real mistakes.**

- Expecting `rfl` to prove a true equation that does not compute (`generated/out/07-equality/demos/ZeroAddStuck.txt`):

```text
error: Tactic `rfl` failed: The left-hand side
  0 + n
is not definitionally equal to the right-hand side
  n
```

- The same as a term, where the message is about `rfl`'s type (`generated/out/07-equality/demos/HookTwoSums.txt`):

```text
error: Type mismatch
  rfl
has type
  ?m.1 = ?m.1
but is expected to have type
  0 + n = n
```

- Guessing which side a definition looks at. Appending nothing at the end feels free, but `++` takes apart its first list (`generated/out/07-equality/demos/AppendNilStuck.txt`):

```text
is not definitionally equal to the right-hand side
  xs
```

**Read more.** "Equality" in "Quantifiers and Equality", [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/); Per Martin-Löf, "An intuitionistic theory of types: predicative part" (Logic Colloquium '73, 1975); Richard Dedekind, *Was sind und was sollen die Zahlen?* (1888), for the recursive definition of addition.

## 07-02 · `rw` is find-and-replace with a proven equation

**The idea.** An equation proved once can be used everywhere. `rw [h]`, for `h : lhs = rhs`, turns `lhs` into a **pattern**, with a hole `?n` for each argument you did not give; finds the first match in the goal's text (each piece before the pieces inside it, and the whole left side, with everything inside it, before the right side) and fills the holes from it; replaces every copy of that piece with `rhs`; then tries a cheap `rfl`, which does not unfold the definitions of `+` and `*` (so `b + 0 = b` stays open), while Lean's built-in numeral support still handles literals and `+ 1` steps (so `2 * 3 = 6` and `n + 2 = n + 1 + 1` close; `demos/RwCheapRfl.lean`). The goal's text means the term Lean stores, with every bracket written out: `a + b + c` is `(a + b) + c`, so it holds no `b + c`, and the search meets the whole `(a + b) + c` before its parts. On `a * (b + c) = a * c + a * b`, `rw [Nat.add_comm]` swaps `b + c`, inside the left side, before it reaches the right side's sum (`demos/RewriteTargets.lean`). Each rewrite with a true equation is SAFE: the new goal is equivalent to the old one. `rw [← h]` uses `h` from right to left, `rw [h₁, h₂]` applies the rules in order, and a proof of `p ↔ q` works as a rule between statements (figure I15).

![Figure I15, frame 3: rw searches the goal's text, so a sum hidden inside eval is not found.](figures/I15-3-rw-pattern-not-in-the-text.svg)

**Reading a name.** The name spells the left side, read from the outside in: `Nat.mul_add` is `n * (m + k) = n * m + n * k`, `Nat.add_mul` is `(n + m) * k = …`, `Nat.zero_add` is `0 + n = n`, `Nat.add_zero` is `n + 0 = n`. `_comm` swaps the operands and `_assoc` moves the brackets. Guess a name, then `#check` it: a wrong guess prints "Unknown constant" (`demos/PrintEquality.lean`).

**Equality as a value.** `Eq.symm h : b = a` from `h : a = b`; the tactic `symm` turns the goal round instead. `Eq.trans h₁ h₂ : a = c` from `a = b` and `b = c`: two links of a chain (`calc`, 07-05, writes longer chains). `congrArg f h : f a = f b`: equal inputs give equal outputs, for any function `f`, such as `(· + 1)` (`examples/EqualityTerms.lean`). `Eq.subst` states Leibniz's law; its `motive` is the statement with a hole where `a` sits. `rw` builds its proofs from `Eq.mpr` and `congrArg` (`demos/RwBuildsTerm.lean` prints one).

**For programmers.** `rw` is a refactoring tool's "replace this exact expression", with a proof attached. It matches the expression tree, never values, and it does not look inside the bodies of the functions the goal calls.

**For mathematicians.** This is substitution of equals for equals (Leibniz's law). The difference from paper: commutativity does not make `1 * d` and `d * 1` the same text, so pick the rule whose left side is literally present, or restate the goal first with `show` or `change`.

**Worked example** (`examples/ZeroAddRewrite.lean`): one rewrite changes both copies of the same sum, and the goal closes.

```lean
theorem every_copy (a b : Nat) : (a + b) * (a + b) = (b + a) * (b + a) := by
  rw [Nat.add_comm] -- @at e1 -- @safe
```

**The real mistakes.**

- Rewriting with a sum that is only inside a definition: `rw [Nat.zero_add]` on `(Expr.add (Expr.num 0) e).eval = e.eval` finds no `0 + ?n` (`demos/RwSeesSyntax.lean`). Fix: `change 0 + e.eval = e.eval` first.
- Expecting `rw` to close a goal that is equal only by computation (`generated/out/07-equality/demos/RwStopsShort.txt`):

```text
error: unsolved goals
a b : Nat
h : a = b
⊢ b + 0 = b
```

  Fix: add `rfl`, or `Nat.add_zero` to the list.
- Rewriting with an inequality: `rw [h]` with `h : a ≤ b` is an "Invalid rewrite argument" (`demos/RwInvalidArgument.lean`).

**More from the lesson: more names.** Cards pinned in `demos/PrintEquality.lean`, in its section for this page:

| Name | Statement |
|---|---|
| `Nat.succ_eq_add_one` | `n.succ = n + 1`: `succ` is `n + 1` in its successor form |
| `Nat.add_left_cancel` | from `n + m = n + k`, conclude `m = k`; `_left` says which side of `+` stays put |
| `Nat.add_right_cancel` | from `n + m = k + m`, conclude `n = k` |
| `List.nil_append` | `[] ++ as = as`, where `nil` is the empty list and `append` is `++` |

**More from the lesson: the cheap `rfl`, and `▸`.** `rw [h]` runs `rewrite [h]`, then `with_reducible rfl`, which unfolds only definitions marked `@[reducible]`; `Nat.add` and `Nat.mul` are not among them, while numeral arithmetic and `n + 2` against `n + 1 + 1` are handled natively. The notation `h ▸ e`, which rewrites the statement of a proof `e` with `h`, belongs to lesson 07-03.

**Read more.** "Rewriting" in the tactics chapter of [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Tactics/#rewriting); "Equality" in [Quantifiers and Equality](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/#equality); the `rw` entry of the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/#rw) and its page on [propositional equality](https://lean-lang.org/doc/reference/4.36.0/Basic-Propositions/Propositional-Equality/).


## 07-03 · `rw … at`, and the dagger it leaves

**The idea.** `rw [h] at hp` rewrites the statement of the hypothesis `hp` with the equation `h`, instead of the goal. It is forward reasoning with an equation, as `have` is forward reasoning with a fact (04-04): it changes what you have, not what you owe. It never edits `hp`. Lean builds a new hypothesis with the rewritten statement, gives it the old name, and then removes the old one if nothing left in the context or the goal mentions it. Usually nothing does, and you see one `hp`, rewritten. `at h1 h2` rewrites several hypotheses; the goal and every hypothesis you did not name stay as they were.

**The dagger.** When the hypothesis is a value whose type mentions the number you rewrite, the goal may mention the value itself. A `Slot size` is an index with a proof that it is below `size`; with `h : size = 8` and the goal `s.index < 8`, `rw [h] at s` builds a new `s : Slot 8`, but the goal is about the old slot, so the old slot cannot go. It stays under a name with a dagger, `s✝`, which you cannot type, and the goal now names it (`demos/DaggerSlot.lean`, figure I55). The step lost nothing, but the slot you can name is not the slot the goal is about.

**The fixes.** Leave the value alone. Rewrite the goal until it matches the proof the value already carries: `rw [← h]` turns `8` into `size`, then `exact s.inRange`. Or carry that proof across as a term with `▸`, read "rewrite with" and typed `\t`: `h ▸ s.inRange` (`demos/DaggerFixes.lean`). Lean elaborates `▸` to `Eq.rec`, the basic rule for using an equation, and it tries the equation in both directions. Copying the proof into a hypothesis and rewriting that fails too, with "motive is not type correct": `s.index` hides a `size` of its own. The goal is no shelter: a rewrite of `size` fails wherever the target still holds `s.index`, so `rw [h, hs]` fails on the goal `s.index + 1 = size` and `rw [hs, h]` works (`demos/HiddenSizeMotive.lean`).

**rwa.** `rwa [h] at hp` rewrites `hp`, then closes the goal with `hp` itself, compared up to computation. If the rewritten `hp` is not the goal, it fails with "The rewritten hypothesis …", even when another hypothesis is the goal (`demos/RwaUsesItsHypothesis.lean`).

**Worked example** (`examples/RingSlot.lean`). A buffer of size `size = cap` with `cap = 8`: `rw [hcap] at h` turns the plain equation `h` into `size = 8` with no dagger, because nothing mentions `h`; `rw [← h]` turns the goal into `s.index < size`; `exact s.inRange` closes it.

**For programmers.** The context is immutable: a rewrite adds a new binding that shadows the old name, as `let x = f(x)` does, and the old value lives on while something refers to it. A type that mentions a value is like `[u8; 8]` in Rust, where the length is part of the type.

**For mathematicians.** A residue modulo `n` (the course's own `Residue n`; Lean's library has `Fin n`) carries its modulus, as an element of ℤ/nℤ does. Substituting `n = 12` inside the residue makes an element of a different type; the old element does not move, and a statement about it still needs the old one.

**The real mistake.** Rewriting the slot, then handing over the new slot's proof (`generated/out/07-equality/demos/DaggerSlot.txt`):

```text
error: Type mismatch
  s.inRange
has type
  s.index < 8
but is expected to have type
  s✝.index < 8
```

**Read more.** The entries for `rw` and `rwa` in the [tactic reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/) of the Lean reference manual; "Equality" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/).

## 07-04 · The binder fence

**The idea.** In `fun x => 0 + x`, the `x` is a **bound** name: the function introduces it, it stands for whatever input arrives, and it means nothing outside the function. Renaming it changes nothing. `rw` fills the hole `?n` of its pattern with a term that makes sense in the goal's context, so it passes over every part of the goal that mentions a bound name. Behind `fun x =>`, behind `∀ x,`, and inside the function handed to `List.map`, the body is fenced off (figure I17, `demos/BinderFence.lean`), although Lean prints `0 + x` in its message.

![Figure I17: rw's pattern refused at the fence around fun x, then matching once funext x has put x in the context.](figures/I17-the-binder-fence.svg)

The way through is to name the variable first. Behind `∀ x,` that is `intro x` (04-03). For an equation `f = g` between functions it is `funext x`: two functions are equal when they give the same output at every input (**function extensionality**), and `funext x` leaves the goal `f x = g x` for a new `x`, with each applied `fun` computed, so `(fun x => 0 + x) = fun x => x` becomes `0 + x = x`. It is SAFE: the two goals are equivalent. For a `fun` inside `List.map`, prove the equation between the two functions with `have` and `funext`, then rewrite with it: the whole function mentions no outside bound name, so `rw` can match it.

`funext` is a library theorem, and Lean proves it from one of its standard axioms; `#print axioms funext` in `demos/FunextTheorem.lean` names it, and it shows up in the axiom list of every proof that uses `funext`. `List.map f xs` applies `f` to every element of `xs` (its card is in `demos/PrintEquality.lean`); a function handed to it is behind a fence too. A curried function `fun base fee => …` has two fences: `funext base` opens only the first, and `funext base fee` opens both (`demos/OneFenceLeft.lean`).

**For programmers.** A bound name is a parameter: the code outside a callback cannot refer to it. Two functions are equal when they behave the same on every input, whatever their code; when `rfl` cannot compute them to the same term, `funext` lets you prove it input by input.

**For mathematicians.** Bound names are the t in ∫ f(t) dt. In set theory extensionality of functions follows from the axiom of extensionality, since a function is its graph; in Lean's type theory it does not follow from the base rules, and the library derives it from `Quot.sound`, the axiom about quotients.

**Worked example** (`examples/FunctionsEqual.lean`): the sequence `2 * n` is the sequence `n + n`.

```lean
theorem double_seq : (fun n : Nat => 2 * n) = (fun n => n + n) := by
  funext n -- @at d1 -- @safe
  rw [Nat.two_mul] -- @at d2 -- @safe
```

**The real mistakes.**

- Rewriting before naming the variable: on the goal `(fun x => 0 + x) = fun x => x`, `rw [Nat.zero_add]` finds no occurrence of the pattern (`demos/BinderFence.lean`).
- Typing the bound name yourself, as `rw [Nat.zero_add x]` (`generated/out/07-equality/demos/FenceNameOutOfScope.txt`):

```text
error: Unknown identifier `x`
```

- Using `intro x` on an equation between functions: the goal is an equation, not a `∀`, and `intro` refuses (`demos/FunextTheorem.lean`). Use `funext x`.

**Read more.** "Function extensionality" in [Theorem Proving in Lean 4, Axioms and Computation](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/); "Function Types" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Functions/), which covers extensionality.

## 07-05 · Proofs by calculation, and a first arithmetic closer

**The idea.** Two tools for equations that need an argument. A `calc` chain writes a calculation the way you would on paper: a first term, then links `_ = next term := reason`, where `_` stands for the previous link's right side. Equality is transitive, so the links join into one equation; Lean checks every link against its own reason, as a goal of its own, and then checks that the chain's first and last terms are the goal's two sides. A wrong reason is an error at its link; a chain that stops short leaves a goal tagged `calc.step`. The `calc` line is a CHOICE (a false middle term is a link nothing can prove); each reason is SAFE.

`omega`, a declared black box until 10-02, proves linear arithmetic over `Nat` and `Int`, using the hypotheses in the context. It implements most of the Omega test, a decision procedure for linear integer arithmetic; Lean's version leaves out the "dark and grey shadows" (its documentation says it is not yet a full decision procedure), so it may fail on a true linear goal, and a failure means "not found", never "false". Anything it cannot read it treats as an **atom**: one unknown number with no properties.

| Inside the territory | Outside: becomes an atom, or `omega` gives up |
|---|---|
| `+`, `-` (with `Nat`'s truncated subtraction), `=`, `<`, `≤` | a product of two unknowns, `x * y` |
| "and", "or", "not", "implies" between such facts | `(i + 1) * size`, taken whole as one atom |
| `3 * a`, `n / 2`, `n % 2`: `*`, `/`, `%` by a fixed number | the square `(a + b) * (a + b)`, one atom |

**How to feed `omega`.** Rewrite first, so that every product is spread out and written in one order; then the goal is linear in a few atoms and `omega` finishes. `x * y` and `y * x` are two unrelated atoms, so `omega` alone refuses `x * y = y * x`; after `rw [Nat.mul_comm]` the two sides hold the same product (`demos/OmegaProductsFixed.lean`). In a `calc`, the early links do the rewriting and the last link is `omega`.

**For programmers.** `omega` is a constraint solver for integer bounds of the kind a compiler's bounds checker asks about. An atom is an expression it cannot see into. Natural numbers here have no upper limit: nothing in this lesson is about overflow.

**For mathematicians.** A `calc` chain is the calculational proof style with every justification made explicit. Linear arithmetic over the integers (Presburger, 1929) is decidable; over the integers, equations that multiply unknowns are not (Matiyasevich, 1970), which is why `omega` treats `x * y` as an atom. It proves no "there exists" goal at all (name a witness with `exists` first; `demos/OmegaTerritory.lean` pins the refusal); it works on linear facts whose variables stand for arbitrary numbers, possibly under leading "for all"s and implications. Polynomial identities are another matter: they are decided by normalising, which Mathlib's `ring` does (lesson 31-03), and Tarski (1948) decided the real numbers with multiplication.

**Worked example** (`examples/RecordAddress.lean`, the record address): one rewrite opens the product, and `omega` does the linear rest.

```lean
theorem next_record_omega (base i size : Nat) :
    base + (i + 1) * size = base + i * size + size := by
  calc base + (i + 1) * size -- @at o0 -- @choice
      = base + (i * size + 1 * size) := by
        rw [Nat.add_mul] -- @at o1 -- @safe
    _ = base + i * size + size := by
        omega -- @at o2 -- @safe
```

**The real mistakes.**

- Asking `omega` to multiply out or reorder products (`generated/out/07-equality/demos/OmegaProducts.txt`):

```text
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  b ≥ 0
  a ≥ 0
  a - b ≥ 1
where
 a := ↑y * ↑x
 b := ↑x * ↑y
```

- Citing a rule in the wrong direction: `rw [← Nat.one_mul]` makes the rule's right side, the bare hole `?n`, its pattern, and Lean refuses such a rule (`demos/BatchCalcAttempt.lean`, pinned with `#guard_msgs`). Each link is checked on its own, so the ends of the chain matching the goal do not help.
- Stopping the chain one link short of the goal's right side: the rest stays open as `calc.step` (`demos/CalcEveryLink.lean`).

**More from the lesson: lists.** `List.append_nil`, `List.append_assoc` and `List.length_append` are the list equations of the gate twin; `demos/JoinLengths.lean` uses two of them as the reasons of a `calc`. `demos/CalcMixedRelations.lean` chains an `=` link, a `<` link and a `≤` link, and the whole chain proves `<`; its second chain closes a `≤` link with `omega`, which reads the hypothesis from the context (`exact h` does not fit, since the link is not `h`).

**Read more.** "Calculational Proofs" in "Quantifiers and Equality", [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Quantifiers-and-Equality/); the `omega` entry in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/); W. Pugh, "The Omega test: a fast and practical integer programming algorithm for dependence analysis", Communications of the ACM 35(8), 1992; M. Presburger (1929), on the decidability of linear integer arithmetic.
