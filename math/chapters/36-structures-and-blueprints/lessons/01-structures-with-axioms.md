---
id: 36-01
title: Structures with axioms
minutes: 40
track: core
branch: math
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 36-structures-and-blueprints/examples/MyGroupBasics
figures: [I143]
recall: [34-01-a, 02-05-b, 07-02-a]
skills: [abstraction, reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. The first asks what the two fields of a `Finset` hold ({{lesson 34-01}}): one is data and one is a proof, and today every group has fields of both kinds. The second asks who decides what a numeral means at a type you defined ({{lesson 02-05}}): an instance does, and today you write instances whose fields include proofs. The third asks what `rw [h]` does ({{lesson 07-02}}): every proof in this lesson is a chain of rewrites with the group laws.

## COMMIT

On paper, a group is closure plus three laws: associativity, an identity, inverses ({{lesson 36-00}}, if you took it). In Lean, the course writes it as a class, a structure whose values Lean finds by instance search ({{lesson 02-05}}). An *instance* of the class for a type is one such value: the type's operations together with proofs of the laws. In mathematical terms, an instance is the sentence "G, with this multiplication, is a group", with its proof attached. Here is the class, from this lesson's worked file:

```lean
class MyGroup (G : Type) extends Mul G, One G, Inv G where
  mul_assoc : ∀ a b c : G, a * b * c = a * (b * c)
  one_mul : ∀ a : G, 1 * a = a
  mul_one : ∀ a : G, a * 1 = a
  inv_mul_cancel : ∀ a : G, a⁻¹ * a = 1
```

`a⁻¹` is read "a inverse" and typed `\inv` or `\-1`. The first line says that `MyGroup G` comes with a multiplication `*`, a one `1` and an inverse `⁻¹` on `G`. Closure is built into the type of `*`: it takes two elements of `G` and returns an element of `G`, so no law needs to say it. The four lines under it state the three laws as four fields: the identity on both sides, the inverse on the left only. Read `a * b` as "a times b". When the elements are moves of a square, it is "a after b": first `b`, then `a`.

`*` groups to the left: `a * b * c` means `(a * b) * c`. So `mul_assoc` says `(a * b) * c = a * (b * c)`: the same three elements, grouped two ways, give the same result.

```commit
id: a
kind: choice
prompt: A teammate makes `Bool` a `MyGroup`: `xor` as `*`, `false` as `1`, each value its own inverse. They write only those three fields and leave the four laws out. What does Lean do?
choice: x | Accepts it: the four laws document what `*` should do. | misc=axioms-are-comments
choice: y | Rejects it: each law is a field, and needs a proof. | correct
choice: z | Accepts it now, and checks the laws later, when a proof uses them. | misc=axioms-are-comments
choice: w | Accepts it, because `xor` on `Bool` really is a group. | misc=axioms-are-comments
feedback: x | A comment is text Lean ignores. The lines under `where` are not comments: each declares a field with a type, and the type of `mul_assoc` is a statement. A value of that type is a proof, and a structure is not built until every field has a value.
feedback: y | Right. The instance must give a value for every field, and the value of a law field is a proof of the law. Lean names each missing law; the reveal shows the message.
feedback: z | Lean builds a value of a structure once, when it elaborates the declaration, and it needs every field then. Nothing is deferred to the proofs that use the instance later: they only read the fields.
feedback: w | It is a group, and that is why the fix works: each law can be proved. But Lean does not search for the proofs on its own. A true law still needs a written proof, and the teammate wrote none.
```

The second prediction is about the proof the lab steps through, `mul_left_cancel`: from `a * b = a * c`, conclude `b = c`. Two rewrites with `MyGroup.one_mul`, each read from right to left, have turned the goal `b = c` into this:

:::state 36-structures-and-blueprints/examples/MyGroupBasics@s2 after

The arrow `←` in front of a law reads it from right to left ({{lesson 07-02}}).

```commit
id: b
kind: choice
prompt: The next line is `rw [← MyGroup.inv_mul_cancel a]`, and the law says `a⁻¹ * a = 1`. What does the goal become?
choice: x | An error: the goal has no `a⁻¹ * a` in it for the law to replace. | misc=rw-reverse-ignored
choice: y | `a⁻¹ * a * b = a⁻¹ * a * c`: each `1` becomes `a⁻¹ * a`. | correct
choice: z | `a⁻¹ * a * b = 1 * c`: only the first `1` is replaced. | misc=rw-first-match-only
choice: w | `a⁻¹ * (a * b) = a⁻¹ * (a * c)`: regrouped, ready for `h`. | misc=rw-regroups
feedback: x | Without the arrow, `rw` would look for the law's left side, `a⁻¹ * a`, and fail here. The arrow turns the law round: Lean looks for its right side, `1`, and puts `a⁻¹ * a` in its place.
feedback: y | Right. The arrow reads the law as `1 = a⁻¹ * a`, so Lean looks for `1` and replaces every copy. Since `*` groups to the left, `(a⁻¹ * a) * b` prints as `a⁻¹ * a * b`.
feedback: z | `rw` settles what it looks for at the first match, then replaces every copy of that. Here it looks for `1`, with nothing left to fill in, so both copies change.
feedback: w | `rw` puts `a⁻¹ * a` where `1` was and changes nothing else, so `(a⁻¹ * a) * b` keeps its grouping. Regrouping is a law of its own, `MyGroup.mul_assoc`, and takes its own rewrite: the next two steps of the proof.
```

## LAB

:::lab proof-theater model=36-structures-and-blueprints/examples/MyGroupBasics caption="What you're looking at: a proof that a * b = a * c gives b = c in every MyGroup, one rewrite at a time. Each step cites one law or the hypothesis h."
First settle the first prediction. From the repository root, run `./prove check math/chapters/36-structures-and-blueprints/demos/MissingAxioms.lean`: it is the teammate's `Bool` instance, and the report names what Lean wants. Then step through `mul_left_cancel`, the first proof REASON reads; its third step settles the second prediction. Before each step, say which law it cites and which part of the goal it will change. Then step through `one_unique`, which the file proves second.
:::

:::reveal a
Lean rejects it. `demos/MissingAxioms.lean` is the teammate's instance, and Lean names every law it is missing:

{{output 36-structures-and-blueprints/demos/MissingAxioms lean}}

`demos/XorGroup.lean` adds the four proofs. `Bool` has two values, so `decide` checks each law on every case, and Lean accepts the instance. `inv := id` makes each value its own inverse: `id` is the function that returns its argument unchanged.

```lean
instance : MyGroup Bool where
  mul := xor
  one := false
  inv := id
  mul_assoc := by decide
  one_mul := by decide
  mul_one := by decide
  inv_mul_cancel := by decide
```
:::

:::reveal b
Each `1` becomes `a⁻¹ * a`: the goal is now {{goals 36-structures-and-blueprints/examples/MyGroupBasics@s3}}. The arrow reads the law as `1 = a⁻¹ * a`, so `rw` looks for `1` and replaces every copy, and it changes nothing else: `(a⁻¹ * a) * b` keeps its grouping. REASON walks through the rest of the proof.
:::

## REASON

### A class whose fields are proofs

If you picked "accepts it: the four laws document what `*` should do", you read the four lines under `where` as comments. They are fields. Lean says so itself when you `#print` the class (`demos/PrintMyGroup.lean`):

```lean
/--
info: class PrintMyGroup.MyGroup (G : Type) : Type
number of parameters: 1
parents:
  PrintMyGroup.MyGroup.toMul : Mul G
  PrintMyGroup.MyGroup.toOne : One G
  PrintMyGroup.MyGroup.toInv : Inv G
fields:
  Mul.mul : G → G → G
  One.one : G
  Inv.inv : G → G
  PrintMyGroup.MyGroup.mul_assoc : ∀ (a b c : G), a * b * c = a * (b * c)
  PrintMyGroup.MyGroup.one_mul : ∀ (a : G), 1 * a = a
  PrintMyGroup.MyGroup.mul_one : ∀ (a : G), a * 1 = a
  PrintMyGroup.MyGroup.inv_mul_cancel : ∀ (a : G), a⁻¹ * a = 1
constructor:
  PrintMyGroup.MyGroup.mk {G : Type} [toMul : Mul G] [toOne : One G] [toInv : Inv G]
    (mul_assoc : ∀ (a b c : G), a * b * c = a * (b * c)) (one_mul : ∀ (a : G), 1 * a = a)
    (mul_one : ∀ (a : G), a * 1 = a) (inv_mul_cancel : ∀ (a : G), a⁻¹ * a = 1) : MyGroup G
field notation resolution order:
  PrintMyGroup.MyGroup, Mul, One, Inv
-/
#guard_msgs (whitespace := lax) in
#print MyGroup
```

The names start with `PrintMyGroup.` because the demo declares its class inside `namespace PrintMyGroup`; in the lesson's files it is plain `MyGroup`. Skip the last two lines, `field notation resolution order`, which list where Lean looks up dotted names. Read the list of fields in two parts. The first three hold **data**: `Mul.mul` is a function of two elements, `One.one` is an element, `Inv.inv` is a function of one element. The last four hold **proofs**: the type of `mul_assoc` is the statement "for all `a b c`, `a * b * c = a * (b * c)`", so a value of it is a proof of that statement ({{lesson 03-02}}: a statement is a type, a proof is a value of it). The constructor `MyGroup.mk` shows the same split: it takes the three operations in square brackets, as instances, and one argument per law.

`extends Mul G, One G, Inv G` borrows Lean's own classes for `*`, `1` and `⁻¹`, so the usual notation works on `G`; {{lesson 36-02}} explains `extends`. Nothing in the class says what `G` is.

:::figure I143 caption="What you're looking at: the class as seven slots, three for operations and four for laws; an instance for the quarter turns with every slot filled; and a Bool instance with its law slots empty, which Lean refuses." misread="axioms are comments"

A law is also a theorem you can cite. Each field becomes a function from the instance to its statement (the same demo):

```lean
/-- info: @MyGroup.mul_assoc : ∀ {G : Type} [self : MyGroup G] (a b c : G), a * b * c = a * (b * c) -/
#guard_msgs (whitespace := lax) in
#check @MyGroup.mul_assoc
```

The `@` in front of the name asks Lean to show every argument, including the ones in braces and square brackets that it fills in by itself; `self` is the name Lean gives the instance argument. Read it as: for any type `G` with an instance `self : MyGroup G`, and any `a b c`, the law holds. You cite it as `MyGroup.mul_assoc`, with the class name in front.

:::familiar math
On paper: a group is a set G with a map G × G → G, an element 1 and a map G → G such that the product is associative, 1 is a left and right identity, and a⁻¹a = 1 for every a. Each "such that" is one field of the class. `MyGroup` asks for the identity law on both sides but for the inverse law on the left only; the Stretch derives it on the right.
:::

### A law is an obligation

An instance builds one value of the structure, so it must supply every field. The teammate's instance supplied three:

:::read-the-error 36-structures-and-blueprints/demos/MissingAxioms
- Lean marks the `instance` declaration, line {{fact 36-structures-and-blueprints/demos/MissingAxioms first_error_line}}, at its `where`: the structure value is what is incomplete, not one of the three lines it has.
- "Fields missing:" is followed by every field without a value, in the order of the class. All four are laws.
- The cause: three operations are not yet a group. A value of `MyGroup Bool` holds a proof of each law, and none was given.
- The fix: one proof per law. For `Bool`, `by decide` checks each law on every case (`demos/XorGroup.lean`, in the reveal).
:::

A false law cannot be filled in. A second teammate tries `&&` ("and") as the multiplication, `true` as the one, and each value as its own inverse (`demos/AndIsNotAGroup.lean`). Three laws hold. The inverse law fails at `false`, since `false && false` is `false`, not `true`:

{{output 36-structures-and-blueprints/demos/AndIsNotAGroup lean}}

`decide` evaluated the statement on both values of `Bool` and found it false; no proof exists, so no instance does.

### A real instance: the quarter turns

`Rot` is the four rotations of a square, by 0, 1, 2 or 3 quarter turns counterclockwise (if you took {{lesson 36-00}}, you have met them). `examples/RotMyGroup.lean` defines it as a type with four values:

```lean src=math/chapters/36-structures-and-blueprints/examples/RotMyGroup.lean
inductive Rot where
  | r0 | r1 | r2 | r3
  deriving DecidableEq
```

`deriving DecidableEq` lets Lean test two rotations for equality. `Rot.turns` reads off the number of quarter turns, 0 to 3, and `Rot.ofTurns n` turns a number back into a rotation, counting modulo 4 (`n % 4` is the remainder of `n` divided by 4):

```lean src=math/chapters/36-structures-and-blueprints/examples/RotMyGroup.lean
def turns : Rot → Nat
  | r0 => 0
  | r1 => 1
  | r2 => 2
  | r3 => 3
```

```lean src=math/chapters/36-structures-and-blueprints/examples/RotMyGroup.lean
def ofTurns (n : Nat) : Rot :=
  match n % 4 with
  | 0 => r0
  | 1 => r1
  | 2 => r2
  | _ => r3
```

The two operations use them:

```lean src=math/chapters/36-structures-and-blueprints/examples/RotMyGroup.lean
def mul (a b : Rot) : Rot := ofTurns (a.turns + b.turns)
```

```lean src=math/chapters/36-structures-and-blueprints/examples/RotMyGroup.lean
def inv (a : Rot) : Rot := ofTurns (4 - a.turns)
```

`Rot.mul` adds the quarter turns, and `Rot.inv a` turns back by what is missing to a full turn. Each law is a theorem about these functions, proved by checking every case:

```lean
theorem mul_assoc (a b c : Rot) : mul (mul a b) c = mul a (mul b c) := by
  cases a <;> cases b <;> cases c -- @at c1
  all_goals rfl -- @at c2
```

`cases a <;> cases b <;> cases c` splits on all three rotations: {{fact 36-structures-and-blueprints/examples/RotMyGroup#c1 goals_after}} goals, one per triple. `all_goals rfl` closes each one by computing both sides. That is a Cayley-table check, the multiplication table of a finite group read entry by entry, done by Lean for every entry (if you took {{lesson 36-00}}, you did it by hand). The instance then fills the seven slots:

```lean
instance : MyGroup Rot where
  mul := Rot.mul
  one := Rot.r0
  inv := Rot.inv
  mul_assoc := Rot.mul_assoc
  one_mul := Rot.one_mul
  mul_one := Rot.mul_one
  inv_mul_cancel := Rot.inv_mul_cancel
```

### Proving from the laws alone

Now the other direction: a theorem about every group at once. Here `G` is any type with an instance, and you know nothing else about it. There are no elements to list and no table to check. The four laws and your hypotheses are the only moves.

:::fold Write something before opening: why can't `cases` prove a theorem about every `G`?
`cases` splits a value of an inductive type, such as `Rot`, into its constructors. `G` is a type variable: Lean knows nothing about how its elements are built, and there may be infinitely many of them. The proof must work for every instance, including ones nobody has written yet, so it may use only what every instance supplies: the four laws.
:::

`mul_left_cancel` is the lab's proof: from `a * b = a * c`, conclude `b = c`. On paper you would multiply both sides by `a⁻¹` on the left. In Lean you rewrite the goal `b = c` until `h` applies. If you predicted an error at the third rewrite, you read the law from left to right; the arrow turns it round. After the first three rewrites, `1` has been grown into `a⁻¹ * a` on both sides:

:::state 36-structures-and-blueprints/examples/MyGroupBasics@s3 after

The rewrite `rw [← MyGroup.inv_mul_cancel a]` reads the law from right to left: every `1` becomes `a⁻¹ * a`. Two uses of `MyGroup.mul_assoc` then move the parentheses so that `a * b` and `a * c` appear:

:::state 36-structures-and-blueprints/examples/MyGroupBasics@s5 after

`rw [h]` turns `a * b` into `a * c`, both sides are the same term, and `rw` closes the goal with `rfl`.

:::paper
Let a, b, c be elements of a group with ab = ac. Then b = 1b = (a⁻¹a)b = a⁻¹(ab) = a⁻¹(ac) = (a⁻¹a)c = 1c = c, using the left identity, the inverse law and associativity, the hypothesis, then the same laws in reverse.
:::

The second theorem of the worked file says that the identity is the only element that acts like it from the left:

```lean
/-- If `e` acts like `1` on the left of every element, then `e` is `1`. Nothing here names a
particular group: `G` is any type with a `MyGroup` instance. -/
theorem one_unique {G : Type} [MyGroup G] (e : G) (h : ∀ a : G, e * a = a) : e = 1 := by
  calc e = e * 1 := (MyGroup.mul_one e).symm
    _ = 1 := h 1
```

The first step is the right identity law read backwards (`.symm`, {{lesson 07-02}}). The second applies `h` to the element `1`: `h 1` says `e * 1 = 1`.

### Two proofs, two kinds of knowledge

:::two-handed code name="the rotation instance"
An instance implements an interface. Here the interface also lists tests, and a test is a theorem: `mul_assoc` must hold for every triple, not for the triples someone thought to try. For `Rot` there are finitely many, and the case split runs them all. The `MyGroup Rot` instance compiles only when every test is proved.
:::

:::two-handed math name="the uniqueness proof"
`one_unique` is proved once, from the axioms. It then holds in every group, with no new work. `examples/RotMyGroup.lean` uses it at `Rot`:

```lean
theorem rot_one_unique (e : Rot) (h : ∀ a : Rot, e * a = a) : e = 1 :=
  one_unique e h
```

Lean found the `MyGroup Rot` instance and passed it to `one_unique`. This is the point of axioms in algebra: prove a fact once, and every structure that satisfies them inherits it.
:::

:::deeper
**Can a group's elements be types?** `MyGroup` takes `G : Type`, and `Type` is the type of ordinary types such as `Nat` and `Bool`. Lean can say what the type of `Type` itself is (`demos/TypeOfType.lean`; read `x : T` as "x has type T"):

```lean src=math/chapters/36-structures-and-blueprints/demos/TypeOfType.lean
/-- info: Type : Type 1 -/
#guard_msgs in
#check Type
```

So `MyGroup Type`, a group of types, is refused:

```lean src=math/chapters/36-structures-and-blueprints/demos/TypeOfType.lean
/--
error: Application type mismatch: The argument
  Type
has type
  Type 1
of sort `Type 2` but is expected to have type
  Type
of sort `Type 1` in the application
  MyGroup Type
---
info: MyGroup sorry : Type
-/
#guard_msgs in
#check MyGroup Type
```

The argument `Type` has type `Type 1` (which lives in `Type 2`, the "sort" in the message), and `MyGroup` expects a term of type `Type`. The last line is Lean's recovery: it puts `sorry` where the refused argument was and carries on. The failure has nothing to do with multiplication: `MyGroup X` is a type for every `X : Type`, and whether `X` carries a group is the separate question of whether that type has a value, an instance.

**Why Mathlib writes `Type*`.** Mathlib's `Group` is declared for a type at any level:

```lean src=math/chapters/36-structures-and-blueprints/demos/TypeOfType.lean
/-- info: Group.{u_2} (G : Type u_2) : Type u_2 -/
#guard_msgs in
#check Group
```

```lean src=math/chapters/36-structures-and-blueprints/demos/TypeOfType.lean
/-- info: Group Type : Type 1 -/
#guard_msgs in
#check Group Type
```

`u_2` is a universe variable: a level Lean leaves open. `Group Type` then picks the level 1. Mathlib's theorems write the same thing as `{G : Type*}`, which {{lesson 30-01}} introduced: `Type*` means "`Type u` for a fresh universe variable `u`".

**Why not let `Type` have type `Type`?** For the reason set theory has no set of all sets. Russell's paradox: the set of all sets that do not contain themselves would contain itself exactly when it does not. A type of all types, containing itself, lets a similar argument through: Jean-Yves Girard showed in his 1972 thesis (*Interprétation fonctionnelle et élimination des coupures de l'arithmétique d'ordre supérieur*, Université Paris VII) that such a system proves a contradiction, and Antonius Hurkens gave a much shorter version ("A simplification of Girard's paradox", TLCA 1995, LNCS 902). Set theory answers with classes, collections too big to be sets; Lean answers with the ladder `Type : Type 1 : Type 2 : …`. A definition can be polymorphic over the rung, as `Group.{u_2}` is, but no rung contains itself. `Prop`, where statements live, sits below `Type`: `Prop : Type`.
:::

:::misconception M12 src=math/chapters/36-structures-and-blueprints/demos/TypeOfType.lean
`Type` is not a term of type `Type`. Types are sorted into levels, called *universes*: `Nat` and `Bool` have type `Type`, `Type` has type `Type 1`, `Type 1` has type `Type 2`, and the ladder has no top. A parameter declared `G : Type` accepts only the first level, so `MyGroup Type` is refused before anyone asks whether `Type` could carry a group.
:::

:::not-proved
`one_unique` and `mul_left_cancel` assume a `MyGroup` instance; they say nothing about whether any type has one, and nothing about Mathlib's `Group`, a different class with its own laws ({{lesson 36-02}}). The laws are assumptions until an instance proves them for a type: the theorems hold for `Rot` because `examples/RotMyGroup.lean` proves the four laws there. The proofs use only the laws, `rw` and `calc`; axioms of the worked file: {{fact 36-structures-and-blueprints/examples/MyGroupBasics axioms}}.
:::

:::from-code
A class with proof fields is closer to a Rust trait or a Haskell type class than to a Java class: it describes what a type must provide, and an instance provides it for one type. The difference is that the requirements include proofs, so the compiler checks the laws, not only the method signatures. A generic function with a `[MyGroup G]` argument is like a function generic over `T: Group`: it may use only what the trait promises.
:::

:::from-math
The class is the definition "a group is a set with an operation such that…", with each "such that" a field. An instance is the sentence "the rotations form a group", with its proof attached. `{G : Type} [MyGroup G]` is how a Lean theorem says "let G be a group". Mathlib does not use a single class like this one: its `Group` sits on top of a hierarchy of weaker structures, which {{lesson 36-02}} reads.
:::

## IN YOUR EDITOR

Open `math/chapters/36-structures-and-blueprints/examples/MyGroupBasics.lean` and put the cursor at the end of the line `rw [← MyGroup.inv_mul_cancel a]`, line {{fact 36-structures-and-blueprints/examples/MyGroupBasics#s3 line}}. The Infoview shows:

:::state 36-structures-and-blueprints/examples/MyGroupBasics@s3 after

Every `1` became `a⁻¹ * a`. Move the cursor one line up and compare. Then check this lesson's exercises from the repository root:

```sh
./prove check 36-01
```

Each exercise starts in starter state. The Warm-up, for example, prints:

:::expected 36-structures-and-blueprints/exercises/01-ex1-cancel-on-the-left/CancelOnTheLeft

## PRACTICE

**Warm-up** (`36-01-ex1`): in every group, `a⁻¹ * (a * b) = b`. A blank proof; the four laws are your moves.

**Core** (`36-01-ex2`): state a lemma of your own, `inv_unique` (whatever undoes `a` from the right is `a⁻¹`), prove it from the laws, and use it to show that `a⁻¹⁻¹ = a`.

**Stretch** (`36-01-ex3`, off the clock): `MyGroup` asks only for the left inverse law. Prove that the inverse also works from the right, then the rule for the inverse of a product.

**Read the proof state** (`36-01-st`, off the clock): a teammate's rewrite with the inverse law stops on its first line. Read Lean's message and say why.

Known course bug: the grader does not yet accept `⁻¹` in the lines you write, and the Core and the Stretch need it. Until it is fixed, your proof of either one is right if the only failures `./prove check` prints are `policy:` lines about `⁻¹`. The Warm-up and the proof-state exercise need no `⁻¹` of yours and pass today.

:::exercises

## EXPLAIN IT

Open `math/chapters/36-structures-and-blueprints/NOTES.md` (run `./prove notes 36` first if it does not exist yet) and answer the three prompts under 36-01, about the Core exercise `36-01-ex2`.

Compare your answers with "36-01 check your explanation" in `math/chapters/36-structures-and-blueprints/HINTS.md`.

## CARDS

```card
id: 36-01-a
q: Which fields of `MyGroup` hold data and which hold proofs? What happens to an instance that leaves out a law?
a: `Mul.mul`, `One.one` and `Inv.inv` hold data; the four laws hold proofs. Lean refuses the instance and names each missing law (demos/MissingAxioms).
```

```card
id: 36-01-b
q: Why can't `cases` prove a theorem about every `G` with a `MyGroup` instance? What may the proof use instead?
a: `G` is an arbitrary type: Lean knows nothing about how its elements are built, and there may be infinitely many. The proof may use only what every instance supplies, the four laws, and its own hypotheses.
```
