<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 09 · Recursion, termination and specifications

A recap of each lesson in plain words, for coming back to. It is not the lesson: each section names the idea, works one example that is not an exercise, shows the real mistakes with Lean's real messages, and points to primary sources.

## The chapter on one card

Two questions run through the chapter. **What should the function do?** That is its specification. Two words name the two promises most specs make: soundness (nothing wrong in the output) and completeness (nothing right left out). For a search that may report no answer, that means every answer it gives is right, and it gives one whenever one exists. Other specs have two halves named by what they say: a list maximum's result is in the list (membership) and is at least every element (upper bound), and a sort's output is `Sorted` and a permutation `~` of the input (09-02). In every case one half alone lets a lazy function through. **Does every call end?** That decides how Lean lets you define the function, and so what you can prove about it afterwards. The chapter meets five ways:

| Definition | What Lean asks for | `rfl`, `decide` run it | Equation for `rw` | What you can prove | Where |
|---|---|---|---|---|---|
| structural | nothing: each call is on a piece of an argument | yes | yes | facts about every result | `examples/InsertSorted.lean` (09-05) |
| a measure, `termination_by` | a proof that the measure shrinks at each call | no | yes, `f.eq_1` | facts about every result | `examples/CountingLoop.lean` (09-03) |
| `partial` | a value of the result type | no | no | nothing about its results | `demos/PartialLoop.lean` (09-04) |
| fuel | nothing: the recursion is structural on the fuel | yes | yes | facts about the answers; "out of fuel" says nothing | `examples/FuelSound.lean` (09-04) |
| `partial_fixpoint` | recursive calls in monotone positions | no | yes, `f.eq_1` | facts about answers that come back, through `f.partial_correctness` | `examples/FindFirst.lean` (09-04) |

All five compile to a program that `#eval` and `#guard` run. The table's last column is about proofs, and it shrinks from top to bottom: a measure gives you everything structural recursion gives except computation inside proofs; fuel and `partial_fixpoint` give soundness and nothing about whether an answer comes; `partial` gives nothing. Lean refusing a definition is not a verdict on the function: Euclid's algorithm is refused until you name its measure and prove that it shrinks (09-03), and the Collatz walk is refused because nobody knows a measure for it.

Then the chapter's habit: write the spec as a separate, plain definition; prove the implementation meets it for every input; and say which half you proved. Lesson 09-05 proves the `Sorted` half for insertion sort, and 09-06 runs that sort as a program, with the proof covering its pure core and not the input and output around it (figure I69).

## 09-01 · A short spec and a fast implementation

**The idea.** A **specification** (spec) says what the right answer is; an **implementation** says how to compute it. They can be two different definitions of one function: `fib`, read off "each number is the sum of the two before it", makes a tree of calls whose size grows with the Fibonacci numbers themselves (`fibCalls_eq`); `fibFast` runs a loop that moves a pair of neighbouring numbers one place per step. A test compares the two on the inputs it runs. A **bridge theorem**, `fibFast_eq : fibFast n = fib n` for every `n`, compares them on all inputs. Only the implementation runs, so the spec may be slow; its job is to be clear enough that a reader can check it (figure I24).

**How the bridge is proved.** Induct on the loop, not on the function that starts it, and state what the loop keeps true from any start: `fibLoop k (fib n) (fib (n + 1)) = fib (n + k)`. The loop changes its arguments before calling itself, so the induction generalizes them, as in 08-04.

**`split`.** When a definition has an `if`, the goal after unfolding has one too. `split` turns a goal containing `if c then t else e` into two goals: one with `t` and a hypothesis `c`, one with `e` and a hypothesis `¬c`. An `if` with the same test elsewhere in the goal is resolved in both cases; an `if` with a different test waits for another `split`.

**Worked example** (`examples/MaxOfTwo.lean`): the larger of two numbers.

```lean
/-- The larger of `a` and `b`. -/
def maxOf (a b : Nat) : Nat := if a ≤ b then b else a

/-- The result is at least `a` and at least `b`. -/
theorem le_maxOf (a b : Nat) : a ≤ maxOf a b ∧ b ≤ maxOf a b := by
  unfold maxOf
  split
  · omega
  · omega
```

In the first case the hypothesis is `a ≤ b` and the goal `a ≤ b ∧ b ≤ b`; in the second, `¬a ≤ b` and `a ≤ a ∧ b ≤ a`. `omega` proves both, `∧` included.

