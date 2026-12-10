---
id: 40-04
title: "`cast` and equality of types"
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
lab_model: 40-dependent-types/examples/AppendNilThreeWays#append_nil_cast
figures: [I115]
recall: [40-03-a, 40-01-a, 07-01-b]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what a motive is, and why `rw` refuses when a type mentions the term it rewrites ({{lesson 40-03}}); why `append` has the length `m + n` and not `n + m` ({{lesson 40-01}}); and what `rfl`'s refusal of `0 + n = n` does and does not say ({{lesson 07-01}}). All three meet today in one equation about appending the empty vector.

## COMMIT

Here is `append` from {{lesson 40-01}}, with the length written so that it computes along the recursion on the first vector, and the theorem that comes free with that choice:

```lean
/-- The values of `xs`, then the values of `ys`; the length computes along the recursion. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- The empty vector on the left changes nothing. -/
theorem nil_append {α : Type} {m : Nat} (ys : Vec α m) : Vec.nil.append ys = ys := rfl
```

Now the mirror image, with the empty vector on the right:

```lean
theorem append_nil {α : Type} {n : Nat} (xs : Vec α n) : xs.append Vec.nil = xs := by
  sorry
```

```commit
id: a
kind: choice
prompt: `nil_append` holds by `rfl`. Lean now reads `append_nil`, whose proof is still `sorry`. What does it say?
choice: x | It accepts the statement, with a `sorry` warning; an induction on `xs`, as for lists, will prove it. | misc=eq-across-index
choice: z | It accepts the statement, with a `sorry` warning; `rfl` will prove it, as it proved `nil_append`. | misc=zero-add-computes
choice: y | It refuses the statement itself: the two sides of `=` have different types. | correct
feedback: x | For lists that is the right plan. Here the plan never starts: before any proof, Lean must check that `xs.append Vec.nil = xs` is a proposition at all, and the type of each side decides that. Work out the length of `xs.append Vec.nil` from the type of `append`.
feedback: z | `nil_append` works because its left side has the length `m + 0`, which computes to `m`. Work out the length on the left of `append_nil` the same way: the empty vector now sits in the place of `ys`, so its length 0 lands on the left of the sum, which is the side that does not compute ({{lesson 07-01}}).
```

The next question looks ahead. `cast h v` moves a value `v` along a proof `h` that two types are equal; REASON shows it in full. Suppose you stated `append_nil` with a cast, and a later lemma meets this goal:

```lean
    (cast (congrArg (Vec Nat) (Nat.zero_add n)) (xs.append Vec.nil)).toList = xs.toList := by
```

```commit
id: b
kind: choice
prompt: The goal is `(cast (congrArg (Vec Nat) (Nat.zero_add n)) (xs.append Vec.nil)).toList = xs.toList`. What does `rw [Nat.zero_add]` do here?
choice: x | It turns `0 + n` into `n`; the cast is then along `Vec Nat n = Vec Nat n`, and it computes away. | misc=rw-unwraps-cast
choice: y | It fails with a motive error: `0 + n` also sits in the type of the proof inside the cast. | correct
choice: z | It fails with "did not find an occurrence": the goal prints the cast's proof as `⋯`, so `rw` sees no `0 + n`. | misc=rw-misses-cast-index
feedback: x | Think back to {{lesson 40-03}}. `rw` cuts out every `0 + n`, and one sits inside the cast, in the type of the proof `Nat.zero_add n`. With it cut out, that proof no longer has the type the cast needs, so the goal with holes is not well typed.
feedback: z | `rw` works on the term, not on the display ({{lesson 40-03}}), so it does find the `0 + n` inside the cast's type equation. Finding it is the trouble: with it cut out, the goal with holes is not well typed.
```

## LAB

:::lab proof-theater model=40-dependent-types/examples/AppendNilThreeWays#append_nil_cast caption="What you're looking at: append_nil said three ways that Lean accepts, with cast, with HEq and with lists and sums, each proved one tactic at a time, with Lean's own goals before and after each step."
The lab opens on `append_nil_cast`; the menu holds the other declarations of the file. Before each step, say what will change.

