---
id: 34-03
title: Pigeonhole
minutes: 42
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [wlog]
constructs: [Finset.exists_ne_map_eq_of_card_lt_of_maps_to, Finset.card_le_card_of_injOn, Set.MapsTo, Set.InjOn, Finset.mem_coe, Finset.coe_range]
requires: []
lens: both
lab: proof-theater
lab_model: 34-combinatorics/examples/FiveNumbers
figures: [I107, I107b, I3402]
recall: [34-01-a, 06-04-a, 32-03-a]
skills: [search, adversarial-inputs, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: finite sets and their sizes ({{lesson 34-01}}), proving a "there exists" ({{lesson 06-04}}), and the inputs a function sends into a set ({{lesson 32-03}}), which is what the lemma's maps-to condition talks about. The second matters most: the pigeonhole principle ends in "there exist two elements such that …", and never says which two.

## COMMIT

The chapter opened with one Mathlib lemma. Here is its type again, as `#check` prints it:

```lean src=math/chapters/34-combinatorics/demos/PigeonholeHook.lean
/--
info: @Finset.exists_ne_map_eq_of_card_lt_of_maps_to : ∀ {α : Type u_1} {β : Type u_2} {s : Finset α}
  {t : Finset β}, t.card < s.card → ∀ {f : α → β}, Set.MapsTo f ↑s ↑t → ∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ f x = f y
-/
#guard_msgs (whitespace := lax) in
#check @Finset.exists_ne_map_eq_of_card_lt_of_maps_to
```

On paper: if there are more pigeons than holes, and every pigeon flies into a hole, then some hole holds two pigeons. REASON reads the type part by part. First, two predictions about the proof in the LAB, which shows a fact about five natural numbers `a 0`, `a 1`, `a 2`, `a 3` and `a 4`: two of them have the same remainder when divided by 4. The remainder of `n` mod 4 is written `n % 4`, and it is one of 0, 1, 2 or 3.

One of the goals the lemma leaves asks that a number lands in a hole. After `intro i hi`, it is {{goals 34-combinatorics/examples/FiveNumbers@a4}}. `↑(Finset.range 4)` is the arrow of {{lesson 34-01}}, and {{name Finset.mem_range}} says `m ∈ Finset.range n ↔ m < n`.

```commit
id: a
kind: choice
prompt: After `intro i hi`, the goal is `(fun x => a x % 4) i ∈ ↑(Finset.range 4)`: a membership in `↑(Finset.range 4)`. On this goal, what does `rw [Finset.mem_range]` do?
choice: z | An error: `rw` finds nothing to rewrite. | correct
choice: x | It turns the goal into `(fun x => a x % 4) i < 4`. | misc=finset-coe-invisible
choice: y | It turns the goal into `a i % 4 < 4`. | misc=M37
feedback: z | Right. The goal's membership is in `↑(Finset.range 4)`, a `Set`, and `Finset.mem_range` is about membership in the `Finset` `Finset.range 4`. `rw` looks for the shape of the lemma's left side, and the coerced membership has a different shape.
feedback: x | That is what the rewrite would give if `↑(Finset.range 4)` were the `Finset` again. It is not: `↑` made it a `Set`, and a `Set` membership is a different shape from the `Finset` membership `Finset.mem_range` talks about, so `rw` finds nothing to rewrite.
feedback: y | The lemma and the goal look alike, but looking alike is not enough: `rw` needs the lemma's left side, a `Finset` membership, and the goal holds a membership in the `Set` `↑(Finset.range 4)`. Nothing is rewritten, and nothing simplifies the function application either.
```

```commit
id: b
kind: number
prompt: You `apply` the lemma to the goal `∃ i ∈ Finset.range 5, ∃ j ∈ Finset.range 5, i ≠ j ∧ a i % 4 = a j % 4`, and you choose the holes with `(t := Finset.range 4)`. How many goals are open after that line?
answer: {{fact 34-combinatorics/examples/FiveNumbers#a1 goals_after}}
band: exact | Right: one goal for each hypothesis of the lemma that the goal does not settle, the size comparison and the maps-to condition.
band: =1 | One would mean `apply` settled one of the two hypotheses by itself. Neither the size condition nor the maps-to condition can be read off the goal, so both stay open ({{lesson 04-03}}: one goal per condition). | misc=apply-closes-hypotheses
band: =3 | Three would be one goal per variable, `s`, `t` and `f`. Variables are not goals: Lean reads `s` and `f` off the goal, and you gave `t`. Only the two hypotheses are left. | misc=apply-closes-hypotheses
band: low | Too few. `apply` closes the goal only when nothing is left to prove; here the lemma has hypotheses, and the goal settles none of them. | misc=apply-closes-hypotheses
band: high | Too many. `apply` leaves at most one goal per hypothesis of the lemma, and this lemma has two. | misc=apply-closes-hypotheses
band: other | Not quite. Count the lemma's hypotheses, the parts before an arrow that are not variables: those are the goals `apply` can leave. | misc=apply-closes-hypotheses
```

## LAB

:::lab proof-theater model=34-combinatorics/examples/FiveNumbers caption="What you're looking at: five numbers a 0 to a 4 and their remainders mod 4, proved to collide by the pigeonhole lemma, one tactic per line, with the goals Lean prints after each step."
Step to the `apply` line. Before you press Next, say how many goals it leaves and what each one asks. Then step through both goals. At the line `rw [Finset.mem_coe, Finset.mem_range]`, compare the goal before and after: what happened to the `↑`, and why did this line work where commit a's did not?
:::

:::reveal a
An error. `rw` looks for the shape of `Finset.mem_range`'s left side, a membership in some {{name Finset.range}}, and the goal's membership is in `↑(Finset.range 4)`, a `Set`. The `↑` is not decoration: it changes which lemmas fit. REASON reads Lean's message and shows the fix, {{name Finset.mem_coe}} first.
:::

:::misconception M37 src=math/chapters/34-combinatorics/demos/MapsToCoercion.lean
A lemma that looks like your goal applies only when its types are your goal's types. `↑(Finset.range 4)` is a `Set`, so `Finset.mem_range` fits only after `Finset.mem_coe` turns the membership back into a `Finset` one.
:::

:::reveal b
{{fact 34-combinatorics/examples/FiveNumbers#a1 goals_after}} goals: the size goal `hc` and the maps-to goal `hf`. `apply` read the pigeons and the map off the goal, you gave the holes, and the two hypotheses are left for you:
:::

:::state 34-combinatorics/examples/FiveNumbers@a1 after

## REASON

### Where the pigeons are

Read the type from left to right. Each part has a job in the pigeon story:

- `{α : Type u_1} {β : Type u_2}`: two types, which Lean fills in. What a pigeon is, and what a hole is.
- `{s : Finset α}`: a finite set of elements of `α`. **The pigeons.**
- `{t : Finset β}`: a finite set of elements of `β`. **The holes.**
- `t.card < s.card`: the size of `t` is less than the size of `s`. **Fewer holes than pigeons.**
- `∀ {f : α → β}`: for every function `f` from `α` to `β`. **Where each pigeon flies.**
- `Set.MapsTo f ↑s ↑t`: `f` maps `s` into `t`. **Every pigeon lands in a hole of `t`.**
- `∃ x ∈ s, ∃ y ∈ s, x ≠ y ∧ f x = f y`: some `x` and `y` in `s`, different, with the same image. **Two pigeons share a hole.**

Curly braces mark implicit arguments, which Lean fills in ({{lesson 01-04}}, or {{lesson 01-00}} on the fast lane). Pigeons and holes can be anything: numbers, people, keys. The lemma asks for two facts, a count and a map.

:::figure I107 caption="What you're looking at: pigeons in s on the left, holes in t on the right, and arrows f from each pigeon to a hole; with fewer holes than pigeons, two arrows end in the same hole." misread="the lemma names which two pigeons share a hole"

`↑s` is read "`s` as a set", the coercion of {{lesson 34-01}}: Mathlib defines {{name Set.MapsTo}} for sets, so the finite sets are converted to fit. `#print` shows the definition:

```lean src=math/chapters/34-combinatorics/demos/PigeonholeVariants.lean
/--
info: def Set.MapsTo.{u, v} : {α : Type u} → {β : Type v} → (α → β) → Set α → Set β → Prop :=
fun {α} {β} f s t => ∀ ⦃x : α⦄, x ∈ s → f x ∈ t
-/
#guard_msgs (whitespace := lax) in
#print Set.MapsTo
```

The second line says: for every `x`, if `x ∈ s` then `f x ∈ t`. The double braces `⦃x⦄` make `x` implicit too; Lean fills it in once you supply the proof of `x ∈ s`.

:::fold Write something before opening: which part of the type says that there are more pigeons than holes, and what would you get wrong by picking another part?
`t.card < s.card`. `Set.MapsTo f ↑s ↑t` is about where the pigeons go, not how many there are; reading "maps into" as "more than" mixes the two. The `∃` part comes after the last arrow: it is what the lemma gives you, not what you supply, and it promises two *different* pigeons, `x ≠ y`, in one hole, `f x = f y`, not two equal pigeons.
:::

The long name reads the same way, in pieces. Mathlib names a lemma after its conclusion first, then `_of_` and its hypotheses:

| Piece of the name | Part of the type |
|---|---|
| `exists_ne_map_eq` | the conclusion: there exist `x ≠ y` with `f x = f y` |
| `of_card_lt` | the hypothesis `t.card < s.card` |
| `of_maps_to` | the hypothesis `Set.MapsTo f ↑s ↑t` |

When you need a lemma, guess its name from what you want and what you have, then check the guess with `#check` ({{lesson 30-02}}). The namespace is part of the guess. By analogy with {{name Finset.card_range}}, the size of the interval `Finset.Icc a b`, the numbers from `a` to `b`, would be `Finset.card_Icc`. Lean does not know that name: a lemma about intervals of one number type lives in that type's namespace, here `Nat.` (`demos/PigeonholeLemmas.lean`):

```lean src=math/chapters/34-combinatorics/demos/PigeonholeLemmas.lean
/-- info: Nat.card_Icc (a b : ℕ) : (Finset.Icc a b).card = b + 1 - a -/
#guard_msgs in
#check Nat.card_Icc

/-- error: Unknown constant `Finset.card_Icc` -/
#guard_msgs in
#check Finset.card_Icc
```

### Choosing the holes

`apply` works backward ({{lesson 04-03}}): it matches the goal against the lemma's conclusion, and it leaves one goal for each hypothesis it cannot fill in. Matching the conclusion against the LAB's goal tells Lean that `s` is `Finset.range 5` and that `f` is `fun x => a x % 4`. The holes `t` appear nowhere in the conclusion, so you name them with `(t := Finset.range 4)`, a named argument ({{lesson 01-04}}, or {{lesson 01-00}} on the fast lane).

```lean src=math/chapters/34-combinatorics/examples/FiveNumbers.lean
  apply Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.range 4) -- @at a1
```

That choice is the creative step of every pigeonhole proof: the pigeons and the map are in the statement, the holes are your idea. Choose `Finset.range 4`, the four possible remainders, and both goals can be proved. Choose `Finset.range 5`, "one hole per number", and `apply` still succeeds, but the size goal asks for a number less than itself. That goal is false; the read-the-state item shows it.

The size goal is a comparison of two sizes. `Finset.card_range` ({{lesson 34-01}}) rewrites the size of `Finset.range 4`, then the size of `Finset.range 5`, which leaves {{goals 34-combinatorics/examples/FiveNumbers@a2}}, and `norm_num` closes that.

### The maps-to goal and the hidden coercion

`Set.MapsTo` is a "for every `x`, if … then …" statement, so `intro i hi` takes a pigeon `i` and the fact that it is one of the five:

:::state 34-combinatorics/examples/FiveNumbers@a4 after

Two things deserve a second look: the element is `(fun x => a x % 4) i`, not yet simplified to `a i % 4`, and the membership is in `↑(Finset.range 4)`, a `Set`. A rewrite minds only the second. The rewrite that looks right fails:

:::read-the-error 34-combinatorics/demos/MapsToCoercion
- Lean underlines `Finset.mem_range` inside the `rw`, on line {{fact 34-combinatorics/demos/MapsToCoercion first_error_line}}: this rewrite found nothing to rewrite.
- "Did not find an occurrence of the pattern" names what `rw` looked for: membership in some `Finset.range`, with placeholders that start with `?m` for the element and the bound. After "in the target expression" comes the goal it searched.
- The real cause is the `↑`. The goal's membership is in the set `↑(Finset.range 4)`, and `Finset.mem_range` is about membership in the `Finset`. `rw` looks for the pattern's shape, and a membership in `↑(Finset.range 4)` does not have that shape.
- The fix: `rw [Finset.mem_coe, Finset.mem_range]`. `Finset.mem_coe` turns the set membership back into a `Finset` membership, and then `Finset.mem_range` fits. `simp only [Finset.coe_range, Set.mem_Iio]` also works, and simplifies the function application as well.
:::

The two library facts of the fix, with their types:

```lean src=math/chapters/34-combinatorics/demos/PigeonholeLemmas.lean
/-- info: @Finset.mem_coe : ∀ {α : Type u_1} {a : α} {s : Finset α}, a ∈ ↑s ↔ a ∈ s -/
#guard_msgs in
#check @Finset.mem_coe

/-- info: Finset.coe_range (n : ℕ) : ↑(Finset.range n) = Set.Iio n -/
#guard_msgs in
#check Finset.coe_range
```

`Finset.mem_coe` reads "`a` is in `s` as a set exactly when `a` is in `s`". `Set.Iio n` is read "the numbers below `n`" (an interval, open at the top). After the fix the goal is a comparison:

:::state 34-combinatorics/examples/FiveNumbers@a5 after

Two more cards finish the maps-to goals of this lesson (`demos/PigeonholeVariants.lean`):

```lean src=math/chapters/34-combinatorics/demos/PigeonholeVariants.lean
/-- info: Nat.mod_lt (x : ℕ) {y : ℕ} (hy : 0 < y) : x % y < y -/
#guard_msgs in
#check Nat.mod_lt
```

```lean src=math/chapters/34-combinatorics/demos/PigeonholeVariants.lean
/-- info: @Set.mem_Iio : ∀ {α : Type u_1} [inst : Preorder α] {b x : α}, x ∈ Set.Iio b ↔ x < b -/
#guard_msgs in
#check @Set.mem_Iio
```

A remainder is below a positive divisor, so `exact Nat.mod_lt (a i) (by norm_num)` closes the goal. `exact` accepts a goal that differs only by unfolding definitions, and `(fun x => a x % 4) i` is `a i % 4` by definition. Keep the error in mind: a `↑` in a goal changes which lemmas fit.

### Five keys, five numbers

The same proof, on two problems that look different.

:::two-handed code name="the hash buckets"
A hash table has four buckets, numbered 0 to 3, and receives five keys, numbered 0 to 4. `bucket k` is the bucket that key `k` goes to, and `hb` says every bucket number is below 4. Whatever the hash function is, two keys share a bucket. It is the LAB's proof with one line changed:

```lean src=math/chapters/34-combinatorics/examples/HashBuckets.lean
theorem bucket_collision (bucket : ℕ → ℕ) (hb : ∀ k, bucket k < 4) :
    ∃ i ∈ Finset.range 5, ∃ j ∈ Finset.range 5, i ≠ j ∧ bucket i = bucket j := by
  apply Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.range 4) -- @at h1
  · rw [Finset.card_range, Finset.card_range] -- @at h2
    norm_num -- @at h3
  · intro k _ -- @at h4
    rw [Finset.mem_coe, Finset.mem_range] -- @at h5
    exact hb k -- @at h6
```

The map Lean reads off the goal is `bucket` itself, and the last line is `exact hb k` instead of the remainder fact. The result is certain, not likely: no hash function into four buckets avoids a collision on five keys.
:::

:::two-handed math name="the shared remainder"
Among any five natural numbers, two have the same remainder mod 4. This is the LAB's theorem:

```lean src=math/chapters/34-combinatorics/examples/FiveNumbers.lean
theorem two_share_mod_four (a : ℕ → ℕ) :
    ∃ i ∈ Finset.range 5, ∃ j ∈ Finset.range 5, i ≠ j ∧ a i % 4 = a j % 4 := by
  apply Finset.exists_ne_map_eq_of_card_lt_of_maps_to (t := Finset.range 4) -- @at a1
  · rw [Finset.card_range, Finset.card_range] -- @at a2
    norm_num -- @at a3
  · intro i hi -- @at a4
    rw [Finset.mem_coe, Finset.mem_range] -- @at a5
    exact Nat.mod_lt (a i) (by norm_num) -- @at a6
```

The pigeons are the positions 0 to 4, not the numbers themselves, and the map sends a position to its number's remainder. So if the same number appears twice, at two different positions, that counts as two numbers with the same remainder, which is what "two of the five numbers" means on paper.
:::

### Pigeons that are integers

In `ℤ`, `%` gives a remainder from 0 up to the divisor, also for a negative number: `(-3 : ℤ) % 4` is {{fact 34-combinatorics/demos/PigeonholeLemmas#negMod eval}}. Two cards say so in general (`demos/PigeonholeLemmas.lean`), and a third says when a number is its own remainder:

```lean src=math/chapters/34-combinatorics/demos/PigeonholeLemmas.lean
/-- info: Int.emod_nonneg (a : ℤ) {b : ℤ} : b ≠ 0 → 0 ≤ a % b -/
#guard_msgs in
#check Int.emod_nonneg

/-- info: Int.emod_lt_of_pos (a : ℤ) {b : ℤ} (H : 0 < b) : a % b < b -/
#guard_msgs in
#check Int.emod_lt_of_pos

/-- info: Int.emod_eq_of_lt {a b : ℤ} (H1 : 0 ≤ a) (H2 : a < b) : a % b = a -/
#guard_msgs in
#check Int.emod_eq_of_lt
```

The holes `Finset.range 4` hold natural numbers, so an integer remainder needs one more step to land in one. `Int.toNat` turns an integer into a natural number, sending a negative one to 0 (`(-3 : ℤ).toNat` is {{fact 34-combinatorics/demos/PigeonholeLemmas#negToNat eval}}); on a remainder, which is never negative, it loses nothing (`Int.toNat_of_nonneg`, card in the same file). `examples/IntRemainders.lean` proves that among five integers two leave the same remainder mod 4, with the map `fun i => (a i % 4).toNat`:

```lean src=math/chapters/34-combinatorics/examples/IntRemainders.lean
theorem five_ints_share_mod_four (a : ℕ → ℤ) :
    ∃ i ∈ Finset.range 5, ∃ j ∈ Finset.range 5, i ≠ j ∧ a i % 4 = a j % 4 := by
  have hc : (Finset.range 4).card < (Finset.range 5).card := by
    rw [Finset.card_range, Finset.card_range]
    norm_num
  have hm : Set.MapsTo (fun i => (a i % 4).toNat) (Finset.range 5 : Set ℕ)
      (Finset.range 4 : Set ℕ) := by
    intro i _
    simp only [Finset.coe_range, Set.mem_Iio] -- @at z3
    have h4 := Int.emod_lt_of_pos (a i) (by norm_num : (0 : ℤ) < 4)
    omega
  obtain ⟨i, hi, j, hj, hne, h⟩ := Finset.exists_ne_map_eq_of_card_lt_of_maps_to hc hm -- @at z5
  refine ⟨i, hi, j, hj, hne, ?_⟩ -- @at z6
  have hi0 := Int.emod_nonneg (a i) (by norm_num : (4 : ℤ) ≠ 0)
  have hj0 := Int.emod_nonneg (a j) (by norm_num : (4 : ℤ) ≠ 0) -- @at z7
  omega
```

The proof states the lemma's two hypotheses as `have`s and uses it forwards. In the maps-to goal, a pigeon must land below 4:

:::state 34-combinatorics/examples/IntRemainders@z3 after

`Int.emod_lt_of_pos` gives a remainder below 4, and `omega` knows `toNat`. `obtain` takes the pair the lemma promises; its `h` is about the `toNat`s, and `refine` leaves the claim about the remainders:

:::state 34-combinatorics/examples/IntRemainders@z6 after

`Int.emod_nonneg` adds that both remainders are at least 0. With that, equal `toNat`s mean equal remainders, and `omega` closes the goal.

The reverse question, which sets of integers share no remainder, needs the third card: a number from 0 up to the divisor is its own remainder, so 0, 1, …, n − 1 leave `n` different remainders mod `n`. Such a set is often written as the image of a function, `(Finset.range n).image g`, the values `g 0`, …, `g (n − 1)` collected into a `Finset`, and `Finset.mem_image` says what it means to be one of them ({{lesson 32-03}} met the image of a set):

```lean src=math/chapters/34-combinatorics/demos/PigeonholeLemmas.lean
/--
info: @Finset.mem_image : ∀ {α : Type u_1} {β : Type u_2} [inst : DecidableEq β] {f : α → β} {s : Finset α} {b : β},
  b ∈ Finset.image f s ↔ ∃ a ∈ s, f a = b
-/
#guard_msgs (whitespace := lax) in
#check @Finset.mem_image
```

### The other face: an injective map cannot shrink a set

Pigeonhole has a second form, about sizes:

```lean src=math/chapters/34-combinatorics/demos/PigeonholeLemmas.lean
/--
info: @Finset.card_le_card_of_injOn : ∀ {α : Type u_1} {β : Type u_2} {s : Finset α} {t : Finset β} (f : α → β),
  Set.MapsTo f ↑s ↑t → Set.InjOn f ↑s → s.card ≤ t.card
-/
#guard_msgs (whitespace := lax) in
#check @Finset.card_le_card_of_injOn
```

`Set.InjOn f ↑s` is read "`f` is injective on `s`": different elements of `s` go to different places. So: if `f` maps `s` into `t` without sending two elements to one place, then `s` is no bigger than `t`.

:::figure I107b caption="What you're looking at: pigeons in s and holes in t, with arrows f that never meet in one hole; such a map needs at least as many holes as pigeons, and some holes may stay unused." misread="an injective map must use every hole"

Pigeonhole is the contrapositive. If `t` is smaller than `s`, `f` cannot be injective on `s`, and "not injective" means two different elements with the same image: the shared hole of the pigeonhole map figure.

:::deeper
The definition, from `demos/PigeonholeVariants.lean`:

```lean src=math/chapters/34-combinatorics/demos/PigeonholeVariants.lean
/--
info: def Set.InjOn.{u, v} : {α : Type u} → {β : Type v} → (α → β) → Set α → Prop :=
fun {α} {β} f s => ∀ ⦃x₁ : α⦄, x₁ ∈ s → ∀ ⦃x₂ : α⦄, x₂ ∈ s → f x₁ = f x₂ → x₁ = x₂
-/
#guard_msgs (whitespace := lax) in
#print Set.InjOn
```

A worked example compares `Finset.range n` with `Finset.range (2 * n)` through doubling:

```lean src=math/chapters/34-combinatorics/examples/Doubling.lean
theorem card_range_le_double (n : ℕ) :
    (Finset.range n).card ≤ (Finset.range (2 * n)).card := by
  apply Finset.card_le_card_of_injOn (fun i => 2 * i) -- @at d1
  · intro i hi -- @at d2
    simp only [Finset.coe_range, Set.mem_Iio] at hi ⊢ -- @at d3
    omega -- @at d4
  · intro i _ j _ hij -- @at d5
    simp only at hij -- @at d6
    omega -- @at d7
```

The injectivity goal unfolds to the definition above, so `intro i _ j _ hij` takes its five parts in order: `x₁`, its membership, `x₂`, its membership, and the equation. An underscore keeps a hypothesis without a name; the goal display then shows it as `a✝`, a name Lean made up that you cannot type. `simp only at hij` with no lemmas evaluates the function applications, so `hij` becomes `2 * i = 2 * j`, and `omega` gives `i = j`.
:::

### Without loss of generality: `wlog`

Pigeonhole gives you `x ≠ y` in no particular order, and often you want the smaller first. On paper you write "without loss of generality, `x < y`": the other case is the same argument with the names swapped. Lean asks you to show that the swap works, with the tactic `wlog`:

```lean src=math/chapters/34-combinatorics/examples/OrderedCollision.lean
theorem ordered_collision (f : ℕ → ℕ) (x y : ℕ) (hne : x ≠ y) (h : f x = f y) :
    ∃ i j, i < j ∧ f i = f j := by
  wlog hxy : x < y generalizing x y with H -- @at w1
  · exact H y x (Ne.symm hne) h.symm (by omega) -- @at w2
  · exact ⟨x, y, hxy, h⟩ -- @at w3
```

Read the line as "without loss of generality, assume `hxy : x < y`; the main case, stated for every `x` and `y` (`generalizing x y`), is called `H`". `wlog` leaves two goals:

:::state 34-combinatorics/examples/OrderedCollision@w1 after

The first is the reduction goal, with `hxy : ¬x < y` and `H` (Lean made up its case name). The second is the main case, with `hxy : x < y`.

:::figure I3402 caption="What you're looking at: the three orders of x and y, with x = y ruled out by x ≠ y; the main case is proved once, and the reduction goal is closed by the main case with x and y swapped." misread="`wlog` drops the other case without a proof"

The reduction goal is closed by the main case with the roles swapped: `H y x` asks for `y ≠ x` (`Ne.symm hne`, card in `demos/PigeonholeVariants.lean`), `f y = f x` (`h.symm`) and `y < x` (`omega`, from `¬x < y` and `x ≠ y`). The main case is one line. So `wlog` drops nothing: the other case is the first goal, closed by a real proof. For two short mirror cases like these, a `by_cases hxy : x < y` split is as short (`ordered_collision_cases` in `demos/WlogDefault.lean`); `wlog` pays off when the main case is long, because you write it once.

:::deeper
Without `generalizing`, `wlog` states the main case for every variable and hypothesis in the context, `f` included. Then `H` asks for `f` first (`demos/WlogDefault.lean`):

```lean src=math/chapters/34-combinatorics/demos/WlogDefault.lean
  wlog hxy : x < y with H -- @at w1
  · exact H f y x (Ne.symm hne) h.symm (by omega) -- @at w2
```

`generalizing x y` keeps `H` shorter: `f` stays fixed and only the variables that swap are general.
:::

:::paper
The shared remainder, as you would write it. Divide each of the five numbers by 4. Each remainder is 0, 1, 2 or 3, so there are four possible remainders and five numbers. If no two of the numbers had the same remainder, the five numbers would need five different remainders, and there are only four. So two of the numbers, at different positions, have the same remainder.
:::

:::not-proved
`two_share_mod_four` says that two of `a 0`, …, `a 4` share a remainder mod 4. It does not say which two, how many such pairs there are, or how to find one; the statement only claims existence. It is about natural numbers and about five of them. `bucket_collision` assumes `hb`: a hash function that can return 4 or more is outside its statement, and so is anything about the time a lookup takes. Axioms of the shared remainder: {{fact 34-combinatorics/examples/FiveNumbers axioms}}.
:::

:::from-code
Hash tables are where programmers meet pigeonhole. More keys than buckets means a collision, with certainty, so every hash table needs a rule for collisions (a list per bucket, or probing for a free slot). The birthday problem is the probability version: with 365 days, a shared birthday becomes likely from 23 people on, long before pigeonhole makes it certain at 366. The same counting shows that no lossless compressor shrinks every file: there are fewer short files than long ones.
:::

:::from-math
Mathlib states pigeonhole for whole finite types as well as for `Finset`s, and in a generalized form that bounds the fullest hole: if `n` times the number of holes is less than the number of pigeons, some hole receives more than `n` pigeons. Their types (`demos/PigeonholeVariants.lean`):

```lean src=math/chapters/34-combinatorics/demos/PigeonholeVariants.lean
/--
info: @Fintype.exists_ne_map_eq_of_card_lt : ∀ {α : Type u_1} {β : Type u_2} [inst : Fintype α]
  [inst_1 : Fintype β] (f : α → β), Fintype.card β < Fintype.card α → ∃ x y, x ≠ y ∧ f x = f y
-/
#guard_msgs (whitespace := lax) in
#check @Fintype.exists_ne_map_eq_of_card_lt
```

The generalized one is `Finset.exists_lt_card_fiber_of_mul_lt_card_of_maps_to`, printed in the same file. Its conclusion counts the pigeons in one hole with Mathlib's notation `{x ∈ s | f x = y}`, read "the elements of `s` that `f` sends to `y`", which is `s.filter` of {{lesson 34-04}}.
:::

## IN YOUR EDITOR

Open `math/chapters/34-combinatorics/examples/FiveNumbers.lean` and put the cursor at the end of the `intro i hi` line, line {{fact 34-combinatorics/examples/FiveNumbers#a4 line}}. The Infoview shows the maps-to goal with its coercion:

:::state 34-combinatorics/examples/FiveNumbers@a4 after

Now change the next line to `rw [Finset.mem_range]` and watch the error appear; then undo the change. Check this lesson's exercises from the repository root:

```sh
./prove check 34-03
```

To check the worked file on its own, run `./prove check math/chapters/34-combinatorics/examples/FiveNumbers.lean`. You should see:

:::expected 34-combinatorics/examples/FiveNumbers

## PRACTICE

The items may use any Mathlib lemma you find. The cards of this chapter and the exercise READMEs name every one the reference solutions use.

**Warm-up** (`34-03-ex1`): thirteen people, twelve months numbered 1 to 12; a blank proof in which you choose the holes, and they are not a `Finset.range`.

**Core** (`34-03-ex2`): write `Collides f s`, test it on maps whose answer you know, show that pigeonhole produces it, and put a collision in order with `wlog`.

**Read the proof state** (`34-03-st`, off the clock): a teammate chose the holes `Finset.range 5`. Find the line after which the size goal could not be proved, then prove a fresh statement of the same shape.

:::exercises

## EXPLAIN IT

Open `math/chapters/34-combinatorics/NOTES.md` (run `./prove notes 34` first if it does not exist yet) and answer the three prompts under 34-03, about the Core exercise (`34-03-ex2`). For the second prompt, say which part of `Collides` the theorem `kills_single` tests.

Compare your answers with "34-03 check your explanation" in `math/chapters/34-combinatorics/HINTS.md`.

## CARDS

```card
id: 34-03-a
q: In `Finset.exists_ne_map_eq_of_card_lt_of_maps_to`, which part names the pigeons, which the holes, and which part is the count condition? What does `Set.MapsTo f ↑s ↑t` add?
a: `s` holds the pigeons, `t` the holes, and `t.card < s.card` is the count. `Set.MapsTo f ↑s ↑t` says every pigeon lands in a hole of `t`. When you `apply` the lemma, you choose `t`; Lean reads `s` and `f` off the goal.
```

```card
id: 34-03-b
q: On the maps-to goal of the shared remainder, Lean says: {{output 34-combinatorics/demos/MapsToCoercion lean}} An assistant summarises: "the name `Finset.mem_range` is wrong; use `List.mem_range`." Is the summary accurate?
a: No. The name is right. The goal is about membership in the set `↑(Finset.range 4)`, a coercion, so `Finset.mem_coe` must turn it back into a `Finset` membership first: `rw [Finset.mem_coe, Finset.mem_range]`.
```
