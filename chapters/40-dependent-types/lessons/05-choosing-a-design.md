---
id: 40-05
title: Choosing a design
minutes: 44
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
lab_model: 40-dependent-types/examples/WhereTheCostLands#length_reverseL
figures: [I76b, I4005]
recall: [40-04-a, 40-02-b, 40-01-b]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, one each from {{lesson 40-04}} (two vectors whose lengths are computed differently), {{lesson 40-02}} (what to match on so that a slot's bound survives) and {{lesson 40-01}} (parameters and indices). This lesson uses all three to answer one question: when should a fact, such as "this batch holds exactly `n` readings", live inside a type, and when beside it?

## COMMIT

{{lesson 40-04}} ended with a statement Lean would not even read: `xs.append Vec.nil = xs`, whose two sides have the types `Vec α (0 + n)` and `Vec α n`. A natural repair is to take the length out of the constructors. Store a plain list, and next to it a proof of its length (`demos/SubtypeKeepsIndex.lean`):

```lean
/-- A batch of exactly `n` values: a list, and a proof that its length is `n`. -/
abbrev VecS (α : Type) (n : Nat) : Type := {xs : List α // xs.length = n}

/-- The empty batch. -/
def VecS.nil {α : Type} : VecS α 0 := ⟨[], rfl⟩

/-- The values of `xs`, then the values of `ys`; the new length proof is built from the old two. -/
def VecS.append {α : Type} {n m : Nat} (xs : VecS α n) (ys : VecS α m) : VecS α (n + m) :=
  ⟨xs.val ++ ys.val, by simp [xs.property, ys.property]⟩
```

`VecS α n` is a subtype, read "the lists xs of alphas such that xs.length = n" ({{lesson 40-00}} or {{lesson 21-02}}). `abbrev` is `def` for a name that Lean may unfold whenever it compares types. `VecS.append` adds the lengths in the order `n + m`.

```commit
id: a
kind: choice
prompt: With `VecS` and `VecS.append` as above and `xs : VecS α n`, is `VecS.nil.append xs = xs` a statement Lean accepts?
choice: x | Yes: underneath, both sides are lists, and the length is only a proof stored beside them. | misc=subtype-erases-index
choice: y | No: the left side has the type `VecS α (0 + n)` and the right side `VecS α n`. | correct
choice: z | Yes, and `rfl` proves it, since `0 + n` and `n` are equal. | misc=zero-add-computes
feedback: x | The values are lists, but the type `VecS α n` still mentions `n`, and `=` asks for one type on both sides. `VecS.append` returns `VecS α (n + m)`; with the empty batch first that is `VecS α (0 + n)`, a different type until a proof connects the two lengths.
feedback: z | `0 + n = n` is true, and {{lesson 07-01}} showed that `rfl` still refuses it: addition computes on its second number, and here that number is the unknown `n`. Lean compares types by computing, so it never gets as far as a proof.
```

Back in the vector design of {{lesson 40-01}}, put a value at the end of a vector, and reverse a vector with it (`demos/ReverseWellTyped.lean`):

```lean
/-- Put `b` at the end: one value more. -/
def Vec.snoc {α : Type} {n : Nat} : Vec α n → α → Vec α (n + 1)
  | nil, b => cons b nil
  | cons a xs, b => cons a (xs.snoc b)

/-- The values in the opposite order: reverse the rest, then put the first value at the end. -/
def Vec.reverse {α : Type} {n : Nat} : Vec α n → Vec α n
  | nil => nil
  | cons a xs => xs.reverse.snoc a
```

```commit
id: b
kind: choice
prompt: With `xs : Vec α n`, is `xs.reverse.reverse = xs` a statement Lean accepts?
choice: x | No: like `append` with the empty vector, it needs a cast before the two sides can be compared. | misc=reverse-needs-cast
choice: z | No: `snoc`'s length `n + 1` is stuck the way `0 + n` is, so `reverse` cannot even be defined. | misc=snoc-length-stuck
choice: y | Yes: both sides have the type `Vec α n`. | correct
feedback: x | A cast is needed when the two lengths are different terms, such as `0 + n` and `n`. Read the type of `reverse`: it returns `Vec α n` for an input of type `Vec α n`, so reversing twice returns `Vec α n` again.
feedback: z | `n + 1` is not stuck: addition takes its second number apart, and here that number is `1`, a constructor form. In the `cons` case `reverse` needs `n✝ + 1`, and `snoc` returns exactly that; the demo defines `reverse` with no error.
```

## LAB

Settle both commits with Lean. From the repository root, run

```sh
./prove check chapters/40-dependent-types/demos/SubtypeKeepsIndex.lean
```

and read which side of the `=` the message is about. For commit b, open `chapters/40-dependent-types/demos/ReverseWellTyped.lean` and put the cursor on its last `#check`.

:::reveal a
No. Lean refuses the statement itself, before any proof starts:

{{output 40-dependent-types/demos/SubtypeKeepsIndex}}

It reads the left side first, `VecS.nil.append xs`, of type `VecS α (0 + n)`, and then asks the right side `xs` for that type; `xs` has `VecS α n`. Storing the length as a proof did not take it out of the type: `VecS α n` still mentions `n`. The same demo proves the mirror image, `xs.append VecS.nil = xs`, where the length is `n + 0`, which computes to `n`. REASON reads the message line by line.
:::

:::reveal b
Yes. `#check` prints the statement's type, `Prop`, so Lean accepts it as a proposition:

```lean
/-- info: ∀ (n : Nat) (xs : Vec Nat n), xs.reverse.reverse = xs : Prop -/
#guard_msgs in
#check ∀ (n : Nat) (xs : Vec Nat n), xs.reverse.reverse = xs
```

`snoc` says its result is one longer, `n + 1`, and its recursion produces exactly that length in each case. So `reverse` can promise `Vec α n` with no proof, and the two sides of the equation have one type. This lesson's Stretch proves the statement.
:::

The two commits were about statements. What about proofs? `examples/WhereTheCostLands.lean` puts the two designs side by side: the vector `Vec α n`, and a plain `List α`, with no length anywhere. Each side proves the facts its design owes.

:::lab proof-theater model=40-dependent-types/examples/WhereTheCostLands#length_reverseL caption="What you're looking at: the facts each design owes, proved one tactic at a time: the plain list proves its lengths, the vector proves the empty batch on the right through lists. Lean's own goals at every step."
The lab opens on `length_reverseL`; the menu holds the other proofs.

- `length_reverseL` says reversing a list keeps its length. The vector design never states it. Where does `Vec.reverse` say it instead?
- `append_nil_toList` compares lists, not vectors. Why can the vector design not state `xs.append Vec.nil = xs`, when the list design states `xs ++ [] = xs` in `appendL_nil`?
- Count the theorems on each side. Which design pays for which fact?
:::

## REASON

### Four places to keep a length

"A sequence of exactly `n` values" is one idea with four common homes in Lean. Each puts `n` in a different place.

1. **An indexed family**, `Vec α n` ({{lesson 40-01}}). The constructors compute the length: `nil` has length 0, and `cons` adds one.
2. **A subtype**, `VecS α n`: a list, with a proof of its length stored next to it.
3. **A function out of `Fin n`**, `Fin n → α`: one value for each number below `n`.
4. **A plain type with theorems beside it**: a `List α`, whose type says nothing about its length, and one theorem per operation that says what happens to the length.

Lean's own library has a vector type of the second shape, over arrays instead of lists (`demos/CoreVector.lean`):

```lean
/--
info: structure Vector.{u} (α : Type u) (n : Nat) : Type u
number of parameters: 2
fields:
  Vector.toArray : Array α
  Vector.size_toArray : self.toArray.size = n
constructor:
  Vector.mk.{u} {α : Type u} {n : Nat} (toArray : Array α) (size_toArray : toArray.size = n) : Vector α n
-/
#guard_msgs in
#print Vector
```

Mathlib, the mathematics library of the mathematics branch, uses the third shape for tuples and for matrices, `Matrix m n α` being `m → n → α`; its `List.Vector α n` is the second shape over lists (`math/chapters/40-dependent-types/demos/MathlibTuples.lean` pins both).

:::figure I4005 caption="What you're looking at: one batch of three values kept four ways, with the length computed by constructors, stored as a proof, taken as the size of a domain, or proved beside a plain list." misread="the four designs hold different data"

The first three are **intrinsic**: the length is part of the type. The fourth is **extrinsic**: the length is a fact proved afterwards. This chapter has shown what the vector, the subtype and the plain list cost; the function design returns in this lesson's from-math fold.

### What each design cost in this chapter

**Inside the type, the length pays at every use.** `head` needs no case for the empty vector and `get` cannot be called out of range ({{lesson 40-02}}); a vector of the wrong length is refused when Lean checks the file ({{lesson 40-01}}). No caller passes a hypothesis.

**Inside the type, some statements stop being statements.** When two lengths are computed in different ways, such as `0 + n` and `n`, the types differ until a proof connects them: the `cast` and `HEq` of {{lesson 40-04}}. Commit a showed that a subtype does not escape this:

:::read-the-error 40-dependent-types/demos/SubtypeKeepsIndex
- Lean underlines the `xs` on the right of `=` in `nil_append`, line {{fact 40-dependent-types/demos/SubtypeKeepsIndex first_error_line}}: the statement fails before its `sorry`.
- `VecS α n` is the type `xs` has; `VecS α (0 + n)` is the one the left side, elaborated first, fixed for `=`.
- The cause is the type of `VecS.append`: with the empty batch first, the length `n + m` is `0 + n`, which does not compute ({{lesson 07-01}}). The proof stored in the subtype does not change the type.
- The fix depends on what you meant: compare the lists underneath (`(VecS.nil.append xs).val = xs.val`), put the empty batch on the right, as `append_nil` in the demo does, or keep the length out of the type.
:::

:::lean src=chapters/40-dependent-types/demos/SubtypeKeepsIndex.lean
The proof inside a value of a subtype is part of the value, not of its type, so it never takes part when Lean compares two types.
:::

The function design meets the same wall in another form: joining `Fin m → α` and `Fin n → α` gives a function out of `Fin (m + n)` (see the from-math fold).

**Beside the type, statements never break, and uses pay.** With plain lists, `[] ++ xs = xs` and `xs ++ [] = xs` are both well typed. The price moves to the callers: every theorem about the length needs a hypothesis at each use, and nothing stops a junk input. `plainResidue d n`, defined as `n % d` in `demos/ResidueInType.lean` ({{lesson 40-00}}, if you took it), divides by zero without complaint:

```lean
/-- info: 17 -/
#guard_msgs in
#eval plainResidue 0 17
```

**Each design pays somewhere.** The lab showed both bills. The list design proves a length theorem for every operation (`length_reverseL`, `length_append_one`); the vector design gets those from its types. The vector design cannot state "the empty batch on the right changes nothing" as an equation of vectors and goes through lists (`append_nil_toList`); the list design states it in one line.

:::fold Write something before opening: when a statement equates two numbers, such as the total of a batch with one more reading, which design costs more?
Neither. `examples/SumWithOneMore.lean` proves "one more reading at the end adds it to the total" in both designs, `sum_snoc` and `sumL_append_one`, with the same tactics line for line. The vector context lists two more numbers, `n` and `n✝` (the length of the tail), and nothing reads them: a length never has to match anything when the statement is about numbers. IN YOUR EDITOR below compares the two contexts.
:::

### When the length computes, and when it does not

Why was `xs.reverse.reverse = xs` a statement, while `xs.append Vec.nil = xs` was not? `snoc` promises `n + 1`, and each case of its recursion builds exactly that length, so `reverse` keeps `Vec α n` with no proof anywhere: the index **computes along the recursion**. `append`'s `m + n` does so only when the empty vector is on the left.

:::two-handed code name="reversing a batch"
A display shows the newest reading first, so a batch is reversed before it is drawn. Built from `snoc`, as in commit b, `reverse` has the type `Vec α n → Vec α n` with no proof, and "reversing twice gives back the batch" is a plain equation. Build it from `append` instead, with `cons a nil` on the right, and Lean refuses the definition: the `cons` case builds length `0 + 1 + n✝` where the type promises `n✝ + 1` (`demos/ReverseByAppend.lean`). Repairing that takes a cast, which every theorem about that `reverse` inherits.
:::

:::two-handed math name="residues inside or beside"
The remainder of `n` on division by `d` is below `d` when `d` is positive. `demos/ResidueInType.lean` keeps the fact in two places, as {{lesson 40-00}} did if you took it:

```lean
/-- Inside the type: the remainder comes back as a value of `Fin d.val`, a number with its bound. -/
def residue (d : {d : Nat // 0 < d}) (n : Nat) : Fin d.1 :=
  ⟨n % d.1, Nat.mod_lt n d.2⟩
```

```lean
/-- The bound of `plainResidue`, proved once, beside it. -/
theorem plainResidue_lt (d n : Nat) (hd : 0 < d) : plainResidue d n < d :=
  Nat.mod_lt n hd
```

Inside, every residue carries its bound, proved once with {{name Nat.mod_lt}}, and residues for different divisors live in different types. Beside, every use passes `hd`, and `plainResidue 0 17` is a legal junk value.
:::

Some operations have no such recursion. Keep the readings of a batch that pass a test: how many remain depends on the readings, not on `n`. An attempt that promises the input's length fails when the first reading is dropped (`demos/FilterNoLength.lean`):

{{output 40-dependent-types/demos/FilterNoLength}}

No length written in terms of `n` alone is right. A filtered batch must return its length together with the vector (the deeper fold below shows one), or give up the index and return a list. Rotation is milder. Rotating left by `k` as "the readings from position `k` on, then the first `k`" gives pieces of lengths `n - k` and `min k n`, whose sum is `n` only by a theorem, so a vector version needs that theorem and a cast in its definition. Rotating one place at a time with `snoc` computes the length instead (`demos/RotateWithSnoc.lean`), and walks the whole batch once per place. The Core exercise weighs exactly this.

### Choosing

These are rules of thumb, not theorems:

- **Put the fact in the type** when many call sites need it, its index computes along the recursion you write, and you rarely compare values whose indices are computed differently.
- **Keep it beside the type** when the lengths do not follow the recursion you write (`filter`, rotation by slicing, `reverse` through `append`), or your theorems often equate values of computed lengths.
- **Use both**: a plain core with theorems beside it, and a checked type at the boundary where data enters, so a bad input is refused once.

:::figure I76b caption="What you're looking at: a remainder's bound inside the type, proved once by residue's definition, or beside it, a theorem whose hypothesis every caller owes." misread="one style is always better"

The same choice returns at the scale of a whole language: a syntax tree whose type records the type of the value each expression computes. Gate 40 asks you to make it.

:::from-code
Alexis King's ["Parse, don't validate"](https://lexi-lambda.github.io/blog/2019/11/05/parse-don-t-validate/) (2019) names the habit: turn raw input into a type that cannot hold a bad value, once, at the boundary, so the core never checks again. The deeper fold below does it for a batch. `Vec` takes the habit further, since the type keeps the length through every operation. It stops paying where your operations do arithmetic the type cannot follow: every such function then carries a proof, and every equation about it needs a cast. One compromise is the last rule above: parse at the edge into a refined type, and keep the core on plain lists with theorems beside it.
:::

:::deeper Parsing at the boundary, and a filter that returns its length
`demos/ParseAtTheBoundary.lean` turns data that arrives as a list into a batch. `Vec.ofList : (xs : List α) → Vec α xs.length` makes any list a vector of its own length, and `parseBatch n : List α → Option (Vec α n)` checks the length once and returns `none` for a batch of the wrong size:

```lean
/-- info: none -/
#guard_msgs in
#eval (parseBatch 3 [5, 7]).map Vec.toList
```

`demos/FilterWithLength.lean` gives `filter` the honest result type: a length `k` together with a vector of that length, written `(k : Nat) × Vec α k`:

```lean
/-- info: @Vec.filter : {α : Type} → (α → Bool) → {n : Nat} → Vec α n → (k : Nat) × Vec α k -/
#guard_msgs in
#check @Vec.filter
```

Both use constructs this course does not teach (`if h :` on the mathematics path, the pair type `(k : Nat) × …`), so read them; do not write them yet.
:::

:::from-math
`filter`'s honest result is an element of the disjoint union ∐ₖ αᵏ, a length `k` with a point of αᵏ, which Lean writes `(k : Nat) × Vec α k` (the deeper fold above). Mathlib takes the third design: an `n`-tuple is a function `Fin n → α` ([Mathlib documentation, tuples](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Data/Fin/Tuple/Basic.html)). Scaling a coefficient vector by `c` is then `fun i => c * a i`, with no recursion and no length theorem, and sums are finite sums over `Fin n`. Index arithmetic does not vanish: `Fin.append` joins tuples into a function out of `Fin (m + n)`, and Mathlib states the empty tuple on the left as an equation with `v ∘ Fin.cast …`, a renaming of the domain where a vector would need a cast of the whole value. Try it over ℝ in the playground, where the file states the scaling fact as `sum_scale` ({{live 40-dependent-types/live/TuplesAsFunctions#sum_scale}}), or in the graded Stretch `40-05-ex4m`, which sums a tuple with one more coordinate, `Fin.snoc`, with no cast.
:::

:::paper
Claim: reversing a vector twice gives it back. Lemma first: the reverse of `xs` with `a` put at the end is `a` in front of the reverse of `xs`, by induction on `xs` (for `b` in front of `ys`, unfold one step on each side and use the hypothesis for `ys`). Now the claim, by induction on `xs`. The empty vector is its own reverse. For `b` in front of `ys`, the reverse is the reverse of `ys` with `b` at the end; by the lemma, reversing that gives `b` in front of the reverse of the reverse of `ys`, which is `b` in front of `ys` by the induction hypothesis.
:::

:::not-proved
This lesson's advice is judgement, not a theorem: nothing here proves that one design is better, or measures time or memory. `snoc` walks the whole vector, so `reverse` built from it does work that grows with the square of the length, and no statement here says so. Axioms of the lab's file, `examples/WhereTheCostLands.lean`: {{fact 40-dependent-types/examples/WhereTheCostLands axioms}}; of `examples/SumWithOneMore.lean`, which holds `sum_snoc` and `sumL_append_one`: {{fact 40-dependent-types/examples/SumWithOneMore axioms}}.
:::

## IN YOUR EDITOR

Open `chapters/40-dependent-types/examples/SumWithOneMore.lean` and put the cursor at the end of the `show` line in the `cons` case of `sum_snoc`, line {{fact 40-dependent-types/examples/SumWithOneMore#v4 line}}. The Infoview shows:

:::state 40-dependent-types/examples/SumWithOneMore@v4 after

Now move to the matching line of `sumL_append_one`, line {{fact 40-dependent-types/examples/SumWithOneMore#l4 line}}, and compare the two contexts line by line. Then check this lesson's exercises from the repository root:

```sh
./prove check 40-05
```

To check the worked file on its own, run `./prove check chapters/40-dependent-types/examples/SumWithOneMore.lean`. You should see:

:::expected 40-dependent-types/examples/SumWithOneMore

## PRACTICE

**Warm-up** (`40-05-ex1`): one fact, "the empty batch on the right changes nothing", proved in three designs: the subtype, the vector (through its list) and the plain list.

**Core, code lens** (`40-05-ex2`): write the rotation of a batch of readings on plain lists and prove the facts that pin it down; write the length statement that design owes yourself, prove it, and say which design you would ship.

**Core, math lens** (`40-05-ex2m`): multiply every coefficient of a polynomial by `c`, as a vector and as a list, and prove that the value at 1 is multiplied by `c` in both designs, writing the list design's statement yourself; then truncate a polynomial, whose length is not structural, and say which design you would ship.

**Read the proof state** (`40-05-st`, off the clock): the first reading of two joined batches, in the vector design and with a plain list. Count what `cases` leaves in each, then finish both proofs.

**Stretch** (`40-05-ex3`, off the clock, the chapter's Stretch): reversing twice gives back the vector.

**Stretch, math lens, Mathlib** (`40-05-ex4m`, off the clock): Mathlib's third design, tuples `Fin n → ℕ`, with finite sums and `Fin.snoc`. It lives in the math package, `math/chapters/40-dependent-types/exercises/05-ex4m-sums-over-tuples/`, and `./prove check 40-05-ex4m` grades it.

:::exercises

## EXPLAIN IT

Open `chapters/40-dependent-types/NOTES.md` (run `./prove notes 40` first if it does not exist yet) and answer the three prompts under 40-05, about your Core exercise (`40-05-ex2` or `40-05-ex2m`). In the optional fourth prompt, say which design you would ship for that operation, and why.

Compare your answers with "40-05 check your explanation" in `chapters/40-dependent-types/HINTS.md`.

## CARDS

```card
id: 40-05-a
q: When does an invariant belong in the type, and when beside it?
a: In the type when many call sites need it, when its index computes along the recursion you write, and when you rarely compare values whose indices are computed differently. Beside the type when the index arithmetic is not structural (filter, rotation by slicing, reverse through append) or when your statements often equate values of computed lengths. A rule of thumb, not a theorem.
```

```card
id: 40-05-b
q: Why does `{xs : List α // xs.length = n}` not escape the trouble with `0 + n`?
a: The length is still in the type: `VecS α n` mentions `n`. An append that adds `n + m` gives `VecS α (0 + n)` with the empty batch first, and `=` needs one type on both sides, so `VecS.nil.append xs = xs` is not a statement (`demos/SubtypeKeepsIndex.lean`). Only a design with no length in the type avoids it.
```
