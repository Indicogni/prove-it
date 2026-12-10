---
id: 40-02
title: Dependent pattern matching
minutes: 45
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: ["cases (h : e)", "rcases (h : e)", nofun]
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 40-dependent-types/examples/SlotRead#get_map
figures: [I32, I4002]
recall: [40-01-a, 08-06-a, 05-03-a]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: why `append` says `m + n` ({{lesson 40-01}}), what `cases h` does with `h : Ev (n + 2)` ({{lesson 08-06}}), and what `¬p` is ({{lesson 05-03}}), where `nomatch` appeared. Today all three meet in definitions that take vectors apart.

## COMMIT

This lesson reads values out of vectors. `Vec α n`, read "a vector of n alphas", is the family of {{lesson 40-01}}: `nil` has length 0, and `cons a xs` has length one more than `xs`. A **slot** of a vector of length `n` is a value of `Fin n`, read "a number below n": a number together with a proof that it is less than `n` ({{lesson 40-00}}, or {{lesson 21-03}} on the software path). In this chapter "slot" always means such a value, never a storage cell. The running case is a sensor batch of exactly `n` readings, a `Vec Nat n`.

The first function needs no slot. It returns the first value (`demos/HeadNoNil.lean`):

```lean
/-- The first value of a vector that has at least one. -/
def Vec.head {α : Type} {n : Nat} : Vec α (n + 1) → α
  | cons a _ => a
```

```commit
id: a
kind: choice
prompt: `head` lists one case, `cons`, and none for `nil`. Does Lean accept the definition?
choice: x | No: a `match` must list every constructor, so Lean reports a missing `nil` case. | misc=match-needs-every-constructor
choice: y | Yes: `nil` has length 0, which is never `n + 1`, so that case cannot occur. | correct
choice: z | Yes: Lean runs `omega` on `0 = n + 1` for the missing case and finds it false. | misc=type-check-proves-arith
feedback: x | For a type with no index, such as `List`, that is the rule. Here Lean first asks which constructors can build a value of the type in front of it. `nil` builds only `Vec α 0`, and `0` is never `n + 1`, so `nil` is not one of them.
feedback: z | Lean accepts it, but no tactic runs to decide which cases are missing. Lean compares the two lengths by how they are built, `0` from the constructor `zero` and `n + 1` from `succ`, as it compares types in {{lesson 40-01}}, and different constructors never build equal values. Tactics run only inside `by` blocks you write.
```

The second function reads a slot. This version matches on the vector and on the number inside the slot, `i.val` (`demos/MatchForgetsFin.lean`). In its second row, `ys` is the rest of the vector, and the new slot `⟨k, by omega⟩` must come with a proof that `k` is below the length of `ys`:

```lean
/-- The value at position `i`, matching on the number inside `i`. -/
def Vec.get {α : Type} {n : Nat} (xs : Vec α n) (i : Fin n) : α :=
  match xs, i.val with
  | cons a _, 0 => a
  | cons _ ys, k + 1 => ys.get ⟨k, by omega⟩
```

In {{lesson 05-03}} and {{lesson 08-06}} you took apart things that were variables, such as `h` and `xs`. The second thing this `match` takes apart is an expression, `i.val`.

```commit
id: b
kind: choice
prompt: In the second row, does `omega` prove that `k` is below the length of `ys`?
choice: x | Yes: matching on `i.val` refines `i` as well, so its bound now says `k + 1` is below the length. | misc=M43
choice: z | No: `omega` cannot see the bound stored inside a value of `Fin n`. | misc=omega-ignores-fin
choice: y | No: the row gets a new number `k`, and no fact says that `i.val` is `k + 1`. | correct
feedback: x | You know that `i.val` is `k + 1` in that row, because you read the `match`. Lean gives the row a new variable `k` and records nothing that links it to `i`, so the bound that `i` carries says nothing about `k`.
feedback: z | `omega` reads the bound of a `Fin` value it can see: from `i : Fin n` alone it proves `i.val + 1 < n + 1` (`demos/OmegaReadsFin.lean`). It fails here for another reason: no fact connects `k` to `i` at all.
```

## LAB

Settle both predictions with Lean. From the repository root:

