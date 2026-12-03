---
id: 36-02
title: Instances and Mathlib's hierarchy
minutes: 42
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [group, noncomm_ring]
constructs: [extends, Group, CommGroup, Monoid, mul_inv_rev, inv_inv]
requires: []
lens: both
lab: tactic-predictor
lab_model: 36-structures-and-blueprints/examples/RotGroup
figures: [I34, I95, I3602, I3605]
recall: [36-01-a, 30-04-a, 02-05-b]
skills: [abstraction, search]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back, and each has a job here. From {{lesson 36-01}}: a class's law fields hold proofs, and an instance without them does not elaborate; today you hand the same four proofs to Mathlib's own {{name Group}}. From {{lesson 30-04}}: Lean finds that ℝ is a field by searching for instances; today you watch that search work backwards from a goal to an instance you wrote. From {{lesson 02-05}}: an instance decides what a numeral means at a type; today an instance decides what `*`, `1` and `⁻¹` mean for the square's rotations.

In {{lesson 36-01}} you built `MyGroup` and proved facts from its laws. None of Mathlib's group lemmas could see them. This lesson connects your type to Mathlib's hierarchy of classes, and finds the edges of what that connection buys.

## COMMIT

The first question is about a class built on top of another one. {{lesson 36-01}} showed the word `extends` in `MyGroup`'s first line without explaining it.

```commit
id: a
kind: choice
prompt: A commutative version of the chapter's class is written `class MyCommGroup (G : Type) extends MyGroup G where mul_comm : ∀ a b : G, a * b = b * a`. Lean then accepts `MyGroup.one_mul a` for any `a` in a `MyCommGroup`. How does a `MyCommGroup` provide what that law needs?
choice: x | It holds a whole `MyGroup G` in a field, and a function, `MyCommGroup.toMyGroup`, reads that field out. | correct
choice: y | It is a subclass: when the proof runs, Lean looks `one_mul` up in the parent class, as a method call. | misc=M68
choice: z | Lean proves a theorem when the class is declared: every `MyCommGroup` is a `MyGroup`. | misc=extends-is-a-theorem
choice: w | It does not: the four laws must be proved again for `MyCommGroup` before `one_mul` applies. | misc=reprove-parent-laws
feedback: x | Right. `extends MyGroup G` gives the new class a field that holds a whole `MyGroup G`, and a function, the projection, that takes it out. The reveal shows both, in Lean's own words.
feedback: y | That is how a class works in Java or Python, where a method is looked up in the parent while the program runs. Lean's `extends` builds a structure: a value of `MyCommGroup G` holds a value of `MyGroup G` in one of its fields, and a function hands it over. The reveal shows that field.
feedback: z | Close to the mathematician's reading, and still not what happens. `MyGroup G` is not a statement but a structure of operations and proofs, and Lean needs the value itself, its multiplication included. `extends` stores that value in a field and adds a function, the projection, to read it out; no theorem is proved.
feedback: w | Lean accepted `MyGroup.one_mul` for a `MyCommGroup` with no new proof at all. You prove the four laws once, when you build the `MyGroup` part of an instance; the commutative class reaches them through its parent field.
```

The second question is about a tactic. Mathlib's {{tactic group}} proves equations in a group by rewriting both sides with the group laws until they match.

```commit
id: b
kind: choice
prompt: `Rot`, the four quarter turns of the square, is now an instance of Mathlib's `Group`, and any two rotations commute. Does `group` prove `a * b = b * a` for `a b : Rot`?
choice: x | Yes: it is true in `Rot`, and `group` proves group identities. | misc=group-tactic-commutes
choice: y | No: `group` proves only identities that hold in every group. | correct
choice: z | Yes, once `Rot` is also declared a commutative group, Mathlib's `CommGroup`. | misc=group-tactic-commutes
choice: w | No: `group` works only on goals about the chapter's `MyGroup`. | misc=mathlib-sees-my-class
feedback: x | The equation is true in `Rot`, but `group` never reads `Rot`'s table. It works from the group laws alone, and no group law says `a * b = b * a`: in the square's eight symmetries, which form a group too, the order of two moves matters.
feedback: y | Right. `group` uses what holds in every group. Commutativity holds in `Rot` but not in every group, so `group` stops. The reveal shows it stopping even where commutativity is part of the class.
feedback: z | A `CommGroup` instance adds the law of commutativity, but `group` does not use it. The reveal shows `group` stopping on `a * b = b * a` in a `CommGroup`. To use commutativity you cite it yourself, as this lesson's Core exercise does.
feedback: w | It is the other way round: `group` works with Mathlib's `Group` and cannot see `MyGroup` at all (REASON shows the message). `Rot` is a Mathlib `Group` now, so `group` runs on it. It stops for another reason.
```

