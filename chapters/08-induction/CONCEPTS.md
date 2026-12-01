<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 08 · Induction is recursion that returns a proof

A recap of each lesson in plain words, for coming back to. It is not the lesson: each section names the idea, works one example that is not an exercise, shows the real mistakes with Lean's real messages, and points to primary sources.

## The chapter on one card

Every induction in this chapter follows one rule: the proof has the shape of the thing it takes apart. One case per way of building the thing, and one hypothesis per smaller piece of the same kind. The table lists the shapes the chapter meets, with the file that shows each.

| Shape | How the proof starts | Cases | Hypotheses | Where |
|---|---|---|---|---|
| a number | `induction n with` | `zero`, `succ k` | one about `k` | `examples/DoubleInduction.lean` (08-01) |
| a list | `induction xs with` | `nil`, `cons x rest` | one about `rest`, none about `x` | `examples/LengthAppend.lean` (08-02) |
| a binary tree | `induction t with` | `leaf`, `node v l r` | one about `l`, one about `r` | `examples/TreeLeaves.lean` (08-03) |
| a tree with a list of children | two theorems in a `mutual` block | one per equation of `flatten` and `flattenAll` | a call to either theorem on a smaller piece | `examples/RoseFlatten.lean` (08-03) |
| an accumulator | `induction xs generalizing acc with` | as for the type | one about the smaller piece, for every `acc` | `examples/SumLoop.lean`, `examples/RevAcc.lean` (08-04) |
| every smaller number | `induction n using Nat.strongRecOn with` | one, `ind n` | one about every `m < n` | `examples/Postage.lean` (08-05) |
| a function's own recursion | `fun_induction f x` | one per equation of `f` | one per recursive call | `examples/PairsFun.lean` (08-05) |
| a function's branches | `fun_cases f x` | one per branch | none; the branch's conditions instead | `examples/FeeCases.lean` (08-05) |
| a derivation by rules | `induction h with` | one per rule | one per premise that is itself a derivation | `examples/EvDerivations.lean` (08-06) |

Two neighbours of induction sit beside the table. `cases` gives the same cases with no hypothesis: enough when the claim for `k + 1` does not need the claim for `k` (the Mixed item, `08-mx`). `decide` settles a claim about particular numbers and refuses a claim with a variable in it (`demos/DecideNeedsClosed.lean`).

When a step is stuck, ask three questions in order. Does the goal mention the term the hypothesis is about? If not, open a definition with `rw`. Is the hypothesis about the value the function calls itself with? If not, keep that variable general (08-04), or follow the function (08-05). Is what remains linear? If not, `omega` sees each product of variables as one unknown, and named facts such as `Nat.mul_add` do the multiplying (08-02).

## 08-01 · Dominoes and the recursion mirror

**The idea.** A claim about every natural number `n` cannot be tested into truth: a test covers the inputs it tried, and `decide` refuses a claim with a variable in it (`demos/DecideNeedsClosed.lean`). **Induction** proves it with two finite parts. The **base case** proves the claim for `0`. The **step case** proves it for `k + 1` from the **induction hypothesis**, the claim for `k`. Every natural number is `0` or `k + 1` for a smaller `k`, so the two parts reach every number. The step does not assume what it proves: the hypothesis is about `k`, the goal about `k + 1`.

In Lean, `induction n with | zero => … | succ k ih => …` makes one case per constructor of `Nat`. You choose the names `k` and `ih`. The step goal says `k + 1` because `induction` on `Nat` applies `Nat.recAux`, the recursor stated with `0` and `n + 1` (`#check @Nat.recAux` in `demos/ChapterCards.lean`). A misspelled or missing alternative is refused, as a `match` with a missing row is. Plain `induction n` makes the same cases with inaccessible names, such as `n✝`, until `case succ k ih =>` names them.

The step usually follows one recipe: open the definition once (`rw [double]` rewrites with the line of `double` that matches), so the goal mentions the term the hypothesis is about; use the hypothesis (`rw [ih]`); finish with `omega` when the rest is linear.

