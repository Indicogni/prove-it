---
id: 40-01
title: Indexed families
minutes: 40
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 40-dependent-types/examples/AppendLengths#toList_append
figures: [I114, I4001]
recall: [08-06-a, 07-01-a, 07-02-a]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `cases` does with a proof of `Ev (n + 2)` ({{lesson 08-06}}), why `rfl` proves `n + 0 = n` and refuses `0 + n = n` ({{lesson 07-01}}), and what `rw` does, step by step ({{lesson 07-02}}). The first two carry this lesson: `Ev` was a family of statements, one for each number, and today the family holds data.

## COMMIT

What does a length in a type buy? A list's type says nothing about how long the list is, so every function that needs a length has to check it, or ask for a proof of it, at each call. In {{lesson 08-06}}, `Ev : Nat → Prop` gave one statement for each number, built by rules. Replace the statements by types that hold data, and you get the running example of this chapter:

```lean
/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)
```

`Vec α n` is read "a vector of n alphas"; `α` is typed `\a`. "Vector" is the programmer's word for a tuple of values; there is no linear structure here. It has two constructors. `nil` is the empty vector, and its type says its length is 0. `cons a xs` puts the value `a` in front of a vector `xs` of length `n`, and its type says the result has length `n + 1`. The braces make `n` an implicit argument: Lean works it out from the type of `xs`.

With the length in the type, a function can ask for what it needs in its type alone. `demos/ZipSameLength.lean` pairs two batches reading by reading with `Vec.zip : Vec α n → Vec β n → Vec (α × β) n`, one `n` for both, and Lean refuses a batch of two zipped with a batch of one, before any program runs:

{{output 40-dependent-types/demos/ZipSameLength}}

