---
id: 36-04
title: Subgroups and Lagrange as a tool
minutes: 40
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: ["ˣ", Subgroup, Nat.card, Subgroup.card_subgroup_dvd_card, Subgroup.card_mul_index, pow_card_eq_one, ZMod.card_units]
requires: []
lens: both
lab: proof-theater
lab_model: 36-structures-and-blueprints/examples/LagrangeTool
figures: [I112, I3604]
recall: [36-03-a, 33-05-a, 34-01-a]
skills: [search, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, and each has a job here. The kernel of a homomorphism ({{lesson 36-03}}) is a subgroup that Mathlib hands you without a single closure proof; today you see why. Fermat's little theorem with its instance `[Fact (Nat.Prime p)]` ({{lesson 33-05}}) comes back as a corollary of a theorem about every finite group. And a `Finset` holds each element once ({{lesson 34-01}}): one of Lean's two ideas of "the size of a type" needs such a `Finset` of all its elements, and today instance search finds none.

The lesson works in Mathlib's `DihedralGroup 4`, the eight symmetries of a square: `r i` is the rotation by `i` quarter turns counterclockwise, and `sr i` is a flip, `sr 0` across the horizontal axis and `sr i` the move "first `r i`, then `sr 0`", with `i` counted modulo 4. Products read right to left: `a * b` is "first `b`, then `a`". If you took {{lesson 36-00}}, these are its paper moves `r_i` and `s_i` (figure I3601 there).

## COMMIT

On paper, |G| is read "the size of G": the number of elements of a finite group G. A *subgroup* of G is a part of G that is a group under the same operation: it contains the identity, the product of any two of its members and the inverse of each member. **Lagrange's theorem** relates the two sizes.

```commit
id: a
kind: choice
prompt: Lagrange's theorem: in a finite group, the size of every subgroup divides the size of the group. The square has eight symmetries. What follows from Lagrange's theorem alone? (`g ^ n` is g to the power n: n copies of g multiplied.)
choice: y | There is a subgroup with four elements, because 4 divides 8. | misc=lagrange-converse
choice: z | Every set of four moves that contains r0 is a subgroup. | misc=subgroup-any-subset
choice: w | For every move g, the first n with g ^ n = 1 is 8. | misc=order-equals-size
choice: x | No subgroup has exactly three elements. | correct
feedback: x | Right. A subgroup with three elements would need 3 to divide 8, and it does not. Lagrange's theorem says this about every subgroup at once, without listing any of them.
feedback: y | The square does have such subgroups, the four rotations for one. But that comes from finding them, not from Lagrange's theorem. The theorem runs one way only: from a subgroup to a divisor, never from a divisor to a subgroup.
feedback: z | Containing the identity is one of three requirements. The set {r0, r1, r2, s0} has four moves and contains r0, yet r1 * r2 = r3 lies outside it, so it is not closed under products.
feedback: w | Lagrange's theorem is about sizes of subgroups. REASON turns it into a fact about powers: g ^ 8 = 1 for every move. Often a smaller power already gives 1 (r2 * r2 = r0; every flip done twice is r0). The first such power, the order of g, is defined below.
```

The second prediction is about two ways Lean measures a size. `Fintype.card α` is the number of elements of a type `α` that comes with a `Fintype` instance, a `Finset` of all its elements; `Nat.card α` is defined for every type.

```commit
id: b
kind: choice
prompt: Mathlib states Lagrange's theorem with `Nat.card`. A teammate states it with `Fintype.card` for a subgroup `H` of a finite group, and cites Mathlib's `Subgroup.card_subgroup_dvd_card` as the proof. What happens?
choice: y | Lean stops: instance search finds no `Fintype` instance for the subgroup. | correct
choice: x | It compiles: Fintype.card and Nat.card are the same size. | misc=fintype-nat-card-same
choice: z | It compiles, because every subgroup of a finite group is finite. | misc=fintype-nat-card-same
choice: w | Lean stops: `Fintype.card` needs a type, and a subgroup is a set. | misc=subgroup-not-a-type
feedback: y | Right. Lean stops before it reads the proof: the statement itself needs the instance.
feedback: x | When both are defined they agree, and Mathlib has a lemma saying so. But `Fintype.card H` is defined only when instance search finds a `Fintype` instance for `H`, and for an arbitrary subgroup it finds none.
feedback: z | Every subgroup of a finite group is finite, and Lean knows it: it finds a `Finite` instance, a proposition. `Fintype.card` asks for data, a `Fintype` instance, and Lean does not turn the fact into data on its own.
feedback: w | Half right: `Fintype.card` takes a type. But Lean reads a subgroup used as a type as `↥H`, the type of its elements, and inserts the arrow itself. The error names `Fintype ↥H`: the type is fine, the instance is missing.
```

## LAB

:::lab proof-theater model=36-structures-and-blueprints/examples/LagrangeTool caption="What you're looking at: the proofs of LagrangeTool.lean, one tactic at a time, with Lean's own goals. The size of the group replaces the exponent; Lagrange's corollary does the rest."
Start with `square_pow_eight`: why does it need a `have` before it can rewrite, and what does `rw [← h8]` turn 8 into?

Then settle the second prediction: from the repository root, run `./prove check math/chapters/36-structures-and-blueprints/demos/FintypeCardLagrange.lean`, the teammate's statement, and read what Lean could not find.

Last, `fermat_units`. A *unit* of `ZMod p` is a residue with an inverse, and `(ZMod p)ˣ` is the group of them; REASON says more. Before the `rw` step, predict what `← ZMod.card_units p` turns `p - 1` into, and why the arrow points backwards. Before `exact pow_card_eq_one`, say which group the library fact is about.
:::

:::reveal a
"No subgroup has exactly three elements." The size of a subgroup of the square divides 8, so it is 1, 2, 4 or 8, and 3 is not on the list. Lean's version of this argument is the Warm-up, `36-04-ex1`. The other three choices are statements about particular subgroups and particular moves, and Lagrange's theorem says nothing about any particular one: it only rules sizes out.
:::

:::reveal b
"Lean stops: instance search finds no `Fintype` instance for the subgroup." The teammate's file is `math/chapters/36-structures-and-blueprints/demos/FintypeCardLagrange.lean`. Lean answers:

{{output 36-structures-and-blueprints/demos/FintypeCardLagrange}}

REASON reads the message line by line and fixes the statement.
:::

## REASON

### A subgroup is a set plus three proofs

If you picked "every set of four moves that contains r0" in commit a, you read a subgroup as any set with the identity in it. Mathlib's definition says what else it needs. `#print` lists its fields (`demos/SubgroupFields.lean`):

```lean src=math/chapters/36-structures-and-blueprints/demos/SubgroupFields.lean
/--
info: structure Subgroup.{u_3} (G : Type u_3) [Group G] : Type u_3
number of parameters: 2
parents:
  Subgroup.toSubmonoid : Submonoid G
fields:
  Subsemigroup.carrier : Set G
  Subsemigroup.mul_mem' : ∀ {a b : G}, a ∈ self.carrier → b ∈ self.carrier → a * b ∈ self.carrier
  Submonoid.one_mem' : 1 ∈ self.carrier
  Subgroup.inv_mem' : ∀ {x : G}, x ∈ self.carrier → x⁻¹ ∈ self.carrier
constructor:
  Subgroup.mk.{u_3} {G : Type u_3} [Group G] (toSubmonoid : Submonoid G)
    (inv_mem' : ∀ {x : G}, x ∈ toSubmonoid.carrier → x⁻¹ ∈ toSubmonoid.carrier) : Subgroup G
field notation resolution order:
  Subgroup, Submonoid, Subsemigroup
-/
#guard_msgs (whitespace := lax) in
#print Subgroup
```

One field is data: `carrier`, a `Set G`, the elements in the subgroup. `∈` is read "is in" and typed `\in`; `x⁻¹` is read "x inverse". The other three are proofs: the carrier is closed under products (`mul_mem'`), contains `1` (`one_mem'`) and is closed under inverses (`inv_mem'`). That is the pattern of `MyGroup` in {{lesson 36-01}}, data and then laws, and the fields arrive through its parent `Submonoid`, which extends `Subsemigroup`, as `extends` assembles them ({{lesson 36-02}}).

So building a subgroup means proving three things. Here are the half turns of the square, {r0, r2}, with Mathlib's `DihedralGroup 4` (`examples/HalfTurns.lean`; `r i` is the paper's `r_i`):

