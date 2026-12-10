---
id: 36-03
title: Maps that respect structure
minutes: 41
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [abel]
constructs: ["→*", MonoidHom, MonoidHom.map_mul, MonoidHom.mem_ker, MonoidHom.ker_eq_bot_iff, injective_iff_map_eq_one]
requires: []
lens: both
lab: proof-theater
lab_model: 36-structures-and-blueprints/examples/FlipDetector
figures: [I144, I144b, I3603]
recall: [36-02-b, 36-01-a, 33-04-a]
skills: [abstraction, search]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, and each has a job here. Mathlib's lemmas see only Mathlib's {{name Group}} ({{lesson 36-02}}): every map in this lesson goes between two of Mathlib's groups, so the library's lemmas about maps apply to them. Data fields and proof fields ({{lesson 36-01}}): a homomorphism is again a structure, with one function and two proofs, and a map whose proof field is false is refused. `ZMod n` ({{lesson 33-04}}): a parity bit lives in `ZMod 2`, and the parity check turns out to be a map that respects addition.

## COMMIT

So far each group stood alone. This lesson compares two groups through a map between them. A map *respects products* when computing first and translating afterwards gives the same result as translating first and computing afterwards: f (a * b) = f a * f b for all a and b. Here `*` is read "times"; for the square's moves, `a * b` means "first b, then a". The arrow `↦` is read "maps to" and typed `\mapsto`.

```commit
id: a
kind: choice
prompt: Squaring, `g ↦ g * g` ("do the move twice"), sends the identity of the square's symmetries to the identity. Does it respect every product, that is, is `(g * h) * (g * h)` always `(g * g) * (h * h)`?
choice: x | Yes: it sends 1 to 1, and that is what a homomorphism must do. | misc=hom-any-map
choice: y | No: for some moves g and h the two sides differ, because order matters. | correct
choice: z | Yes: squaring respects products in every group, as it does for numbers. | misc=order-never-matters
choice: w | No: it sends two moves to one move, and a homomorphism must be one-to-one. | misc=hom-must-be-injective
feedback: x | Sending 1 to 1 is one requirement out of two. The other is every product, and it is the one that fails here. A map that keeps the identity and scrambles products tells you nothing about the group.
feedback: y | Right. Written out, the two sides are g h g h and g g h h: they differ by swapping the middle h and g, and on the square that swap can change the result.
feedback: z | That holds when any two elements commute, as in the integers under addition or the rotations alone. The square's moves do not commute: a quarter turn then a flip differs from that flip then the quarter turn.
feedback: w | The verdict is right, the reason is not. Squaring does send different moves to the same move (every flip, done twice, is the identity), but a homomorphism may do that. This lesson's main example, the flip detector, sends four moves to 1 and is a homomorphism.
```

The second prediction is about a map that does respect products. It sends each move of the square to a number, `1` or `-1`, and the numbers are multiplied as usual: `(-1) * (-1) = 1`. The *kernel* of a homomorphism is the part of its source that it sends to the identity of its target.

```commit
id: b
kind: choice
prompt: `isFlip` sends each rotation of the square to 1 and each flip to −1, in `ℤˣ` (the integers that have an inverse: 1 and −1). What is its kernel?
choice: y | 1, the image of the identity. | misc=kernel-image-of-one
choice: z | The four flips: the moves it changes. | misc=kernel-is-what-changes
choice: x | The four rotations: everything it sends to 1. | correct
choice: w | {1, −1}: everything it can produce. | misc=kernel-is-image
feedback: x | Right. The kernel is a collection of moves, in the source, and these four are the moves the map sends to the identity of the target.
feedback: y | 1 is where the kernel goes, not what it is. The kernel lives in the source: it is the moves of the square that land on 1, and the rotations all do.
feedback: z | The flips are the moves sent to −1, the one value that is not the identity. The kernel collects the moves sent to the identity, 1.
feedback: w | That is the image, everything the map produces, and it lives in the target. The kernel is a part of the source: the moves sent to 1.
```

## LAB

:::lab proof-theater model=36-structures-and-blueprints/examples/FlipDetector caption="What you're looking at: the flip detector built as a homomorphism, then a proof that its kernel is the rotations: membership in the kernel becomes an equation, then a finite check of every move. Step with Next and Previous."
The first step is the field `map_mul'` of `isFlip`: before `decide` runs, read the statement it must check. Then step through `ker_is_rotations`. Before the `rw` step, predict what "`g` is in the kernel" turns into. Before `decide`, predict why the proof first puts `g` back into the goal with `revert`.
:::