**For programmers.** A proof by induction is a recursive function that returns a proof. `double_eq_rec` in `examples/DoubleInduction.lean` has a row for `0` and a row for `k + 1` that calls itself on `k`, exactly like `double`. Lean accepts the call because `k` is smaller than `k + 1`; a proof that calls itself on its own input is refused with a termination error (`demos/CircularProof.lean`). Read as a loop, the claim is an invariant: true at the start, kept by each iteration.

**For mathematicians.** This is ordinary induction on the natural numbers. In Peano arithmetic induction is an axiom schema; in Lean it is a rule of the type theory: declaring `Nat` makes the kernel add its recursor `Nat.rec`, and `#print axioms Nat.rec` lists nothing (both pinned in `demos/ChapterCards.lean`). The schema P(0) ∧ (∀k, P(k) → P(k + 1)) → ∀n, P(n) maps onto the two cases: `zero` is P(0), `succ k ih` is the step with `k` arbitrary and `ih` its antecedent, and the motive is P. `0 + n = n` is proved in `examples/ZeroAdd.lean` from the two lines of `+` alone, by induction on the number on the right.

**Worked example** (`examples/DoubleInduction.lean`). `double_eq : double n = 2 * n`. Base: `double 0` and `2 * 0` both compute to `0`, so `rfl`. Step: `rw [double]` turns `double (k + 1)` into `double k + 2`; `rw [ih]` turns that into `2 * k + 2`; `omega` proves `2 * k + 2 = 2 * (k + 1)`.

**The real mistakes.**

- Closing the step case with `rfl`. The computation stops at `double k`, and the hypothesis sits unused in the context (`generated/out/08-induction/demos/StepByRfl.txt`):

```text
is not definitionally equal to the right-hand side
  2 * (k + 1)

case succ
k : Nat
ih : double k = 2 * k
```

- Splitting with `cases` instead of `induction`. The cases are the same, but there is no hypothesis, so `omega` sees `double k` as an unknown number (`generated/out/08-induction/demos/CasesNoHypothesis.txt`):

```text
where
 a := ↑k
 b := ↑(double k)
```

- Writing a proof that uses itself at its own input. Lean refuses it (`generated/out/08-induction/demos/CircularProof.txt`):

```text
Not considering parameter n of CircularProof.double_eq_again:
  it is unchanged in the recursive calls
```

**Read more.** "Induction and Recursion", [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/); "Inductive Types" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Inductive-Types/); Richard Dedekind, *Was sind und was sollen die Zahlen?* (1888), which proves the recursion theorem: a function given by a base value and a step exists and is unique; Giuseppe Peano, *Arithmetices principia, nova methodo exposita* (1889).

## 08-02 · Nat and List in the same lesson

**The idea.** Induction is not about numbers. It works on any type built from constructors, and its shape is the type's shape: one case per constructor, and in each case one induction hypothesis per field whose type is the type itself (figure I801).

| Type | Cases | Hypotheses |
|---|---|---|
| `Nat` | `zero`, `succ k` | none in `zero`; one about `k` in `succ` |
| `List α` | `nil`, `cons x rest` | none in `nil`; one about `rest` in `cons`, none about the element `x` |
| a binary tree | `leaf`, `node v l r` | none in `leaf`; one about `l` and one about `r`, none about the value `v` |

A proof by induction mirrors a recursive function on the same type: `length` calls itself on `rest` and never on `x`, and the proof of `length_append` uses its hypothesis about `rest` the same way. The names after `| node` are positional: every field first, in order, then one name per hypothesis; `_` skips a name (`examples/TreeLinks.lean`).

**The recipe for a step.** Compare the goal with the hypothesis. If the goal mentions `append (x :: rest) ys` and the hypothesis mentions `append rest ys`, open the definition with `rw [append]` (one equation), then `rw [length]` for each `length` of a `::`, until the goal mentions what the hypothesis mentions. Each `rw [length]` rewrites the first term it fits, and only that term, so two such terms need two rules. Then rewrite with the hypothesis, or let `omega` finish a linear goal that already has the hypothesis's terms in it.