```lean src=math/chapters/36-structures-and-blueprints/examples/HalfTurns.lean
def halfTurns : Subgroup (DihedralGroup 4) where
  carrier := {g | g = r 0 ∨ g = r 2}
  mul_mem' := by
    intro a b
    show (a = r 0 ∨ a = r 2) → (b = r 0 ∨ b = r 2) → (a * b = r 0 ∨ a * b = r 2)
    revert a b
    decide
  one_mem' := by
    show (1 : DihedralGroup 4) = r 0 ∨ (1 : DihedralGroup 4) = r 2
    decide
  inv_mem' := by
    intro x
    show (x = r 0 ∨ x = r 2) → (x⁻¹ = r 0 ∨ x⁻¹ = r 2)
    revert x
    decide
```

`{g | g = r 0 ∨ g = r 2}` is the set of moves that are `r 0` or `r 2`. Each `show` restates membership as the plain claim it means, and `decide` checks that claim on every move of the finite group.

Now compare the rotations, from the flip detector of {{lesson 36-03}}:

```lean src=math/chapters/36-structures-and-blueprints/examples/HalfTurns.lean
def rotations : Subgroup (DihedralGroup 4) := isFlip.ker
```

No proof in sight. {{lesson 36-03}} showed on paper that the kernel of any homomorphism contains 1 and is closed under products and inverses. Mathlib proved that once, where it defines `MonoidHom.ker`, so every kernel arrives as a finished {{name Subgroup}}.