**The real mistake.** Calling `omega` while an `if` is still in the goal (`demos/OmegaSeesIfAsAtom.lean`). `omega` names each `if` as an atom, an unknown number, and cannot see that two of them test the same thing:

```text
where
 a := ↑acc
 b := ↑(if p x = true then 1 else 0)
 c := ↑(countIf p xs)
 d := ↑(if p x = true then acc + 1 else acc)
```

The theorem is true; `split` before `omega` proves it. A second mistake: `rw [Nat.zero_add] at h` with no argument rewrites the first sum of that shape it finds, which may not be the one in your way (`demos/ZeroAddFirst.lean`); give the argument, `Nat.zero_add n`.

**Specs that do not compute.** "The largest common divisor", read with `≤`, has no answer at `0` and `0`, because every number divides `0`. The divisibility spec `IsGcd` (every common divisor divides the answer) gives `0` there, and core's `Nat.gcd` meets it by three library facts (`examples/GcdSpec.lean`).

**For programmers.** The spec is a reference implementation used as a test oracle, and the bridge theorem is a differential test that has run on every input. The generalized statement about `fibLoop` is the loop invariant you would write in a comment, now checked.

**For mathematicians.** `IsGcd` is the usual definition of a gcd: the greatest element in the divisibility order, not in `≤`. In that order `0` is the top, since everything divides it, which is why `gcd 0 0 = 0` is right and not a convention.

**Read more:** "Induction and Recursion" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/); the `split` tactic in the [Lean reference manual's tactic reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/); Euclid, *Elements*, Book VII, [Proposition 2](https://mathcs.clarku.edu/~djoyce/elements/bookVII/propVII2.html).

## 09-02 · Specifying a sort

**The idea.** A **specification** (spec) says what the right answer is; an **implementation** says how to compute it; a theorem says the implementation meets the spec for every input. For a sort with input `xs` and output `ys` the spec has two halves: `Sorted ys` (the output is in order) and `ys ~ xs` (the output is a permutation of the input: the same elements, each as often, in any order). `IsSortOf ys xs := Sorted ys ∧ ys ~ xs`. Either half alone is met by a function that skips the work: `badSort`, which returns `[]`, meets `Sorted`; `idSort`, which returns its input, meets `~`.

**Two words.** **Soundness**: nothing wrong is in the output. **Completeness**: nothing right is left out. For a search that may report no answer, that is: every answer it gives is right, and it gives one whenever one exists. A divisor finder that always returns `none` is sound (it never answers wrong) and not complete; one that always answers `1` is complete and not sound. A spec that states only soundness lets the first through (M71). A filter's two promises are the same pair (every element kept passes the test; every element that passes is kept), and so are the two directions of a sort's `~` (nothing invented; nothing lost). A list maximum's membership half is its soundness, and its upper-bound half a form of completeness.

**Two kinds of spec.** A reference implementation is a second, plain function, and the theorem says `impl x = spec x` (09-01). A property is a statement about input and output, and the theorem says `P x (impl x)`; the sort spec is one.

**Rules, again.** `Sorted` is an inductive predicate with three rules, `nil`, `single` and `cons`; a proof is a derivation, and `cases` on a proof asks which rule built it. `List.Perm` is also defined by rules: `nil`, `cons`, `swap` and `trans`. Its notation `~`, read "is a permutation of", is scoped: write `open List` first. On lists written out in full, `decide` checks `~`. `Sorted`, as this chapter defines it, comes with no decision procedure, so `decide` cannot check it; a proof is a derivation built by its rules. `~` is equality of multisets (order does not count, repeats do); that the four rules capture exactly this is a library theorem.

**Membership.** `x ∈ xs`, read "is an element of", is taken apart one element at a time by `List.mem_cons`: `a ∈ b :: l` holds exactly when `a = b` or `a ∈ l`. On a goal, `rw [List.mem_cons]` and then `left` or `right`; on a hypothesis, `rcases List.mem_cons.mp h with h | h`. A hypothesis `x ∈ []` has no proof, and `cases` on it closes the goal.

**Worked example** (`examples/BadSort.lean`, not an exercise). `zeroSort` replaces every element by `0`. On `[3, 1, 2]` it returns `[0, 0, 0]`: sorted (`zeroSort_sorted`), as long as the input (`zeroSort_length`), and not a permutation of it (`zeroSort_not_perm`, by `decide`). So "sorted, with the same length" is not a spec of sorting either; only `~` keeps the elements.

**The real mistakes.**

- Taking one half for the whole. `badSort_sorted : ∀ xs, Sorted (badSort xs)` builds green; it is a correct proof of a weak statement.
- Writing `~` without `open List`. The parser stops at the tilde (`generated/out/09-recursion-and-specs/demos/PermScoped.txt`):

```text
error: unexpected token '~'; expected ':=', 'where' or '|'
```

- Reading `~` as equality. `[3, 1, 2] ~ [1, 2, 3]` holds (`demos/PermRules.lean`); `~` allows any order and keeps how often each element occurs.

**For programmers.** A property test that checks only "the output is sorted" passes `badSort`. Each half of the spec is one property; a sort's test suite needs both.

**For mathematicians.** For a total order such as `≤` on `Nat`, a list has exactly one sorted permutation, so `IsSortOf` pins the output down: the spec defines a function, and any two sorts that meet it agree on every input. Neither half alone does.

**Read more.** "Inductive Types" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/The-Type-System/Inductive-Types/); "Inductive Types" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Inductive-Types/); Donald E. Knuth, *The Art of Computer Programming*, volume 3, *Sorting and Searching* (2nd edition, 1998), section 5.2.1 on insertion sort.

