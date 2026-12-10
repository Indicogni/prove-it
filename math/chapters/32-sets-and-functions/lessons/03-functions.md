---
id: 32-03
title: Functions
minutes: 44
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [convert, "convert (convert_to)", congr!]
constructs: ["''", "⁻¹'", Set.image, Set.preimage, Set.range, Function.Injective, Function.Surjective, Function.Bijective, Function.LeftInverse, Function.RightInverse, Set.mem_image, Set.mem_preimage, Set.mem_image_of_mem, Set.mem_range, Set.inter_comm, Function.comp_apply, mul_eq_zero]
requires: []
lens: both
lab: proof-theater
lab_model: 32-sets-and-functions/examples/SquarePreimage
figures: [I101, I102, I3202, I3203]
recall: [06-03-a, 32-02-a, 05-03-a]
skills: [intent, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `obtain` gives you from an `∃` ({{lesson 06-03}}), the connective behind each set operation ({{lesson 32-02}}), and `¬p` as an arrow into `False` ({{lesson 05-03}}). This lesson opens an `∃` inside every image, reads every preimage as one membership, and proves a theorem that is a `¬`.

## COMMIT

This lesson is about functions and the sets they move. A function `f : α → β` sends each element of the type `α` to one element of the type `β`. `{4}` is the set whose only element is 4.

```commit
id: a
kind: choice
prompt: `f ⁻¹' t`, read "the preimage of `t` under `f`", is the set of all `x` with `f x ∈ t`. Take the squaring map on the integers, `f := fun x : ℤ => x * x`. Which set is `f ⁻¹' {4}`?
choice: y | The set of 2 only. | misc=preimage-is-inverse
choice: z | The set of 16. | misc=preimage-is-image
choice: w | There is none: squaring has no inverse on ℤ. | misc=preimage-is-inverse
choice: x | The set of 2 and -2. | correct
feedback: x | Right. An integer `x` is in the preimage when `x * x ∈ {4}`, that is when `x * x = 4`, and two integers pass that test. Nothing needs to be undone: the preimage only asks a question of each input.
feedback: y | That is what an inverse function would give: one answer, the square root. The preimage is not a function back. It collects every input whose output lands in `{4}`, and `-2` lands there too.
feedback: z | 16 is `f 4`: you applied `f` to the element of `{4}`. That set is the image of `{4}`, written `f '' {4}`. The preimage goes the other way, from outputs back to the inputs that produce them.
feedback: w | Squaring has no inverse on ℤ, but the preimage never asks for one. It is defined for every function and every set, as the inputs that land in the set. Sometimes there are many, and sometimes none.
```

```commit
id: b
kind: choice
prompt: Mathlib's `Function.cantor_surjective` says no `f : α → Set α` hits every set. Its proof: assume some `a` has `f a = {x | x ∉ f x}`; rewriting with that equation shows `a ∈ f a` exactly when `a ∉ f a`, and a statement equivalent to its own negation gives `False`, with no case split. Which axioms does `#print axioms` list for it?
choice: y | `Classical.choice` at least, because the proof argues by contradiction. | misc=negation-needs-classical
choice: x | None. | correct
choice: z | `propext` and `Quot.sound`, because the proof compares sets. | misc=uses-ext-axioms
feedback: x | Right. The theorem is a negation, proved by assuming its statement and deriving `False`. That proof is a function into `False`, and this one only rewrites with an equation it is given: it reaches no axiom.
feedback: y | Assuming `P` and deriving `False` proves `¬P`, and that is constructive ({{lesson 05-03}}). The classical step is the other one: proving `P` by refuting `¬P` ({{lesson 05-06}}). Cantor's proof never takes it.
feedback: z | Those two enter through `Set.ext`, when a proof shows two sets equal by comparing their elements ({{lesson 32-01}}). Cantor's proof never shows two sets equal. It only rewrites with an equation it is given.
```

## LAB

:::lab proof-theater model=32-sets-and-functions/examples/SquarePreimage caption="What you're looking at: the proof of mem_square_preimage_four, with Lean's goal before and after each step. Step with Next and Previous, or the arrow keys."
Step to the `change` line first: what does membership in the preimage say about `a`, once it is written out? Then read the statement the proof ends with and compare it with your answer to commit a.
:::

:::reveal a
The set of 2 and -2. Membership in a preimage is a question about the output: `a ∈ f ⁻¹' {4}` says `a * a = 4`, and two integers answer yes. The same file shows the other extreme. No natural number doubles to 3, so the preimage of `{3}` under doubling has no points at all:

```lean
theorem not_mem_double_preimage_three (a : ℕ) : a ∉ (fun n : ℕ => 2 * n) ⁻¹' {3} := by
  intro h -- @safe
  change 2 * a = 3 at h -- @at p3
  omega
```

A preimage can hold many points, one, or none. It exists for every map.
:::

:::reveal b
None. The chapter's hook pins the answer under `#guard_msgs`, in `demos/CantorHook.lean`:

```lean
/-- info: 'Function.cantor_surjective' does not depend on any axioms -/
#guard_msgs in
#print axioms Function.cantor_surjective
```

`¬P` is the arrow `P → False`, so a proof of `¬P` is a function: it takes a proof of `P` and returns a proof of `False`. Cantor's function only rewrites with an equation it is given, so it reaches no axiom. REASON shows the whole argument.
:::

## REASON

### The vocabulary of functions

Each word below is a short definition; each `rfl` checks that two sides are the same by definition.

**Image.** `f '' s`, read "the image of `s` under `f`" and typed as two apostrophes, is the set of outputs of `f` on inputs from `s`:

```lean
/-- The image of `s` under `f`, by definition. -/
theorem image_is (f : α → β) (s : Set α) : f '' s = {y | ∃ x, x ∈ s ∧ f x = y} := rfl
```

So membership in an image is an `∃`, which hides its witness until you open it ({{lesson 06-03}}). As a lemma:

```lean
/-- info: Set.mem_image f s y : y ∈ f '' s ↔ ∃ x, x ∈ s ∧ f x = y -/
#guard_msgs in
#check Set.mem_image f s y
```

{{name Set.mem_image_of_mem}} builds an image membership from one input; `Set.range f`, the image of every input, holds the outputs hit at all. The image also moves a set to another type. {{lesson 32-01}} found that a set of naturals is not a `Set ℝ`; its image under the cast from ℕ to ℝ is one:

```lean
/-- info: Nat.cast '' s : Set ℝ -/
#guard_msgs in
#check ((↑) : ℕ → ℝ) '' s
```

`(↑)` is chapter 31's cast written as a function; Lean prints its name, `Nat.cast`.

**Preimage.** `f ⁻¹' t`, read "the preimage of `t` under `f`" and typed `\inv` followed by an apostrophe, goes the other way:

```lean
/-- The preimage of `t` under `f`, by definition. -/
theorem preimage_is (f : α → β) (t : Set β) : f ⁻¹' t = {x | f x ∈ t} := rfl

/-- Membership in a preimage is membership of the value: the two sides are the same statement. -/
theorem mem_preimage_same (f : α → β) (t : Set β) (a : α) : a ∈ f ⁻¹' t ↔ f a ∈ t :=
  ⟨fun h => h, fun h => h⟩
```

`a ∈ f ⁻¹' t` and `f a ∈ t` are one statement ({{name Set.mem_preimage}}), so each direction is `fun h => h`, and no inverse function appears. A law about preimages alone often holds by definition for that reason; a law that mixes images and preimages needs a chase, because the image brings an `∃`.

:::figure I101 caption="What you're looking at: doubling pushes a set s forward to its image; squaring pulls a set t back to its preimage, where 4 is hit twice and 5 by nothing." misread="preimage is an inverse function"

If you picked "the set of 2 only" or "there is none", you read `⁻¹'` as an inverse function; "the set of 16" is the image `f '' {4}`. The figure's lower panel is commit a. In the lab, `change a * a = 4 at h` restated the hypothesis as the equation it already was:

:::state 32-sets-and-functions/examples/SquarePreimage@p2 both

**Injective and surjective.** Lean prints the two definitions:

```lean
/--
info: def Function.Injective.{u_1, u_2} : {α : Sort u_1} → {β : Sort u_2} → (α → β) → Prop :=
fun {α} {β} f => ∀ ⦃a₁ a₂ : α⦄, f a₁ = f a₂ → a₁ = a₂
-/
#guard_msgs in
#print Function.Injective
```

```lean
/--
info: def Function.Surjective.{u_1, u_2} : {α : Sort u_1} → {β : Sort u_2} → (α → β) → Prop :=
fun {α} {β} f => ∀ (b : β), ∃ a, f a = b
-/
#guard_msgs in
#print Function.Surjective
```

Skip `.{u_1, u_2}` and `Sort`: they place the definition at every level of the type hierarchy (what chapter 30 called sizes of types; not how many elements a type has). `⦃a₁ a₂ : α⦄`, typed `\{{` and `\}}`, binds two inputs; read it "for any `a₁` and `a₂`", and `intro a b h` takes them as usual.

:::familiar math
So `f` is **injective** when equal outputs force equal inputs, and **surjective** (onto) when every `b` is `f a` for some `a`. **Bijective** means both.
:::

The two conditions are independent:

:::figure I3203 caption="What you're looking at: four small maps, injective but not onto (doubling), onto but not injective, both, and neither, each with its quantifier reading under it." misread="onto implies one-to-one"

**Composition and inverses on one side.** `g ∘ f`, read "`g` composed with `f`" and typed `\comp`, applies `f` first: `(g ∘ f) a = g (f a)`. Two often-swapped words name a function that undoes another on one side:

| | says | read as | then |
|---|---|---|---|
| `Function.LeftInverse g f` | `∀ x, g (f x) = x` | `g ∘ f` is the identity on `α`: `g` undoes `f` | `f` is injective |
| `Function.RightInverse g f` | `∀ y, f (g y) = y` | `f ∘ g` is the identity on `β`: `f` undoes `g` | `f` is surjective |

"Left" and "right" say where `g` stands in the composite that is the identity.

Sources for this section: `demos/FunctionWords.lean`, `demos/FunctionCards.lean` (cards for every word; `CONCEPTS.md` repeats them) and `demos/CastImage.lean`.

### Chasing an element through an image

To use a membership in an image, open its `∃`. The same move, once on the integers and once on account records.

:::two-handed math name="the doubling map"
The doubling map on the integers, `fun n : ℤ => 2 * n`, is injective, is not surjective, and hits exactly the even integers.

```lean
theorem double_injective : Function.Injective (fun n : ℤ => 2 * n) := by
  intro a b h -- @at m1 -- @safe
  simp only at h -- @at m2
  omega

/-- Some integer is not a double. -/
theorem double_not_surjective : ¬ Function.Surjective (fun n : ℤ => 2 * n) := by
  intro h -- @safe
  obtain ⟨n, hn⟩ := h 1 -- @at m3
  simp only at hn -- @at m4
  omega

/-- The doubles are exactly the even integers. -/
theorem double_image : (fun n : ℤ => 2 * n) '' Set.univ = {m | Even m} := by
  ext m -- @safe
  constructor -- @safe
  · rintro ⟨n, -, rfl⟩ -- @at m5 -- @safe
    exact ⟨n, by ring⟩
  · rintro ⟨r, rfl⟩ -- @at m6 -- @safe
    exact ⟨r, Set.mem_univ r, by ring⟩
```

`simp only at h` applies the `fun` to its argument, so `h` reads `2 * a = 2 * b`, and `omega` finishes. Not surjective is a negation: assume surjectivity, ask it for an `n` that doubles to 1, and `omega` sees that none exists.
:::

:::two-handed code name="the id lookup"
An account is a record with an id and an age, and `Account.id '' s` is the set of ids of the accounts in `s`. Looking an account's id up in that set should find exactly the accounts of `s`. When is that true?

```lean
/-- An account record: a numeric id and an age in years. -/
structure Account where
  id : ℕ
  age : ℕ
```

```lean
theorem id_mem_image_iff (db s : Set Account) (hs : s ⊆ db)
    (hdb : ∀ a ∈ db, ∀ b ∈ db, a.id = b.id → a = b) (a : Account) (ha : a ∈ db) :
    a.id ∈ Account.id '' s ↔ a ∈ s := by
  constructor -- @safe
  · rintro ⟨b, hb, h⟩ -- @at i2 -- @safe
    have hba : b = a := hdb b (hs hb) a ha h -- @at i3
    rw [← hba] -- @at i5
    exact hb
  · intro has -- @safe
    exact ⟨a, has, rfl⟩ -- @at i4
```

Why not assume `Function.Injective Account.id`? It is false: two records with one id and different ages are two accounts (`id_not_injective` in `examples/IdLookup.lean`), and a theorem with a false hypothesis says nothing ({{lesson 05-05}}). So `hdb` asks only that ids be unique inside the database `db`. Left to right, `rintro ⟨b, hb, h⟩` opens the image's `∃`; `hdb` turns `b.id = a.id` into `hba : b = a`, and `rw [← hba]` leaves a goal that `hb` closes.
:::

In the id lookup, `hdb b (hs hb) a ha h` feeds `hdb` its five arguments in order: the record `b`; `hs hb`, the proof that `b` is in `db` (apply `hs : s ⊆ db` to `hb : b ∈ s`); the record `a`; `ha : a ∈ db`; and `h : b.id = a.id`. What comes back is `b = a`. Here is the state after that `have`, with the equation the rewrite will use:

:::state 32-sets-and-functions/examples/IdLookup@i3 after

:::from-math
A Lean function is total on its type, so "injective on a subset" needs its own word. Mathlib has three: `Set.InjOn f s` (injective on `s`), `Set.SurjOn f s t` (every point of `t` is `f x` for some `x ∈ s`) and `Set.MapsTo f s t` (`f` sends `s` into `t`); `demos/FunctionCards.lean` pins their cards. The id lookup's `hdb` is `Set.InjOn Account.id db` with the binders written out, and the same file proves the two forms equivalent. Chapter 34 uses all three.
:::

The new move in the doubling map is `rfl` inside a pattern. `rintro ⟨n, -, rfl⟩` opens `m ∈ (fun n => 2 * n) '' Set.univ` into the witness `n`, the proof that `n ∈ Set.univ` (the `-` drops it), and the equation `(fun n => 2 * n) n = m`. A pattern named `rfl` uses the equation to replace `m` everywhere, and `m` is gone:

:::state 32-sets-and-functions/examples/DoublingMap@m5 both

You now reason about the `n` that `m` came from, and `⟨n, by ring⟩` closes `Even (2 * n)`.

### Cantor's theorem

The chapter opened on this statement:

```lean
/-- info: @Function.cantor_surjective : ∀ {α : Type u_1} (f : α → Set α), ¬Function.Surjective f -/
#guard_msgs in
#check @Function.cantor_surjective
```

For every type `α` and every `f` from `α` to the sets of elements of `α`, some set is never `f a`. The proof names it: the **diagonal set** `D = {x | x ∉ f x}`, the elements not in the set `f` gives them.

:::figure I102 caption="What you're looking at: the sets f x as rows of in/out entries; D flips each diagonal entry, so D differs from every row f a at column a. The proof never decides a cell." misread="the diagonal set is in the list"

Suppose some `a` has `f a = D`. By the definition of `D`, `a ∈ D` exactly when `a ∉ f a`, and `f a` is `D`, so `a ∈ D` exactly when `a ∉ D`. Neither answer can hold, so no such `a` exists. (The halting problem uses the same diagonal.) In Lean: `intro hf`, hand `hf` the set `D`, get an `a` with `f a = D`; the rest is your Core exercise.

The clash "`a ∈ D` exactly when `a ∉ D`" has the form `p ↔ ¬p`, and it refutes itself with no case split. First `¬p` holds: assume `p`; the "iff" turns it into `¬p`, and `¬p` applied to `p` gives `False`. Then `p` holds too, because the "iff" turns that `¬p` back into `p`, and `¬p` applied to this `p` gives `False`. A split with `by_cases` on `p` also works, but it uses excluded middle, and the axiom list shows it:

```lean
/-- info: 'IffNotSelf.by_split' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms by_split
```

:::fold Write something before opening: does the argument need α to be infinite? Try a type with one element.
No. The argument never counts anything, so it works for every type. With one element `a`, there are two sets, the empty set and `{a}`, and `f a` is one of them. If `a ∈ f a`, then `D` is empty and `f` misses it; if not, `D` is `{a}` and `f` misses that. Even for the empty type, `D` is the empty set and no `a` exists to hit it. For `ℕ`, the theorem says that no `f : ℕ → Set ℕ` lists every set of natural numbers.
:::

The proof is a negation, built as in {{lesson 05-03}}: assume, derive `False`. That is why commit b's answer was none.

**Other diagonals.** The same argument works for Boolean tests `α → Bool` in place of sets, and it needs two small facts. An equation between two functions gives an equation at each point: apply both sides to the point, with `congrArg` ({{lesson 07-02}}). And a Boolean is never its own negation; `!b`, read "not b", flips it ({{lesson 01-02}}, or {{lesson 02-00}} on the fast lane).

```lean
/-- Two tests that are equal as functions give the same answer at 3. If `p 3 = true`, what is
`q 3`? -/
theorem agree_at_three (p q : ℕ → Bool) (h : p = q) (hp : p 3 = true) : q 3 = true := by
  have h3 : p 3 = q 3 := congrArg (fun g => g 3) h -- @at c1
  rw [← h3] -- @at c2
  exact hp -- @at c3

/-- A Boolean is never its own negation. How many cases are there? -/
theorem not_ne_self (b : Bool) : (!b) ≠ b := by
  cases b <;> decide -- @at c4
```

`congrArg (fun g => g 3) h` applies "evaluate at 3" to both sides of `h : p = q`. After that line:

:::state 32-sets-and-functions/examples/AtAPoint@c1 after

`cases b` makes one goal for `true` and one for `false`, and `<;> decide` ({{lesson 05-04}}) evaluates each.

Sources for this section: `demos/CantorHook.lean`, `demos/IffNotSelf.lean` and `examples/AtAPoint.lean`.

### When a fact almost fits: convert and congr!

The goal of `double_mem` says that `x * 2` lies in the image of `s` under doubling; `Set.mem_image_of_mem` says that `2 * x` does. `exact` needs the types to match. The tactic {{tactic convert}} takes the fact anyway: `convert e` uses `e` even when its type differs from the goal in places, and leaves each difference as a new goal.

:::lab tactic-predictor model=32-sets-and-functions/examples/DoubleImage caption="What you're looking at: the goal of double_mem in examples/DoubleImage.lean and four first moves; Lean ran each one on that goal, and the lab shows what each one left."
Before you open a move, predict: closed, an error, or which goals are left. One `convert` move leaves goals that are true. Can you prove the other's?
:::

The catch is how far `convert` looks.

:::figure I3202 caption="What you're looking at: the goal and the fact compared depth by depth; using 1 stops at the arguments of the membership and leaves a true pairing, while going deeper pairs the parts and leaves false ones." misread="the goals convert leaves are always true"

`convert e` compares the goal with the type of `e` part by part. Where both have the same head (the outermost operation), it compares their arguments in order: `∈` meets `∈`, the image meets the same image, `x * 2` meets `2 * x`. With no limit it goes on: `*` meets `*`, so it pairs `x` with `2` and `2` with `x`. A teammate's attempt shows the result:

:::state 32-sets-and-functions/demos/ConvertTooDeep@d1 after

Neither goal holds for every `x`, and the teammate's next line fails:

:::read-the-error 32-sets-and-functions/demos/ConvertTooDeep
- Lean underlines `exact Nat.mul_comm x 2`, on line {{fact 32-sets-and-functions/demos/ConvertTooDeep first_error_line}}: the last line, not the `convert`.
- The message sets the proof's type beside the expected one: {{name Nat.mul_comm}} proves `x * 2 = 2 * x`, but the goal was `x = 2`.
- The real cause is one line earlier: `convert` matched too deep and left `x = 2` and `2 = x`, which no proof can close for every `x`.
- The fix is `convert … using 1`: it stops at the arguments of `∈` and leaves `x * 2 = 2 * x`, which `exact Nat.mul_comm x 2` closes.
:::

Here is the state after the `using 1` line:

:::state 32-sets-and-functions/examples/DoubleImage@c1 after

The form `convert_to` starts from the goal you would rather have. `convert_to 2 * x ∈ (fun n => 2 * n) '' s using 1` replaces the goal, and leaves the difference to prove:

:::state 32-sets-and-functions/examples/AlmostFits@a1 after

{{tactic congr!}} works on an equation whose two sides share outer layers. On `f '' (s ∩ t) = f '' (t ∩ s)`, `congr! 1` strips the image and leaves {{goals 32-sets-and-functions/examples/AlmostFits@a2}}, which `Set.inter_comm s t` closes:

```lean
/-- info: Set.inter_comm s t : s ∩ t = t ∩ s -/
#guard_msgs in
#check Set.inter_comm s t
```

All three fit when the fact and the goal differ in a few places, each of which you can prove. When you can name the witness, a direct proof leaves nothing to go wrong, as the Tactic Predictor's last move did: `exact ⟨x, hx, Nat.mul_comm 2 x⟩`.

Sources for this section: `examples/DoubleImage.lean`, `demos/ConvertTooDeep.lean` and `examples/AlmostFits.lean`.

:::paper
Cantor's theorem, as you would write it. Let α be a type and f a function that assigns to each element a of α a set f(a) of elements of α. Let D be the set of those x in α with x ∉ f(x). Suppose f(a) = D for some a. If a ∈ D, then a ∉ f(a) by the definition of D; since f(a) = D, a ∉ D, a contradiction. So a ∉ D, that is a ∉ f(a), and by the definition of D, a ∈ D: a contradiction again. Hence no a has f(a) = D, and f is not surjective.
:::

:::not-proved
Cantor's theorem says that no `f : α → Set α` is surjective, for every type `α`. That is one half of the strict inequality between the size of `α` and the size of its power set; the map sending `a` to `{a}` is one-to-one, and the two together give the inequality, which this chapter states without Mathlib's `Cardinal`. It says nothing about the real numbers directly. `double_image` is about doubling on ℤ only. `id_mem_image_iff` trusts the model: a database is a set of records. Axioms of the doubling map: {{fact 32-sets-and-functions/examples/DoublingMap axioms}}; of the id lookup: {{fact 32-sets-and-functions/examples/IdLookup axioms}}.
:::

:::from-code
Injective means no collisions: a unique id is injective on accounts, a hash function into fewer buckets than inputs is not. The image is `map` over a predicate rather than a list: `y ∈ f '' s` asks whether some `x` in `s` maps to `y`, and nothing builds the list. The preimage is a filter on the inputs by a property of `f x`.
:::

:::from-math
With `Set α` as the power set of α, the definitions are the textbook ones. Mathlib also states the dual form, that no map `Set α → α` is injective:

```lean
/-- info: @Function.cantor_injective : ∀ {α : Type u_1} (f : Set α → α), ¬Function.Injective f -/
#guard_msgs in
#check @Function.cantor_injective
```

Cantor's 1891 paper used the diagonal on infinite sequences of two symbols. `convert` is "up to the obvious identification" made explicit: each identification it cannot see becomes a goal.
:::

## IN YOUR EDITOR

Open `math/chapters/32-sets-and-functions/examples/DoublingMap.lean` and put the cursor at the end of the line `rintro ⟨n, -, rfl⟩`, line {{fact 32-sets-and-functions/examples/DoublingMap#m5 line}}. The Infoview shows:

:::state 32-sets-and-functions/examples/DoublingMap@m5 after

Move the cursor to the end of the `constructor` line before it and compare: `m` is still there, inside an implication. Then check this lesson's exercises from the repository root:

```sh
./prove check 32-03
```

To check the worked file on its own, run `./prove check math/chapters/32-sets-and-functions/examples/DoublingMap.lean`. You should see:

:::expected 32-sets-and-functions/examples/DoublingMap

## PRACTICE

**Warm-up** (`32-03-ex1`): adapt a worked image chase to the image of an intersection, and combine it with a worked preimage equation. Automation is turned off.

**Core** (`32-03-ex2`): Cantor's theorem for sets, from a locked statement and a blank proof, with no classical step. Mathlib's own proof is not available to you here.

**Stretch** (`32-03-ex3`, off the clock): for a surjective `f`, the image of the preimage of `t` is `t`. A supplied witness shows the hypothesis can hold.

**Read the proof state** (`32-03-st`, off the clock): a teammate's attempt to prove that squaring is injective on the integers. Is it true? Find the input that breaks it, and prove what is true instead.

:::exercises

## EXPLAIN IT

Open `math/chapters/32-sets-and-functions/NOTES.md` (run `./prove notes 32` first if it does not exist yet) and answer the three prompts under 32-03, about the Core exercise `32-03-ex2`.

Compare your answers with "32-03 check your explanation" in `math/chapters/32-sets-and-functions/HINTS.md`.

## CARDS

```card
id: 32-03-a
q: What is `f ⁻¹' t`, and does it need `f` to have an inverse?
a: The inputs that `f` sends into `t`, `{x | f x ∈ t}`. It exists for every `f`, and it may hold many points or none.
```

```card
id: 32-03-b
q: You hold `h : p = q` for two functions `p q : ℕ → Bool`. How do you get `p 3 = q 3`?
a: Apply "evaluate at 3" to both sides: `congrArg (fun g => g 3) h`. An equation between functions gives an equation at every point.
```