:::reveal a
"No: for some moves g and h, (g * h) * (g * h) differs from (g * g) * (h * h), because the order of moves matters." The file `math/chapters/36-structures-and-blueprints/demos/NotAHom.lean` asks Lean to build squaring as a homomorphism, with `decide` for the proof that it respects products. Lean answers:

{{output 36-structures-and-blueprints/demos/NotAHom}}

REASON reads this message line by line, and shows one pair of moves that breaks it.
:::

:::reveal b
"The four rotations: everything it sends to 1." The LAB proves it for every move at once, in `math/chapters/36-structures-and-blueprints/examples/FlipDetector.lean`:

```lean
theorem ker_is_rotations : ∀ g : DihedralGroup 4, g ∈ isFlip.ker ↔ ∃ i, g = r i := by
```

Read it as: a move `g` is in the kernel of `isFlip` exactly when it is a rotation `r i` for some number of quarter turns `i`. The kernel is a collection of moves of the square, so it lives in the source of the map. The value 1 is in the target, and so is everything the map produces.
:::

## REASON

### The notation of this lesson

| Symbol | Read | Typed |
|---|---|---|
| `G →* H` | monoid homomorphism from G to H | `\to` then `*` |
| `A →+ B` | additive homomorphism from A to B | `\to` then `+` |
| `ℤˣ` | the units of ℤ: 1 and −1 | `\^x` after `ℤ` |
| `x ∈ S` | x is in S | `\in` |
| `⊥` | bottom: the subgroup holding only 1 | `\bot` |
| `⇑f` | f used as a plain function | Lean prints it |
| `∑ i, v i` | the sum of `v i` over every `i` | `\sum` |

### A homomorphism respects products

:::familiar math
Take two groups G and H and a function f from G to H. The function is a *homomorphism* when it respects products: f (a * b) = f a * f b for every a and b in G. On the left, multiply in G, then apply f; on the right, apply f to each, then multiply in H.
:::

The flip detector is the running example. G is the eight symmetries of the square (`DihedralGroup 4` in Mathlib, with `r i` the rotation by `i` quarter turns and `sr i` a flip). H is `ℤˣ`, read "the units of ℤ" and typed `\^x` after `ℤ`: the integers that have a multiplicative inverse, which are 1 and −1. The map sends every rotation to 1 and every flip to −1. It respects products because the moves combine the way signs do:

| first move | second move | product | values | product of the values |
|---|---|---|---|---|
| rotation | rotation | rotation | 1, 1 | 1 |
| rotation | flip | flip | 1, −1 | −1 |
| flip | rotation | flip | −1, 1 | −1 |
| flip | flip | rotation | −1, −1 | 1 |

:::fold Write something before opening: a homomorphism respects products. Must it also send 1 to 1, or is that a separate requirement?
Between groups it follows: f 1 = f (1 * 1) = f 1 * f 1, and multiplying both sides by the inverse of f 1 leaves 1 = f 1. In a monoid there may be no inverse to multiply by, which is why Mathlib's `map_one'` is a field of its own.
:::

In Lean, a homomorphism is a structure, as `MyGroup` was in {{lesson 36-01}}: a function together with proofs about it. Mathlib writes the type of homomorphisms from G to H as `G →* H`, read "monoid homomorphism from G to H" and typed `\to` then `*`. A monoid is a group without the inverses, and the same structure serves both. The example file builds the flip detector like this:

```lean
/-- `1` for a rotation, `-1` for a flip. -/
def isFlip : DihedralGroup 4 →* ℤˣ where
  toFun
    | r _ => 1
    | sr _ => -1
  map_one' := rfl
  map_mul' := by decide
```

There are three fields. `toFun` is the function, by cases on the move: `r _` matches any rotation, whatever its number of turns, and `sr _` any flip. `map_one'` is the proof that the identity goes to 1; `rfl` works because the identity is the rotation `r 0`. `map_mul'` is the proof that every product is respected; the group is finite, so `decide` checks the equation for every pair of moves, as the LAB's first step shows.

You build the field `map_mul'`; you cite the lemma {{name MonoidHom.map_mul}} (`demos/KernelCards.lean`):