```sh
./prove check chapters/40-dependent-types/demos/HeadNoNil.lean
./prove check chapters/40-dependent-types/demos/MatchForgetsFin.lean
```

Then step through a `get` that works, and a proof about it. `examples/SlotRead.lean` defines `map` (apply a function to every value) and `get`, and proves `get_map`: converting every reading, then reading slot `i`, equals reading slot `i`, then converting.

:::lab proof-theater model=40-dependent-types/examples/SlotRead#get_map caption="What you're looking at: get_map proved one tactic at a time, with Lean's own goals at each step; watch the line for the slot i in every case."
Before each step, say what the type of `i` will be. After `induction xs`, look at the `nil` case first: what is the type of `i` there, and why can the case end with `exact nomatch i`? After the `rcases` line, compare the two goals: which one has a hypothesis named `h`, and what does it say?
:::

:::reveal a
Lean accepts `head` with one case. `demos/HeadNoNil.lean` also pins what happens when `head` meets the empty vector: Lean refuses the expression when it checks the file.

```lean
/--
error: Application type mismatch: The argument
  Vec.nil
has type
  Vec Nat 0
but is expected to have type
  Vec ?m.4 (?m.5 + 1)
in the application
  Vec.nil.head
-/
#guard_msgs in
#check (Vec.nil : Vec Nat 0).head
```

`?m.4` and `?m.5` are placeholders Lean has not filled yet: the element type and the `n` of `head`'s type. No choice of `?m.5` makes `?m.5 + 1` equal to `0`, so there is no program that runs `head` on an empty vector, and nothing to fail.
:::

:::reveal b
No. Lean's message:

{{output 40-dependent-types/demos/MatchForgetsFin}}

`omega` lists the facts it found and a way to satisfy all of them in which the goal is false. Its letters stand for these:

| Letter | Stands for | Meaning |
|---|---|---|
| `a` | `↑k` | the number of the new row |
| `b` | `↑n✝` | the length of `ys` (read "n dagger": a name Lean made up and you cannot type, as in {{lesson 40-01}}) |

`↑` is read "coercion" ({{lesson 40-00}}, or {{lesson 21-03}} on the software path): `omega` works over the integers. The constraint `a - b ≥ 0` says that `k` is at least the length of `ys`, and nothing rules it out. No line mentions `i`: the row knows its new `k` and nothing about where `k` came from.
:::

:::misconception M43 src=chapters/40-dependent-types/demos/MatchForgetsFin.lean
Matching on the expression `i.val` gives the row a fresh `k` and records no equation `i.val = k + 1`, so the bound that `i` carries says nothing about `k`. Match on `i` itself, which takes the number and its proof apart together, or keep the equation with `cases h : e`. REASON shows both.
:::

## REASON

### What a match does when the type has an index

"A missing `nil` case" is the rule for types without an index. With an index, Lean first compares, for each constructor, the index it builds with the index in the type of the value matched. This comparison is called **unification**: find values for the unknowns that make two terms equal, by taking constructors apart.

For `head`, the value has type `Vec α (n + 1)`.

- `nil` builds `Vec α 0`. Can `0` equal `n + 1`? `0` is built from `zero` and `n + 1` from `succ`, and different constructors never build equal values. So `nil` never has this type, and its row is gone.
- `cons` builds `Vec α (k + 1)` for some `k`. Can `k + 1` equal `n + 1`? Yes, with `k := n`. One row remains, and inside it the tail has type `Vec α n`.

This is the move `cases h` made on `h : Ev (n + 2)` in {{lesson 08-06}}, applied to data. Writing the impossible row is an error.

:::read-the-error 40-dependent-types/demos/ImpossibleNil
- Lean underlines the pattern `nil` in `headOr`, on line {{fact 40-dependent-types/demos/ImpossibleNil first_error_line}}, not the right-hand side `0`: the pattern is the problem.
- `Vec ?m.1 0` is what `nil` can stand for, a vector of length 0 of an element type `?m.1` not yet known; `Vec Nat (n + 1)` is the type of the value `headOr` takes apart. No value fits both.
- The real cause is the signature, one line earlier: it promises at least one value.
- The fix is to delete the `nil` row; its "safe default" `0` was never reachable. If an empty batch can arrive, take `Vec Nat n` and return an `Option Nat`, as a list does.
:::