**For programmers.** One match arm per constructor and one recursive call per field of the same type: the proof is that function, and `ih` is the recursive call.

**For mathematicians.** This is structural induction, the principle every inductive type comes with. On lists it is induction on how the list is built, not on its length.

**Worked example** (`examples/EvenOrOdd.lean`, even or odd): the step takes the witness out of the hypothesis and picks the next one. The witness and the side of the "or" are the CHOICE moves; `omega` checks each.

```lean
theorem even_or_odd (n : Nat) : ∃ k, n = 2 * k ∨ n = 2 * k + 1 := by
  induction n with -- @at e1 -- @safe
  | zero =>
    exists 0 -- @at e2 -- @choice
  | succ m ih =>
    obtain ⟨k, hk | hk⟩ := ih -- @at e3 -- @safe
    · exists k -- @at e4 -- @choice
      right -- @at e5 -- @choice
      omega -- @at e6 -- @safe
    · exists k + 1 -- @at e7 -- @choice
      left -- @at e8 -- @choice
      omega -- @at e9 -- @safe
```

**The real mistakes.**

- Calling `omega` before opening the definitions. In `demos/OmegaBeforeUnfold.lean` it sees the goal's left side as one unknown number, unrelated to the hypothesis (`generated/out/08-induction/demos/OmegaBeforeUnfold.txt`):

```text
where
 a := ↑(length rest)
 b := ↑(length ys)
 c := ↑(length (x :: rest))
 d := ↑(length (append (x :: rest) ys))
```

- Expecting `omega` to multiply. In the step of the `sumTo` formula, `demos/SumToOmega.lean`, a product of two expressions that contain `k` is one atom to it:

```text
 b := ↑(k + 1) * ↑(k + 1 + 1)
```

  `omega` did use `ih`: it solved it for its own product atom and substituted, which is why that atom is missing from the list (compare `demos/SumToOmegaNoIh.lean`, the same step after `clear ih`). The goal's product is a different atom. The fix is to multiply out with named facts (`Nat.mul_add`, `Nat.add_mul`, `Nat.mul_comm`, `Nat.add_comm`), as `examples/SumToFormula.lean` does.
- Expecting one case per element of a list. The number of cases is the number of constructors, two for lists, whatever the length of the list.

**Read more.** "Induction and Recursion" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/); "Inductive Types" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Inductive-Types/).

## 08-03 · Trees: one hypothesis per child

**The idea.** Induction gives one case per constructor, and in each case one hypothesis for each field whose type is the type itself. A binary tree node, `Tree.node v l r`, has two such fields, so its case has two hypotheses: `ihl`, the claim for `l`, and `ihr`, the claim for `r`. The value `v : Nat` gets a name and no hypothesis (figure I56). The same rule gives `succ k` one hypothesis and `cons x rest` one, about `rest`. The names after `| node` are positional, as in 08-02: every field first, then one name per hypothesis.

**For programmers.** The proof has the shape of the function. `mirror` calls itself on both subtrees, and the proof of `size_mirror` uses the claim for both subtrees. A recursive function on a tree that only recursed into one child would be suspicious; so is a tree proof that uses only one hypothesis.

**For mathematicians.** This is structural induction on a free algebra: a property that holds for `leaf` and is preserved by `node` (from both arguments to the result) holds for every tree. The usual "induction on the number of nodes" also works, but it needs strong induction (08-05) and an argument that every tree splits into two smaller ones; structural induction takes that from the constructors.

**Worked example** (`examples/TreeLeaves.lean`, the empty leaves): a tree with `n` nodes has `n + 1` empty leaves, the bracket rule "one more player than matches" of 02-03.

```lean
theorem leaves_eq (t : Tree) : leaves t = size t + 1 := by
  induction t with -- @at s1 -- @safe
  | leaf => rfl -- @at s2 -- @safe
  | node v l r ihl ihr =>
    rw [leaves, size, ihl, ihr] -- @at s3 -- @safe
    omega -- @at s4 -- @safe
```