```lean
/--
info: @MonoidHom.map_mul : ∀ {M : Type u_1} {N : Type u_2} [inst : MulOne M] [inst_1 : MulOne N]
  (f : M →* N) (a b : M), f (a * b) = f a * f b
-/
#guard_msgs (whitespace := lax) in
#check @MonoidHom.map_mul
```

For every homomorphism `f` and every `a` and `b`, `f (a * b) = f a * f b`. `MulOne M` asks only that `M` have a `*` and a `1`; every monoid and group has one.

### A map that is not one

Squaring keeps the identity, `1 * 1 = 1`, so its `map_one'` field is fine. Its `map_mul'` field is a statement about every pair of moves, and it is false:

:::read-the-error 36-structures-and-blueprints/demos/NotAHom
- Lean reports line {{fact 36-structures-and-blueprints/demos/NotAHom first_error_line}}: the line `map_mul' := by decide`. The `toFun` and `map_one'` lines were accepted.
- "Tactic `decide` proved that the proposition … is false": `decide` evaluated the field's statement, a claim about every pair of moves, and got `false`. This is a verdict, not "could not tell": the statement is false. It does not say which pair fails; `demos/SquaringPair.lean`, next, shows one.
- The cause is in `toFun`, not in the tactic. `x * y * (x * y)` and `x * x * (y * y)` differ by swapping the middle `y` and `x`, and on the square that swap can change the move. No proof of a false field exists, so no tactic can fill it.
- The fix: squaring is a homomorphism on a group where any two elements commute, such as the rotations alone; on the whole square, pick another map.
:::

One pair breaks it, a quarter turn `r 1` and the flip `sr 0` (`demos/SquaringPair.lean`). Lean computes both sides:

```lean
/-- info: DihedralGroup.r 0 -/
#guard_msgs in
#eval ((r 1 * sr 0) * (r 1 * sr 0) : DihedralGroup 4)
```

```lean
/-- info: DihedralGroup.r 2 -/
#guard_msgs in
#eval ((r 1 * r 1) * (sr 0 * sr 0) : DihedralGroup 4)
```

The first is the identity, the second a half turn. If you picked "it sends 1 to 1", this pair is the evidence: keeping the identity is not enough.

### The kernel

:::familiar math
The *kernel* of a homomorphism f from G to H is everything in G that f sends to the identity of H. It is a collection of elements of the source, never an element of the target.
:::

Not to be confused with Lean's kernel, the small trusted checker that rechecks every proof ({{lesson 12-05}}, if your path took it); the grader's "checked by the kernel" means that one.

:::figure I144 caption="What you're looking at: the flip detector draws an arrow from each move of the square to 1 or −1; the moves whose arrow lands on 1, the rotations, form the kernel, fenced in the source." misread="the kernel is the value 1, the image of the identity"

Mathlib writes the kernel of `f` as `f.ker`, and its card says what membership means:

```lean
/--
info: @MonoidHom.mem_ker : ∀ {G : Type u_1} [inst : Group G] {M : Type u_2} [inst_1 : MulOneClass M]
  {f : G →* M} {x : G}, x ∈ f.ker ↔ f x = 1
-/
#guard_msgs (whitespace := lax) in
#check @MonoidHom.mem_ker
```

`x ∈ f.ker` holds exactly when `f x = 1`. Where does `isFlip.ker` live? The example file asks Lean for its type:

```lean
/-- info: isFlip.ker : Subgroup (DihedralGroup 4) -/
#guard_msgs in
#check isFlip.ker
```

A `Subgroup (DihedralGroup 4)` is a *subgroup* of the square's moves: a collection of moves that contains the identity, the product of any two of its members and the inverse of each member. The kernel of every homomorphism is one.

:::fold Write something before opening: why is the kernel of every homomorphism a subgroup? Check the three requirements.
It contains 1, because f 1 = 1. If f a = 1 and f b = 1, then f (a * b) = f a * f b = 1 * 1 = 1. And if f a = 1, then f (a⁻¹) = 1, where `a⁻¹` is read "a inverse": f (a⁻¹) * f a = f (a⁻¹ * a) = f 1 = 1, and f a = 1, so f (a⁻¹) = 1.
:::

The LAB proof finds the kernel of `isFlip` in two moves. The first is the card above, used as a rewrite:

:::state 36-structures-and-blueprints/examples/FlipDetector@k2 after

Membership became an equation about one move `g`; `decide` settles closed statements only.