The tactic `cases` follows the same rule: on `xs : Vec α (n + 1)` it gives only the `cons` case (`demos/NilNotNeeded.lean`).

:::fold Write something before opening: a list's type says nothing about its length. How does the library's first-element function handle the empty list?
Two ways, both visible in the types (`demos/ListHead.lean`):

```lean
/-- info: @List.head? : {α : Type u_1} → List α → Option α -/
#guard_msgs in
#check @List.head?

/-- info: @List.head : {α : Type u_1} → (as : List α) → as ≠ [] → α -/
#guard_msgs in
#check @List.head
```

`head?` returns an `Option`, `none` for the empty list; `head` asks for a proof that the list is not empty as an extra argument (`≠` is read "is not equal to"). Ignore `u_1`, a universe level (universes come in {{lesson 41-01}}; {{lesson 40-00}} previewed `Sort u` if your path took it); the list is named `as` because the next argument's type, `as ≠ []`, mentions it. `Vec.head` needs neither: the proof is in the type of its argument.
:::

### An index that travels with the length

Reading a slot works the same way, with one more value. Here is `get` from the lab (`examples/SlotRead.lean`):

```lean
/-- The value at slot `i`. Slot 0 is the first value; slot `k + 1` is slot `k` of the rest. -/
def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩
```

`⟨k + 1, h⟩` is the anonymous constructor ({{lesson 40-00}}, or {{lesson 21-02}} on the software path) used as a pattern: it takes a slot apart into its number and its proof. Watch what each step of the match does to the two arguments:

:::figure I32 caption="What you're looking at: a batch and a slot sharing n; matching the batch moves the slot; matching the slot splits number and proof; matching only the number changes nothing else; matching the slot itself is the cure." misread="matching on `i.val` refines `i` and its dependents"

Matching the vector fixes the length in each row, and the slot's type moves with it. In the `cons` row the length is `m + 1`, one more than the tail's, so the slot has type `Fin (m + 1)`. Matching the slot gives slot `0`, or slot `k + 1` with `h : k + 1 < m + 1`, which `omega` turns into `k < m`, the proof the tail's slot needs. No `nil` row is needed: there the slot would have type `Fin 0`, which has no values.

:::fold Write something before opening: could you write the nil row anyway? What would its right-hand side be?
Yes, ending it with `nomatch`, because the slot has no values to look at (`demos/EmptySlots.lean`):

```lean
/-- `get` with the row for the empty vector written out. -/
def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | nil, i => nomatch i
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩
```
:::

:::familiar code
If your path took {{lesson 21-03}}, you read lists with `xs[i]'h`: a plain index with the proof `h : i < xs.length` beside it, at every call. `xs.get i` with `i : Fin n` puts the proof inside the index. {{lesson 40-05}} weighs the two designs.
:::

:::two-handed math name="the k-th coordinate"
A point of n-dimensional space has coordinates x₀, …, xₙ₋₁, and "the k-th coordinate" means something only for k < n. `get` with a slot of type `Fin n` is that coordinate map, with no junk value for k ≥ n. `get_map`: applying f to each coordinate and then reading coordinate k gives f(xₖ).
:::

:::two-handed code name="reading a slot"
A batch of exactly `n` readings, read at slot `i : Fin n`, has no out-of-range case, so `get` returns a reading, not an `Option`. `get_map` says that calibrating every reading and then reading slot `i` equals reading slot `i` and calibrating that one.
:::

### An index of your own

The index of a family need not be a number: Gate 40 indexes a language's terms by their type, and this fold works through a smaller one.

:::fold Write something before opening: Gate 40 indexes terms by their type, numbers or flags. What could a function from such an index to `Type` look like?
`examples/TwoKinds.lean` is a small language with two kinds of expression, numbers and flags. Its index type is one of our own, and `Kind.denote` is a function whose results are types: `Kind.num.denote` computes to `Nat`.

```lean
/-- The two kinds of expression. -/
inductive Kind where
  | num
  | flag

/-- What a value of each kind is in Lean: a function whose results are types. -/
def Kind.denote : Kind → Type
  | num => Nat
  | flag => Bool

/-- Whether a number is zero. -/
def isZero (n : Nat) : Bool := n == 0
```

