<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 36 · Algebraic structures and formalizing a result

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the proof states and the exercises. Each section gives the idea from first principles, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

| Lesson | The idea in one sentence | The Lean form | The tactic or library fact | The misreading to avoid |
|---|---|---|---|---|
| 36-00 | A group is a set with an associative operation, an identity, and an inverse for every element; the square's eight moves are one. | paper only; Mathlib's `DihedralGroup 4` | a Cayley table, Lagrange's theorem on paper | an identity and closure make a group |
| 36-01 | A class holds operations and the proofs of their laws, and a theorem with `[MyGroup G]` holds for every instance. | `class MyGroup (G : Type) extends Mul G, One G, Inv G where …` | `MyGroup.mul_assoc` and the other law fields, `calc` | the law fields are comments |
| 36-02 | An instance makes your type a Mathlib group, and `extends` puts the parent structure inside the new one. | `instance : Group Rot`, `class … extends MyGroup G` | `group`, `noncomm_ring`, `mul_inv_rev` | `extends` copies the parent, as in object-oriented inheritance |
| 36-03 | A homomorphism respects products; its kernel is everything it sends to `1`, and a trivial kernel means one-to-one. | `G →* H`, `f.ker` | `MonoidHom.mem_ker`, `injective_iff_map_eq_one`, `abel` | the kernel is the image of `1` |
| 36-04 | In a finite group the size of a subgroup divides the size of the group, and so the order of each element does. | `Subgroup G`, `Nat.card H` | `Subgroup.card_subgroup_dvd_card`, `pow_card_eq_one` | every divisor of the size is the size of a subgroup |
| 36-05 | Formalize from a blueprint: every statement first with `sorry`, then the leaves, until no node is `sorry` or blocked. | theorems with `sorry` bodies; `./prove deps <file>` | `#print axioms`, `./prove ai-check --against` | a node with no `sorry` of its own is finished |

## 36-00 · Groups on paper, from zero

**The idea.** A symmetry of a square is a move that puts it back on its own outline: four rotations `r0` to `r3` and four flips `s0` to `s3`, where `s_k` is "first `r_k`, then `s0`". Moves combine: `a * b` means first `b`, then `a`, the order of function composition, and the result is again a move (closure). A *group* is a set with such an operation that is associative, has an identity `1` (here `r0`), and gives every element an inverse `a⁻¹`, read "a inverse", that undoes it. The laws do not ask for commutativity, and the square's moves do not commute: `r1 * s0` is `s3`, while `s0 * r1` is `s1`. A *Cayley table* lists every product; in a group, every row and every column holds each element once. A *subgroup* is a subset that is a group under the same operation: it contains `1` and is closed under products and inverses. A *homomorphism* is a map between groups that respects products, f(a * b) = f(a) · f(b); its *kernel* is what it sends to the identity. A *left coset* gH is a subgroup H multiplied on the left by g. The cosets of H do not overlap and each has |H| elements, which gives *Lagrange's theorem*: in a finite group, the size of a subgroup divides the size of the group.

**For readers who program.** A group is an interface: an associative combine, an empty element, and an undo for every value. Bytes under XOR are one, with `0x00` as the identity and every byte its own inverse. Without the undo it is a monoid, such as strings under concatenation.

**For readers who write proofs.** The square's group is the dihedral group of order 8, Mathlib's `DihedralGroup 4`, with `r i` and `sr i` indexed by `ZMod 4`; the products follow `r i * r j = r (i + j)`, `r i * sr j = sr (j - i)`, `sr i * r j = sr (i + j)`, `sr i * sr j = r (j - i)`.

**Worked example** (not an exercise). The remainders {1, 5, 7, 11} under multiplication modulo 12 form a group. Each one is its own inverse: 5 · 5 = 25, 7 · 7 = 49 and 11 · 11 = 121 all leave 1. The other products stay in the set: 5 · 7 = 35 leaves 11, 5 · 11 = 55 leaves 7, 7 · 11 = 77 leaves 5. Its subgroups {1}, {1, 5}, {1, 7}, {1, 11} and the whole set have 1, 2, 2, 2 and 4 elements, each a divisor of 4, as Lagrange's theorem says they must.

**The real mistake.** Taking an identity and closure for a group. Multiplication of remainders modulo 4 has the identity 1, and `demos/NotAGroupTable.lean` asks Lean whether every value has an inverse:

```text
error: Tactic `decide` proved that the proposition
  ∀ (a : ZMod 4), ∃ b, b * a = 1
is false
```