- In `append_nil_cast`, the `cons` case takes two steps. What does the goal look like between them, and what does Lean print in place of the proof inside the cast?
- `cast_cons` and `cons_heq` start with `cases h`, where `h : p = q`. What happens to `q`, and to every type that mentions it?
- `append_nil_toList` never mentions a cast or `HEq`. Why does its statement typecheck?
:::

:::reveal a
Lean refuses the statement, before any proof starts:

{{output 40-dependent-types/demos/AppendNilIllTyped}}

The left side `xs.append Vec.nil` has the type `Vec α (0 + n)`: in the type of `append`, `m` is the length of the second vector, here 0, and the result has length `m + n`. The right side `xs` has the type `Vec α n`. Equality needs one type, and `0 + n` does not compute to `n` while `n` is a variable. So `append_nil`, written this way, is not a false statement or an unproved one. It is not a statement.
:::

:::reveal b
It fails with a motive error: the term `0 + n` sits in the type of the proof `Nat.zero_add n` inside the cast, and the goal with that term cut out is not well typed. `simp` and `rfl` fail on this goal too, `simp` with no progress and `rfl` because the left side does not compute to the right; the output under this reveal runs all three. One route does work: a lemma about any equation `p = q` between two variable lengths, proved by `cases` and then used here. The last section of REASON shows it.
:::

`demos/CastWontLeave.lean` runs `rw [Nat.zero_add]`, `simp` and `rfl` on the goal of commit b. All {{fact 40-dependent-types/demos/CastWontLeave errors}} fail:

:::expected 40-dependent-types/demos/CastWontLeave

## REASON

### Equal, but not the same type

"An induction will prove it" reads `=` as a relation between any two things. In Lean, `a = b` is notation for `Eq a b`, and `Eq` takes the type first:

```lean
/-- info: @Eq : {α : Sort u_1} → α → α → Prop -/
#guard_msgs in
#check @Eq
```

Read it as: for one type `α` (`Sort u_1` means any type at all; {{lesson 05-03}}), two values of that type give a proposition. Both sides of `=` must have the same type after computation, and Lean checks that by computing, as `rfl` does ({{lesson 07-01}}), never by searching for a proof.

The types of the two sides of `append_nil` are equal, and Lean can prove it. {{name Nat.zero_add}} proves `0 + n = n`, and {{name congrArg}} applies the function `Vec α` to both sides ({{lesson 07-02}}):

```lean
/-- info: fun n => congrArg (Vec Nat) (Nat.zero_add n) : ∀ (n : Nat), Vec Nat (0 + n) = Vec Nat n -/
#guard_msgs in
#check fun (n : Nat) => congrArg (Vec Nat) (Nat.zero_add n)
```

So the two types are equal by a proof, but not *definitionally* equal ({{lesson 07-01}}), and the type checker never looks for a proof such as `Nat.zero_add n`. Read Lean's refusal with that in mind:

:::read-the-error 40-dependent-types/demos/AppendNilIllTyped
- Lean underlines the `xs` on the right of `=`, on line {{fact 40-dependent-types/demos/AppendNilIllTyped first_error_line}}: it reads the left side first, so the left side fixes the type that `=` compares in.
- "has type `Vec α n`" is the right side; "is expected to have type `Vec α (0 + n)`" is the type the left side fixed.
- The cause sits in {{lesson 40-01}}: `append` puts the first vector's length second, `m + n`, so that the length computes along the recursion, and the empty vector on the right gives `0 + n`, which does not compute.
- Three fixes leave `append` alone: move the left side into `Vec α n` with `cast`, compare across the two types with `HEq`, or say something whose two sides have one type.
:::

### Way one: carry the value across with `cast`

`cast`, the Lean function, is not the coercion arrow `↑`, which turns a value into a value of another type (a `Nat` into an `Int`):

```lean
/-- info: @cast : {α β : Sort u_1} → α = β → α → β -/
#guard_msgs in
#check @cast
```

Given a proof that `α = β` and a value of `α`, it returns a value of `β`. Lean's definition (ignore the attribute line and `.{u}`: they say how eagerly Lean unfolds `cast`, and that it works at every universe level, {{lesson 41-01}}):

```lean
/--
info: @[implicit_reducible] def cast.{u} : {α β : Sort u} → α = β → α → β :=
fun {α β} h a => h ▸ a
-/
#guard_msgs in
#print cast
```