`n == 0` compares two numbers and returns a `Bool`, `true` or `false`, a value a program can compute with; `n = 0` would state a proposition. `Expr : Kind → Type` is a family indexed by `Kind`, and its second constructor is named `zero?`: the question mark is part of the name, a habit for names that ask a yes-or-no question.

```lean
/-- Expressions, indexed by their kind. -/
inductive Expr : Kind → Type where
  | lit (n : Nat) : Expr Kind.num
  | zero? (e : Expr Kind.num) : Expr Kind.flag

/-- The value of an expression: a `Nat` for a number, a `Bool` for a flag. -/
def Expr.eval {k : Kind} : Expr k → k.denote
  | lit n => n
  | zero? e => isZero e.eval
```

`eval` returns `k.denote`, so its two rows return values of two different types. In the `lit` row `k` is `num`, and the row returns a `Nat`; in the `zero?` row it returns a `Bool`, and `e.eval` is accepted as the `Nat` that `isZero` asks for, because `Kind.num.denote` computes to `Nat`. So `(Expr.lit 3).eval` is {{fact 40-dependent-types/examples/TwoKinds#e1 eval}}, and `(Expr.zero? (Expr.lit 3)).eval` is {{fact 40-dependent-types/examples/TwoKinds#e2 eval}}.

Taking apart an expression of kind `flag` leaves one case, as `head` did. `eval_flag` says that every flag expression asks whether some number is zero:

```lean
/-- Every flag expression asks whether some number is zero. -/
theorem eval_flag (e : Expr Kind.flag) : ∃ n : Nat, e.eval = isZero n := by
  rcases e with _ | a -- @at k1
  exact ⟨a.eval, rfl⟩ -- @at k2
```

The pattern `_ | a` has one slot per constructor. After the `rcases` line one goal is left, for `zero?` with its argument `a`: {{goals 40-dependent-types/examples/TwoKinds@k1}}. `lit` builds only number expressions, so it never has kind `flag`, and its case is gone.
:::

:::from-code
In TypeScript, `function head<T>(xs: [T, ...T[]]): T { return xs[0]; }` takes a tuple type with at least one element, and the compiler accepts the read with no empty check. `head` here is the same idea. The analogy breaks at the length: TypeScript knows "at least one" or a fixed tuple, while Lean's `n` is any `Nat` term, computed with the same `+` the program uses, and theorems about it work in both. Haskell's and OCaml's GADTs are a nearer relative: a constructor fixes a type argument, and a match may leave out a constructor that cannot build the matched type.
:::

### Matching a variable, matching an expression

Which matches move the slot along? The rule:

:::lean src=chapters/40-dependent-types/demos/MatchOnVariable.lean
Matching on a **variable** (`match n with`, `cases n`, `cases xs`) refines every hypothesis whose type mentions it. In `firstOf`, the match is on the length `n` alone, and both `xs` and `i` follow:

```lean
def firstOf {α : Type} {n : Nat} (xs : Vec α n) (i : Fin n) : α :=
  match n with
  | 0 => nomatch i
  | _ + 1 => xs.head
```

In the `0` row `i` has type `Fin 0`, so `nomatch i` ends it; in the other row `xs` has a length of the form `_ + 1`, so `xs.head` is accepted. Matching on an **expression** (`i.val`, `k % 2`, `xs.toList`) replaces it in the goal at most, refines no hypothesis, and records no equation.
:::

The tactic `cases n` shows the same thing in a proof: both hypotheses change type.

:::state 40-dependent-types/demos/MatchOnVariable@v1 after

Matching a variable such as `n` lets Lean replace that variable in every hypothesis that mentions it. Matching an expression such as `i.val` does not: there is no variable to replace, so the row gets new names, the hypotheses stay as they were, and no equation is recorded. Two remedies: match the variable or the structure itself, as `get` matches `i`; or keep the equation, as the next section shows.

A third case, matching a vector whose length is an expression, such as `xs : Vec α (n + m)`, fails outright: `cases xs` cannot decide whether `n + m` can be `0` (`demos/CasesNeedsVariable.lean`). {{lesson 40-03}} explains that failure and fixes it.

### Keeping the equation: `cases h : e`

:::familiar code
If your path took {{lesson 21-01}}, you met this form there, beside `if h :`; skim the paragraphs marked like this one.

Sometimes you must split on an expression and know, in each case, what it was. A rack sends readings from even slots left and the others right (`demos/KeepTheRemainder.lean`):

```lean
/-- The side of the rack a reading from slot `k` goes to. -/
def side (k : Nat) : String :=
  match k % 2 with
  | 0 => "left"
  | _ => "right"
```

To prove that a reading sent right came from an odd slot, split on the remainder `k % 2`, an expression. Without a name for the split (`demos/ForgetTheRemainder.lean`), the first case is left with this state:
:::

:::state 40-dependent-types/demos/ForgetTheRemainder@f1 before

The goal `0 = 1` is false, and `hs` still talks about `k % 2`, with nothing saying that `k % 2` is 0 here. The second case fails as `get` did:

{{output 40-dependent-types/demos/ForgetTheRemainder}}

Here `a` stands for `j`, the new number of the second case, and nothing links it to `k`.

:::familiar code
`cases h : e with`, read "cases on e, calling the equation h", splits the same way and adds the equation `h` to each case:

```lean
theorem side_right (k : Nat) (hs : side k = "right") : k % 2 = 1 := by
  unfold side at hs
  cases h : k % 2 with
  | zero =>
    simp [h] at hs -- @at k1
  | succ j =>
    omega -- @at k2
```

In the second case the context now holds the link:
:::

:::state 40-dependent-types/demos/KeepTheRemainder@k2 before

:::figure I4002 caption="What you're looking at: a bare split on the remainder of k by two keeps no equation; the named split gives each branch an equation saying what the remainder was." misread="a bare split on an expression remembers which value it found"

`omega` knows that a remainder by 2 is below 2, so `h` forces `j` to be 0. In the first case, `simp [h] at hs` rewrites `k % 2` to `0` in `hs`, which computes the `match` to `"left" = "right"`, a false hypothesis that closes the goal. `rcases h : k % 2 with _ | j` does the same (`side_right'` in the demo).

:::fold Write something before opening: then why not fix `get` with `match xs, h : i.val with`?
Try it (`demos/MatchEquationNotEnough.lean`):

{{output 40-dependent-types/demos/MatchEquationNotEnough}}

| Letter | Stands for | Meaning |
|---|---|---|
| `a` | `↑k` | the number of the new row |
| `b` | `↑n` | the length in the type of `i` |
| `c` | `↑n✝` | the length of `ys` |

With `h`, `omega` now knows that `k + 1` is below `n` (`a - b ≤ -2`). But nothing in the row says that `n` is one more than the length of `ys`, so the bound the tail's slot needs is still missing. Matching on `i` itself, as `⟨k + 1, h⟩`, hands the row a bound that is already about the length of `ys`.
:::

### Empty types

`Fin 0` has no values: no number is below 0. Lean refuses even a numeral there (`demos/NoNumeralInFinZero.lean`):

{{output 40-dependent-types/demos/NoNumeralInFinZero}}

`OfNat (Fin 0) 3` names the rule that would read the numeral 3 as a value of `Fin 0`; none exists, since none could work.

A function out of an empty type needs no cases. {{tactic nofun}} writes one: `fun x => nomatch x`, a match on its argument with no rows. `nomatch` ({{lesson 05-03}}) matches a value already in the context. The two are not interchangeable (`demos/NofunNeedsArrow.lean`):

```lean
/-- Nothing can be read from an empty index type. -/
theorem from_fin_zero (p : Prop) : Fin 0 → p := by
  nofun

/-- The same fact, with the index already introduced. -/
theorem fin_zero_in_context (p : Prop) (i : Fin 0) : p := by
  nofun
```

The first is accepted; the second is not:

{{output 40-dependent-types/demos/NofunNeedsArrow}}

Its goal is `p`, not a function type, so `nofun` has no argument to rule out; the list after "Missing cases:" is empty because there is no pattern to print. With `i` already in the context, write `exact nomatch i`, as the lab's `nil` case did.

:::from-math
`Fin 0` is the empty set. From the empty set to any set there is exactly one function, the empty function, which needs no values because it has no arguments to send anywhere. In Lean, `nofun` writes it, and `fin_zero_funs_eq` in `demos/EmptySlots.lean` proves that any two functions `Fin 0 → Nat` are equal: `funext` reduces that to one slot at a time, and there are none.
:::

:::paper
Claim: for every vector xs of length n, every f and every slot i below n, map f xs at slot i is f of xs at slot i. By induction on xs. If xs is empty, there is no slot. Otherwise xs is a followed by ys of length k, and the claim holds for ys at every slot below k. A slot below k + 1 is 0, where both sides are f(a), or j + 1 with j below k, where both sides are the expressions for ys at slot j, equal by the claim for ys.
:::

:::not-proved
`get_map` is about `Vec`, `map` and `get` as `examples/SlotRead.lean` defines them, not the library's `Vector`. It says that reading commutes with converting, not that slot `i` holds the reading the sensor took `i`-th, which depends on the code that built the batch. Axioms of the file: {{fact 40-dependent-types/examples/SlotRead axioms}}.
:::

## IN YOUR EDITOR

Open `chapters/40-dependent-types/examples/SlotRead.lean` and put the cursor at the end of the `rcases i with ⟨_ | k, h⟩` line (line {{fact 40-dependent-types/examples/SlotRead#m2 line}}). Before you look, say how many goals the Infoview will list and what `h` says in each. The Infoview shows:

:::state 40-dependent-types/examples/SlotRead@m2 after

Then delete `| nil =>` and the `exact nomatch i` line under it, and read what Lean says about the induction; undo the edit before you go on. Check the file, then this lesson's exercises, from the repository root:

```sh
./prove check chapters/40-dependent-types/examples/SlotRead.lean
./prove check 40-02
```

The file reports this:

:::expected 40-dependent-types/examples/SlotRead

## PRACTICE

**Warm-up** (`40-02-ex1`, 6 minutes): two blank proofs about `head` and `tail`, and one about the empty type `Fin 0`, which needs `nofun` or `nomatch`. How many cases does taking a vector of length `n + 1` apart give?

**Core**, one of two variants of the same skill. Code lens (`40-02-ex2`, 13 minutes): write `get` for a sensor batch from a two-sentence description, then prove the equations that pin it down, write the statement "every slot of a batch of copies reads the copied value" yourself and prove it; then a fact about checksum slots where `cases h : e` is the direct route. Math lens (`40-02-ex2m`, 15 minutes): write "d divides every entry" for a vector of natural numbers, prove that it means what it says, and prove that such a d divides the sum; then a fact about parity where `cases h : e` is the direct route.

**Off the clock.** `40-02-st` asks you to read the type of a slot in each case of an induction on a vector, and the bound its second case gains, then to finish the proof.

:::exercises

## EXPLAIN IT

Open `chapters/40-dependent-types/NOTES.md` (run `./prove notes 40` first if it does not exist yet) and answer the three prompts under 40-02, about the Core exercise you did. For the second prompt, say what breaks if your `get` matches on `i.val` instead of `i`, and what breaks if `Fin n` in its type becomes `Nat`.

Compare your answers with "40-02 check your explanation" in `chapters/40-dependent-types/HINTS.md`.

## CARDS

```card
id: 40-02-a
q: Why does `Vec.head : Vec α (n + 1) → α` need no case for the empty vector?
a: Before asking for cases, Lean unifies each constructor's length with the length in the type. `nil` has length `0`, and `0` and `n + 1` start with different constructors of `Nat`, so `nil` can never have this type and its row is dropped; writing it is a type error (`demos/ImpossibleNil.lean`). `head` of the empty vector is refused when Lean checks the file.
```

```card
id: 40-02-b
q: You matched on `i.val` and cannot prove the bound in a branch. Why, and what do you match on instead?
a: `i.val` is an expression: matching on it gives the branch a new number `k` and records no equation `i.val = k + 1`, so `i`'s bound says nothing about `k` (M43). Match on `i` itself, `⟨k + 1, h⟩`, which takes the number and its proof apart together and hands you `h`; or, when you need the value of an expression, keep the equation with `cases h : e`.
```