A third way to get a subgroup: take every power of one element. `Subgroup.zpowers g` is the subgroup *generated* by `g`, the powers `g ^ k` for every integer `k` (`^` is read "to the power"); a negative power is a power of the inverse, g^(−k) = (g⁻¹)^k:

```lean src=math/chapters/36-structures-and-blueprints/demos/SizeCards.lean
/--
info: @Subgroup.zpowers : {G : Type u_1} → [inst : Group G] → G → Subgroup G
-/
#guard_msgs (whitespace := lax) in
#check @Subgroup.zpowers
```

So the half turns need no closure proofs either: Mathlib users write them as `Subgroup.zpowers (r 2)`.

:::fold Write something before opening: are `halfTurns` and `Subgroup.zpowers (r 2)` the same subgroup, and how would you prove it?
Yes. For subgroups, `H ≤ K` means every member of `H` is in `K`, so two `≤`, one each way, give `=` (`le_antisymm`, {{lesson 30-02}}). `examples/HalfTurns.lean`:

```lean src=math/chapters/36-structures-and-blueprints/examples/HalfTurns.lean
theorem halfTurns_eq_zpowers : halfTurns = Subgroup.zpowers (r 2) := by
  apply le_antisymm
  · rintro g (rfl | rfl)
    · exact Subgroup.one_mem _
    · exact Subgroup.mem_zpowers _
  · rw [Subgroup.zpowers_le]
    right
    rfl
```

The first half takes the two members, `r 0` (which is `1`) and `r 2` (which is `r 2 ^ 1`), and finds each among the powers. The second half uses `Subgroup.zpowers_le`: `zpowers g ≤ H` holds exactly when `g ∈ H`, since the powers of `g` form the smallest subgroup containing `g`.
:::

The *order* of `g` is the smallest positive `n` with `g ^ n = 1`. In a finite group it is also the size of `Subgroup.zpowers g`, since the powers of `g` cycle through that many elements before they repeat. This turns Lagrange's theorem into a statement about powers.

### Cosets cut the group into equal blocks

Fix a subgroup H of G and an element g. The *left coset* gH is every product g * h with h in H. For the half turns H = {r0, r2}, the coset r1H is {r1 * r0, r1 * r2} = {r1, r3} (`cosets_of_halfTurns` in `examples/HalfTurns.lean` checks it). The figure draws every coset of two subgroups:

:::figure I112 caption="What you're looking at: the eight moves of the square, cut into the left cosets of H = {r0, r2} and, below, of the rotations R. Each fence is one coset; every move lies in exactly one." misread="cosets overlap"

Three facts make this a partition, a cutting of G into pieces with no overlaps and no gaps. Every element lies in a coset: g is g * 1, in gH. Every coset has as many elements as H. And two cosets are equal or have no element in common.

:::fold Write something before opening: r1 lies in r1H = {r1, r3}. Which other coset contains r1, and what is it equal to?
r3H = {r3 * r0, r3 * r2} = {r3, r1}: the same set. A coset can have several names, one for each of its elements, but two names never give two cosets that share some elements and differ in others. That is the third fact, proved in the paper block below.
:::

