<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 40 · Dependent types in practice

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the step-by-step proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## 40-00 · Values that carry proofs: subtypes and `Fin` from zero

**The idea.** `{d : Nat // 0 < d}`, read "the `d` in `Nat` such that `0 < d`", is a subtype: a type whose values are pairs `⟨v, h⟩` of a number `v` and a proof `h : 0 < v`. `#print Subtype` shows a structure with two fields, `val` and `property`, and the type of the second, `p self.val`, mentions the value of the first. The two projections of the pair are written `.1` and `.2`, and Lean prints them as `.val` and `.property` (`demos/PairPositions.lean`). A value of the subtype is not a natural number: `three + 1` works only where Lean knows a `Nat` is wanted and inserts the conversion to the number inside (`demos/SubtypeIsNotNat.lean`). The proof is checked once, when the value is built, and travels with it; for 0 there is no proof, so no such value exists. Two values with the same number are equal by `rfl`, whatever their proofs (`same_number` in `demos/SubtypePieces.lean`). `Fin n` is the same idea for the property "below `n`", built into the library: fields `val` and `isLt`. Lean prints the number inside `i : Fin n` as `↑i`, read "coercion": a conversion Lean inserts. (Lesson 31-02 called it a cast; the function `cast` of 40-04 is a different operation.) A numeral in `Fin n` is read modulo `n`, so `(7 : Fin 5)` holds 2; `Fin 0` has no values, and every numeral in it is refused. A function such as `residue : (d : { d // 0 < d }) → Nat → Fin d.val` has a **dependent function type**: its result type mentions the value of an argument.

**For programmers.** A subtype resembles Python's `NewType` behind a smart constructor, or a TypeScript branded type, except that the check is a proof inside the value, done when Lean checks the file, and no other code can build a value without one. `Fin n` is an index type whose values cannot be out of range.

**For mathematicians.** The subtype is the set {d ∈ ℕ | 0 < d} made into a type of its own: its elements are pairs, and `.val` is the inclusion into ℕ, injective because each fibre has at most one point (proofs of one fact are equal), so the subtype is in bijection with the subset. `residue` is an element of ∏_d (ℕ → Fin d). A `Set ℕ` in Lean wraps a predicate ({{lesson 32-01}}); its members stay in `Nat`. `Fin n` is {0, …, n − 1}, the carrier of `ZMod n` for positive `n` ({{lesson 33-04}}).

**Worked example** (`examples/ResidueMap.lean`): the bound of the remainder lives in the result type, paid for by the divisor's own proof.

```lean
/-- The residue of `n` modulo a positive divisor `d`: the remainder, packed with its bound. -/
def residue (d : {d : Nat // 0 < d}) (n : Nat) : Fin d.1 :=
  ⟨n % d.1, Nat.mod_lt n d.2⟩
```

Beside the type instead, a plain `plainResidue (d n : Nat) : Nat` needs a hypothesis `0 < d` at every use of its bound, and `plainResidue 0 17` evaluates to 17, the junk value of {{lesson 12-03}} (`demos/ResidueInType.lean`).

**The real mistakes.** Building a divisor from 0. The proof part fails when the value is built (`demos/NoZeroDivisor.lean`):

```text
Tactic `decide` proved that the proposition
  0 < 0
is false
```

Expecting a numeral in `Fin 0`. Lean finds no way to read it (`demos/NoNumeralInFinZero.lean`):

```text
failed to synthesize instance of type class
  OfNat (Fin 0) 3
```

**Read more.** *Theorem Proving in Lean 4*, the chapters "Structures and Records" and "Axioms and Computation" (proof irrelevance).

## 40-01 · Indexed families

**The idea.** `inductive Vec (α : Type) : Nat → Type` defines a whole family of types at once: `Vec α 0`, `Vec α 1`, `Vec α 2`, and so on, one for each length. `Vec α n` is read "a vector of n alphas". The two arguments play different roles. `α` is a **parameter**: every constructor returns a `Vec α …` with the same `α`, and `#print Vec` counts it ("number of parameters: 1"). The length is an **index**: each constructor chooses it, `nil` the length 0 and `cons` one more than its tail's. So `Vec Nat : Nat → Type` is a function from numbers to types, and a value belongs to exactly one of them. Lean checks a vector's length when it checks the file, by computing: `0 + 1 + 1`, the length `#check` prints for two `cons` cells on `nil`, computes to `2`, so `Vec.cons 5 (Vec.cons 7 Vec.nil)` is accepted as a `Vec Nat 2`. A wrong length is a type error. Because the comparison is computation, not arithmetic, a function's length must be written so that it computes along the function's own recursion: `append` takes its first vector apart, and addition takes its second number apart, so the first vector's length goes second, `Vec α (m + n)`.