## LAB

:::lab tactic-predictor model=36-structures-and-blueprints/examples/RotGroup caption="What you're looking at: the goal of rot_conj in examples/RotGroup.lean, a * b * a⁻¹ = b for any two rotations, and six moves; Lean ran each move on that goal, and the lab shows what each one left."
Predict each move before you open it: closed, an error, or which goal is left. The goal is true for rotations. It is false in the square's eight symmetries, where a flip and a quarter turn do not commute. Which moves can tell the two groups apart, and which cannot?
:::

:::reveal a
It contains a `MyGroup` as a field. `demos/ExtendsParent.lean` declares the commutative class and asks Lean about the projection:

```lean src=math/chapters/36-structures-and-blueprints/demos/ExtendsParent.lean
class MyCommGroup (G : Type) extends MyGroup G where
  mul_comm : ∀ a b : G, a * b = b * a

/-- info: @MyCommGroup.toMyGroup : {G : Type} → [self : MyCommGroup G] → MyGroup G -/
#guard_msgs (whitespace := lax) in
#check @MyCommGroup.toMyGroup
```

`MyCommGroup.toMyGroup` is a function: give it a `MyCommGroup G` and it returns a `MyGroup G`. The constructor, the one way to build a value of the class, shows where that `MyGroup G` lives. Here are its lines from `#print MyCommGroup` in the same file:

```lean src=math/chapters/36-structures-and-blueprints/demos/ExtendsParent.lean
constructor:
  ExtendsParent.MyCommGroup.mk {G : Type} [toMyGroup : MyGroup G]
    (mul_comm : ∀ (a b : G), a * b = b * a) : MyCommGroup G
```

Two arguments: a whole `MyGroup G`, named `toMyGroup`, and one proof of {{name mul_comm}}. Nothing else, and no copy of any law.
:::

:::misconception M68 src=math/chapters/36-structures-and-blueprints/demos/ExtendsParent.lean
`extends` is not object-oriented inheritance. `class MyCommGroup (G : Type) extends MyGroup G` builds a bigger structure: one field holds a `MyGroup G`, a new field holds `mul_comm`, and the projection `MyCommGroup.toMyGroup` returns the first field. A lemma about `MyGroup` applies to a commutative group because Lean applies that projection while it elaborates your file, not because a method is looked up while a program runs.
:::

:::reveal b
No. `group` proves identities from the group laws, so it proves only what holds in every group. `demos/GroupIgnoresCommutativity.lean` asks it for `a * b = b * a` in a group declared commutative, where the equation is one of the laws:

```lean src=math/chapters/36-structures-and-blueprints/demos/GroupIgnoresCommutativity.lean
/--
error: `group` made no progress
G : Type
inst✝ : CommGroup G
a b : G
⊢ a * b = b * a
-/
#guard_msgs in
example {G : Type} [CommGroup G] (a b : G) : a * b = b * a := by
  group
```

The same file shows the same message with `[Group G]` in place of `[CommGroup G]`. In the lab, `group` on `Rot` also stopped short of the goal. REASON reads what it left.
:::

## REASON

### Mathlib's `Group`, read field by field

You built `MyGroup` with three operations and four laws. Mathlib's `Group` is the class that its lemmas and tactics are written for, and it is built in steps: each class in a chain adds a few fields to a smaller class. The figure draws the chain, its projections as `demos/PrintGroup.lean` prints them, and where your four laws sit.

:::figure I3605 caption="What you're looking at: Mathlib's chain from CommGroup down to Semigroup, the fields each class adds, the projection on each arrow (dashed: rebuilt from fields), and where MyGroup's four laws sit; MulOneClass is a side branch of Monoid." misread="Group is one class with every law in it, as MyGroup is"

`demos/PrintGroup.lean` prints `Group` itself; here is what to read. The top shows the class and its one parent:

```lean src=math/chapters/36-structures-and-blueprints/demos/PrintGroup.lean
info: class Group.{u_2} (G : Type u_2) : Type u_2
number of parameters: 1
parents:
  Group.toDivInvMonoid : DivInvMonoid G
fields:
  One.one : G
  Mul.mul : G → G → G
  Semigroup.mul_assoc : ∀ (a b c : G), a * b * c = a * (b * c)
  MulOneClass.one_mul : ∀ (a : G), 1 * a = a
  MulOneClass.mul_one : ∀ (a : G), a * 1 = a
```

Ten fields of extra data with defaults come next, read in a fold below; skip them for now. Then come the inverse, the last field and the constructor:

```lean src=math/chapters/36-structures-and-blueprints/demos/PrintGroup.lean
  Group.inv_mul_cancel : ∀ (a : G), a⁻¹ * a = 1
constructor:
  Group.mk.{u_2} {G : Type u_2} [toDivInvMonoid : DivInvMonoid G]
    (inv_mul_cancel : ∀ (a : G), a⁻¹ * a = 1) : Group G
```

The output ends with two lines, `field notation resolution order`, which list where Lean looks up dotted names; skip them too. Read the rest in three passes.

**Your four laws are there.** Each field name starts with the structure that declares it:

| `MyGroup` ({{lesson 36-01}}) | Mathlib's `Group` |
|---|---|
| `MyGroup.mul_assoc` | `Semigroup.mul_assoc` |
| `MyGroup.one_mul` | `MulOneClass.one_mul` |
| `MyGroup.mul_one` | `MulOneClass.mul_one` |
| `MyGroup.inv_mul_cancel` | `Group.inv_mul_cancel` |

Each prefix names a smaller class with its own lemmas. A *semigroup* is a type with an associative multiplication. A *monoid* is a semigroup with a `1` on both sides. A `DivInvMonoid` is a monoid that also has `⁻¹` (read "inverse", typed `\inv` or `\-1`) and `/`, with no law saying that `a⁻¹` undoes `a` yet: its laws only say what `/` and integer powers compute. A *group* is a `DivInvMonoid` in which `a⁻¹ * a = 1`: the `parents` line says `Group` extends `DivInvMonoid` and adds only `inv_mul_cancel`.

Each step is a function the search can apply, such as `Group.toDivInvMonoid`, from richer to poorer. Some steps read a parent stored whole (`Group` holds a `DivInvMonoid`); others rebuild a parent whose fields were flattened in (`Monoid.toSemigroup`, `CommGroup.toCommMonoid`). {{lesson 30-04}} drew a chain of this kind for number systems:

:::figure I95 caption="What you're looking at: lesson 30-04's slice of the hierarchy for number systems, built like the group chain: each arrow reads 'every … is a …'; the accent arrow is the step its search took." misread="the hierarchy is OOP inheritance"

:::fold Write something before opening: a parent that is not stored. `Monoid` lists `Semigroup` among its parents. Does a value of `Monoid M` hold a whole `Semigroup M` in a field?
No. `demos/PrintGroup.lean` also prints `Monoid`, and its constructor reads:

```lean src=math/chapters/36-structures-and-blueprints/demos/PrintGroup.lean
  Monoid.mk.{u_2} {M : Type u_2} [toOne : One M] [toMul : Mul M] (mul_assoc : ∀ (a b c : M), a * b * c = a * (b * c))
    (one_mul : ∀ (a : M), 1 * a = a) (mul_one : ∀ (a : M), a * 1 = a) [toNPow : NPow M]
```

Mathlib's `Monoid` lists `One` and `Mul` first, so `1` and `*` are stored. `Semigroup` and `MulOneClass` would bring `*` a second time, so Lean stores neither whole, only their laws, and `Monoid.toSemigroup` builds a `Semigroup M` from `*` and `mul_assoc` each time it is applied. `Group`'s constructor, by contrast, takes `[toDivInvMonoid : DivInvMonoid G]` whole.
:::

:::fold Write something before opening: extra data with defaults. The `Rot` instance in this lesson's example gives `mul`, `one`, `inv` and the four laws, and nothing else. Does `Rot` have a division?
Yes, the default one. Here are the ten fields skipped above:

```lean src=math/chapters/36-structures-and-blueprints/demos/PrintGroup.lean
  NPow.npow : ℕ → G → G :=
    npowRecAuto
  Monoid.npow_zero : ∀ (x : G), x ^ 0 = 1 := by
    intros; rfl
  Monoid.npow_succ : ∀ (n : ℕ) (x : G), x ^ (n + 1) = x ^ n * x := by
    intros; rfl
  Inv.inv : G → G
  Div.div : G → G → G :=
    DivInvMonoid.div'
  ZPow.zpow : ℤ → G → G :=
    zpowRec
  DivInvMonoid.div_eq_mul_inv : ∀ (a b : G), a / b = a * b⁻¹ := by
    intros; rfl
  DivInvMonoid.zpow_zero' : ∀ (a : G), a ^ 0 = 1 := by
    intros; rfl
  DivInvMonoid.zpow_succ' : ∀ (n : ℕ) (a : G), a ^ ↑n.succ = a ^ ↑n * a := by
    intros; rfl
  DivInvMonoid.zpow_neg' : ∀ (n : ℕ) (a : G), a ^ Int.negSucc n = (a ^ ↑n.succ)⁻¹ := by
    intros; rfl
```

`NPow.npow`, `ZPow.zpow` and `Div.div` are operations: powers with exponents in ℕ, powers with exponents in ℤ, and division. `^` is read "to the power". After each one, `:=` gives a default: an instance that does not mention the field gets that definition. The laws next to them say what the defaults compute, `x ^ 0 = 1`, `x ^ (n + 1) = x ^ n * x` and `a / b = a * b⁻¹`, and each law's default proof is `by intros; rfl`, so an instance that keeps the default never proves it. Two glosses: `↑n.succ` is the natural number n + 1 read as an integer (the arrow `↑` marks the cast), and `Int.negSucc n` is Lean's name for the integer −(n + 1).

`examples/RotGroup.lean` proves `rot_div : Rot.r1 / Rot.r3 = Rot.r2` by `rfl`: Lean computes `r1 * r3⁻¹`, and `r3⁻¹` is `r1`. Nobody wrote `/` for `Rot`; the `:=` after `Div.div` did.
:::

**Why a field, and not a definition.** An instance may supply a power of its own: `Monoid ℕ` supplies Lean's fast built-in `Nat.pow` instead of the default (`nat_npow_is_nat_pow` in `demos/InstanceCards.lean` checks it by `rfl`). The laws stored next to the field make every lemma about `x ^ n` hold for whichever power an instance supplies.


### `extends`: the parent goes inside

If you picked "a subclass that inherits the methods" in the first prediction, you read `extends` as it works in Java, Python or C++. The constructor of `MyCommGroup` in the reveal says otherwise: its arguments are a whole `MyGroup G` and a proof of `mul_comm`.

The field list of `#print MyCommGroup` can mislead you, because it names every field you can reach:

```lean src=math/chapters/36-structures-and-blueprints/demos/ExtendsParent.lean
fields:
  Mul.mul : G → G → G
  One.one : G
  Inv.inv : G → G
  ExtendsParent.MyGroup.mul_assoc : ∀ (a b c : G), a * b * c = a * (b * c)
  ExtendsParent.MyGroup.one_mul : ∀ (a : G), 1 * a = a
  ExtendsParent.MyGroup.mul_one : ∀ (a : G), a * 1 = a
  ExtendsParent.MyGroup.inv_mul_cancel : ∀ (a : G), a⁻¹ * a = 1
  ExtendsParent.MyCommGroup.mul_comm : ∀ (a b : G), a * b = b * a
```

Read the prefixes again: every field but the last belongs to `MyGroup` or its parents; only `mul_comm` belongs to `MyCommGroup`. The list shows what dot notation can reach, through the parent; the constructor shows what is stored.

:::figure I3602 caption="What you're looking at: MyCommGroup G as a structure with two fields, a whole MyGroup G and the law mul_comm; the projection toMyGroup takes the group part out. Below, in a dashed box marked NOT THIS, the subclass picture." misread="extends copies the parent's methods, as in object-oriented inheritance"

So when `one_mul_comm` in `demos/ExtendsParent.lean` rewrites with `MyGroup.one_mul` for a `G` that has only `[MyCommGroup G]`, Lean needs a `MyGroup G` and builds one: the projection applied to the commutative instance. A *projection* is the function that reads one field of a structure. Lean treats a parent projection of a class as an instance, so instance search can use it, as the next section shows.