`h ▸ a` is the "rewrite with" of {{lesson 07-03}}: the value stays, and only the type Lean sees for it changes. When the two types compute to the same type, the cast computes away, whatever the proof (`cast_rfl` in `demos/CastAndHEq.lean` is proved by `rfl`); the library states it for any proof of `α = α`:

```lean
/-- info: @cast_eq : ∀ {α : Sort u_1} (h : α = α) (a : α), cast h a = a -/
#guard_msgs in
#check @cast_eq
```

With `cast`, `append_nil` becomes a statement, because both sides now have the type `Vec α n`:

```lean
theorem append_nil_cast {α : Type} {n : Nat} (xs : Vec α n) :
    cast (congrArg (Vec α) (Nat.zero_add n)) (xs.append Vec.nil) = xs := by
  induction xs with
  | nil => rfl -- @at a1
  | cons a xs ih =>
    refine (cast_cons (Nat.zero_add _) a _).trans ?_ -- @at a2
    rw [ih] -- @at a3
```

In the `nil` case the length is `0 + 0`, which computes to `0`, so `rfl` closes it although the cast's proof is `Nat.zero_add 0`. The `cons` case is the one you stepped in the lab:

:::state 40-dependent-types/examples/AppendNilThreeWays@a2 before

Lean prints the proof inside each cast as `⋯`. `n` is the length from the theorem's header; after `induction xs` nothing refers to it, and the tail's length is `n✝`. The goal has a cast of `cons a (…)` on the left; `ih` is about a cast of the smaller vector. The helper `cast_cons` connects the two:

```lean
theorem cast_cons {α : Type} {p q : Nat} (h : p = q) (a : α) (xs : Vec α p) :
    cast (congrArg (fun k => Vec α (k + 1)) h) (Vec.cons a xs)
      = Vec.cons a (cast (congrArg (Vec α) h) xs) := by
  cases h -- @at c1
  rfl -- @at c2
```

Read it as: moving `cons a xs` along "`p + 1` equals `q + 1`" is the same as moving `xs` along `p = q` and putting `a` in front. Because `p` and `q` are variables, `cases h` can replace `q` by `p` everywhere, and then both casts are along `rfl`. The first step of the `cons` case uses it, with `.trans` ({{name Eq.trans}}, {{lesson 07-02}}) leaving the rest of the chain as the new goal:

:::state 40-dependent-types/examples/AppendNilThreeWays@a2 after

Why does `cast_cons` fit the goal, when the goal's cast is along `Nat.zero_add (n✝ + 1)` and the lemma's along another proof? The two type equations compute to one statement, and any two proofs of one statement are equal (proof irrelevance, {{lesson 40-00}} or {{lesson 21-02}}). The goal is now `cons a` in front of both sides of `ih`, so `rw [ih]` finishes.

### Way two: compare across types with `HEq`

The second way leaves both values where they are and uses a different equality, one that accepts two types:

```lean
/-- info: @HEq : {α : Sort u_1} → α → {β : Sort u_1} → β → Prop -/
#guard_msgs in
#check @HEq
```

```lean
/--
info: inductive HEq.{u} : {α : Sort u} → α → {β : Sort u} → β → Prop
number of parameters: 2
constructors:
HEq.refl : ∀ {α : Sort u} (a : α), a ≍ a
-/
#guard_msgs in
#print HEq
```

Lean prints `HEq a b` as `a ≍ b`, read "a is heterogeneously equal to b"; you write `HEq a b`. The statement accepts any two types, but its one constructor, `refl`, relates a value only to itself. So a proof of `HEq a b` amounts to two facts: the types are equal, and along that equation `a` is `b`. `HEq` moves the question of the types from the statement into the proof. When the types do agree, `eq_of_heq` gives back an ordinary equation:

```lean
/-- info: @eq_of_heq : ∀ {α : Sort u_1} {a a' : α}, a ≍ a' → a = a' -/
#guard_msgs in
#check @eq_of_heq
```

`append_nil` with `HEq` goes by the same induction, with a helper `cons_heq` in place of `cast_cons`:

```lean
theorem cons_heq {α : Type} {p q : Nat} (h : p = q) (a : α) (xs : Vec α p) (ys : Vec α q)
    (hxy : HEq xs ys) : HEq (Vec.cons a xs) (Vec.cons a ys) := by
  cases h -- @at h1
  cases hxy -- @at h2
  rfl -- @at h3
```