So |G| is |H| times the number of cosets. Mathlib calls that number the *index* of H and states the count as an equation (`demos/LagrangeCards.lean`):

```lean src=math/chapters/36-structures-and-blueprints/demos/LagrangeCards.lean
/--
info: @Subgroup.card_mul_index : ∀ {G : Type u_1} [inst : Group G] (H : Subgroup G),
  Nat.card ↥H * H.index = Nat.card G
-/
#guard_msgs (whitespace := lax) in
#check @Subgroup.card_mul_index
```

`↥H` is read "the elements of H, as a type"; Lean inserts the arrow where a subgroup is used as a type. {{name Nat.card}} is the next section's subject.

:::familiar math
**Lagrange's theorem**, proved on paper as in {{lesson 36-00}} if you took it. Let H be a subgroup of a finite group G. The map h ↦ g * h sends H onto gH, and it never sends two elements to one, since g * h = g * h' gives h = h' after multiplying by g⁻¹ on the left; so gH has |H| elements. Suppose x lies in aH and in bH: x = a * h₁ = b * h₂. Then a = b * (h₂ * h₁⁻¹), so every a * h is b * (h₂ * h₁⁻¹ * h), which lies in bH because H is closed under products and inverses. So aH is inside bH, and by the same argument bH is inside aH: two cosets that meet are equal. The cosets cut G into pieces of |H| elements each, so |H| divides |G|.
:::

:::paper
**The corollary.** Let g be in G, and let n be its order, the size of the subgroup generated by g. By Lagrange, |G| = n · m for some m, so g^|G| = (g^n)^m = 1^m = 1.
:::

### Lagrange as a tool

Mathlib's statement of Lagrange's theorem, with its corollary about powers:

```lean src=math/chapters/36-structures-and-blueprints/demos/LagrangeCards.lean
/--
info: @Subgroup.card_subgroup_dvd_card : ∀ {α : Type u_1} [inst : Group α] (s : Subgroup α),
  Nat.card ↥s ∣ Nat.card α
-/
#guard_msgs (whitespace := lax) in
#check @Subgroup.card_subgroup_dvd_card
```

```lean src=math/chapters/36-structures-and-blueprints/demos/LagrangeCards.lean
/--
info: @pow_card_eq_one : ∀ {G : Type u_1} [inst : Group G] [inst_1 : Fintype G] {x : G},
  x ^ Fintype.card G = 1
-/
#guard_msgs (whitespace := lax) in
#check @pow_card_eq_one
```

`∣` is read "divides" and typed `\mid`. The first card is the theorem for every subgroup `s` of every group; the second is the paper corollary. To use a tool, match its shape. To prove `g ^ 8 = 1` for every move of the square, make the exponent read `Fintype.card (DihedralGroup 4)`. `demos/SizeCards.lean` has the size in both forms:

```lean src=math/chapters/36-structures-and-blueprints/demos/SizeCards.lean
/--
info: @DihedralGroup.nat_card : ∀ {n : ℕ}, Nat.card (DihedralGroup n) = 2 * n
-/
#guard_msgs (whitespace := lax) in
#check @DihedralGroup.nat_card

/--
info: @DihedralGroup.card : ∀ {n : ℕ} [inst : NeZero n], Fintype.card (DihedralGroup n) = 2 * n
-/
#guard_msgs (whitespace := lax) in
#check @DihedralGroup.card
```

Pick the card whose left side matches your goal: `DihedralGroup.card` for a {{name Fintype.card}} goal, as here, and `DihedralGroup.nat_card` for a `Nat.card` goal, as in the Warm-up.

```lean src=math/chapters/36-structures-and-blueprints/examples/LagrangeTool.lean
theorem square_pow_eight (g : DihedralGroup 4) : g ^ 8 = 1 := by
  have h8 : Fintype.card (DihedralGroup 4) = 8 := DihedralGroup.card -- @at q1
  rw [← h8] -- @at q2
  exact pow_card_eq_one -- @at q3
```

The `have` states the size as 8, the exponent in the statement. Lean accepts `DihedralGroup.card` as its proof because `2 * 4` computes to 8. `rw [← h8]` rewrites from right to left, turning 8 into the size:

:::state 36-structures-and-blueprints/examples/LagrangeTool@q2 after

Now the goal has the shape of the card, and `exact pow_card_eq_one` closes it. The proof never looks at a single move.