:::fold Write something before opening: after `revert g`, what statement does `decide` face, and why can it settle it?
`revert g` moves `g` back into the goal as "for every `g`". The statement is then closed, and it ranges over a finite type, the eight moves. `decide` checks it move by move: compute `isFlip g`, compare with 1, and compare with "is a rotation". Without `revert`, `decide` stops at the free variable `g`.
:::

### Injective exactly when the kernel is trivial

A function is *injective*, or one-to-one, when f a = f b only for a = b. For an arbitrary function you would compare every pair of inputs; for a homomorphism, the kernel alone decides.

:::paper
**Claim.** A homomorphism f from G to H is injective exactly when its kernel holds only the identity.

**Proof.** Suppose f is injective and f a = 1. Since f 1 = 1, f a = f 1, so a = 1: the kernel holds only 1.

Suppose the kernel holds only 1, and f a = f b. First, f (b⁻¹) is the inverse of f b, because f (b⁻¹) * f b = f (b⁻¹ * b) = f 1 = 1. Then f (a * b⁻¹) = f a * f (b⁻¹) = f b * f (b⁻¹) = 1, so a * b⁻¹ is in the kernel, and a * b⁻¹ = 1. Multiplying both sides by b on the right gives a = b. So f is injective. ∎
:::

The second half is where the homomorphism matters: a repeat f a = f b anywhere shows up as the element a * b⁻¹ of the kernel. So knowing what maps to 1 does say whether values repeat, for homomorphisms only. For the flip detector the repeats have a shape:

:::figure I144b caption="What you're looking at: the moves sent to 1 form the kernel K; the moves sent to −1 form s0·K, the kernel moved by one flip. Two moves share a value exactly when they share a fence." misread="a homomorphism that is not injective repeats its values at random"

Mathlib states the claim twice; `⊥` and `⇑f` are in the notation table.

```lean
/--
info: @MonoidHom.ker_eq_bot_iff : ∀ {G : Type u_1} [inst : Group G] {M : Type u_2}
  [inst_1 : MulOneClass M] (f : G →* M), f.ker = ⊥ ↔ Function.Injective ⇑f
-/
#guard_msgs (whitespace := lax) in
#check @MonoidHom.ker_eq_bot_iff
```

```lean
/--
info: @injective_iff_map_eq_one : ∀ {F : Type u_1} {G : Type u_2} {H : Type u_3} [inst : Group G]
  [inst_1 : MulOneClass H] [inst_2 : FunLike F G H] [MonoidHomClass F G H] (f : F),
  Function.Injective ⇑f ↔ ∀ (a : G), f a = 1 → a = 1
-/
#guard_msgs (whitespace := lax) in
#check @injective_iff_map_eq_one
```

In the second card, `F` is any type of maps that behave like monoid homomorphisms: `G →* H` is one such type, so you pass `isFlip` as `f`. `FunLike F G H` is what lets a value of `F` be applied to an element of `G`, and `⇑f` is that application, `f` used as a plain function. The second card avoids subgroups: f is injective exactly when every `a` with `f a = 1` is `1`. The flip detector fails it: the quarter turn `r 1` is in its kernel and is not the identity. The Core exercise turns that sentence into a proof.

### The same idea, written with `+`

Many groups are written additively: the operation is `+`, the identity `0`, the inverse of `a` is `-a`. The integers under `+` are one: Lean finds an `AddGroup ℤ` instance (`demos/AdditiveHomCards.lean`). An additive homomorphism, of type `A →+ B`, has the fields `toFun`, `map_zero'` and `map_add'`, and its kernel is everything sent to 0. An `AddCommGroup` is an additive group where `a + b = b + a`.

:::fold Write something before opening: Mathlib keeps `Group` and `AddGroup` as separate classes. What becomes of a lemma such as `mul_inv_rev` from 36-02 in an additive group?
It has an additive twin, stated with `+` and `-`. Mathlib's lemmas come in such pairs, one for each kind of notation:

```lean src=math/chapters/36-structures-and-blueprints/demos/AdditiveHomCards.lean
/--
info: @neg_add_rev : ∀ {G : Type u_1} [inst : SubtractionMonoid G] (a b : G), -(a + b) = -b + -a
-/
#guard_msgs (whitespace := lax) in
#check @neg_add_rev
```

`SubtractionMonoid` is the additive counterpart of `DivisionMonoid`, the class {{name mul_inv_rev}} asks for; every additive group is one.
:::