**A node with a list of children.** `inductive Rose where | node (v : Nat) (kids : List Rose)` is the shape of a folder tree, a syntax tree or a JSON value. It is a nested inductive type, and `induction` refuses it (`demos/NestedInduction.lean`), with a hint to use `cases`, which takes one node apart and gives no hypothesis. A claim that needs the children is proved the way the function is written: in `examples/RoseFlatten.lean`, `length_flatten` (for a tree) and `length_flattenAll` (for a list of trees) are two theorems in a `mutual` block that call each other where `flatten` and `flattenAll` do, each call on a smaller piece (figure I802). That is the chapter's thesis in plain form: induction is recursion that returns a proof.

**The real mistakes.**

- Using one hypothesis and forgetting the other. `demos/OneChildForgotten.lean` rewrites with `ihl` only and runs nothing after its `rw` line, and Lean stops at the node case with a goal that still mentions `size (mirror r)` (an `omega` after the `rw` would have read `ihr` from the context; every hypothesis has to reach the goal one way or the other):

```text
error: unsolved goals
case node
v : Nat
l r : Tree
ihl : size (mirror l) = size l
ihr : size (mirror r) = size r
```

- Leaving out the name of a non-tree field. With `| node l r ihl ihr`, the name `ihl` lands on the right subtree, and `rw` reports that `ihl` is a value of type `Tree` (`demos/ShiftedNames.lean`).
- Asking `induction` for a nested type: it refuses `Rose`, and the way out is the mutual recursion above.

**Read more.** "Structural Induction" and "Mutual and Nested Inductive Types" in the chapter [Induction and Recursion](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/) of *Theorem Proving in Lean 4*; "Nested Inductive Types" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Inductive-Types/).

## 08-04 · When the hypothesis is too weak

**The idea.** An induction proves the goal as it stands. A variable that sits in the context when `induction` runs stays fixed: the induction hypothesis talks about that one value. That is a problem when the function you reason about calls itself with a *different* value of that variable. An accumulator, a parameter that carries the result built so far, is the usual case: `sumLoop n acc` calls `sumLoop k (acc + (k + 1))`, and `revAcc (x :: rest) acc` calls `revAcc rest (x :: acc)`. The step goal then needs the claim at the new accumulator, and a hypothesis about the old one cannot give it. The step is stuck, and the claim can still be true (M40). The rule: **generalize every argument that changes in the recursive call.**

**The fix, three ways.** `induction n generalizing acc` proves the claim for every `acc` at once, so `ih` starts with `∀ (acc : Nat)`, and `rw [ih]` uses it at whatever accumulator the goal shows (figure I22). By hand, `revert acc` puts `acc` back into the goal under a `∀` (it takes along every hypothesis that mentions `acc`), then plain `induction`, then `intro acc` in each case. Or write the `∀` into the statement and induct before any `intro`. `clear h` drops a hypothesis you do not need; Lean refuses to clear a variable that another hypothesis still mentions (`demos/ClearDependent.lean`). `revert` is SAFE; `clear` is a CHOICE, since it can drop what you need. An early `intro acc` is SAFE too, yet it leaves the next induction with a weak hypothesis: stuck is not unprovable.

**Worked example** (`examples/SumLoop.lean`): the running-total loop, which relates `sumLoop` to `sumTo`.

```lean
theorem sumLoop_eq (n acc : Nat) : sumLoop n acc = sumTo n + acc := by
  induction n generalizing acc with -- @at s1 -- @safe
  | zero =>
    rw [sumLoop, sumTo] -- @at s2 -- @safe
    omega -- @at s3 -- @safe
  | succ k ih =>
    rw [sumLoop] -- @at s4 -- @safe
    rw [ih] -- @at s5 -- @safe
    rw [sumTo] -- @at s6 -- @safe
    omega -- @at s7 -- @safe
```

The case the program calls, `sumLoop n 0 = sumTo n`, follows by `rw [sumLoop_eq]` and `omega`. Proving it by a fresh induction gets stuck for the same reason. Proving more makes the induction go through.