The order of a move can be smaller than 8, as commit a's last choice forgot: r2 and every flip have order 2, r1 has order 4. Lagrange's theorem says only that each order divides 8. Nor does it run backwards. Every divisor of 8 is the size of some subgroup of the square ({r0}, the half turns, the rotations, the whole group), but only because those subgroups were found. A4, the 12 rotations of a regular tetrahedron, has no subgroup with 6 elements.

### Two sizes, and the missing Finset

Now the teammate's statement from commit b.

:::read-the-error 36-structures-and-blueprints/demos/FintypeCardLagrange
- Lean reports the error on line {{fact 36-structures-and-blueprints/demos/FintypeCardLagrange first_error_line}}, at `Fintype.card H` in the statement. It stops before it reads the proof, so citing the right lemma could not help.
- "failed to synthesize instance of type class" means instance search, the mechanism that fills square-bracket arguments ({{lesson 33-05}}), found nothing. The line after it names what it looked for: `Fintype ↥H`, a `Finset` of all the elements of `H`. A `Finset` holds each element once and ignores order, so it fixes a size. The last line is a general hint about tracing instance search; you do not need it here.
- The cause: instance search finds no `Fintype` for an arbitrary subgroup. One exists in classical logic: `Fintype.ofFinite` chooses one for any type with a `Finite` instance, and `open Classical` lets search use classical choices (`demos/DecidableMembership.lean` shows both). Lean does not make that choice silently. With a decision procedure for membership as a hypothesis, `[DecidablePred (· ∈ H)]`, the statement compiles too.
- The fix: state the theorem with `Nat.card`, which asks for no instance. That is Mathlib's own statement, so the proof is the library lemma itself.
:::

Two classes say "finite" in Lean. `Finite α` is a proposition, the fact that `α` has finitely many elements; `Fintype α` is data, a `Finset` of all of them. A subgroup of a finite group has a `Finite` instance, which search finds, and {{lesson 36-05}} meets it again as the hypothesis `[Finite ↥H]`. `Nat.card` needs neither: it gives every type a size, finite or not. Two cards say what it is (`demos/SizeCards.lean`):

```lean src=math/chapters/36-structures-and-blueprints/demos/SizeCards.lean
/--
info: @Nat.card_eq_fintype_card : ∀ {α : Type u_1} [inst : Fintype α], Nat.card α = Fintype.card α
-/
#guard_msgs (whitespace := lax) in
#check @Nat.card_eq_fintype_card

/--
info: @Nat.card_eq_zero_of_infinite : ∀ {α : Type u_1} [Infinite α], Nat.card α = 0
-/
#guard_msgs (whitespace := lax) in
#check @Nat.card_eq_zero_of_infinite
```

When a `Fintype` instance exists, the two sizes agree. When the type is infinite, `Nat.card` is 0: a *junk value*, like `(5 : Nat) - 7 = 0` in {{lesson 12-03}} and `x / 0 = 0` in {{lesson 31-04}}. It keeps `Nat.card` defined everywhere, at a price: for an infinite group, Lagrange's statement reads "the size of H divides 0", which is true and says nothing. Mathlib keeps both sizes: `Nat.card` for statements about any subgroup, `Fintype.card` where a `Fintype` instance exists, as for {{name pow_card_eq_one}} and the units below.

### Fermat's little theorem, a second way

A *unit* of a structure with a multiplication is an element with an inverse. Mathlib writes the units of `M` as `Mˣ`, read "the units of M" and typed `\^x`. In `ZMod p` every residue except 0 has an inverse when p is prime, so the units of `ZMod p` form a group with p − 1 elements. For any modulus n the count of units is Euler's totient `Nat.totient n`, the number of residues whose only common factor with n is 1; the Core uses it for n = 10. Two cards give the counts, for a prime and for every modulus (`demos/LagrangeCards.lean`, `demos/SizeCards.lean`):

```lean src=math/chapters/36-structures-and-blueprints/demos/LagrangeCards.lean
/--
info: ZMod.card_units : ∀ (p : ℕ) [inst : Fact (Nat.Prime p)], Fintype.card (ZMod p)ˣ = p - 1
-/
#guard_msgs (whitespace := lax) in
#check @ZMod.card_units
```

```lean src=math/chapters/36-structures-and-blueprints/demos/SizeCards.lean
/--
info: ZMod.card_units_eq_totient : ∀ (n : ℕ) [NeZero n] [inst : Fintype (ZMod n)ˣ],
  Fintype.card (ZMod n)ˣ = n.totient
-/
#guard_msgs (whitespace := lax) in
#check @ZMod.card_units_eq_totient
```