**For programmers.** Close to a fixed-size array type such as `[T; N]`, except that the size can be any term, even an unknown one, and Lean compares sizes by computing with their definitions.

**For mathematicians.** `Vec α` is the ℕ-indexed family (αⁿ), and `append` the bijection from αⁿ × αᵐ onto αᵐ⁺ⁿ. Paper identifies αⁿ⁺ᵐ with αᵐ⁺ⁿ silently; Lean keeps two types until a proof connects them.

**Worked example** (`examples/PointCoords.lean`): the type of `map` says that scaling a point keeps its dimension.

```lean
/-- Apply `f` to every coordinate. -/
def Vec.map {α β : Type} (f : α → β) {n : Nat} : Vec α n → Vec β n
  | nil => nil
  | cons a xs => cons (f a) (xs.map f)
```

Each case is checked against the type: `nil` has length 0 on both sides, and `cons (f a) (xs.map f)` has one more than `xs.map f`, which has the length of `xs`. No theorem about the length is needed afterwards.

**The real mistakes.** Writing the length of `append` as `n + m`, with the recursion on the first vector. Both cases are refused; the first message is (`demos/AppendWrongOrder.lean`):

```text
error: Type mismatch
  ys
has type
  Vec α m
but is expected to have type
  Vec α (0 + m)
```

Giving a vector fewer values than its type says (`demos/WrongLength.lean`): the tail must be a `Vec Nat 1`, and Lean reports that `Vec.nil` has length 0:

```text
error: Application type mismatch: The argument
  Vec.nil
has type
  Vec ?m.1 0
but is expected to have type
  Vec Nat 1
```

**Read more.** *Functional Programming in Lean*, "Programming with Dependent Types", the section on indexed families; *Theorem Proving in Lean 4*, "Inductive Types", the section on inductive families.

## 40-02 · Dependent pattern matching

**The idea.** When the type of the value you match has an index, Lean compares, for each constructor, the index that constructor builds with the index in the type, by unification: find values for the unknowns that make the two equal. A constructor whose index can never match is dropped. `Vec.head : Vec α (n + 1) → α` has one case, `cons`, because `nil` builds length `0`, and `0` and `n + 1` start with different constructors of `Nat`. Writing the `nil` row anyway is an error, not a harmless extra, and `head` of the empty vector is refused when Lean checks the file.

What the match learns also reaches every other value whose type mentions the matched variable. In `get : Vec α n → Fin n → α`, matching the vector fixes `n` in each row, and the slot's type follows: `Fin (m + 1)` in the `cons` row. Matching the slot itself, `⟨k + 1, h⟩`, splits its number and its proof together and hands the row `h : k + 1 < m + 1`. There is no `nil` row: the slot would be a value of `Fin 0`, which has none.

Matching an expression (`i.val`, `k % 2`, `n + m`) is different: the row gets fresh names and nothing else changes, and no equation is recorded (M43, as the lesson states it: matching on `i.val` does not refine `i`). Match the variable or structure itself, or keep the equation with `cases h : e` (`rcases h : e` with a pattern). A function out of an empty type needs no cases: `nofun` is `fun x => nomatch x`, and `exact nomatch i` handles an `i : Fin 0` that is already in the context.

The index need not be a number. `examples/TwoKinds.lean` indexes expressions by a type of its own, `Kind`, and `Kind.denote : Kind → Type` is a function whose results are types, so `eval : Expr k → k.denote` returns a `Nat` in one row and a `Bool` in another; Gate 40 has this shape.

**For programmers.** A TypeScript function on a non-empty tuple type `[T, ...T[]]` needs no empty check, and GADTs in Haskell and OCaml let a match leave out a constructor that cannot have the matched type; in Lean the index is an ordinary value, computed with the same `+` as everything else.

**For mathematicians.** A slot of type `Fin n` is a coordinate index k < n; `get` is the coordinate map, defined exactly where it makes sense, and the empty set `Fin 0` has exactly one function out of it.

**Worked example** (`demos/MatchOnVariable.lean`): the first value of a batch, given any slot of it as evidence that the batch is not empty. The match is on the length `n` alone; `i` and `xs` follow it.

```lean
def firstOf {α : Type} {n : Nat} (xs : Vec α n) (i : Fin n) : α :=
  match n with
  | 0 => nomatch i
  | _ + 1 => xs.head
```

**The real mistakes.**

- Writing the impossible row (`demos/ImpossibleNil.lean`):

