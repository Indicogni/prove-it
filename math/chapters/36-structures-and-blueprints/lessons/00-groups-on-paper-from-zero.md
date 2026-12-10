---
id: 36-00
title: Groups on paper, from zero
minutes: 41
track: core
branch: math
lane: first-time
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: software
lab: none
figures: [I163, I3601, I112]
recall: [02-05-b, 33-04-a, 34-01-a]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, each with a job here; if a card's Lean wording is unfamiliar, read its answer and move on, because this lesson writes no Lean. Two of them ({{lesson 02-05}}, {{lesson 33-04}}) are about remainders: a number can stand for its remainder after division, so 7 counts as 3 modulo 4. Today you multiply remainders modulo 4 and find that a tidy multiplication table is not always a group. The third ({{lesson 34-01}}) is about the size of a finite collection, counted with each element once; the size of a group, and of the pieces inside it, is what Lagrange's theorem is about.

This lesson has no Lean to write. It teaches on paper the mathematics that chapter 36 turns into Lean: groups, subgroups, maps that respect products, cosets and Lagrange's theorem, all on one object you can hold in your hand, a paper square. If you studied groups in a course, the two predictions tell you whether you can go straight to {{lesson 36-01}}.

## COMMIT

Why care? Groups are the mathematics of moves that can be undone: the symmetries of a shape, the twists of a Rubik's cube, the hours of a clock, where 9 o'clock plus 5 hours is 2 o'clock. Solving x + 3 = 5 is a group move: you undo the + 3 by adding −3 to both sides. Maps that respect combining compare two such systems ({{lesson 36-03}}). In programs, the same laws make a chunked fold correct and undo cheap (the box "From code" at the end of REASON).

Picture a square hole cut in a sheet of card, and a paper square that fits it.

```commit
id: a
kind: number
prompt: Lift the paper square out of its hole and put it back so that it fits again. Count the different moves that do this, leaving it alone included. Two moves are the same when every corner ends in the same place.
answer: {{fact 36-structures-and-blueprints/demos/SquareMoves#moves eval}}
exact: true
band: exact | Right: four rotations and four flips. The LAB names them.
band: =4 | You counted the rotations. You may also turn the square over before you put it back: the four flips fit too (figure I3601, in REASON). | misc=rotations-only
band: =24 | 24 is the number of ways to put four corners in order, but most of those orders tear the paper. A rigid move keeps neighbouring corners neighbours, so corner 1 and corner 3 never end up side by side. | misc=every-arrangement
band: low | Too few. The quarter turn, the half turn and the three-quarter turn all fit, so does leaving the square alone, and there are more moves once you turn it over. | misc=rotations-only
band: high | Too many. A rigid move keeps neighbouring corners neighbours: once you know where corner 1 lands and whether the square was turned over, every other corner is forced. | misc=every-arrangement
band: other | If you said 6, you found the flips across the horizontal and the vertical line and missed the two diagonals. If you said 7, you left out "leave it alone", which the question counts. Corner 1 has four places to go, and the square can land face up or face down: four times two.
```

The word *group* names a set with a way to combine its elements that obeys a short list of laws. REASON gives the whole list. One law you can judge already is *undo*: for each a, some b with b * a = 1.

```commit
id: b
kind: choice
prompt: Multiply remainders modulo 4: 2 * 3 = 6, which leaves 2. On 0, 1, 2, 3 this multiplication is associative, and 1 is an identity: 1 * a = a. Is it a group?
choice: y | No: some value has no inverse; no b gives b * 2 = 1. | correct
choice: x | Yes: it is associative, has an identity, and every product is again 0, 1, 2 or 3. | misc=identity-enough
choice: z | Yes: 3 * 3 leaves 1, so 3 is its own inverse, and the other values work the same way. | misc=identity-enough
choice: w | No: 0 * a = 0 for every a, so 0 breaks the identity law. | misc=zero-breaks-identity
feedback: x | Those are closure and two of the three laws. The third law asks every element for an inverse: some b with b * a = 1. For a = 2 the products b * 2 are 0, 2, 0, 2, and none of them is 1.
feedback: y | Right. One element without an inverse is enough, and here there are two: 0 and 2.
feedback: z | 3 is its own inverse, since 9 leaves 1. "The others work the same way" is where it breaks: b * 2 is always 0 or 2, and b * 0 is always 0. Checking some elements is not checking all of them.
feedback: w | The verdict is right, the reason is not. The identity law asks for one element e with e * a = a for every a, and 1 is such an element; the law says nothing about 0. What 0 breaks is the inverse law: b * 0 is 0 for every b, never 1.
```