`n.totient` is `Nat.totient n` written with a dot, and `[NeZero n]` asks that n not be 0. A closed claim about one number, such as the totient of a given n, is settled by computation: `rfl` evaluates the left side.

```lean src=math/chapters/36-structures-and-blueprints/demos/SizeCards.lean
example : Nat.totient 12 = 4 := by
  rfl
```

Lagrange's corollary in that group is Fermat's little theorem. The figure shows it modulo 7, where `Fintype.card (ZMod 7)ˣ` is {{fact 36-structures-and-blueprints/examples/LagrangeTool#units7 eval}}. Start at 1 and multiply by one unit again and again: the products cycle back to the start, and the length of the cycle, the order of that unit, divides the size of the group.

:::figure I3604 caption="What you're looking at: the six units modulo 7 on a ring; multiplying by 3 visits all six, by 2 cycles through three, by 6 through two. Each cycle length divides 6, so a^6 = 1." misread="every element's order equals the size of the group"

The powers come from `examples/LagrangeTool.lean`: for 3, {{fact 36-structures-and-blueprints/examples/LagrangeTool#powers3 eval}}; for 2, {{fact 36-structures-and-blueprints/examples/LagrangeTool#powers2 eval}}; for 6, {{fact 36-structures-and-blueprints/examples/LagrangeTool#powers6 eval}}.

:::two-handed math name="the Fermat example"
Fermat's little theorem for every prime, from the size of the group of units:

```lean src=math/chapters/36-structures-and-blueprints/examples/LagrangeTool.lean
theorem fermat_units (p : ℕ) [Fact p.Prime] (a : (ZMod p)ˣ) : a ^ (p - 1) = 1 := by
  rw [← ZMod.card_units p] -- @at f1
  exact pow_card_eq_one -- @at f2
```

`rw [← ZMod.card_units p]` replaces `p - 1` by the number of units, and `pow_card_eq_one` is Lagrange's corollary in that group. Compare {{lesson 33-05}}'s {{name ZMod.pow_card_sub_one_eq_one}}, which asks for `a ≠ 0` about an `a : ZMod p`. Here the hypothesis has moved into the type: a value of `(ZMod p)ˣ` is a residue packaged with its inverse and two proofs (`#print Units` in `demos/SubgroupFields.lean`), so it cannot be 0.
:::

:::two-handed code name="the exponent example"
To compute 3^100 modulo 7, fast code first reduces the exponent modulo 6, the number of units, since 3^6 = 1 there. `examples/LagrangeTool.lean` writes that shortcut:

```lean src=math/chapters/36-structures-and-blueprints/examples/LagrangeTool.lean
def powReduced (a : ZMod 7) (n : ℕ) : ZMod 7 := a ^ (n % 6)
```

`powReduced 3 100` is {{fact 36-structures-and-blueprints/examples/LagrangeTool#red3 eval}}, the same as `(3 : ZMod 7) ^ 100`, which is {{fact 36-structures-and-blueprints/examples/LagrangeTool#pow100 eval}}; `three_pow_hundred` proves `(3 : ZMod 7) ^ 100 = 3 ^ 4` by `decide`. Now try 0: `powReduced 0 6` is {{fact 36-structures-and-blueprints/examples/LagrangeTool#red0 eval}}, while `(0 : ZMod 7) ^ 6` is {{fact 36-structures-and-blueprints/examples/LagrangeTool#zero6 eval}}. The shortcut is Lagrange's corollary, and the corollary is about the group of units; 0 is not in it.
:::

:::not-proved
This lesson used Lagrange's theorem; it did not prove it. The Lean proofs trust Mathlib's {{name Subgroup.card_subgroup_dvd_card}}, `pow_card_eq_one` and {{name ZMod.card_units}} as Mathlib proves them, with the axioms {{fact 36-structures-and-blueprints/examples/LagrangeTool axioms}}. `fermat_units` says nothing about the residue 0 of `ZMod p`, and nothing about a modulus that is not prime. `three_pow_hundred` is one closed statement checked by computation. `powReduced` is a definition and a few evaluations; no theorem here says it is right for every unit.
:::

:::from-code
Libraries that compute large modular powers use the same reduction. RSA decryption with the Chinese remainder theorem works with the private exponent reduced modulo p − 1 and modulo q − 1, one prime at a time: the reduction of the exponent example, applied twice. For a message that is not a unit modulo p, the reduced power is still right as long as the reduced exponent is not 0; `powReduced 0 6` shows what goes wrong when it is. {{lesson 33-05}} proves the round trip for every message.
:::

:::from-math
Lagrange's theorem has partial converses. Sylow's first theorem gives, for each prime p, a subgroup whose size is the largest power of p dividing |G|; Cauchy's theorem (usually proved first, and also a consequence of Sylow's) gives an element of order p whenever p divides |G|. Neither gives a subgroup for every divisor. See Dummit and Foote, *Abstract Algebra*, 3rd edition, section 4.5.
:::

:::deeper
**The coset relation in Mathlib.** Two elements a and b lie in the same left coset of H exactly when a⁻¹ * b is in H. Mathlib names that relation `QuotientGroup.leftRel H`, an equivalence relation in the sense of {{lesson 32-05}}, whose classes are the cosets:

```lean src=math/chapters/36-structures-and-blueprints/demos/SizeCards.lean
/--
info: @QuotientGroup.leftRel_apply : ∀ {α : Type u_1} [inst : Group α] {s : Subgroup α} {x y : α},
  (QuotientGroup.leftRel s) x y ↔ x⁻¹ * y ∈ s
-/
#guard_msgs (whitespace := lax) in
#check @QuotientGroup.leftRel_apply
```

`examples/HalfTurns.lean` checks the same criterion for the half turns, over every pair of moves, as `same_coset_iff`. Dividing G by this relation, as {{lesson 32-05}} divided by a relation, gives the type of cosets; the index counts its elements.
:::

## IN YOUR EDITOR

Open `math/chapters/36-structures-and-blueprints/examples/LagrangeTool.lean` and put the cursor at the end of the `rw [← ZMod.card_units p]` line (line {{fact 36-structures-and-blueprints/examples/LagrangeTool#f1 line}}). The Infoview shows:

:::state 36-structures-and-blueprints/examples/LagrangeTool@f1 after

The exponent is now the number of units modulo `p`, and the goal has the shape of `pow_card_eq_one`. `inst✝ : Fact (Nat.Prime p)` is the instance saying that `p` is prime; `ZMod.card_units` needs it. Move down one line, past `exact pow_card_eq_one`, and the proof is finished.

Then check this lesson's items from the repository root:

```sh
./prove check 36-04
```

Each exercise reports starter state until you fill its gaps; the read-the-state item reports which questions have no answer yet. To check the worked file on its own, run `./prove check math/chapters/36-structures-and-blueprints/examples/LagrangeTool.lean`. You should see:

:::expected 36-structures-and-blueprints/examples/LagrangeTool

## PRACTICE

**Warm-up** (`36-04-ex1`): no subgroup of the square has exactly three elements. The statement is locked and the proof is blank: Lagrange's theorem, the size of the square's group as a `Nat.card`, and `omega`.

**Core** (`36-04-ex2`): every unit modulo 10, raised to the fourth power, is 1. You state and prove a helper about Euler's totient, then route the proof through Lagrange's corollary.

**Read the output** (`36-04-st`, off the clock): from the teammate's failed statement and the size cards, name the missing instance, the size Mathlib's Lagrange uses, and the size Mathlib gives the integers.

:::exercises

## EXPLAIN IT

Open `math/chapters/36-structures-and-blueprints/NOTES.md` (run `./prove notes 36` first if it does not exist yet) and answer the three prompts under 36-04, about your Core proof `units_mod_ten`:

1. What I proved, and why the statement says what I meant.
2. Which hypothesis or definition, if changed, breaks it.
3. What this proof does not establish.

Compare your answers with "36-04 check your explanation" in `math/chapters/36-structures-and-blueprints/HINTS.md`.

## CARDS

```card
id: 36-04-a
q: What does Lagrange's theorem say, and what does it not say?
a: The size of a subgroup divides the size of the group. It does not promise a subgroup for every divisor.
```

```card
id: 36-04-b
q: Why is Mathlib's Lagrange stated with Nat.card?
a: Nat.card needs no list of elements, so it works for any subgroup; Fintype.card needs a Fintype instance, which instance search does not find for an arbitrary subgroup (one exists only by a classical choice Lean will not make silently).
```