## 09-03 · Termination

**The idea.** Lean accepts a recursive definition only when it knows that every call ends. Structural recursion, each call on a piece of an argument, is accepted as written. Anything else needs a **measure**: a value computed from the arguments, in an order with no endless descending chain (a well-founded order), that is smaller at every recursive call. Most often it is a natural number; for Ackermann's function it is a pair in dictionary order. No chain of ever smaller values goes on forever, so the calls stop. `termination_by` names the measure, and Lean then must prove the decrease at each call; when its own prover fails, `decreasing_by` gives the proof. This course writes the decrease as a lemma whose statement is the goal Lean prints, with the branch condition of the call as its hypothesis, and applies it in one line. Recursion justified by a measure is **well-founded recursion**.

Acceptance says nothing about speed (Ackermann's function is accepted). And a definition by well-founded recursion is **irreducible by default**: tactics such as `rfl` and `decide` do not unfold it. Test it with `#guard`, which runs the compiled program; prove things about it through its equation (`f.eq_1`), with `rw [f]` for one call and `split` for each `if`.

**A worked example (not an exercise).** The counting loop `sumFrom i n` adds `i`, `i + 1`, … up to `n - 1`. No argument gets smaller, but the steps left, `n - i`, do, as long as `i < n` (the branch condition of the call). From `examples/CountingLoop.lean`:

```lean
theorem steps_left_shrink (i n : Nat) (h : i < n) : n - (i + 1) < n - i := by
  omega -- @at d1

/-- `sumFrom i n` is `i + (i + 1) + … + (n - 1)`, or 0 when `i` is at least `n`. -/
def sumFrom (i n : Nat) : Nat :=
  if i < n then i + sumFrom (i + 1) n else 0
termination_by n - i
decreasing_by exact steps_left_shrink i n (by assumption) -- @at dec
```

Lean would find `n - i` on its own (`termination_by?` in `demos/MeasureFound.lean` reports it); writing it keeps the fact the definition rests on in view. A fact about `sumFrom` for every `n`, such as `sumFrom n n = 0`, is `rw [sumFrom]`, then `split`, then one line per case.

**Real mistakes, with Lean's messages.**

1. No measure at all, for Euclid's algorithm. Lean tries each argument and shows the table of what it could prove (`demos/EuclidRefused.lean`):

```text
Could not find a decreasing measure.
The basic measures relate at each recursive call as follows:
(<, ≤, =: relation proved, ? all proofs failed, _: no proof attempted)
            a b
1) 13:23-39 ? ?
Please use `termination_by` to specify a decreasing measure.
```

Each `?` is a measure Lean could not prove smaller at the call. The fix is `termination_by b` and a proof of `a % b < b`.

2. Testing a well-founded definition with `rfl` (`demos/WfRfl.lean`):

```text
error: Type mismatch
  rfl
has type
  ?m.1 = ?m.1
but is expected to have type
  gcdSub 12 18 = 6
```

The statement is true; `rfl` cannot unfold `gcdSub`. Use `#guard`, or a proof by `rw [gcdSub]` and `show`, one call at a time.

**For programmers.** The measure is a loop variant, Dafny's `decreases` clause, checked when the code is compiled. Unlike a timeout, it covers every run before any run starts.

**For mathematicians.** This is recursion on a well-founded order: no infinite descending chain, so every chain of calls is finite. Ackermann's pairs go down in the lexicographic order on `ℕ × ℕ`, which is well-founded although no single argument shrinks at every call.

**Read more.** [Recursive definitions](https://lean-lang.org/doc/reference/4.36.0/Definitions/Recursive-Definitions/) in the Lean reference manual; "Induction and Recursion" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/); J. C. Lagarias, "The 3x + 1 problem and its generalizations", *American Mathematical Monthly* 92 (1985), https://doi.org/10.2307/2322189 ; R. M. Robinson, "Recursion and double recursion", *Bulletin of the AMS* 54 (1948), https://doi.org/10.1090/S0002-9904-1948-09121-2 .

## 09-04 · `partial`, fuel and `partial_fixpoint`

**The idea.** Some recursions have no known measure: the Collatz walk is the standard example. Lean offers three ways to run them anyway, each leaving a different amount to prove with.

- `partial def` compiles the body for running and gives the logic only an **opaque** constant: a name with a type, and no body a proof can open. `#eval` works; `rfl`, `unfold` and `rw` have nothing to use. Lean hides the body because some bodies are false as equations: `spin n = spin n + 1` would prove `False`. It only asks that the result type have a value, and it declares no axiom: `collatzSteps` depends on no axioms. A result type that Lean knows only to be nonempty makes the constant depend on `Classical.choice` (`demos/AxiomSources.lean`).
- **Fuel** is an extra argument that counts down by one per call. The recursion is then structural, so `decide`, `rfl` and induction work. The result type must say when the budget ran out (`Outcome.outOfFuel`, `Search.outOfFuel`); an `Option` whose `none` covers both "no answer" and "ran out" hides the difference.
- `partial_fixpoint` keeps the function without a budget, for an `Option` result whose recursive calls are monotone: in the order where `none` sits below every `some`, a call can fill in an answer, never change one. Lean checks this automatically, but only for shapes it has rules for, such as a `do` step that binds the call's result or an `if` branch. `Option.map` is monotone too, yet the check has no rule for it and refuses it; write the call as `let x ← f …` inside `do`. Lean proves the equation `f.eq_1` and a rule `f.partial_correctness` for properties of the answers that come back. For a function whose body never returns `none`, such as `findFrom`, `none` means "this recursion never finishes".

**Axiom lists.** `propext`, `Classical.choice` and `Quot.sound` are Lean's standard axioms, and harmless. Where they come from (`demos/AxiomSources.lean`): `partial_fixpoint` builds its function with `Lean.Order.fix`, which depends on all three, so every `partial_fixpoint` definition and every proof that mentions one does too; that list is a consequence of the definition style. Many tactics, such as `omega`, and some library definitions add `propext` and `Quot.sound`; some library code, `String.toNat?` for example, adds `Classical.choice`. A proof by `split` or `decide` alone can depend on no axioms, as the fuel file of 09-04 does. An axiom list matters when it shows `sorryAx` or an axiom you declared yourself.

What you prove about fuel and fixpoint functions is **soundness**, or partial correctness: if an answer comes back, it is right. Neither says an answer comes back.

**A worked example (not an exercise).** A countdown with a budget, and one fact about its answers, from `examples/CountDown.lean`:

```lean
def countDown : Nat → Nat → Outcome
  | 0, _ => Outcome.outOfFuel
  | fuel + 1, n => if n = 0 then Outcome.done 0 else countDown fuel (n - 1)
```

Whenever `countDown fuel n = Outcome.done k`, `k = 0`. By induction on `fuel` generalizing `n`: with no fuel, `h` says `Outcome.outOfFuel = Outcome.done k`, and `cases h` closes it; with fuel, `rw [countDown] at h` and `split at h` give the case `n = 0`, where `cases h` sets `k` to `0`, and the recursive case, where the induction hypothesis at `n - 1` applies. Nothing says the budget suffices: with a budget of `3`, the countdown from `5` gives `Outcome.outOfFuel`, and with `6` it gives `Outcome.done 0`.

**Real mistakes.**

1. Proving a fact about a `partial` function by computation. `demos/PartialRfl.lean`:

   ```text
   Not a definitional equality: the left-hand side
     collatzSteps 1
   is not definitionally equal to the right-hand side
     0
   ```

   No tactic helps; change the definition.
2. Taking the equation as a hypothesis instead (AI item 09-ai1). The theorem then speaks about any function that satisfies the equation, and nobody can show the `partial` one does. Lean refuses the obvious way to supply it:

   ```text
   but is expected to have type
     firstDivisorFrom n d = if n % d = 0 then d else firstDivisorFrom n (d + 1)
   ```

3. Reading "out of fuel" or a fuel-blind `none` as "no answer exists". In `demos/FuelBlind.lean` the same call says `none` with one budget and answers with a larger one.

**For programmers.** Fuel is a timeout written into the return type, so the caller can tell "failed" from "timed out". `partial` is code the compiler runs and the prover cannot see into.

**For mathematicians.** Soundness here is Hoare's partial correctness (1969): if the computation ends, the answer is right; termination is a separate claim. `partial_fixpoint` defines the function as a fixed point of its body in the order where `none` sits below every `some`, which is why it may answer `none` where the recursion never ends.

**Read more.** [Recursive definitions](https://lean-lang.org/doc/reference/4.36.0/Definitions/Recursive-Definitions/) in the Lean reference manual, for `partial` and `partial_fixpoint`; C. A. R. Hoare, "An axiomatic basis for computer programming", *Communications of the ACM* 12 (1969), https://doi.org/10.1145/363235.363259; J. C. Lagarias, "The 3x + 1 problem and its generalizations", *American Mathematical Monthly* 92 (1985), https://doi.org/10.2307/2322189.

## 09-05 · Verifying `insert`

**The idea.** To prove that a function keeps a property built by rules, induct on the proof of the property, not on the data. `Sorted` has three rules, so induction on `h : Sorted xs` has one case per rule: `nil`, `single` and `cons`. Only the case `cons` has an induction hypothesis, because only that rule has a premise that is itself a proof of `Sorted`. This is the rule induction of 08-06, used here to prove `insert_sorted`: inserting `x` into a sorted list gives a sorted list.

**The proof, case by case.** In each case, unfold `insert` once and `split` its `if`. The cases `nil` and `single` end with one rule each. In the case `cons`, with the list `y :: z :: rest` and `x ≤ y` false, `y` stays first, and the second element is `x` or `z`, depending on a second test, `x ≤ z`. Both are at least `y`: `y ≤ x` because `x ≤ y` is false, and `y ≤ z` because the rule `cons` said so (figure I905). Then `insertionSort_sorted` follows by induction on the list: the sort is `insert` applied again and again, and `insert_sorted` keeps the result sorted at every step.

**`split at ih`.** `split` changes the goal only. A hypothesis with an `if` keeps it until you write `split at ih`, which does to the hypothesis what `split` did to the goal. Two splits of the same test give four pairings: in two the tests agree, and the rule uses `ih`; in two they disagree, and `omega` closes the case from the contradicting hypotheses.

**Worked example** (`examples/DoubleSorted.lean`): doubling keeps order.

```lean
theorem double_sorted (xs : List Nat) (h : Sorted xs) : Sorted (double xs) := by
  induction h with -- @at d1
  | nil => exact Sorted.nil -- @at d2
  | single x => exact Sorted.single (2 * x) -- @at d3
  | cons x y rest hxy hs ih => exact Sorted.cons (2 * x) (2 * y) (double rest) (by omega) ih -- @at d4
```

Each case is rebuilt by the rule that built the input, with doubled values; the only arithmetic, `2 * x ≤ 2 * y` from `x ≤ y`, is for `omega`. Any map that keeps `≤` works the same way.

**The real mistake.** Splitting the goal and handing `ih` to the rule while it still holds its `if` (`demos/InsertIfLeft.lean`). Lean refuses the argument `ih`:

```text
  ih
has type
  Sorted (if x ≤ z then x :: z :: rest else z :: insert x rest)
but is expected to have type
  Sorted (x :: z :: rest)
```

The goal's case knows `x ≤ z`; `ih` was never told. `split at ih` fixes it. A second mistake, in a loop with an accumulator such as `insertAll`: inducting on the list without `generalizing` the accumulator leaves an `ih` about the old accumulator, which cannot be applied at `insert x ys` (08-04).

**Half a spec.** `insertionSort_sorted` is the sortedness half of the specification from 09-02. A function that returns `[]` meets it too. The permutation half, `insertionSort xs ~ xs`, is shown in the lesson as a preview and proved in 10-05; until then the sort is proved sorted, not proved to keep its elements.

**For programmers.** `induction h` is a recursive function over the proof tree, one arm per rule, like a pass over a syntax tree; `ih` is the recursive call on the subtree. Sortedness of `insert`'s output is the invariant of insertion sort's inner loop.

**For mathematicians.** This is rule induction: `Sorted` is the least set of lists closed under its three rules, so a property closed under the same rules holds on all of it.

**Read more:** "Inductive Types" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Inductive-Types/); the `split` tactic in the [Lean reference manual's tactic reference](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/); D. E. Knuth, *The Art of Computer Programming*, volume 3, *Sorting and Searching*, section 5.2.1, "Sorting by insertion".

## 09-06 · Run it: a verified function in a real program, in your own project

**The idea.** A program in Lean is a definition `def main : IO Unit`. A value of type `IO Unit` describes actions, such as reading standard input or printing a line, that run only when the compiled program starts; a `do` block (02-06) chains them. `sortlines` reads its input as an `Array String`, turns the lines that read as numbers into a list with `parseNumbers`, sorts the list with `insertionSort`, and prints it. The theorem `sortNumbers_sorted` is proved by applying `insertionSort_sorted` to whatever list `parseNumbers` returns. So the proof covers the pure core, for every input, and nothing around it (figure I69).

**Three layers.** Proved: `insertionSort` returns a sorted list, for every list. Tested: the shell, that is reading the lines, `String.toNat?` deciding which lines are numbers (it reads `4_2` as `42` and drops ` 5` and `-3`, `demos/ToNatEdges.lean`), and printing; `#guard` checks a few inputs. Trusted: the compiler, the runtime, the operating system. The permutation half of the sort's specification is still open until 10-05.

**Arrays.** `#[10, 20, 30]` is an array literal. `a[i]?` gives `some` of the element or `none`; `a[i]!` gives the element, or reports a panic and carries on with the default value; `a[i]` needs a proof that `i` is in range (`demos/ArrayIndex.lean`). In Lean's logic an `Array` is a structure around a `List` (`demos/ArrayIsAList.lean`); compiled code stores it as one block of memory. Proofs work on lists, and programs convert at the edge with `toList` and `toArray`.

**Worked example** (`examples/GcdTool.lean`, not an exercise). The gcd tool reads lines such as `12 18` and prints `gcdOfPair` of each pair. Its theorem is the divisibility spec of 09-01, for every pair:

```lean
theorem gcdOfPair_isGcd (p : Nat × Nat) : IsGcd (gcdOfPair p) p.1 p.2 :=
  ⟨Nat.gcd_dvd_left p.1 p.2, Nat.gcd_dvd_right p.1 p.2, fun _ ha hb => Nat.dvd_gcd ha hb⟩
```

The function `parsePair`, which decides that `7 x` is not a pair, appears in no theorem.

**Your own project.** `./prove my-proofs export <dir>` writes a Lake project: `lean-toolchain` (the Lean version, read by elan), `lakefile.toml` (the library and the executables, read by Lake), and your files under `MyProofs/`. `lake build` builds the library; `lake exe sortlines` builds and runs the program; Lake writes `lake-manifest.json` and the build folder `.lake/` (figure I158). `lake new` writes the toolchain that ran it, so a project made that way needs the course's version written into `lean-toolchain`. `./prove doctor --project <dir>` checks it. Keep the project in a private repository.

**The real mistake.** Handing the sort an array (`demos/ArrayNotList.lean`). `lines.filterMap` resolves to `Array.filterMap`, which returns an array:

```text
error: Application type mismatch: The argument
  Array.filterMap String.toNat? lines
has type
  Array Nat
but is expected to have type
  List Nat
```

Convert first: `lines.toList.filterMap String.toNat?`.

**For programmers.** This is the functional core and imperative shell pattern, with a proof on the core. The shell is where the bugs the proof cannot see live: `String.toNat?` accepting `4_2` is one.

**For mathematicians.** The theorem is about a mathematical function on lists. That the compiled program computes that function is trusted, not proved: it rests on the compiler and runtime, outside the kernel's check.

**Read more:** "Hello, World!" in [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/Hello___-World___/); the Lean reference manual on [arrays](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Arrays/), [`IO`](https://lean-lang.org/doc/reference/4.36.0/IO/) and [Lake](https://lean-lang.org/doc/reference/4.36.0/Build-Tools-and-Distribution/Lake/).