:::fold Write something before opening: why does cons_heq need h as well as hxy, and why must cases h come first?
`hxy` relates `xs : Vec α p` to `ys : Vec α q`. To take it apart, Lean must solve "these are the same value of the same type", and the types `Vec α p` and `Vec α q` are only the same once `p` and `q` are. `cases h` makes them the same (it replaces `q` by `p`), and then `cases hxy` replaces `ys` by `xs`. In the other order, `cases hxy` fails with "Dependent elimination failed", the message of {{lesson 40-03}}: it cannot solve the equation between the two vector types (`demos/TypeEquationStuck.lean` pins the message, for `Vec Nat q` and `Vec Nat p`). Without `h` at all, nothing would connect `p` and `q`. Read-the-state item `40-04-st` walks through both states.
:::

### Way three: say it where the types agree

Often you do not need the vectors to be equal. You need something about them that has one type whatever the length: their list of values, their sum, the value at a position. Then state that.

:::two-handed math name="the sum ignores the cast"
The sum of a vector of natural numbers is a natural number, whatever the length, so `xs.append Vec.nil` and `xs` have the same sum. The lemma `sum_heq` turns `HEq` into equal sums, once, by the two `cases` lines of `cons_heq`:

```lean
theorem sum_heq {p q : Nat} (h : p = q) (xs : Vec Nat p) (ys : Vec Nat q) (hxy : HEq xs ys) :
    xs.sum = ys.sum := by
  cases h -- @at s1
  cases hxy -- @at s2
  rfl -- @at s3
```

```lean
theorem sum_append_nil {n : Nat} (xs : Vec Nat n) : (xs.append Vec.nil).sum = xs.sum :=
  sum_heq (Nat.zero_add n) _ _ (append_nil_heq xs)
```

A reader of `sum_append_nil` meets an equation between two numbers: `rw` and `simp` use it like any other.
:::

:::two-handed code name="an empty batch appended"
A dashboard that charts a batch `Vec Nat n` reads its list of values, a `List Nat` whatever the length. Appending an empty batch keeps that list:

```lean
theorem append_nil_toList {α : Type} {n : Nat} (xs : Vec α n) :
    (xs.append Vec.nil).toList = xs.toList := by
  rw [toList_append] -- @at t1
  exact List.append_nil _ -- @at t2
```

`toList_append` turns the list of an append into two lists joined by `++`. No cast, no `HEq`, no induction of its own.
:::

### What a cast costs later

A cast is free to write. The bill comes later, in the proofs that use the statement: commit b showed `rw`, `simp` and `rfl` leaving the cast where it is. Nor can `cases` take the equation `0 + n = n` apart (`demos/TypeEquationStuck.lean`):

```lean
/--
error: Dependent elimination failed: Failed to solve equation
  n = 0 + n
-/
#guard_msgs in
example {n : Nat} (h : 0 + n = n) (xs : Vec Nat (0 + n)) :
    (cast (congrArg (Vec Nat) h) xs).toList = xs.toList := by
  cases h
```

`cases` on an equation replaces one side by the other everywhere, which needs one side to be a variable that does not occur on the other, or both sides built from constructors ({{lesson 40-03}}). In `0 + n = n`, `n` occurs on both sides.

What removes the cast is a **bridge lemma**: prove the fact for two variable lengths `p` and `q`, where `cases` works, then use it at the equation you have (`demos/CastBridge.lean`):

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

After the `rw` line two goals are left:

:::state 40-dependent-types/demos/CastBridge@b1 after

The first is about lists. The second asks for a proof of `0 + n = n`: `rw` matched the cast without reading which proof sat inside it, since any two proofs of one fact are equal, so it asks you for one.

:::fold Write something before opening: `cast h a` is defined as `h ▸ a`. Why is the bridge lemma stated with `cast`, not with `▸`?
When you type `h ▸ xs`, Lean builds a term to fit where you wrote it, and that term differs from the one inside `cast`. So a lemma written with `▸` does not match a goal written with `cast` (`demos/ArrowIsNotCast.lean`):

{{output 40-dependent-types/demos/ArrowIsNotCast}}

The pattern `(?h ▸ ?xs).toList` never appears in the goal, which holds `cast ⋯ (…)`. This lesson writes `cast` everywhere.
:::