## LAB

A paper activity, about ten minutes. You need paper, scissors and a pen.

**What you're looking at:** a paper model of the square's moves. You name each move by where the corners land, then fill one row and one column of the table that says what two moves make together.

1. Cut out a paper square. Number its corners 1, 2, 3, 4 counterclockwise, starting at the top right. Turn it over and write each number again behind the same corner, so a flipped square still shows its numbers.
2. Trace its outline on a sheet: this is the hole. Write the positions 1, 2, 3, 4 beside the outline's corners, in the same places. On the sheet, not on the square, draw a line across the outline's middle, left to right: the horizontal axis. It stays put while the square moves.
3. The moves. `r1` turns the square a quarter turn counterclockwise; `r2` and `r3` turn it two and three quarter turns; `r0` leaves it alone. `s0` flips it over across the sheet's horizontal line, so top and bottom swap. `s0` always flips across that line on the sheet, wherever the square's own markings have moved to. The other flips are defined by a rule: `s1` is "first `r1`, then `s0`", `s2` is "first `r2`, then `s0`", `s3` is "first `r3`, then `s0`".
4. Do each move starting from the home position, then read the corner numbers at positions 1, 2, 3, 4. That reading is the move's fingerprint. Check yours against this table:

| Move | Fingerprint | Move | Fingerprint |
|---|---|---|---|
| `r0` | 1 2 3 4 | `s0` | 4 3 2 1 |
| `r1` | 4 1 2 3 | `s1` | 3 2 1 4 |
| `r2` | 3 4 1 2 | `s2` | 2 1 4 3 |
| `r3` | 2 3 4 1 | `s3` | 1 4 3 2 |

5. Write `a * b` for "first `b`, then `a`". Fill the row of `r1`: for each move `x`, do `x`, then `r1`, read the fingerprint, and look up which move has it. Then fill the column of `s0`: for each `x`, do `s0` first, then `x`. Copy these two grids onto your paper:

| `r1 * x` for `x` = | `r0` | `r1` | `r2` | `r3` | `s0` | `s1` | `s2` | `s3` |
|---|---|---|---|---|---|---|---|---|
| move | ? | ? | ? | ? | ? | ? | ? | ? |

| `x * s0` for `x` = | `r0` | `r1` | `r2` | `r3` | `s0` | `s1` | `s2` | `s3` |
|---|---|---|---|---|---|---|---|---|
| move | ? | ? | ? | ? | ? | ? | ? | ? |

No paper at hand? Compose fingerprints by lookup instead. For `a * b`, take each position p from 1 to 4: read the number q that `a`'s fingerprint has at position p, then read `b`'s fingerprint at position q. The four numbers you read are the fingerprint of `a * b`. For `r2 * r1`: `r2` has 3 at position 1, and `r1` has 2 at position 3, so `r2 * r1` starts with 2; the other positions give 3, 4, 1, and 2 3 4 1 is the fingerprint of `r3`.

Two entries are worth a second look: `r1 * s0` and `s0 * r1`. Lean computes both in `math/chapters/36-structures-and-blueprints/demos/SquareMoves.lean`, where Mathlib's `DihedralGroup 4` is the group of the square's moves, `r 1` is your `r1` and `sr 0` is your `s0`:

```lean
/-- info: DihedralGroup.sr 3 -/
#guard_msgs in
#eval (r 1 * sr 0 : DihedralGroup 4)

/-- info: DihedralGroup.sr 1 -/
#guard_msgs in
#eval (sr 0 * r 1 : DihedralGroup 4)
```

`#eval` computes the product; the comment above it is Lean's answer, `sr 3` and `sr 1`, which is `s3` and `s1` on paper. `#guard_msgs` makes the file fail to build if the answer ever changes, so what you read here is what Lean printed. The same two moves, in the two orders, give two different flips. Compare with your row and your column.