Two examples, where the kernel is what the map cannot see. The figure draws the checksum example's three words:

:::figure I3603 caption="What you're looking at: a sent word v, an error word e and the received word v + e, each with its parity bit; a one-bit error is seen; a two-bit error lies in the kernel and passes unseen." misread="a check that passes means the data arrived unchanged"

:::two-handed code name="the checksum example"
A byte is eight bits; `examples/Checksum.lean` models a word as `Fin 8 → ZMod 2`, a bit `0` or `1` for each position 0 to 7. Adding two words adds them bit by bit with `1 + 1 = 0`, which is XOR. The parity bit is the sum of the eight bits:

```lean
/-- The parity bit of a word: the sum of its eight bits, modulo 2. -/
def parity : (Fin 8 → ZMod 2) →+ ZMod 2 where
  toFun v := ∑ i, v i
  map_zero' := by simp
  map_add' v w := Finset.sum_add_distrib
```

`∑ i, v i` adds the eight bits. In `map_add' v w := …`, `v` and `w` name the field's two words; the proof is the library fact that a sum of sums splits (`Finset.sum_add_distrib`). A transmission error is a word `e` of flipped bits, and the receiver gets `v + e`. Every additive homomorphism respects sums:

```lean
/--
info: @map_add : ∀ {M : Type u_1} {N : Type u_2} {F : Type u_3} [inst : Add M] [inst_1 : Add N]
  [inst_2 : FunLike F M N] [AddHomClass F M N] (f : F) (x y : M), f (x + y) = f x + f y
-/
#guard_msgs (whitespace := lax) in
#check @map_add
```

So `parity (v + e) = parity v + parity e`: the check notices `e` exactly when `parity e ≠ 0`, and an error in the kernel is invisible. `twoFlips` flips bits 0 and 3; in `parity_blind`, after `rw [map_add]`, Lean shows {{goals 36-structures-and-blueprints/examples/Checksum@b1}}, and `twoFlips_unseen` (by `decide`) gives `parity twoFlips = 0`. `oneFlip` flips one bit, and `oneFlip_seen` shows it is seen.
:::

:::two-handed math name="the determinant example"
The determinant sends each invertible n × n matrix to a nonzero number, and det (AB) = det A · det B: a homomorphism from invertible matrices to nonzero numbers, both under multiplication. Its kernel is the matrices of determinant 1, the ones that preserve volume, and a determinant cannot tell A from A · S when S is in the kernel. This example stays on paper.
:::

:::fold Write something before opening: a 12-hour clock reads an integer by its remainder. Does that reading respect addition, and which integers does it send to 0?
It does: reading the sum of two integers gives the sum of their readings. Mathlib packages the reading as `Int.castAddHom (ZMod 12) : ℤ →+ ZMod 12`, and its kernel is the multiples of 12 (`clock_ker` in `examples/ClockHom.lean`):

```lean src=math/chapters/36-structures-and-blueprints/examples/ClockHom.lean
theorem clock_ker (n : ℤ) : Int.castAddHom (ZMod 12) n = 0 ↔ (12 : ℤ) ∣ n := by
```

`a ∣ b` is read "a divides b" and typed `\mid`. The proof rewrites with `Int.coe_castAddHom`, which says the homomorphism is the cast `↑n` (`n` read in another type), and then cites this card from `demos/AdditiveHomCards.lean`:

```lean src=math/chapters/36-structures-and-blueprints/demos/AdditiveHomCards.lean
/--
info: ZMod.intCast_zmod_eq_zero_iff_dvd : ∀ (a : ℤ) (b : ℕ), ↑a = 0 ↔ ↑b ∣ a
-/
#guard_msgs (whitespace := lax) in
#check @ZMod.intCast_zmod_eq_zero_iff_dvd
```

So two integers read the same on the clock exactly when 12 divides their difference: the textbook congruence, and the subject of `36-mx`.
:::

### `abel`: bookkeeping in additive commutative groups

Is doubling, x ↦ x + x, an additive homomorphism? Its `map_add'` field asks for pure rearranging:

:::state 36-structures-and-blueprints/examples/ClockHom@d1 before

{{tactic abel}} proves such identities of sums and whole-number multiples in an `AddCommMonoid`, and also of differences and negatives in an `AddCommGroup`, by rewriting both sides into one normal form and comparing; it closes this goal in one line. Its limit (`demos/AbelTerritory.lean`):