```text
error: Type mismatch
  nil
has type
  Vec ?m.1 0
but is expected to have type
  Vec Nat (n + 1)
```

- Matching on `i.val` and expecting the bound of `i` to follow (`demos/MatchForgetsFin.lean`): `omega` lists `k` and the tail's length as unrelated numbers.

```text
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  b ≥ 0
  a ≥ 0
  a - b ≥ 0
```

- `nofun` on a goal that is not a function, with the slot already introduced (`demos/NofunNeedsArrow.lean`): Lean reports `Missing cases:`; write `exact nomatch i`.

**Read more.** "Induction and Recursion", the sections on dependent pattern matching and inaccessible patterns, in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/); Thierry Coquand, "Pattern Matching with Dependent Types" (1992). <!-- lint-allow: number reason=publication year, not a count -->

## 40-03 · Motives

**The idea.** To rewrite a goal `e` with `h : a = b`, `rw` cuts every occurrence of `a` out of `e`, the hidden ones too, and gets a function: the goal with a hole, which gives back `e` when the hole is filled with `a`. That function is the **motive**. Equal inputs give equal outputs (`congrArg`), so the goal with `b` in the hole proves `e`. The motive must typecheck on its own, for any value in the hole. It fails to when something in the goal has a type that mentions `a`. Two kinds matter. A **proof** may mention `a` (`hi : i < n` inside a position `⟨i, hi⟩`); since two proofs of one fact are equal, `simp only [h]` may swap in a new proof, and `cases h` works too. A **value** may mention `a` in its type (`xs : Vec Nat n`, used in the goal through the hidden argument of `toList`); then `simp` makes no progress, and the routes are: `cases h` (or `subst h`) when one side is a local variable, which changes every type at once; rewriting the other way, so that what is cut out is something no type mentions; a lemma that removes the value from the goal first; or `conv`, which rewrites only the part you point at. `cases` builds a motive too: it must match the index of a value against each constructor's index, which works for a variable and fails for an expression such as `n + m`; `generalize hk : n + m = k at xs` makes it a variable and keeps the equation.

**For programmers.** A rename refactoring that refuses when a typed declaration elsewhere would stop matching; `cases h` changes the declaration itself.

**For mathematicians.** Paper substitutes equals for equals everywhere at once. `rw` substitutes in the goal only, through a function of the replaced term that must be well typed; `cases h` is "let n be 2 throughout".

**Worked example** (`demos/ConvOneSide.lean`): the goal shows `n` at its end and hides it in the type of `xs`, so `rw [h]` would fail; `conv` rewrites only the visible one.

```lean
theorem length_matches {n : Nat} (xs : Vec Nat n) (h : n = 2) (hlen : xs.toList.length = 2) :
    xs.toList.length = n := by
  conv => rhs; rw [h] -- @at c1
  exact hlen -- @at c2
```

`rhs` ("right-hand side") selects the part to rewrite. Read only for now: the words inside `conv` are not yet accepted by the grader in this course, so the exercises take the other routes; the lesson's table pairs each kind of dependency with its tools.

**The real mistakes.** Rewriting an index that a value's type mentions (`demos/HiddenIndex.lean`):

```text
error: Tactic `rewrite` failed: motive is not type correct:
  fun _a => xs.toList.length = 2
```

Expecting `simp` to reach it (`demos/SimpCannotReachIndex.lean`):

```text
error: `simp` made no progress
```

Splitting a vector whose length is an expression (`demos/CasesNeedsVariable.lean`):

```text
error: Dependent elimination failed: Failed to solve equation
  n.add m = 0
```

Rewriting the value instead of the goal, `rw [h] at xs` (M29). It succeeds, and changes nothing useful: Lean adds a new `xs` whose type says length 2 and keeps the old one, renamed `xs✝`, because the goal still talks about it (`demos/RwAtKeepsOld.lean`). Nothing connects the two. `cases h` changes the old `xs` itself.

Writing `generalize n + m = k at xs` without a name for the equation: the empty case loses the fact it needs, and `omega` fails (`demos/GeneralizeForgets.lean`). Writing `generalize hk : n + m = k at xs` when the goal also uses a proof `h : 0 < n + m`: `h` keeps `n + m` while `xs` gets `k`, and `generalize` fails with "result is not type correct"; `at xs h` is the fix (`demos/GeneralizeOnePlace.lean`). Inducting on a vector whose length is `n + 1` (`demos/InductionNeedsVariable.lean`):

```text
error: Invalid target: Index in target's type is not a variable (consider using the `cases` tactic instead)
  n + 1
```