:::fold Write something before opening: can the bridge be built inline, without a separate lemma?
Yes, with the `generalize` of {{lesson 40-03}}: `toList_cast_zero_add` in `demos/CastBridge.lean` makes `0 + n` a new variable first, and then `cases h` works.
:::

:::fold Write something before opening: if your path took {{lesson 10-03}}, does `grind` remove the cast?
It can. `grind` sorts terms into classes of equal terms, and it can put a value and the same value moved by a cast into one class (`demos/GrindSeesThroughCast.lean`):

```lean
/-- The goal of commit b: `grind`, told how `toList` and `append` compute. -/
theorem toList_append_nil_cast_grind {n : Nat} (xs : Vec Nat n) :
    (cast (congrArg (Vec Nat) (Nat.zero_add n)) (xs.append Vec.nil)).toList = xs.toList := by
  grind [toList_append, Vec.toList]
```

The items of this lesson turn `grind` off: they practise the bridge lemma, which works on every path and shows where the equation of lengths is used.
:::

So the cost is not that a cast can never be removed. It is that every later proof about a cast value cannot remove it by `rw`, `simp` or `rfl` alone: each needs a bridge lemma over variable lengths, used with `rw` or `simp`, one for each function you apply to the value (its list, its sum, the value at a position).

:::figure I115 caption="What you're looking at: two types equal only by a proof; = cannot reach across, cast carries a value across, HEq compares across. Writing the cast costs nothing; later proofs pay with a bridge lemma." misread="`cast` is free"

The three statements, as the lab proved them:

- `append_nil_cast`: `cast (congrArg (Vec α) (Nat.zero_add n)) (xs.append Vec.nil) = xs`
- `append_nil_heq`: `HEq (xs.append Vec.nil) xs`
- `append_nil_toList`: `(xs.append Vec.nil).toList = xs.toList`

| Way | Theorem | What a later proof must do |
|---|---|---|
| `cast` | `append_nil_cast` | carry the cast, or remove it with a bridge lemma over variable lengths |
| `HEq` | `append_nil_heq` | turn it into something with one type first (`sum_heq`, `eq_of_heq`) |
| one type | `append_nil_toList` | nothing special: rewrite with it |

So prefer the third way, use `HEq` when you must speak about the vectors themselves, and reach for `cast` last. Better still, avoid the problem in the design: the empty vector on the right is the price of {{lesson 40-01}}'s choice of `m + n`, and {{lesson 40-05}} weighs designs that sidestep it.

:::paper
On paper: appending the empty sequence to a sequence xs of n values adds no values, so the result is xs, by induction on xs. Paper never notices a problem with types, because "the sequences of length 0 + n" and "the sequences of length n" are one set, and 0 + n = n is used without being written. Lean makes that fact visible, and asks where it is used.
:::

:::not-proved
`append_nil_cast` says that one particular cast of `xs.append Vec.nil` is `xs`; later proofs about that cast still need a bridge lemma such as `toList_cast`. `append_nil_heq` says nothing about any function of the two vectors until a lemma like `sum_heq` converts it. `append_nil_toList` is about lists only. The file relies on these axioms: {{fact 40-dependent-types/examples/AppendNilThreeWays axioms}}.
:::

:::deeper
`HEq` accepts two values of any two types, so `HEq (3 : Nat) true` is a well-formed proposition (`demos/HEqAcrossTypes.lean`):

```lean
/-- info: 3 ≍ true : Prop -/
#guard_msgs in
#check HEq (3 : Nat) true
```

It is false: `Nat` has more than two values and `Bool` has two, so the two types differ, and the only constructor relates a value to itself at one type. But a hypothesis that says it is hard to use. `cases` would have to solve the type equation first, and it cannot:

```lean
/--
error: Dependent elimination failed: Failed to solve equation
  Bool = Nat
-/
#guard_msgs in
example (h : HEq (3 : Nat) true) : False := by
  cases h
```

Turning "these types have different numbers of values" into a proof takes real work. In general Lean has no way to decide whether two types are equal, and `cases` cannot take apart an equation between two different named types such as `Bool = Nat`, so a proof of `α = β` is used one way: to move values along it with `cast`. This is why heterogeneous equality is used between types already known to be equal (`Vec α p` and `Vec α q` with `h : p = q` beside it), and almost never across types that may differ.
:::