:::from-code
`extends` is composition plus an automatic conversion, not a subclass. `MyCommGroup G` is a record with a field of type `MyGroup G`, and `toMyGroup` is the conversion the compiler may insert where a `MyGroup G` is expected. There is no virtual dispatch and no overriding while the program runs: Lean picks the instance while it elaborates the file.
:::

### What an instance buys

`examples/RotGroup.lean` proves the four laws for `Rot.mul` and `Rot.inv` by cases, as {{lesson 36-01}} did, and hands them to Mathlib:

```lean src=math/chapters/36-structures-and-blueprints/examples/RotGroup.lean
/-- `Rot` as a group in Mathlib's sense: three operations, then the four laws proved above. -/
instance : Group Rot where
  mul := Rot.mul
  one := Rot.r0
  inv := Rot.inv
  mul_assoc := rot_mul_assoc
  one_mul := rot_one_mul
  mul_one := rot_mul_one
  inv_mul_cancel := rot_inv_mul_cancel
```

An *instance* is a value of a class that Lean registers for search. From here on, every Mathlib lemma about groups is a lemma about `Rot`. One of them reverses the order of a product's inverse:

```lean src=math/chapters/36-structures-and-blueprints/demos/InstanceCards.lean
/-- info: mul_inv_rev.{u_1} {G : Type u_1} [DivisionMonoid G] (a b : G) : (a * b)⁻¹ = b⁻¹ * a⁻¹ -/
#guard_msgs in
#check mul_inv_rev
```

{{name mul_inv_rev}} asks for a `DivisionMonoid G`, another class every group belongs to (`demos/InstanceCards.lean` checks that Lean finds it). Nobody declared `Rot` one, and the example applies the lemma anyway:

```lean src=math/chapters/36-structures-and-blueprints/examples/RotGroup.lean
theorem rot_mul_inv_rev (a b : Rot) : (a * b)⁻¹ = b⁻¹ * a⁻¹ :=
  mul_inv_rev a b
```

Lean found the missing instance by search. `demos/InstanceClimb.lean` traces a search of that kind: it asks for `Monoid Rot`, which nobody declared either. In the trace, `instGroupRot` is the name Lean gave the file's unnamed instance.

:::instances 36-structures-and-blueprints/demos/InstanceClimb caption="What you're looking at: the search for Monoid Rot, read from the top. Each step applies a parent projection and leaves a goal for a bigger structure, until the instance the file declared closes the last goal." misread="the search climbs up from the declared instance"

The search starts from the goal and works backwards. To get a `Monoid Rot`, `DivInvMonoid.toMonoid` needs a `DivInvMonoid Rot`. To get that, `Group.toDivInvMonoid` needs a `Group Rot`, and the file's instance supplies it. That is the shape of the printer search in {{lesson 02-05}}, on Mathlib's classes:

:::figure I34 caption="What you're looking at: the printer search of lesson 02-05, a goal on top and candidates below, each opening a smaller goal. Lean tries several candidates per level (the trace in demos/InstanceClimb.lean); the tree shows the one that succeeded." misread="instances are inherited like OOP classes"

:::lean src=math/chapters/36-structures-and-blueprints/demos/InstanceClimb.lean
Instance search runs while Lean elaborates a term. It starts from the class the term needs, tries the instances whose result fits, and works backwards through what each one needs. Parent projections such as `DivInvMonoid.toMonoid` are among the instances it tries.
:::

:::misconception M55 src=math/chapters/36-structures-and-blueprints/demos/InstanceClimb.lean
A class is a structure type, and an instance is a value of it. Nothing inherits from anything at run time. When a lemma needs `Monoid Rot`, Lean searches for a value while it elaborates your file, and builds one from the projections and the instance you declared.
:::

### Two examples of one instance

:::two-handed math name="the theorem example"
On paper, you prove (ab)⁻¹ = b⁻¹a⁻¹ once, for every group, from the axioms. You never prove it again for the integers or for the symmetries of a cube: you check that each one is a group, and the theorem applies. `rot_mul_inv_rev` is that step in Lean. The instance is the check, and `mul_inv_rev` is the theorem, applied to two rotations with no new proof.
:::

:::two-handed code name="the interface example"
`Group` works like an interface with default methods. You implement three operations and four laws; Mathlib supplies powers and division with defaults, and every generic function and lemma written against `Group` now accepts `Rot`. `rot_div` computes a division that nobody wrote for `Rot`. The difference from an interface: the laws are part of the contract, and Lean refuses an instance that does not prove them.
:::