Nothing times 0 and nothing times 2 leaves 1. Keep only 1 and 3, and the table is a group.

**A second mistake.** Taking any subset with the identity for a subgroup: {`r0`, `r1`} contains `r0`, but `r1 * r1 = r2` is outside it.

**Read more.** Arthur Cayley, "On the theory of groups, as depending on the symbolic equation θⁿ = 1", *Philosophical Magazine* (1854), where the tables first appear. The chapter "Groups and Rings" of [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), which meets the same definitions in Lean.

## 36-01 · Structures with axioms

**The idea.** A class can hold proofs as well as data. `class MyGroup (G : Type) extends Mul G, One G, Inv G where …` gives `G` a multiplication, a one and an inverse (`extends` borrows Lean's classes for `*`, `1` and `⁻¹`; 36-02 explains it), and four law fields: `mul_assoc`, `one_mul`, `mul_one` and `inv_mul_cancel`. The type of a law field is a statement, so its value is a proof. An *instance* `MyGroup X` is one value of the class for the type `X`: it must give every field, the four proofs included, or Lean refuses it. A law is also a theorem you can cite: `MyGroup.mul_assoc` holds for any `G` with an instance. A theorem stated with `{G : Type} [MyGroup G]` is proved from the laws alone, for a type about which nothing else is known, and then holds for every instance at once.

**For readers who program.** A class with proof fields is a trait or an interface whose requirements include proofs. The compiler checks the laws, not only the signatures, and a generic function over `[MyGroup G]` may use only what the class promises.

**For readers who write proofs.** The class is "a group is a set with an operation such that…", with each "such that" a field. Lean's levels of types matter here: `Type` has type `Type 1`, so `MyGroup Type` does not elaborate, while Mathlib's `Group`, declared for `Type u` at every level `u`, accepts it (`demos/TypeOfType.lean`). Mathlib's theorems write `{G : Type*}` for the same reason.

**Worked example** (not an exercise). In every `MyGroup`, if `e * a = a` for every `a`, then `e = 1`: `e = e * 1` by the right identity law, and `e * 1 = 1` by the hypothesis at `a = 1` (`one_unique`, `examples/MyGroupBasics.lean`). The quarter turns of a square are an instance: each law is proved by splitting into cases and computing (`examples/RotMyGroup.lean`), so `one_unique` holds there with no new work.

**The real mistakes.** Leaving the laws out of an instance, as if they were comments (`demos/MissingAxioms.lean`):

```text
error: Fields missing: `mul_assoc`, `one_mul`, `mul_one`, `inv_mul_cancel`
```

Rewriting with a law whose left side is not in the goal as Lean groups it. `b * a⁻¹ * a` is `(b * a⁻¹) * a`, so the inverse law does not apply until associativity moves the parentheses (`demos/ParenthesesHide.lean`):

```text
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  ?a⁻¹ * ?a
in the target expression
  b * a⁻¹ * a = b
```

Citing Mathlib's `mul_assoc` instead of `MyGroup.mul_assoc`: Mathlib's laws are about Mathlib's classes, and a `MyGroup` instance is not one of them.

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the chapter "Hierarchies", which builds algebraic classes by hand; [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/), the chapters "Structures and Records" and "Type Classes"; the [Lean reference manual on type classes](https://lean-lang.org/doc/reference/4.36.0/Type-Classes/); A. J. C. Hurkens, "A simplification of Girard's paradox", TLCA 1995, on why `Type` cannot have type `Type`.

## 36-02 · Instances and Mathlib's hierarchy

**The idea.** Mathlib's `Group` has the same four laws as the chapter's `MyGroup` (`Semigroup.mul_assoc`, `MulOneClass.one_mul`, `MulOneClass.mul_one`, `Group.inv_mul_cancel` in `#print Group`), plus powers and division with default definitions, so that every group gets them for free (`demos/PrintGroup.lean`). `Group` is one step of a chain of classes: a semigroup, a monoid, a `DivInvMonoid`, a group, a commutative group. Each step `extends` the one before. `extends` builds a bigger structure: with one parent, one field holds the whole parent, and a projection such as `MyCommGroup.toMyGroup` hands it back (`demos/ExtendsParent.lean`). Where parents overlap, as `Semigroup` and `MulOneClass` do inside `Monoid`, their fields are flattened into the new class and the projection rebuilds the parent from them (`#print Monoid` in `demos/PrintGroup.lean`). It is not object-oriented inheritance. An *instance* of `Group` for your type plugs it into the library: every lemma about groups then applies, with no new proof. Lean finds the instances a lemma needs by search while it elaborates, working backwards from the goal through parent projections to an instance someone declared (`demos/InstanceClimb.lean`).

**For readers who program.** A class is an interface with laws in the contract. `extends` is composition plus an automatic conversion. Instance search is resolution at compile time, not dispatch at run time.

**For readers who write proofs.** "A commutative group is a group together with a proof that its operation commutes" is exactly what `extends` writes. An instance is the sentence "Rot is a group", proved once, after which every theorem about groups applies to rotations.

**Worked example** (not an exercise). `examples/RotGroup.lean` gives the four quarter turns a `Group` instance from four laws proved by cases. Then `mul_inv_rev a b`, proved in Mathlib for every group, gives `(a * b)⁻¹ = b⁻¹ * a⁻¹` for rotations at once. `Rot.r1 / Rot.r3 = Rot.r2` holds by `rfl`, with a division nobody wrote for `Rot`: the default of `Group`.

**Tactics.** `group` proves the identities that follow from the group laws, and never uses commutativity, even in a `CommGroup` (`demos/GroupIgnoresCommutativity.lean`). In the lesson's LAB, on `a * b * a⁻¹ = b` for rotations, it rewrites `a⁻¹` as `a ^ (-1)` and stops: the goal is commutativity in disguise. `noncomm_ring` proves identities of every ring, keeping the order of factors; `ring` needs a commutative ring (`demos/RingNeedsCommutativity.lean`).

**The real mistakes.** Pointing `group` at a class Mathlib does not know (`demos/GroupNoProgress.lean`):

```text
error: `group` made no progress
G : Type
inst✝ : MyGroup G
a b : G
⊢ a * b * b⁻¹ = a
```

The laws of `MyGroup` are true; `group` and Mathlib's lemmas look for a `Group` instance and find none. Build one, or rewrite with `MyGroup`'s own laws. Expecting `group` to prove `a * b = b * a` because it holds in your group: it holds in some groups, not in all. Reading the field list of `#print MyCommGroup` as copies of the parent's laws: their prefixes say they still belong to `MyGroup`, and the constructor shows one `MyGroup` field.

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the chapter "Hierarchies"; [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/), the chapter "Type Classes"; the Mathlib documentation of [`Mathlib.Algebra.Group.Defs`](https://leanprover-community.github.io/mathlib4_docs/Mathlib/Algebra/Group/Defs.html).

## 36-03 · Maps that respect structure

**The idea.** A *homomorphism* from a group G to a group H is a function f that respects products: f (a * b) = f a * f b for all a and b. Multiplying first and translating afterwards gives the same result as translating first and multiplying afterwards. It then also sends 1 to 1. In Mathlib the type of such maps is `G →* H`, read "monoid homomorphism from G to H", and a value of it is a structure with three fields: the function `toFun`, the proof `map_one'` and the proof `map_mul'`. A map whose `map_mul'` is false cannot be built at all. The *kernel* of f, `f.ker`, is everything in G that f sends to 1 (`MonoidHom.mem_ker`); it is a subgroup of the source G, never an element of the target. A homomorphism is injective exactly when its kernel holds only 1 (`MonoidHom.ker_eq_bot_iff`, `injective_iff_map_eq_one`), because f a = f b means that a * b⁻¹ is sent to 1. With the operation written `+`, everything is the same with 0 for 1: `A →+ B` is an additive homomorphism, and its kernel is everything sent to 0. `abel` proves equalities of sums and whole-number multiples in an `AddCommMonoid`, and also of differences and negatives in an `AddCommGroup`; in both, `a + b = b + a`.

**For readers who program.** A homomorphism is a map you can push through an operation: the length of two joined lists is the sum of the lengths, and the parity bit of the XOR of two words is the XOR of their parity bits. Its kernel is exactly what it cannot tell apart from "nothing changed": an error with an even number of flipped bits passes a parity check (`examples/Checksum.lean`).

**For readers who write proofs.** The kernel is a normal subgroup, and the first isomorphism theorem identifies G modulo the kernel with the image (Mathlib's `QuotientGroup.quotientKerEquivRange`); this chapter uses only the kernel and the injectivity criterion. Reduction modulo 12 from ℤ is an additive homomorphism with kernel 12ℤ (`examples/ClockHom.lean`), the textbook congruence.

**Worked example** (not an exercise). The flip detector `isFlip`, from the square's moves to `ℤˣ`, sends each rotation to 1 and each flip to −1. `decide` proves `map_mul'` by checking every pair of moves. Its kernel is the rotations: `rw [MonoidHom.mem_ker]` turns membership into `isFlip g = 1`, `revert g` makes the statement closed, and `decide` checks each move (`examples/FlipDetector.lean`).

**The real mistakes.** Thinking that a map which sends 1 to 1 is a homomorphism. Squaring on the square's moves does, and its `map_mul'` is false (`demos/NotAHom.lean`):

```text
error: Tactic `decide` proved that the proposition
  ∀ (x y : DihedralGroup 4), x * y * (x * y) = x * x * (y * y)
is false
```

Second, reading the kernel as the image of 1, or as the values the map produces: it is a part of the source. Third, expecting `abel` to work where addition need not commute: in an `AddGroup` it makes no progress on `a + b - a = b` (`demos/AbelTerritory.lean`).

**The chapter's four algebra tactics.** Each rewrites both sides into a normal form and compares; they differ in which laws they may use.

| Tactic | Operations | Where it works | Uses commutativity |
|---|---|---|---|
| `group` | `*`, `⁻¹` | any `Group` | never, even when it holds |
| `abel` | `+` and whole-number multiples in an `AddCommMonoid`; also `-` in an `AddCommGroup` | an `AddCommMonoid` or `AddCommGroup` | always, for `+` |
| `noncomm_ring` | `+`, `-`, `*` | any `Ring` | for `+` only |
| `ring` | `+`, `-`, `*` | commutative (semi)rings, ℕ included | for `+` and `*` |

When `ring` or `abel` fails it falls back to its normalising form, so the message names `ring_nf` or `abel_nf`.

**Read more.** [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the chapter "Groups and Rings", section "Monoids and Groups"; the [Mathlib documentation](https://leanprover-community.github.io/mathlib4_docs/) of `MonoidHom`, `MonoidHom.ker` and `AddMonoidHom`.

## 36-04 · Subgroups and Lagrange as a tool

**The idea.** A subgroup of a group G is a part of G that contains the identity, the product of any two of its members and the inverse of each member. In Mathlib a `Subgroup G` is a structure: one field of data, `carrier`, the set of its elements, and three fields of proof, `mul_mem'`, `one_mem'` and `inv_mem'`, one per closure property. Building one by hand means proving the three; a kernel of a homomorphism arrives with them already proved. `Subgroup.zpowers g` is the subgroup of all integer powers of `g`, and its size is the order of `g`, the smallest positive `n` with `g ^ n = 1`.

**Cosets and Lagrange.** The left coset gH is every product g * h with h in H. Two cosets are equal or share nothing, each has as many elements as H, and every element lies in one, so the cosets cut G into equal blocks. Hence |G| = |H| times the number of cosets (the index), and |H| divides |G|: Lagrange's theorem, `Subgroup.card_subgroup_dvd_card`. Applied to `Subgroup.zpowers g`, it says the order of `g` divides |G|, so `g ^ |G| = 1`: `pow_card_eq_one`. The theorem runs one way only. It rules sizes out (no subgroup of the square has three elements); it never promises a subgroup of a given size.

**Two sizes.** `Fintype.card α` needs a `Fintype α` instance, a list of the elements of `α`, each once. `Nat.card α` needs nothing: it is the number of elements of a finite type and 0, a junk value, for an infinite one. Where both exist they agree (`Nat.card_eq_fintype_card`). Mathlib states Lagrange with `Nat.card`, because an arbitrary subgroup has no list of its elements: listing them would need a procedure that decides membership.

**For readers who program.** A `Subgroup` is a set plus three invariants whose proofs the constructor demands, and Lagrange's theorem is a static check that rules a size out without listing any subgroup.

**For readers who write proofs.** `Subgroup.card_subgroup_dvd_card` asks for no finiteness (its card in `demos/LagrangeCards.lean`). For an infinite group it holds by the junk value: `Nat.card` is 0, and every number divides 0.

**Worked example** (not an exercise). Fermat's little theorem from Lagrange. For a prime `p`, the units of `ZMod p`, written `(ZMod p)ˣ`, are the nonzero residues, and there are `p - 1` of them (`ZMod.card_units`). Rewrite the exponent `p - 1` into that size and apply `pow_card_eq_one`:

```lean src=math/chapters/36-structures-and-blueprints/examples/LagrangeTool.lean
theorem fermat_units (p : ℕ) [Fact p.Prime] (a : (ZMod p)ˣ) : a ^ (p - 1) = 1 := by
  rw [← ZMod.card_units p] -- @at f1
  exact pow_card_eq_one -- @at f2
```

Modulo 7 there are six units; 3 has order 6, 2 has order 3 and 6 has order 2, and each divides 6. The same fact lets code reduce an exponent modulo 6 before computing a power of a unit modulo 7; for 0, which is not a unit, the shortcut gives the wrong answer.

**The real mistakes.**

- Stating Lagrange with `Fintype.card` for an arbitrary subgroup. Lean stops at the statement:

```text
failed to synthesize instance of type class
  Fintype ↥H
```

- Reading Lagrange backwards: 4 divides 8, but the theorem does not produce a subgroup with four elements.
- Using the prime count `ZMod.card_units` modulo 10. It asks for an instance saying 10 is prime, and none exists; the count of units modulo any `n` is Euler's totient, `ZMod.card_units_eq_totient`.

**Read more.** [Mathlib's cosets and Lagrange's theorem](https://leanprover-community.github.io/mathlib4_docs/Mathlib/GroupTheory/Coset/Card.html); [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/), the chapter "Groups and Rings".

## 36-05 · Formalizing a paper result

**The idea.** A paper proof is a paragraph; a formalization is a set of statements that cite each other. A **blueprint** makes that explicit before any proof is written: one Lean statement per sentence of the paper proof, each proved by `sorry`, and a graph whose edges say which statement uses which. Lean checks every statement as soon as it is written, so a statement that does not typecheck fails while it is one line. Then you prove in any order the graph allows, usually the **leaves** (statements that use no other) first, and the count of declarations that depend on a `sorry` falls stage by stage. Each node has one of three statuses: **proved**; **sorry**, when `sorry` is written in its own proof; **blocked**, when it has no `sorry` of its own but uses a node that does. A blocked node looks finished and is not. Lean warns only where `sorry` is written; `#print axioms` (or `./prove axioms`) shows `sorryAx` on every declaration that reaches one, and `./prove deps <file>` prints each node's status.

The statements are also a **contract**. You can hand the proofs to a teammate or an AI assistant and keep the statements; `./prove ai-check <reply> --against <contract>` then compares each returned statement with yours, name by name, and lists the axioms of each proof. A reply that changed a statement has proved something else, however well.

**For readers who program.** A blueprint is the header file written before the implementation: the typechecker validates every interface, and `sorry` is a stub that compiles. A blocked node is a target whose own recipe is fine while a dependency is still a stub.

**For readers who write proofs.** It is the lemma structure of a paper with every hypothesis written out, so each sentence must say which size function and which assumptions it means before anyone may cite it.

**Worked example** (not an exercise). `demos/SorryUpstream.lean` is a blueprint with two nodes. `step` states `a * a⁻¹ = 1` in every group and is proved by `sorry`. `main` states `a * b * b⁻¹ = a` and is proved by `rw [mul_assoc, step, mul_one]`: it cites `step` and has no `sorry` of its own. Lean warns on `step` only, and `#print axioms main`, pinned in the demo, lists `sorryAx`. So `main` is blocked. Proving `step` is the only change that turns `main` into proved: the proof of `main` stays as it is.

**The real mistakes.**

- Citing the library's own theorem in an exercise whose imports leave it out. `demos/NoShortcut.lean` cites Mathlib's `isCyclic_of_prime_card` under the blueprint's imports:

  ```text
  Unknown identifier `isCyclic_of_prime_card`
  ```

  The name does not exist in that file's environment. It is forbid by absence, as in lesson 33-03, not a typo.
- Reading the warnings as the list of what is unfinished. In `examples/PrimeCyclicLeaves.lean` Lean warns on the two `sorry` nodes, and the check names a third declaration, the blocked main theorem.
- Stating a node with fewer hypotheses than its proof needs, or more than its use sites can supply. The first fails when you prove the node; the second fails at the citation. Writing the main theorem's proof early, from the statements, finds the second kind at once.

**Read more.** Patrick Massot's [leanblueprint](https://github.com/PatrickMassot/leanblueprint), the tool behind the blueprints of large formalization projects; the chapters "Groups and Rings" and "Hierarchies" of [Mathematics in Lean](https://leanprover-community.github.io/mathematics_in_lean/); the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Axioms/) on axioms.