```lean
theorem cancel_first {A : Type} [AddCommGroup A] (a b : A) : a + b - a = b := by
  abel
```

```lean
/-- error: `abel_nf` made no progress on the goal -/
#guard_msgs in
example {A : Type} [AddGroup A] (a b : A) : a + b - a = b := by
  abel
```

In an `AddGroup` addition need not commute and `abel` refuses. Like `ring` in {{lesson 36-02}}, a failed `abel` falls back to its normalising form, `abel_nf`, which the message names. `CONCEPTS.md` tabulates the chapter's four tactics.

:::not-proved
`ker_is_rotations` is about one map on one group: the eight moves of a square, settled by `decide`, whose proof is checked by Lean's kernel (its proof checker), which evaluates `isFlip` on each move again. It says nothing about the symmetries of a pentagon or a cube. The Mathlib cards are trusted as Mathlib proves them. The checksum example checks `twoFlips` alone; that parity misses every even number of flips follows from its definition, since `parity e` is the number of flipped bits modulo 2; nothing here models how often such errors happen. Axioms of `examples/FlipDetector.lean`: {{fact 36-structures-and-blueprints/examples/FlipDetector axioms}}.
:::

:::from-code
You already use maps that respect an operation. A checksum of a concatenation that combines the checksums of the parts, the length of two lists joined (`length (xs ++ ys) = length xs + length ys`), a hash into a group that lets you update a digest incrementally: each is a homomorphism. Its kernel is exactly what it cannot tell apart from "nothing changed", which is why a checksum's kernel is the first question to ask about it.
:::

:::from-math
The kernel of a homomorphism is a *normal* subgroup, closed under conjugation g k g⁻¹, and Mathlib proves it once for every homomorphism:

```lean src=math/chapters/36-structures-and-blueprints/demos/KernelCards.lean
/--
info: @MonoidHom.normal_ker : ∀ {G : Type u_1} [inst : Group G] {M : Type u_2} [inst_1 : MulOneClass M] (f : G →* M),
  f.ker.Normal
-/
#guard_msgs (whitespace := lax) in
#check @MonoidHom.normal_ker
```

That lets G be divided by the kernel, and the first isomorphism theorem (`QuotientGroup.quotientKerEquivRange`) says the quotient is isomorphic to the image: the square's moves divided by the rotations is a group of two elements, matching {1, −1}. This lesson proves neither.
:::

## IN YOUR EDITOR

Open `math/chapters/36-structures-and-blueprints/examples/FlipDetector.lean` and put the cursor at the end of the `rw [MonoidHom.mem_ker]` line (line {{fact 36-structures-and-blueprints/examples/FlipDetector#k2 line}}). The Infoview shows:

:::state 36-structures-and-blueprints/examples/FlipDetector@k2 after

The goal says nothing about kernels any more: it is an equation about `isFlip g`. Move the cursor one line down, after `revert g`: the move `g` is gone from the context and back in the goal as "for every `g`".

Then check this lesson's items from the repository root:

```sh
./prove check 36-03
```

Each exercise reports starter state until you fill its gaps; the read-the-error item reports which questions have no answer yet. To check the worked file on its own, run `./prove check math/chapters/36-structures-and-blueprints/examples/FlipDetector.lean`. You should see:

:::expected 36-structures-and-blueprints/examples/FlipDetector

## PRACTICE

**Warm-up** (`36-03-ex1`): prove that every rotation lies in the kernel of the flip detector, then that doubling respects addition, with `abel`.

**Core** (`36-03-ex2`): state a helper, an element of the kernel other than the identity, prove it, and use it to show that the flip detector is not injective.

**Read the error** (`36-03-st`, off the clock): read why squaring is refused as a homomorphism, and decide whether it would be accepted on the rotations alone.

:::exercises

## EXPLAIN IT

Open `math/chapters/36-structures-and-blueprints/NOTES.md` (run `./prove notes 36` first if it does not exist yet) and answer the three prompts under 36-03, about your Core proof `not_injective`:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

Compare your answers with "36-03 check your explanation" in `math/chapters/36-structures-and-blueprints/HINTS.md`.

## CARDS

```card
id: 36-03-a
q: What is the kernel of a homomorphism, and where does it live?
a: Everything the homomorphism sends to 1; a subgroup of the source.
```

```card
id: 36-03-b
q: When is a homomorphism injective?
a: Exactly when its kernel is trivial: f a = f b means a * b⁻¹ is sent to 1.
```