### What `group` proves, and what it cannot see

{{tactic group}} rewrites both sides of an equation with the group laws, into a fixed form, and closes the goal when the two sides agree. In any group it regroups the parentheses and cancels a product against its inverse:

```lean src=math/chapters/36-structures-and-blueprints/demos/GroupIgnoresCommutativity.lean
theorem cancel_pair {G : Type} [Group G] (a b c : G) : a * b * c * (b * c)⁻¹ = a := by
  group
```

Now the lab. On `a * b * a⁻¹ = b`, `group` left the goal with `a⁻¹` written as `a ^ (-1)`, a power with an integer exponent: the fixed form it rewrites into uses the `zpow` field you read in `#print Group`. Then it stopped, because nothing in the group laws moves `b` past `a`. The rewrite with `mul_inv_eq_iff_eq_mul` showed why:

```lean src=math/chapters/36-structures-and-blueprints/demos/InstanceCards.lean
/--
info: mul_inv_eq_iff_eq_mul.{u_3} {G : Type u_3} [Group G] {a b c : G} : a * b⁻¹ = c ↔ a = c * b
-/
#guard_msgs in
#check mul_inv_eq_iff_eq_mul
```

It turned the goal into `a * b = b * a`: commutativity, in disguise. In the square's eight symmetries, also a group, two moves do not always commute (`order_matters` in `demos/SquareMoves.lean`), so no proof from the group laws alone exists, and `group` uses nothing else. Only `cases a <;> cases b <;> rfl` closed the goal, by checking the sixteen pairs against `Rot`'s table.

The other edge is the class itself. Point `group` at the chapter's `MyGroup`, whose four laws are in scope:

```lean src=math/chapters/36-structures-and-blueprints/demos/GroupNoProgress.lean
theorem cancel_right {G : Type} [MyGroup G] (a b : G) : a * b * b⁻¹ = a := by
  group
```

:::read-the-error 36-structures-and-blueprints/demos/GroupNoProgress
- Lean reports the error on line {{fact 36-structures-and-blueprints/demos/GroupNoProgress first_error_line}}, the `group` line. Nothing above it is wrong: the class and the statement elaborate.
- "`group` made no progress" means it tried its rewrites and none applied; the goal it prints is unchanged. In the context, `inst✝ : MyGroup G` is the unnamed instance of the chapter's class.
- The real cause: every lemma `group` rewrites with is about Mathlib's `Group`, and there is no `Group G` here. The laws of `MyGroup` are true and in scope, but they are different constants, which no Mathlib lemma mentions. Mathlib's lemmas fail the same way: `demos/InstanceCards.lean` applies `mul_inv_rev a b` to a `MyGroup`, and Lean cannot find the `DivisionMonoid G` the lemma asks for.
- The fix: build Mathlib's instance for your type, as `examples/RotGroup.lean` does, or stay with `MyGroup` and rewrite with its laws by hand, as in {{lesson 36-01}}.
:::

Rings have the same split. A *ring* is a type with `+` and `*`, where addition forms a commutative group, multiplication is associative with a `1`, and multiplication distributes over addition. Multiplication need not commute: square matrices are the usual example. `ring`, the tactic you know from {{lesson 31-03}}, works in commutative rings and semirings, ℕ included, and it gives up on the plain square of a sum in a `Ring`. When `ring` cannot close a goal it falls back to its normalising form, `ring_nf`, so the message comes from that fallback:

```lean src=math/chapters/36-structures-and-blueprints/demos/RingNeedsCommutativity.lean
/-- error: `ring_nf` made no progress on the goal -/
#guard_msgs in
example {R : Type} [Ring R] (a b : R) :
    (a + b) * (a + b) = a * a + a * b + b * a + b * b := by
  ring

theorem square_of_sum {R : Type} [Ring R] (a b : R) :
    (a + b) * (a + b) = a * a + a * b + b * a + b * b := by
  noncomm_ring
```

{{tactic noncomm_ring}} expands products and keeps the order of factors, so `a * b` and `b * a` stay two different terms. It proves the identities that hold in every ring. In a `CommRing`, `ring` merges them and proves `a * a + 2 * (a * b) + b * b` (`square_of_sum_comm` in the same file).