**The real mistake.** Plain `induction n` on `sumLoop_eq` (`demos/LoopStuck.lean`) ends with `omega` failing in the step. Its "possible counterexample" is over atoms, terms `omega` cannot look inside:

```text
where
 a := ↑(sumTo k)
 b := ↑acc
 c := ↑k
 d := ↑(sumLoop k (acc + (k + 1)))
```

No atom stands for `sumLoop k acc`, the term the hypothesis is about: `omega` solved `ih` for it and substituted `sumTo k + acc`, and the constraint `a + b ≥ 0` is what is left of `ih` (it is missing after `clear ih`, `demos/LoopStuckNoIh.lean`). The real problem is that the goal's atom `d` differs from the hypothesis's. The values `omega` could choose for `a` to `d` are not a counterexample to the theorem. A second mistake: `intro acc` first, then `induction n`, the attempt of `demos/EarlyIntroAttempt.lean`; its `ih` is again about one accumulator.

**For programmers.** The general lemma is the loop invariant of the accumulator loop, stated for every start state.

**For mathematicians.** This is strengthening the induction hypothesis; Pólya's inventor's paradox (*How to Solve It*) names it. `examples/Progression.lean` is a mathematical instance: `prog 1 n = 2 * n + 1` (the odd numbers) is stuck by itself, and `prog a n = a + 2 * n` for every start `a` goes through. `induction n` takes along every hypothesis that mentions `n` and leaves the rest fixed (`demos/InductionTakesAlong.lean`).