`?m.1` is a placeholder Lean has not filled yet, the type of the second batch's values; the `2` beside it is the length the first batch fixed. Python's [`zip`](https://docs.python.org/3/library/functions.html#zip) stops at the shorter list without a word, unless you pass `strict=True` (Python 3.10 and later), and then it fails while the program runs.

To join two vectors, the values of the first and then those of the second, take the first one apart, as `++` on lists does ({{lesson 08-02}}). Here is a definition, with the length written as the sum of the two lengths:

```lean
/-- The values of `xs`, then the values of `ys`. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (n + m)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)
```

```commit
id: a
kind: choice
prompt: Lean checks this definition of `Vec.append`, with the length `n + m`. What happens?
choice: x | It is accepted: `n + m` is the true length of the result. | misc=true-length-compiles
choice: z | It is accepted: when it compares two types, Lean proves `0 + m = m` and `n + 1 + m = n + m + 1`, as `omega` would. | misc=type-check-proves-arith
choice: w | Only the `cons` case is refused; in the `nil` case `0 + m` is `m`. | misc=zero-add-computes
choice: y | It is refused, in both cases of the match. | correct
feedback: x | The length is true, and that is not what Lean checks. It checks that each case produces a vector whose type is the declared type, and it compares the two lengths by computing, as `rfl` does.
feedback: z | Comparing two types is computation, not proof search: Lean never calls `omega` or looks for a lemma there. Both equations are true and `omega` proves them, but neither side computes to the other.
feedback: w | `0 + m` is equal to `m`, and {{lesson 07-01}} showed that `rfl` still refuses `0 + n = n`: addition computes on its second number, and here the second number is the unknown `m`.
```

The second question is about the types of vectors themselves. `#check` prints an expression and its type.

```commit
id: b
kind: choice
prompt: What type does `#check Vec.cons 5 (Vec.cons 7 Vec.nil)` print?
choice: z | `Vec Nat (0 + 1 + 1)` | correct
choice: x | `Vec Nat 2` | misc=index-shown-computed
choice: y | `List Nat` | misc=vec-is-list
feedback: x | The length is a term, built by the constructors: `nil` says 0, and each `cons` adds `+ 1`. Lean does not compute it for display. It computes only when it must compare two types.
feedback: y | `Vec Nat 2` and `List Nat` are different types. A vector holds the same values a list would, and its type also says how many there are; a function such as `toList` goes from one to the other.
```

## LAB

Settle both commits with Lean. For commit a, run from the repository root

```sh
./prove check chapters/40-dependent-types/demos/AppendWrongOrder.lean
```

and count the errors. For commit b, open `chapters/40-dependent-types/demos/VecFamily.lean` in your editor and put the cursor on the `#check` of `Vec.cons 5 (Vec.cons 7 Vec.nil)`.

:::reveal a
Lean refuses the definition, once for each case of the match:

{{output 40-dependent-types/demos/AppendWrongOrder}}

Neither the true length nor Lean's arithmetic saves it: comparing two types is computation, not proof. In the `nil` case it has `ys`, of type `Vec α m`, where the type asks for `Vec α (0 + m)`. In the `cons` case it has a vector of length `n✝ + m + 1` (read "n dagger plus m plus one"; `n✝` is the length of the tail, a name Lean made up and you cannot type), where the type asks for `n✝ + 1 + m`. Each pair is equal for every `m`. Neither pair computes to the same term, and computing is what Lean does when it compares two types. REASON reads both messages and repairs the definition.
:::

:::reveal b
The type is `Vec Nat (0 + 1 + 1)`. The demo pins it:

```lean
/-- info: Vec.cons 5 (Vec.cons 7 Vec.nil) : Vec Nat (0 + 1 + 1) -/
#guard_msgs in
#check Vec.cons 5 (Vec.cons 7 Vec.nil)
```

`Vec.nil` has length `0`. The inner `cons` adds `+ 1`, and the outer `cons` adds another. Lean shows the length the way the constructors wrote it, because the length is a term like any other. Is it 2? Ask Lean to compare: the same file declares `def fiveSeven : Vec Nat 2 := Vec.cons 5 (Vec.cons 7 Vec.nil)`, and Lean accepts it, because `0 + 1 + 1` computes to `2`. Here the computation succeeds: every number in it is known.
:::

Now step through the version Lean accepts. `examples/AppendLengths.lean` writes the length as `m + n`, joins two batches of sensor readings, and proves that joining vectors and then forgetting their lengths gives the same list as forgetting first and joining the lists.

:::lab proof-theater model=40-dependent-types/examples/AppendLengths#toList_append caption="What you're looking at: toList_append proved one tactic at a time, with Lean's own goals at each step; in the cons case the tail's length is a made-up name."
Step to the `show` line. Before you look at the context, say what type `xs` has there. Then step once more: after `rw [ih]`, why are there no goals left?
:::

## REASON

### From a family of statements to a family of types

Put the two definitions side by side, as Lean prints them (`demos/VecFamily.lean`):

```lean
/--
info: inductive VecFamily.Vec : Type → Nat → Type
number of parameters: 1
constructors:
VecFamily.Vec.nil : {α : Type} → Vec α 0
VecFamily.Vec.cons : {α : Type} → {n : Nat} → α → Vec α n → Vec α (n + 1)
-/
#guard_msgs in
#print Vec

/--
info: inductive VecFamily.Ev : Nat → Prop
number of parameters: 0
constructors:
VecFamily.Ev.zero : Ev 0
VecFamily.Ev.add_two : ∀ {n : Nat}, Ev n → Ev (n + 2)
-/
#guard_msgs in
#print Ev
```

Both are *inductive families*: definitions that make a whole family at once, one member for each value of a number; for `Ev` the members are statements, for `Vec` they are types of data. The two arguments of `Vec` play different roles, and Lean has a word for each.

- A **parameter** is the same in every constructor's result type. Each constructor of `Vec` returns a `Vec α …` with the same `α`, so `α` is a parameter, written before the colon. "number of parameters: 1" counts it. `Ev` has none.
- An **index** is chosen by each constructor. `nil` says the number is 0; `cons` says it is one more than the tail's. The number is an index, written after the colon, in `Nat → Type`.

:::familiar code
A parameter works like a generic type parameter: `Vec Nat` and `Vec String` are built the same way, and nothing in the definition looks at `α`. The index has no counterpart in most languages, because it is a value, not a type. If your path took chapters 21 and 23, you have used types that mention values already: `Fin n` ({{lesson 21-03}}) and `BitVec 64`, whose width is a number in the type. `Vec α n` does the same for data of any length.
:::

So `Vec Nat` on its own is a function from numbers to types:

```lean
/-- info: Vec Nat : Nat → Type -/
#guard_msgs in
#check Vec Nat
```

Give it 3 and you get the type `Vec Nat 3`, the vectors of three numbers. Give it 2 and you get a different type. A value belongs to exactly one of them, and the constructors decide which.

:::figure I114 caption="What you're looking at: the family Vec α as one fenced type per length, nil alone in length 0, each cons moving a value one row down, and a wrong length refused when Lean checks the file." misread="the length is checked at run time"

### Lengths are checked when Lean checks the file

What happens to a vector of the wrong length? `demos/WrongLength.lean` declares two readings and gives one:

{{output 40-dependent-types/demos/WrongLength}}

Read it from the outside in. The declared type `Vec Nat 2` must match the type of `cons`, `Vec α (n + 1)`, so `n + 1` must be `2`, and the tail must have type `Vec Nat 1`. The tail given is `Vec.nil`, whose type has length `0`; the `?m` in its type is an unknown Lean has not solved yet, the type of its values. `0` is not `1`, and Lean stops there.

:::lean src=chapters/40-dependent-types/demos/WrongLength.lean
A vector's length is checked when Lean checks the file, by comparing the length its type states with the length its constructors build. A wrong length is a type error, and nothing is left to check while a program runs.
:::

"When Lean checks the file" is what a programmer calls compile time; "run time" is when a compiled program runs on real data.

How does Lean decide whether two lengths are the same? It computes both, as `rfl` does: two types are the same when their terms compute to the same term, *definitionally equal* in the words of {{lesson 07-01}}. That is why `fiveSeven` is accepted: `0 + 1 + 1` and `2` compute to the same number.

### Functions whose types say the length

`toList` forgets the length. Its type takes a vector of any length to a list:

```lean
/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList
```

The patterns say `nil` and `cons`, not `Vec.nil` and `Vec.cons`, because inside a definition named `Vec.toList` Lean looks a name up in the namespace `Vec` first. Outside such a definition, in a theorem or in another namespace, write the full names `Vec.nil` and `Vec.cons a xs`. Lean also accepts a third spelling, `.cons a xs`, with a leading dot, when it already knows the type; the course does not use that form, and its checks refuse it in your lines.

The other direction is where the type pays. The list `toList` returns has exactly the length the type promised, and the proof is a short induction (`VecFamily.lean`):

```lean
/-- The list a vector forgets to has exactly the length the type promised. -/
theorem toList_length {α : Type} {n : Nat} (xs : Vec α n) : xs.toList.length = n := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [Vec.toList, ih]
```

For a list, each function that keeps the length needs a theorem to say so. For a vector, the type says it. Here is `Vec.map` (`examples/PointCoords.lean`), which applies `f` to every value:

```lean
/-- Apply `f` to every coordinate. -/
def Vec.map {α β : Type} (f : α → β) {n : Nat} : Vec α n → Vec β n
  | nil => nil
  | cons a xs => cons (f a) (xs.map f)
```

Its type, `Vec α n → Vec β n`, says that it keeps the length, and Lean checked that when it accepted the definition. {{lesson 40-05}} weighs what that saves against what it costs.

:::fold Write something before opening: in the lab's `cons` case, why does `show` come before `rw [ih]`?
`rw` does not compute ({{lesson 07-02}}). The goal of the `cons` case still reads `((Vec.cons a xs).append ys).toList`, and the left side of `ih`, `(xs.append ys).toList`, does not occur in that text; it appears only after one step of `append` and one of `toList`. Without the `show` line, `rw [ih]` reports that it did not find the pattern (`demos/RewriteBeforeShow.lean`). `show` states the computed form of the goal, and Lean accepts it because both forms compute to the same term; then the pattern is there to rewrite.
:::

### Why `append` says `m + n`

Back to commit a.

:::read-the-error 40-dependent-types/demos/AppendWrongOrder
- Lean underlines the result of the `nil` case, on line {{fact 40-dependent-types/demos/AppendWrongOrder first_error_line}}, then that of the `cons` case on the next line: the header is accepted, and each case's value fails against it.
- "has type `Vec α m` but is expected to have type `Vec α (0 + m)`": in the `nil` case the first vector has length 0, so the promised type becomes `Vec α (0 + m)`, while `ys` has length `m`.
- "has type `Vec α (n✝ + m + 1)` but is expected to have type `Vec α (n✝ + 1 + m)`": in the `cons` case the promise becomes `n✝ + 1 + m`, while `cons a (xs.append ys)` has the recursive call's length plus one.
- The real cause is the order of the sum, not the code of either case. Addition takes its *second* number apart (07-01), and the second number here is `m`, which nothing in either case knows. So `0 + m` and `n✝ + 1 + m` cannot compute. The fix is in the header: write the length `m + n`.
:::

Why does the swap work? Now the first vector's length is the *second* number of the sum, the one addition takes apart, and each case of `append` tells it which constructor that number was built from:

:::lean src=chapters/40-dependent-types/demos/WhichSideComputes.lean
With the length written `m + n`, the case `nil` needs `m + 0` to compute to `m`, and the case `cons` needs `m + (n + 1)` to compute to `(m + n) + 1`. Both hold by `rfl`. Written `n + m`, the two cases need `0 + m = m` and `n + 1 + m = n + m + 1`: `rfl` refuses both, and `omega` proves both.
:::

:::figure I4001 caption="What you're looking at: addition takes its second number apart, append takes its first vector apart, and a table of the length each case needs, written n + m (stuck) and m + n (computes)." misread="`n + m` and `m + n` are different lengths"

The definition Lean accepts, from `examples/AppendLengths.lean`:

```lean
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)
```

The rule to keep: *write the index so that it computes along the recursion you write.* `append` recurses on its first vector, addition on its second number, so the first vector's length goes second. `m + n` and `n + m` are equal numbers; only one of them computes in step with this definition.

:::fold Write something before opening: the right length comes at a price. What is the type of `xs.append Vec.nil`, for `xs : Vec α n`?
`Vec α (0 + n)`: the empty vector has length 0, and it is the *second* argument, so its length comes first in the sum. As a term, that is not the type `Vec α n` of `xs`, and `0 + n` does not compute to `n`. What Lean does with the statement `xs.append Vec.nil = xs` is the opening question of {{lesson 40-04}}.
:::

:::deeper Why does the type checker not call `omega`?
Comparing two types by computing has properties a proof search lacks. It needs no proof to be written down, because the computation is the evidence, and anyone can repeat it, the kernel included. It follows the definitions and nothing else, so it does not change when a library adds a lemma or a tactic. `omega` decides linear arithmetic over `Nat` and `Int`, and it could prove both stuck equations; but if the type checker called it, "the same type" would depend on which tactics exist, and the reason two types agree would be recorded nowhere. When you need `0 + m` to count as `m`, you write the proof yourself, and Lean makes you say where it is used: that is `cast` and `▸`, in {{lesson 40-04}}. On paper the two lengths are equal and nobody writes the step; in Lean the step is explicit, and a design that avoids needing it is usually the better design.
:::

### Same shape, two worlds

Both examples join two vectors and read the length from the type.

:::two-handed code name="the sensor batch"
A batch of readings from a sensor is a `Vec Nat n`: exactly `n` readings, and the type says how many. The morning batch has three, the noon batch two (`examples/AppendLengths.lean`):

```lean
/-- info: morning.append noon : Vec Nat (2 + 3) -/
#guard_msgs in
#check morning.append noon

/-- The day so far, as one batch of five readings. -/
def daySoFar : Vec Nat 5 := morning.append noon
```

The type prints `2 + 3`: the noon batch's length, then the morning batch's, in the order `m + n`. Lean accepts `daySoFar` as a batch of 5 because `2 + 3` computes to `5`. Its readings, in order, are {{fact 40-dependent-types/examples/AppendLengths#day eval}}. Code that receives `daySoFar` knows from its type that it holds 5 readings, with no count and no theorem.
:::

:::two-handed math name="points in n dimensions"
A point with `n` natural-number coordinates, a point of ℕ to the power n, is a `Vec Nat n` (`examples/PointCoords.lean`). Scaling a point keeps its dimension, and joining the coordinates of a point of the plane and a point of space gives a point with five coordinates:

```lean
/-- info: Vec.map (fun x => 2 * x) p : Vec Nat 2 -/
#guard_msgs in
#check p.map (fun x => 2 * x)

/-- info: p.append q : Vec Nat (3 + 2) -/
#guard_msgs in
#check p.append q
```

With `p` the point (3, 1) and `q` the point (4, 1, 5), the scaled point is {{fact 40-dependent-types/examples/PointCoords#scaled eval}} and the joined one is {{fact 40-dependent-types/examples/PointCoords#joined eval}}. The type of `map` is the statement "scaling keeps the dimension", checked when the definition was accepted. The sum of the coordinates is your Core exercise.
:::

:::from-code
`Vec α n` resembles Go's array type `[5]int`, whose length is part of the type, or a TypeScript tuple type such as `[number, number, number]`; Rust's `[T; N]` and C++'s `std::array<T, N>` are the same idea. The analogy breaks in two places. There, the size must be a constant known when the program is compiled; in Lean `n` can be any term, a variable, a sum, or a number the program receives while it runs, as in a function of type `(n : Nat) → Vec Nat n`, read "for each n, a vector of n numbers". And Lean compares two sizes by computing with their definitions, so `2 + 3` matches `5`, while `0 + m` does not match `m` for an unknown `m`.
:::

:::from-math
`Vec α` is the ℕ-indexed family of sets (α⁰, α¹, α², …), with `Vec α n` its member αⁿ: α⁰ has one element, the empty tuple, and an element of the next member is a value followed by an element of the one before. `append` is a map αⁿ × αᵐ → αᵐ⁺ⁿ (a bijection, though nothing here proves it). Paper identifies αⁿ⁺ᵐ with αᵐ⁺ⁿ without comment; Lean keeps them as two types until a proof connects them, and this lesson shows why the order you choose matters. Mathlib's usual representation of αⁿ is different, functions `Fin n → α`; it also has `List.Vector`, a subtype of lists. {{lesson 40-05}} compares the designs.
:::

:::paper
Claim: for vectors `xs` and `ys`, the list of `xs` joined to `ys` is the list of `xs` followed by the list of `ys`. By induction on `xs`. If `xs` is empty, joining gives `ys`, and the empty list followed by the list of `ys` is that list. If `xs` is `a` in front of a tail `t`, joining gives `a` in front of `t` joined to `ys`, whose list is `a` in front of the list of `t` joined to `ys`; by the induction hypothesis for `t`, that is `a` in front of the list of `t` followed by the list of `ys`, which is the list of `xs` followed by the list of `ys`.
:::

:::not-proved
`toList_append` says what the joined vector *contains*: its list is the two lists joined. It says nothing about how long the join takes or how vectors are stored. The length was never proved here: the type of `append` states it, and Lean checked each case against it when it accepted the definition. Axioms of the worked file: {{fact 40-dependent-types/examples/AppendLengths axioms}}.
:::

## IN YOUR EDITOR

Open `chapters/40-dependent-types/examples/AppendLengths.lean` and put the cursor at the end of the `show` line, line {{fact 40-dependent-types/examples/AppendLengths#t3 line}}. The Infoview shows:

:::state 40-dependent-types/examples/AppendLengths@t3 after

The tail `xs` has length `n✝`, a length nobody named, and `ih` is the claim for that tail. Now change the length in the header of `Vec.append` to `n + m` and read the errors in the editor; then change it back. Check this lesson's exercises from the repository root:

```sh
./prove check 40-01
```

To check the worked file on its own, run `./prove check chapters/40-dependent-types/examples/AppendLengths.lean`. You should see:

:::expected 40-dependent-types/examples/AppendLengths

## PRACTICE

**Warm-up** (`40-01-ex1`): three blank proofs about `Vec.map`: map and `toList` in either order, two maps in a row, and the map that changes nothing.

**Core, code lens** (`40-01-ex2`): a new reading arrives at the end of a batch. Write `Vec.snoc`, whose type says the batch grows by one, prove what it does on two real batches, then write the statement "it adds the reading at the end" yourself and prove it for every batch.

**Core, math lens** (`40-01-ex2m`): write `Vec.sum`, the sum of the entries, and prove it on one vector and on a vector with all entries equal; write the statement "it adds up over a join" yourself and prove it. Watch which side of each product computes.

**Read the proof state** (`40-01-st`, off the clock): a teammate started a proof with `induction xs` and gave the cases no names. Read the length of the tail in the `cons` case, then finish the proof.

:::exercises

## EXPLAIN IT

Open `chapters/40-dependent-types/NOTES.md` (run `./prove notes 40` first if it does not exist yet) and answer the three prompts under 40-01, about your Core exercise (`40-01-ex2` or `40-01-ex2m`).

Compare your answers with "40-01 check your explanation" in `chapters/40-dependent-types/HINTS.md`.

## CARDS

```card
id: 40-01-a
q: Why does `append` say `m + n` when its recursion takes the first vector apart?
a: Lean compares the length each case builds with the declared length by computing. Addition takes its second number apart, so the first vector's length, the one the cases know as `0` or `n + 1`, must be the second number: `m + 0` computes to `m`, and `m + (n + 1)` to `(m + n) + 1`. Written `n + m`, both cases are refused (`0 + m`, `n + 1 + m` are stuck).
```

```card
id: 40-01-b
q: What is the difference between a parameter and an index of an inductive family?
a: A parameter is the same in every constructor's result type and is written before the colon (the `α` of `Vec α n`); an index is chosen by each constructor and is written after the colon (`nil` says the length is 0, `cons` says it is one more than the tail's). `#print` counts the parameters only.
```