:::from-code
`cast` resembles a type assertion such as `x as T` in TypeScript: the value stays as it is, and only the type the compiler sees changes. The difference is that Lean makes you supply a proof that the two types are equal, so a `cast` can never be wrong at run time. The analogy breaks at the cost: a type assertion is forgotten once the code compiles, while a `cast` stays in the term and moves an obligation into every proof that later reasons about the value.
:::

:::from-math
On paper α^(0+n) and αⁿ are the same set, because 0 + n = n is a fact you use silently. In Lean the index is part of the type, and two types are the same only by computation, so the fact stays visible. `cast` is transport along a canonical identification, here α^(0+n) = αⁿ; `HEq a b` says "a and b are equal after identifying their types"; and, best, a statement about a quantity (a sum, a list of coordinates) has a type that does not mention the index at all. `40-04-ex2` is the associativity case, α^(k+(m+n)) against α^((k+m)+n), as optional practice.
:::

## IN YOUR EDITOR

Open `chapters/40-dependent-types/examples/AppendNilThreeWays.lean` and put the cursor right after `=>` on the `| cons a xs ih => exact …` line of `append_nil_heq`, line {{fact 40-dependent-types/examples/AppendNilThreeWays#e2 line}}. The Infoview shows the `cons` case before the `exact`:

:::state 40-dependent-types/examples/AppendNilThreeWays@e2 before

`ih` is printed with `≍`, the notation for `HEq`; `n`, from the header, is unused after `induction xs`, and the tail's length is `n✝`. Then check this lesson's exercises from the repository root:

```sh
./prove check 40-04
```

To check the worked file on its own, run `./prove check chapters/40-dependent-types/examples/AppendNilThreeWays.lean`. You should see:

:::expected 40-dependent-types/examples/AppendNilThreeWays

## PRACTICE

`grind` and `simp_all` are turned off in this lesson's items, which ask for the moves themselves: `cases` on an equation between variables, and the bridge lemma.

**Warm-up** (`40-04-ex1`): three blank proofs. Move a batch along an equation between two variable lengths and keep its list; a cast along `rfl`; and an `HEq` between two vectors whose types compute to one type. Try `rw [h]` on the first before you write the proof that works.

**Core, code** (`40-04-ex2`): three batches of readings, merged in two groupings, `(xs ++ ys) ++ zs` and `xs ++ (ys ++ zs)` in vector form. Their types are `Vec α (k + (m + n))` and `Vec α (k + m + n)`. Say that they agree in all three ways, with the helpers supplied; the third statement, the one where the types agree, is yours to write.

**Core, math** (`40-04-ex2m`): moving a vector along any equation between lengths keeps its sum; a divisor of the sum still divides it after the move; and appending the empty vector keeps the sum, a statement you write yourself.

Do either Core variant; both count.

**Read the proof state** (`40-04-st`, off the clock): a teammate's proof of `cons_heq` stops after its two `cases` lines. Say what each line took away from the context, then finish it.

:::exercises

## EXPLAIN IT

Open `chapters/40-dependent-types/NOTES.md` (run `./prove notes 40` first if it does not exist yet) and answer the three prompts under 40-04, about the Core exercise you did, `40-04-ex2` or `40-04-ex2m`.

Compare your answers with "40-04 check your explanation" in `chapters/40-dependent-types/HINTS.md`.

## CARDS

```card
id: 40-04-a
q: Why is `xs.append Vec.nil = xs` not even a statement Lean accepts?
a: `=` needs one type for both sides. The left side has the type `Vec α (0 + n)` and the right `Vec α n`; they are equal by a proof (`Nat.zero_add n`) but `0 + n` does not compute to `n` for a variable `n`, and the type checker only computes.
```

```card
id: 40-04-b
q: Three ways to say it: `cast (…) (xs.append Vec.nil) = xs`, `HEq (xs.append Vec.nil) xs`, `(xs.append Vec.nil).toList = xs.toList`. Which do later proofs prefer, and why?
a: The last: its two sides have one type, so `rw` and `simp` use it directly. A cast must be removed in every later proof, with a bridge lemma about variable lengths proved by `cases`; `HEq` must first be turned into a one-type statement.
```