:::reveal a
{{fact 36-structures-and-blueprints/demos/SquareMoves#moves eval}}: the four rotations and the four flips of the fingerprint table, and no two share a fingerprint. Why no more: a rigid move keeps neighbouring corners neighbours, so once corner 1 has a place (four choices) and the square lies face up or face down (two choices), every other corner is forced. Lean counts the elements of `DihedralGroup 4` on the `#eval` line that IN YOUR EDITOR points to.

**Placement.** If you answered both predictions correctly, each at 90 % confidence or more, and can say why `r1 * s0` and `s0 * r1` differ, you know this lesson's material: do the read-the-proof item `36-00-st` and go on to {{lesson 36-01}}. Otherwise stay; REASON builds every idea from zero.
:::

:::reveal b
"No: some value has no inverse; no b gives b * 2 = 1." The products b * 2, for b = 0, 1, 2, 3, are 0, 2, 0, 2: no 1 among them. Associativity, an identity and closure are not enough; a group also needs an inverse for every element. REASON shows the table and Lean's verdict on it.
:::

## REASON

### A symmetry is a move, not a picture

If you said 4, you kept the square face up; if 24, you counted every order of four corners. Both read a symmetry as a picture instead of a move.

A *symmetry* of the square is a move that lifts it and puts it back on its own outline. The outline looks the same before and after; what changes is where each corner went.

:::figure I3601 caption="What you're looking at: the square with its corners numbered, the quarter turn r1, the four flip axes, and two moves, r1 and s0, each drawn as a before and an after with the same outline." misread="a symmetry is a picture of the square, not a move of it"

There are {{fact 36-structures-and-blueprints/demos/SquareMoves#moves eval}}: the rotations `r0` to `r3` and the flips `s0` to `s3`. The rule "`s_k` is first `r_k`, then `s0`" makes each `s_k` the flip across one axis of the figure (`r_k` is read "r-sub-k").

Treat a move as a function: each point of the square goes to where it lands. Doing `b` and then `a` sends x to a(b(x)), the *composition* a ∘ b, read "a after b". This course writes it `a * b`, read "a times b": **first `b`, then `a`**, the order of composition and the order Mathlib uses.

### Moves combine: the Cayley table

Do one symmetry, then another: the square is back on its outline, so the result is again one of the moves. Combining never leads outside the set: that is *closure*.

A *Cayley table* lists every product: the entry in row `a` and column `b` is `a * b`. Four rules compute every entry. Write `r_i` for the rotation by i quarter turns and `s_i` for the flip `s0` done after `r_i`, so the indices count quarter turns, modulo 4 (4 counts as 0, −1 as 3):

- `r_i * r_j = r_(i + j)`: quarter turns add up;
- `r_i * s_j = s_(j − i)`;
- `s_i * r_j = s_(i + j)`;
- `s_i * s_j = r_(j − i)`: two flips make a rotation.

Check the second rule on the LAB's pair: `r1 * s0` is `s_(0 − 1)`, which is `s3`, as Lean said. The deeper box derives all four rules from one fact about mirrors.

Here is the square's table. Four cells are left for you: they are the Warm-up, `36-00-ex1`.

| `a * b` | `r0` | `r1` | `r2` | `r3` | `s0` | `s1` | `s2` | `s3` |
|---|---|---|---|---|---|---|---|---|
| **`r0`** | `r0` | `r1` | `r2` | `r3` | `s0` | `s1` | `s2` | `s3` |
| **`r1`** | `r1` | `r2` | `r3` | `r0` | `s3` | `s0` | `s1` | `s2` |
| **`r2`** | `r2` | `r3` | `r0` | `r1` | `s2` | ? | `s0` | `s1` |
| **`r3`** | `r3` | `r0` | `r1` | `r2` | `s1` | `s2` | `s3` | `s0` |
| **`s0`** | `s0` | `s1` | `s2` | `s3` | `r0` | `r1` | ? | `r3` |
| **`s1`** | `s1` | `s2` | `s3` | `s0` | `r3` | `r0` | `r1` | `r2` |
| **`s2`** | `s2` | `s3` | `s0` | `s1` | `r2` | ? | `r0` | `r1` |
| **`s3`** | `s3` | ? | `s1` | `s2` | `r1` | `r2` | `r3` | `r0` |

The row is the move done second, the column the move done first. Every row holds each move once, like a sudoku: `a * b = a * b'` gives `b = b'` by cancelling `a` on the left, which the read-the-proof item `36-00-st` proves. Every column does too, by the same argument with `a` cancelled on the right. And the table is not symmetric across its diagonal: row `r1`, column `s0` holds `s3`, while row `s0`, column `r1` holds `s1`, the two products of the LAB. Order matters. The demo checks every pair at once:

```lean
theorem order_matters : ¬ ∀ a b : DihedralGroup 4, a * b = b * a := by
  decide
```

`¬` is read "not" and `∀ a b` "for all a and b": not every pair commutes. `decide` settles a claim about finitely many values by trying them all. A group in which every pair commutes is *commutative*, or *abelian*; the laws below never ask for it.

### The laws, and why each one is there

:::familiar math
A *group* is a set G with an operation `*` that takes two elements of G to an element of G (closure), such that:

1. **associativity**: `(a * b) * c = a * (b * c)` for all a, b, c;
2. **identity**: there is an element `1`, read "one", with `1 * a = a` and `a * 1 = a` for every a;
3. **inverses**: every a has an element `a⁻¹`, read "a inverse" (typed `\inv` or `\-1`), with `a⁻¹ * a = 1` and `a * a⁻¹ = 1`.

So a group is closure plus three laws.
:::

Each law has a reason on the square. **Associativity**: both sides mean "first c, then b, then a", so a long product may be computed in any grouping. **Identity**: `r0`, the move that does nothing, plays the part of `1`. **Inverses**: every move can be undone: `r1` by `r3`, `r2` by itself, every flip by itself; so `g * x = h` gives `x = g⁻¹ * h`. Associativity and an identity without inverses make a *monoid*: strings under concatenation, where nothing undoes `"abc"`.

### A table with an identity is not always a group

Now the table of commit b, beside the rotations alone.

:::figure I163 caption="What you're looking at: two tables read row a, column b, entry a * b. Left, the rotations, each in every row once. Right, multiplication modulo 4, whose rows 0 and 2 contain no 1." misread="every table with an identity is a group"

Row 1 copies the top row, so 1 is an identity; rows 0 and 2 never reach 1. `demos/NotAGroupTable.lean` hands Lean both claims in `ZMod 4`, `one_is_identity` and `every_value_has_inverse`.

:::read-the-error 36-structures-and-blueprints/demos/NotAGroupTable
- Lean reports on line {{fact 36-structures-and-blueprints/demos/NotAGroupTable first_error_line}}, at the `decide` of `every_value_has_inverse`. `one_is_identity` gets no message: Lean accepted it.
- "`decide` proved that the proposition … is false": `decide` tried every value and found the claim false. `∀ (a : ZMod 4), ∃ b, b * a = 1` reads "for every a in `ZMod 4` there is a b with b * a = 1".
- The cause is the claim, not the proof: 0 and 2 have no inverse (figure I163). No tactic could prove it.
- The fix is a different set: keep only 1 and 3, the *units* modulo 4, the remainders with an inverse. 3 * 3 leaves 1, so it is a group; {{lesson 36-04}} uses groups of units.
:::

:::two-handed code name="the XOR example"
Bytes under XOR, written x ⊕ y here. C-like languages write it `x ^ y`, which is not the power `^` that Lean uses from {{lesson 36-02}} on. A bit of x ⊕ y is 1 when one input bit is 1 and the other 0. XOR of two bytes is a byte. It is associative: bit by bit, (x ⊕ y) ⊕ z and x ⊕ (y ⊕ z) are 1 when an odd number of the three bits are 1. The identity is `0x00`, and every byte is its own inverse: x ⊕ x = `0x00`. So the 256 bytes form a group, the one behind parity bits, which {{lesson 36-03}} returns to.
:::

:::two-handed math name="the integers example"
The integers ℤ under addition form a group: sums of integers are integers, addition is associative, 0 is the identity, and the inverse of a is −a. The natural numbers ℕ = {0, 1, 2, …} under addition do not: closed, associative, with identity 0, but no natural number n has n + 1 = 0, so 1 has no inverse.
:::

### Subgroups

:::familiar math
A *subgroup* of a group G is a subset H that is a group under the same operation. Associativity comes for free from G, so three checks remain: `1` is in H; the product of two elements of H is in H; the inverse of an element of H is in H.
:::

The rotations form a subgroup: rotations combine and undo to rotations. So do {`r0`, `r2`} and {`r0`, `s0`}, since `r2 * r2 = r0` and `s0 * s0 = r0`. The set {`r0`, `r1`} is not one, although it contains the identity: `r1 * r1 = r2` lies outside it.

:::fold Write something before opening: {r0, s0, s1} contains the identity, and each flip undoes itself. Is it a subgroup?
No. It is not closed: `s0 * s1 = r1` and `s1 * s0 = r3` (rule `s_i * s_j = r_(j − i)`), and neither is in the set. Each element having its inverse inside the set is one check of three; closure under products is another, and it fails here.
:::

### Maps that respect products

Send every rotation to +1 and every flip to −1; the numbers +1 and −1 under multiplication form a group. This map f *respects products*: f(a * b) = f(a) · f(b) for all moves a and b. A flip after a flip is a rotation, and (−1)(−1) = +1; a flip and a rotation give a flip, and (+1)(−1) = −1. A map between groups that respects products is a *homomorphism*. The elements it sends to the identity form its *kernel*: here the rotations, a subgroup again. {{lesson 36-03}} writes this map in Lean.

### Cosets and Lagrange's theorem

Multiply the subgroup H = {`r0`, `r2`} on the left by a move g. The result, gH = {g * h : h in H}, read "all products g * h, one for each h in H", is a *left coset* of H. By the product rules:

| g | gH |
|---|---|
| `r0` or `r2` | {`r0`, `r2`} |
| `r1` or `r3` | {`r1`, `r3`} |
| `s0` or `s2` | {`s0`, `s2`} |
| `s1` or `s3` | {`s1`, `s3`} |

:::figure I112 caption="What you're looking at: r1·H worked out, then the eight moves cut into the left cosets of H = {r0, r2}, then of the rotations R. Each fence is one coset, named once per element: r1·H = r3·H." misread="cosets overlap"

The cosets never overlap, together they hold every move, and each has as many elements as H. Write |G|, read "the size of G", for the number of elements of a finite group G. Then |G| is the number of cosets times |H|, so |H| divides |G|.

**Lagrange's theorem.** In a finite group G, the size of every subgroup divides |G|.

So a subgroup of the square has 1, 2, 4 or 8 elements, never 3, 5, 6 or 7. {{lesson 36-04}} uses the theorem in Lean.

:::fold Write something before opening: 6 divides 12. Must every group of 12 elements have a subgroup with 6?
No. The converse is not part of the theorem: a divisor of |G| need not be the size of any subgroup. The square cannot show this, since it has subgroups of sizes 1, 2, 4 and 8. The standard example is A4, the 12 rotations of a regular tetrahedron: it has no subgroup with 6 elements.
:::

:::paper
**Lagrange's theorem.** Let H be a subgroup of a finite group G.

*Cancellation*, used in step 1: if g * h = g * h', then h = 1 * h = (g⁻¹ * g) * h = g⁻¹ * (g * h) = g⁻¹ * (g * h') = (g⁻¹ * g) * h' = 1 * h' = h'.

1. Every coset gH has |H| elements: the map h ↦ g * h reaches all of gH, and it never sends two elements of H to one, by cancellation.
2. Every g lies in a coset, namely gH, since g = g * 1 and 1 is in H.
3. Two cosets aH and bH are equal or disjoint. Suppose x = a * h₁ = b * h₂ lies in both. Multiply both sides of a * h₁ = b * h₂ on the right by h₁⁻¹ and regroup:

   a = a * (h₁ * h₁⁻¹) = (a * h₁) * h₁⁻¹ = (b * h₂) * h₁⁻¹ = b * (h₂ * h₁⁻¹).

   Then, for every h in H, by associativity:

   a * h = (b * (h₂ * h₁⁻¹)) * h = b * ((h₂ * h₁⁻¹) * h),

   and (h₂ * h₁⁻¹) * h is in H, because H is closed under products and inverses. So every element a * h of aH is in bH, and by the same argument with a and b swapped, bH is inside aH.

So the cosets cut G into disjoint pieces of |H| elements each, and |H| divides |G|.

**The identity is unique.** Suppose an element e acts like the identity on the left: e * a = a for every a. Take a = 1: e * 1 = 1. The identity law with a = e says e * 1 = e. So e = e * 1 = 1.
:::

:::not-proved
A table checked by hand covers the products you checked, and a slip in one cell goes unnoticed. Lean's `decide` checked claims about two finite tables, the remainders modulo 4 and the square's moves, and nothing about groups in general. Lagrange's theorem shown on one subgroup is an example; the paper proof covers every finite group, and you checked it, not a machine. Nothing here touches Lean's definition of a group yet: {{lesson 36-01}} writes one.
:::

:::deeper
**Which order is first?** Books differ. Many write a * b for "a after b", as here; others write functions on the right of their argument and read a * b as "first a, then b". Under that convention every product in this lesson reverses, and `r1 * s0` would be `s1`. Mathlib's `DihedralGroup n` is defined by the four product rules, not by a picture; this lesson's paper names are matched to it through the rule "`s_k` is first `r_k`, then `s0`", which the demo checks for every k:

```lean
/-- `sr k` is "rotate by `k` quarter turns, then flip with `sr 0`". -/
theorem flip_after_turn (k : ZMod 4) : (sr k : DihedralGroup 4) = sr 0 * r k := by
  rw [sr_mul_r, zero_add]
```

**Where the rules come from.** One fact does the work: a turn seen in a mirror runs the other way, `s0 * r_i * s0 = r_(−i)`. Then `s_i * r_j = s0 * r_i * r_j = s_(i + j)`; `r_i * s_j = r_i * s0 * r_j = s0 * r_(−i) * r_j = s_(j − i)`; and `s_i * s_j = s0 * r_i * s0 * r_j = r_(−i) * r_j = r_(j − i)`.
:::

:::from-code
A group is a "monoid with undo". A checksum is a map that respects combining, the kind {{lesson 36-03}} builds. Associativity is what lets a reduce run on chunks in parallel and merge the partial results in any grouping. The identity is the starting value of the reduce. The inverse is what lets you take a value back out: a running XOR or a rolling sum removes the element that leaves the window without recomputing the rest. {{lesson 36-01}} writes this interface as a Lean `class`, with the laws as fields that must be proved.
:::

:::from-math
The square's group is the dihedral group of order 8, written D₄ by geometers and D₈ in some algebra books, with the presentation ⟨r, s | r⁴ = s² = 1, s r s = r⁻¹⟩. Mathlib's `DihedralGroup 4` indexes both families by `ZMod 4`: `r i` and `sr i`. Lagrange's 1770–71 work on equations counted the values a polynomial takes when its variables are permuted, a forerunner of the theorem; the form for abstract groups came with the nineteenth-century theory of groups.
:::

## IN YOUR EDITOR

Open `math/chapters/36-structures-and-blueprints/demos/SquareMoves.lean` and put the cursor on line {{fact 36-structures-and-blueprints/demos/SquareMoves#moves line}}:

```lean
#eval Fintype.card (DihedralGroup 4) -- @at moves
```

The Infoview shows {{fact 36-structures-and-blueprints/demos/SquareMoves#moves eval}}, the number of elements of `DihedralGroup 4`, which answers commit a. Move the cursor to the `decide` under `order_matters`: no error, so Lean checked every pair. Then check the whole demo from the repository root:

```sh
./prove check math/chapters/36-structures-and-blueprints/demos/SquareMoves.lean
```

You should see:

:::expected 36-structures-and-blueprints/demos/SquareMoves

"goal met: pass" says every claim in the file was checked, with no `sorry`. Then check this lesson's answer files:

```sh
./prove check 36-00
```

Before you write anything, each item reports its starter state and names its unanswered questions. Once every answer is in, an item whose answers are all right reports "goal met"; a wrong answer is named with a hint and a link to this lesson, never with the answer.

## PRACTICE

**Warm-up** (`36-00-ex1`): fill the four empty cells of the square's table.

**Core** (`36-00-ex2`): decide for six sets with an operation whether each is a group, and if not, which check fails first: closure, or one of the three laws.

**Read the proof** (`36-00-st`, off the clock): name the law behind each move of a paper proof that you can cancel on the left.

**Paper** (off the clock): the two proofs in the "On paper" box of REASON. Check your understanding against "36-00 check your explanation" in `math/chapters/36-structures-and-blueprints/HINTS.md`.

:::exercises

## EXPLAIN IT

Open `math/chapters/36-structures-and-blueprints/NOTES.md` (run `./prove notes 36` first if it does not exist yet) and answer the three prompts under 36-00, about the paper proof that the identity is unique:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

Compare your answers with "36-00 check your explanation" in `math/chapters/36-structures-and-blueprints/HINTS.md`.

## CARDS

```card
id: 36-00-a
q: For the square's symmetries, what does a * b mean, and does the order matter?
a: First b, then a. Order matters: a quarter turn then a flip differs from that flip then the quarter turn.
```

```card
id: 36-00-b
q: Multiplication modulo 4 has an identity and is associative. Why is it not a group?
a: Nothing times 2 gives 1, and nothing times 0 does: a group needs an inverse for every element.
```