:::misconception M10 src=math/chapters/36-structures-and-blueprints/demos/InstanceCards.lean
In the type of `mul_inv_rev`, `{G : Type u_1}` in braces and `[DivisionMonoid G]` in square brackets are arguments too, not optional defaults. Lean fills `G` by unification, from the type of `a`, and then the instance by search. With nothing to unify, the search has nothing to search for:

```lean src=math/chapters/36-structures-and-blueprints/demos/InstanceCards.lean
/--
error: failed to synthesize instance of type class
  DivisionMonoid ?m.1

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#check mul_inv_rev _ _
```

`?m.1` is the group Lean could not determine.
:::

:::paper
For every group, (ab)⁻¹ = b⁻¹a⁻¹. First, uniqueness: if xy = 1, then y = 1y = (x⁻¹x)y = x⁻¹(xy) = x⁻¹·1 = x⁻¹. Now (ab)(b⁻¹a⁻¹) = a(bb⁻¹)a⁻¹ = a·1·a⁻¹ = aa⁻¹ = 1, by associativity and the inverse law on the right, which a group's definition on paper includes (`MyGroup` leaves it out; {{lesson 36-01}}'s Stretch derives it). By uniqueness, b⁻¹a⁻¹ = (ab)⁻¹. Applied to two rotations, this gives `rot_mul_inv_rev`.
:::

:::not-proved
The laws of `Rot` were proved by computing on four elements, so they say what `Rot.mul`'s table says, and nothing about physical rotations beyond it. The instance makes Mathlib's theorems apply; it does not check that `Rot` is the group you had in mind. A `group` proof says the identity holds in every group; a proof by cases says only that it holds in `Rot`. The example's axioms: {{fact 36-structures-and-blueprints/examples/RotGroup axioms}}.
:::

:::from-math
A commutative group is a group together with a proof that its operation commutes, and `extends` writes exactly that. Mathlib's hierarchy is the textbook chain semigroup, monoid, group, abelian group; a step holds the one before it whole unless parents overlap, as `Semigroup` and `MulOneClass` do inside `Monoid`.
:::

## IN YOUR EDITOR

Open `math/chapters/36-structures-and-blueprints/examples/RotGroup.lean` and put the cursor at the start of the `cases a <;> cases b <;> rfl` line inside `rot_conj` (line {{fact 36-structures-and-blueprints/examples/RotGroup#c1 line}}). The Infoview shows the lab's goal:

:::state 36-structures-and-blueprints/examples/RotGroup@c1 before

Replace the line with `group` and read the goal it leaves; then put the line back. Then check this lesson's exercises from the repository root:

```sh
./prove check 36-02
```

To check the worked file on its own, run `./prove check math/chapters/36-structures-and-blueprints/examples/RotGroup.lean`. You should see:

:::expected 36-structures-and-blueprints/examples/RotGroup

## PRACTICE

**Warm-up** (`36-02-ex1`): the Klein four-group, four of the square's moves that form a group of their own. Prove its four laws by cases, watch the supplied instance turn them into a Mathlib `Group`, then prove two facts about it, one of them with `group`.

**Core** (`36-02-ex2`): for rotations, the inverse of a product is the product of the inverses in the same order. Mathlib's lemma reverses the order; you state the fact about rotations that puts it back, as a lemma of your own, and use both.

**Read the proof state** (`36-02-st`, off the clock): read the traced search for `Monoid Rot` in `demos/InstanceClimb.lean`, and name its first step, the goal that step opens and the instance that ends it.

:::exercises

## EXPLAIN IT

Open `math/chapters/36-structures-and-blueprints/NOTES.md` (run `./prove notes 36` first if it does not exist yet) and answer the three prompts under 36-02, about the Core exercise (`36-02-ex2`).

Compare your answers with "36-02 check your explanation" in `math/chapters/36-structures-and-blueprints/HINTS.md`.

## CARDS

```card
id: 36-02-a
q: What does `extends` add to a class?
a: A field holding the parent structure, and a projection (`MyCommGroup.toMyGroup`) that hands the parent over wherever it is needed.
```

```card
id: 36-02-b
q: On a goal about the chapter's `MyGroup`, Lean says: {{output 36-structures-and-blueprints/demos/GroupNoProgress lean}} An assistant summarises: "MyGroup is not associative, so group cannot work." Is the summary accurate?
a: No. The laws hold; `group` works with Mathlib's `Group` and finds no `Group` instance for `G`. Build the Mathlib instance or rewrite with `MyGroup`'s laws.
```