**Read more:** the `induction` tactic in the [Lean reference manual's tactic reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/); "Induction and Recursion" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/).

## 08-05 · Strong and functional induction

**The idea.** Plain induction follows the type: on a list, a case for `[]` and a case for `x :: rest` with a hypothesis about `rest`. When a function calls itself further back, as `pairs` does on the list two elements shorter, that hypothesis is about the wrong value. There are two ways out. **Functional induction**, `fun_induction f x`, follows the function: one case per equation of `f`, and in each case one hypothesis per recursive call, about the argument of that call. **Strong induction**, `induction n using Nat.strongRecOn`, gives a hypothesis about every smaller number, so the step can reach back as far as it needs. Neither is a new logic or a new axiom. Lean derives `pairs.induct` from the definition of `pairs` (`demos/PairsInduct.lean`), and `Nat.strongRecOn` is a definition in core Lean, built by well-founded recursion on `<`, that depends on no axioms (`demos/ChapterCards.lean` pins its `#print` and its axiom list). `fun_cases f x` is functional induction without the recursion: one case per branch of an `if` or `match`, each with the conditions of its branch as hypotheses.

**Which one.** Follow the function when the claim is about a function that jumps back. Use strong induction when there is no function to follow, only an argument that needs some smaller value. With strong induction there is one case, `ind`; the base cases are yours to split off inside it, and the step's reach decides how many there are.

**Worked example** (`examples/FeeCases.lean`). `fee_top : 1000 ≤ amount → fee amount = 20`. `fun_cases fee amount` gives one case per tier. The middle case asks for `10 = 20`, which is false, but its conditions say the amount is below 1000 while `h` says it is at least 1000; `omega` closes the case from that contradiction. The top case is `20 = 20`.

**The stamps by plain induction.** Strong induction is not required for stamps of 3 and 5; it only makes the step uniform. With plain induction the step goes from `k` to `k + 1` and cannot ask about `k - 2`. It trades stamps instead. If the payment for `k` uses a 5, replace that 5 by two 3s: one more cent. If it uses no 5, it is all 3s, and since `k` is at least 8 there are at least three of them; replace three 3s by two 5s: again one more cent. The base is 8 = 3 + 5. `demos/PostageByExchange.lean` writes this proof in Lean.

**The real mistakes.**

- Plain induction on `pairs`. `omega` sees `pairs rest` and `pairs (x :: rest)` as two unrelated numbers (`generated/out/08-induction/demos/JumpBackStuck.txt`):

```text
where
 a := ↑(length rest)
 b := ↑(pairs rest)
 c := ↑(pairs (x :: rest))
```

- Opening `pairs (x :: rest)` with `rw [pairs]`. No equation of `pairs` matches a list whose tail is unknown, and Lean says it failed to rewrite (`demos/PairsInduct.lean`).
- Too few base cases under strong induction. If the step asks about `n - 3` but only 8 and 9 are done by hand, then 10 reaches the step, which needs `8 ≤ 7`; that side condition has no proof.

**Read more.** "Induction and Recursion", [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/); the `induction`, `fun_induction` and `fun_cases` entries of the [tactic reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/) in the Lean reference manual.

## 08-06 · Inductive predicates: rules that build proofs

**The idea.** Some statements are defined by rules: "0 is even, and if `n` is even then so is `n + 2`". In Lean that is `inductive Ev : Nat → Prop` with two constructors, `Ev.zero : Ev 0` and `Ev.add_two n h : Ev (n + 2)` for `h : Ev n`. The values of `Ev n` are proofs, and each constructor is a **rule** for building one. The number in `Ev n` is the **index**; each rule fixes it in its conclusion. A family of statements defined this way is an **inductive predicate**. A proof of `Ev 4` is a **derivation**: `Ev.add_two 2 (Ev.add_two 0 Ev.zero)`, the rule `add_two` applied to the result of `add_two` applied to `zero`.

Nothing in the definition computes. `isEven 4` (chapter 03) is a `Bool` that Lean evaluates, and `IsEven 4` unfolds to `True`; `Ev 4` unfolds to nothing. You build it.

**Three moves.** *Build* a proof with `apply` and a rule: the goal becomes the rule's premise. *Use* one with `cases h`: one goal per rule that could have built `h`, with the index replaced by that rule's conclusion. A rule whose conclusion cannot match is dropped, so on `h : Ev (n + 2)` only `add_two` survives, and on `h : Ev 1` nothing does: the goal is closed. This matching works when the index is built from constructors and variables; on `h : Ev (2 * n + 1)` `cases` fails with "Dependent elimination failed" (`demos/EvCasesStuck.lean`), and rule induction through `ev_double`, then `omega`, is the way in. *Prove a property of every derivation* with `induction h`, **rule induction**: one case per rule, and an induction hypothesis for each premise that is itself an `Ev` proof.

**For programmers.** The rules are inference rules, as in a type system's typing rules; a derivation is a tree; `cases` matches on the last rule; `induction` is a recursive function over the tree. A rule set is a specification, not a program.

**For mathematicians.** `Ev` is the smallest set of natural numbers that contains 0 and is closed under `+ 2`. Rule induction is the statement that it is the smallest: a property that holds at 0 and is kept by `+ 2` holds on all of it. `cases` is inversion.

**Worked example** (`examples/EvDerivations.lean`). `ev_zero_or_ge_two : Ev n → n = 0 ∨ 2 ≤ n`. With nothing known about `n`, `cases h` keeps both rules: in the `zero` goal `n` is `0`, in the `add_two` goal it is `m + 2`. `omega` closes each. The same file proves `ev_double`, every `n` with `Ev n` is `2 * k` for some `k`, by rule induction.

**The real mistakes.**

- Asking `decide` for `Ev 4`. There is no procedure to run (`generated/out/08-induction/demos/EvNoDecide.txt`):

```text
error: failed to synthesize
  Decidable (Ev 4)
```

- Stopping after one `cases` on `h : Ev 3`. The kept rule hands you a proof about a smaller number, printed as a sum (`generated/out/08-induction/demos/EvOneCaseLeft.txt`):

```text
h✝ : Ev (0 + 1)
```

A second `cases` on that proof keeps no rule and finishes.

- Inducting on the number instead of the proof. In `demos/EvInductOnNumber.lean` the step case has a hypothesis that asks for `Ev m` while you hold `Ev (m + 1)`, and nothing connects them. Induct on `h`: its hypothesis is about the premise the rule used.

**Read more.** "Inductive Types", section "Inductive Families", in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Inductive-Types/); "Inductive Types" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Inductive-Types/); Peter Aczel, "An Introduction to Inductive Definitions", in *Handbook of Mathematical Logic* (1977).