**Read more.** C. McBride, ["Elimination with a Motive"](https://doi.org/10.1007/3-540-45842-5_13), in *Types for Proofs and Programs* (TYPES 2000), Lecture Notes in Computer Science 2277, Springer, 2002, which explains motives for eliminators; *Theorem Proving in Lean 4*, "Induction and Recursion", the sections on dependent pattern matching and inaccessible patterns; the Lean reference manual on `generalize` and `conv`, <https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/>.


## 40-04 · `cast` and equality of types

**The idea.** `a = b` is notation for `Eq a b`, and `Eq` takes one type and two values of it. "One type" means the same type after computation; the type checker computes and never searches for a proof. With `append : Vec α n → Vec α m → Vec α (m + n)`, the vector `xs.append Vec.nil` has the type `Vec α (0 + n)`, and `0 + n` does not compute to `n` for a variable `n` (07-01). So `xs.append Vec.nil = xs` is not a false statement, nor an unproved one: it is not a statement. The two types are equal by a proof, `congrArg (Vec α) (Nat.zero_add n)`, and there are three ways to use that proof.

- **`cast`** carries a value along a proof `h : α = β`: `cast h a : β`. It is defined as `h ▸ a` (07-03) and computes away when the two types compute to the same type, whatever the proof. It is not the coercion arrow `↑`. When you type `h ▸ xs`, Lean builds a term to fit where you wrote it, and that term differs from the one inside `cast`, so a lemma stated with one does not rewrite a goal stated with the other (`demos/ArrowIsNotCast.lean`); write `cast` throughout.
- **`HEq a b`**, printed `a ≍ b` and read "a is heterogeneously equal to b", accepts two values of two types. Its one constructor relates a value to itself, so a proof needs the types to agree in the end; `eq_of_heq` returns to `=` when they do.
- **One type:** say what you need about the values in a type that does not mention the length: their list, their sum, the value at a position.

Figure I115 draws the three, and the bill: the cast costs nothing to write, and every later proof about the cast value pays with a bridge lemma.

![Figure I115: two types equal only by a proof; = cannot cross, cast carries a value across, HEq compares across, and every later proof about a cast value pays with a bridge lemma.](figures/I115-cast-and-heq.svg)

**Why the bill.** A later goal about `cast (…) (xs.append Vec.nil)` cannot lose the cast by `rw [Nat.zero_add]` (the proof inside the cast mentions `0 + n`, so the motive fails), by `simp`, or by `rfl`. `cases` on `0 + n = n` fails too: `cases` needs one side to be a variable that does not occur on the other side (or both sides built from constructors, as in 40-03), and `n` occurs on both. What works is a bridge lemma: a lemma about `p = q` with `p`, `q` variables, `toList_cast`, proved by `cases h; rfl`, then used at `Nat.zero_add n` (`demos/CastBridge.lean`; the same move inline is `generalize 0 + n = k at h xs`, then `cases h`). If your path took 10-03, `grind` also closes the goal, since it puts a value and its cast in one class of equal terms (`demos/GrindSeesThroughCast.lean`). So casts tie later proofs to a bridge lemma per function of the cast value.

**For programmers.** `cast` looks like an unchecked cast that must carry a proof; it cannot fail at run time, and its cost is in proofs, not in running code.

**For mathematicians.** On paper α^(0+n) and α^n are one set and 0 + n = n is used silently; Lean keeps that fact in sight, which is why statements about quantities (sums, coordinates) travel better than statements about the vectors.

**Worked example** (`demos/CastBridge.lean`): the lemma about two variable lengths, then its use at `0 + n`; `rw` leaves `0 + n = n` as a second goal, because it matched the cast without reading which proof sat inside.

```lean
/-- Moving a vector along an equation between two variable lengths keeps its list. -/
theorem toList_cast {α : Type} {p q : Nat} (h : p = q) (xs : Vec α p) :
    (cast (congrArg (Vec α) h) xs).toList = xs.toList := by
  cases h -- @at c1
  rfl -- @at c2

/-- The goal of commit b, closed with the lemma about two variable lengths. -/
theorem toList_append_nil_cast {n : Nat} (xs : Vec Nat n) :
    (cast (congrArg (Vec Nat) (Nat.zero_add n)) (xs.append Vec.nil)).toList = xs.toList := by
  rw [toList_cast, toList_append] -- @at b1
  · exact List.append_nil _ -- @at b2
  · exact Nat.zero_add n -- @at b3
```

**The real mistakes.**

- Stating `xs.append Vec.nil = xs` (`demos/AppendNilIllTyped.lean`):

```text
error: Type mismatch
  xs
has type
  Vec α n
but is expected to have type
  Vec α (0 + n)
```

- Expecting `simp` to remove a cast along `Nat.zero_add n` (`demos/CastWontLeave.lean`):

```text
error: `simp` made no progress
```

- Taking `HEq xs ys` apart before the lengths are one: `cases hxy` first fails with "Dependent elimination failed", because it cannot solve an equation between the types `Vec α p` and `Vec α q` (`demos/TypeEquationStuck.lean` pins the message). `cases h` must come first; exercise `40-04-st` reads both states.

**Read more.** The Lean reference manual on [propositional equality](https://lean-lang.org/doc/reference/4.36.0/Basic-Propositions/Propositional-Equality/); "Programming with Dependent Types", including its pitfalls section, in [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/Programming-with-Dependent-Types/).

## 40-05 · Choosing a design

**The idea.** "A sequence of exactly `n` values" can keep `n` in four places. In an **indexed family**, `Vec α n`, the constructors compute the length. In a **subtype**, `{xs : List α // xs.length = n}`, a proof of the length is stored next to a plain list; Lean's own `Vector α n` has this shape over `Array` (`demos/CoreVector.lean`). In a **function** `Fin n → α`, the length is the size of the domain; Mathlib uses this for tuples and matrices, and also has `List.Vector`, a subtype of lists (`math/chapters/40-dependent-types/demos/MathlibTuples.lean`). In a **plain type with theorems beside it**, `List α`, the length is in no type, and each operation has a theorem about it. The first three are intrinsic: the length is in the type, so values of different computed lengths, such as `0 + n` and `n`, have different types, and an equation between them is not a statement. A subtype does not escape that: the type `VecS α n` still mentions `n`. The fourth design never has ill-typed equations, and pays with a hypothesis at every use and junk values for bad inputs. Whether the index costs anything depends on how it is computed: `snoc` builds exactly `n + 1` in each case, so `reverse` built from it has type `Vec α n → Vec α n` and `xs.reverse.reverse = xs` is a statement; `reverse` through `append` builds `0 + 1 + n`, which does not compute to `n + 1`. `filter` has no length written in terms of `n` at all; its honest result is a pair `(k : Nat) × Vec α k` (`demos/FilterWithLength.lean`). Each design pays somewhere: the list design proves a length theorem per operation, the vector design goes through lists for the empty batch on the right (`examples/WhereTheCostLands.lean`).

**For programmers.** Intrinsic types are "parse, don't validate" (Alexis King, 2019) carried through every operation; `demos/ParseAtTheBoundary.lean` checks a batch's length once, where data enters (`Vec.ofList`, `parseBatch`). They stop paying where the operations do arithmetic the type cannot follow; parsing into a refined type at the boundary and keeping the core plain is one middle way.

**For mathematicians.** Equal is not interchangeable for types: `Vec α (0 + n)` and `Vec α n` are different types although `0 + n = n` is a theorem. The extrinsic design works in the ambient type and proves a closure lemma per operation, as you would show that a subset is closed under an operation.

**Worked example** (`demos/RotateWithSnoc.lean`): rotation one place at a time keeps its length in its type, and no line proves it.

```lean
/-- One place: the first value moves to the end. -/
def Vec.rotateOne {α : Type} {n : Nat} : Vec α n → Vec α n
  | nil => nil
  | cons a xs => xs.snoc a
```

Rotation by slicing, "from position `k` on, then the first `k`", gives pieces of lengths `n - k` and `min k n`, whose sum is `n` only by a theorem; that version is cheaper on plain lists with `length_rotateBy` beside it (exercise `40-05-ex2`).

**The real mistakes.**

- Expecting a subtype to remove the trouble with `0 + n` (`demos/SubtypeKeepsIndex.lean`):

```text
error: Type mismatch
  xs
has type
  VecS α n
but is expected to have type
  VecS α (0 + n)
```

- Promising the input's length for an operation whose result length depends on the values (`demos/FilterNoLength.lean`):

```text
has type
  Vec α n✝
but is expected to have type
  Vec α (n✝ + 1)
```

- Expecting `xs.reverse.reverse = xs` to need a cast: it does not, because `snoc` computes its index (`demos/ReverseWellTyped.lean`).

**Read more.** "Programming with Dependent Types", including its pitfalls section, in [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/Programming-with-Dependent-Types/); Mathlib's [tuples](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Fin/Tuple/Basic.html) and [matrices](https://leanprover-community.github.io/mathlib4_docs/Mathlib/LinearAlgebra/Matrix/Defs.html), the function design.
