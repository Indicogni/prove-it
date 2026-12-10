---
id: 41-01
title: Universes
minutes: 36
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [universe, Sort u]
requires: []
lens: both
lab: none
figures: [I18b, I4102]
recall: [02-05-b, 03-02-a, 40-01-b]
skills: [evidence, abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: who decides what a numeral means at a type you defined ({{lesson 02-05}}, whose deeper fold previewed the tower this lesson finishes), what the type of a theorem is ({{lesson 03-02}}), and the difference between a parameter and an index ({{lesson 40-01}}). The second card carries this lesson. A statement is a type, and a proof is a value of it; the statement itself has a type too, `Prop`. Today asks the next question up: what is the type of `Prop`, and of every other type?

## COMMIT

`List Nat` is a type, and so is `List Bool`. `List` itself takes a type and returns one, so types are values a function can receive, the way `3` is a value `Nat.succ` receives. In Lean every expression it accepts has a type. So a type, being an expression, has a type as well.

```commit
id: a
kind: choice
prompt: `Nat` has the type `Type`. What does `#check Type` print?
choice: x | `Type : Type`: `Type` is a type like `Nat`, so it is one of the values of `Type`. | misc=M12
choice: y | `Type : Type 1`: `Type` needs a type, and Lean gives it a new one above it. | correct
choice: z | `Type : Prop`: `Prop` is the most general type, so it holds `Type` too. | misc=prop-is-top
choice: w | An error: `Type` is a sort, not a value, so it has no type of its own. | misc=sorts-have-no-type
feedback: x | It is the most natural guess, and Lean refuses it on purpose. A type that contains itself lets you build a paradox of the same family as Russell's set of all sets that do not contain themselves. REASON shows Lean's refusal, line by line.
feedback: z | `Prop` holds statements, such as `2 + 2 = 4`, and the values of a statement are its proofs. `Type` is not a statement: its values are types such as `Nat`, not proofs. `Prop` turns out to be the bottom floor of the tower, not the top.
feedback: w | You have written `Type` as a value already: `(α : Type)` in a definition treats it as the type of the argument `α`, and `List` receives types as values. Every expression Lean accepts has a type, and that includes `Type` and `Prop`.
```

The second question is about statements. Read `∀ p : Prop, p → p` as "every proposition implies itself": one statement that ranges over a whole floor, every proposition at once.

```commit
id: b
kind: choice
prompt: `∀ p : Prop, p → p` ranges over every proposition. What does `#check` print after its colon: where does it live?
choice: x | `Prop`: it is a statement, like every theorem's statement. | correct
choice: y | `Type`: it ranges over the propositions, so it sits one floor above them. | misc=forall-climbs
choice: z | `Type 1`: it ranges over a whole universe, so it climbs two floors. | misc=forall-climbs
choice: w | Nowhere: a statement that ranges over itself is circular, so Lean refuses it. | misc=self-reference-refused
feedback: y | That is the rule for types, as REASON shows, and it is a good guess. But `and_swap`'s statement ranges over propositions too, and it is a theorem: a theorem's statement is a proposition, so it lives in `Prop`. Propositions are allowed to range over all propositions.
feedback: z | Count again from what you know: a theorem's statement is a proposition, and theorems such as `and_swap` range over propositions. Whatever the rule for types is, the statements you have proved since chapter 03 lived in `Prop`.
feedback: w | Lean accepts it, and you can even apply it to its own statement: the lab and REASON do exactly that, with no axioms. Ranging over a collection that contains the statement is not the same as a definition that refers to itself.
```

## LAB

Your lab is the editor. Open `chapters/41-under-the-hood/demos/TypeOfTypes.lean`. Each `#check` line sits under a comment that starts `/-- info:`; that comment holds Lean's answer, and `#guard_msgs` fails the file if Lean ever prints something else. Cover the comment, predict, then look. Put the cursor at the end of each `#check` line and the Infoview shows the same text. "Lives on" a floor means "has that floor as its type": `Nat` lives on `Type` because `Nat : Type`.

:::fold Write something before opening: which floor does `Prop` live on?
```lean src=chapters/41-under-the-hood/demos/TypeOfTypes.lean
/-- info: Prop : Type -/
#guard_msgs in
#check Prop
```
`Prop` is itself a value of `Type`, one floor up from the statements it holds.
:::

:::fold Write something before opening: `Nat → Prop` and `List Prop` mention `Prop`. Do they live in `Prop`?
```lean src=chapters/41-under-the-hood/demos/TypeOfTypes.lean
/-- info: Nat → Prop : Type -/
#guard_msgs in
#check Nat → Prop
```
```lean src=chapters/41-under-the-hood/demos/TypeOfTypes.lean
/-- info: List Prop : Type -/
#guard_msgs in
#check List Prop
```
No. Neither is a statement: the first is the type of predicates on numbers, the second the type of lists whose entries are statements. Both live in `Type`, next to `Prop` itself.
:::

:::fold Write something before opening: `List Prop` and `List Type` differ by one word. Why are they on different floors?
```lean src=chapters/41-under-the-hood/demos/TypeOfTypes.lean
/-- info: List Type : Type 1 -/
#guard_msgs in
#check List Type
```
A list lives on the floor of its entries' type. `Prop` lives in `Type`, so `List Prop` does; `Type` lives in `Type 1`, so `List Type` does.
:::

:::fold Write something before opening: `(α : Type) → α → α` and `∀ p : Prop, p → p` both range over a whole floor. Which one climbs?
The function over types climbs to `Type 1`; the statement over propositions stays in `Prop`. Reveal b prints both, and REASON states the rule.
:::

Then open `chapters/41-under-the-hood/demos/SelfApply.lean` and read `idSelf`: an identity applied to its own statement.

To check both files from the terminal, run `./prove check chapters/41-under-the-hood/demos/TypeOfTypes.lean` and the same for `SelfApply.lean`. The second prints:

:::expected 41-under-the-hood/demos/SelfApply

:::reveal a
`Type : Type 1`. From `demos/TypeOfTypes.lean`:

```lean src=chapters/41-under-the-hood/demos/TypeOfTypes.lean
/-- info: Prop : Type -/
#guard_msgs in
#check Prop

/-- info: Type : Type 1 -/
#guard_msgs in
#check Type

/-- info: Type 1 : Type 2 -/
#guard_msgs in
#check Type 1
```

`Type` has a type, and it is not `Type`: it is a new name, `Type 1`, which has the type `Type 2`, and so on up. `Prop`, where statements live, is below `Type`. Each of these is called a **universe**: a type whose values are types (or, for `Prop`, statements). REASON explains why the tower never stops and why it cannot fold back on itself.
:::

:::misconception M12 src=chapters/41-under-the-hood/demos/TypeInType.lean
`Type` is not a value of type `Type`. Asked to accept `def allTypes : Type := Type`, Lean refuses with a type mismatch: `Type` has the type `Type 1`. Types are sorted into floors, `Type : Type 1 : Type 2 : …`, with no top floor, and no floor is a value of itself.
:::

:::reveal b
`Prop`. From `demos/TypeOfTypes.lean`:

```lean src=chapters/41-under-the-hood/demos/TypeOfTypes.lean
/-- info: (α : Type) → α → α : Type 1 -/
#guard_msgs in
#check (α : Type) → α → α

/-- info: ∀ (p : Prop), p → p : Prop -/
#guard_msgs in
#check ∀ p : Prop, p → p
```

A function over every type climbs one floor, to `Type 1`. A statement over every proposition stays a proposition. And because it is a proposition, it is one of the `p` it ranges over, so it can be applied to itself (`demos/SelfApply.lean`):

```lean src=chapters/41-under-the-hood/demos/SelfApply.lean
/-- The identity applied to its own statement, and then to its own proof. -/
theorem idSelf : ∀ p : Prop, p → p := idProp (∀ p : Prop, p → p) idProp

/-- info: 'SelfApply.idSelf' does not depend on any axioms -/
#guard_msgs in
#print axioms idSelf
```

Nothing circular happened: Lean checked an ordinary application, and `#print axioms` lists no axiom at all.
:::

## REASON

### Every type has a type

If you picked `Type : Type`, you treated `Type` as one more type among the others. It is a natural reading, and the tower is what Lean uses instead.

Start at the bottom. `3` is a value, and its type is `Nat`. `Nat` is an expression too, so it has a type, `Type`: the type whose values are ordinary types such as `Nat`, `Bool` and `List Nat`. `Type` is an expression, so it needs a type, and Lean gives it a new one, `Type 1`. These floors are the **universes**, and "`X` lives on the floor `U`" means `X : U`. Every expression needs a type, and no floor is its own type (the next section shows why), so each floor needs another floor above it to be its type: `Type 1` gets `Type 2`, and so on. That is why the tower has no top.

| A value | its type | the type's type | and the next |
|---|---|---|---|
| `3` | `Nat` | `Type` | `Type 1` |
| a proof of `2 + 2 = 4` | `2 + 2 = 4` | `Prop` | `Type` |
| `Nat` | `Type` | `Type 1` | `Type 2` |

:::figure I18b caption="What you're looking at: the full tower, each floor with its Sort number; proofs live in statements, statements in Prop, Prop and Nat in Type, and each floor in the next floor up, with no top." misread="you need universes to write ordinary proofs"

You have used the two lowest floors, `Type` since chapter 01 and `Prop` since chapter 03, without naming the tower. Nearly all programs and proofs live there. The tower matters when a definition takes types as arguments, or stores them, as the rest of this lesson shows.

### Why not `Type : Type`

Ask Lean for a type whose value is `Type` itself (`demos/TypeInType.lean`):

```lean src=chapters/41-under-the-hood/demos/TypeInType.lean
def allTypes : Type := Type
```

:::read-the-error 41-under-the-hood/demos/TypeInType
- Lean underlines the value `Type`, after `:=`, on line {{fact 41-under-the-hood/demos/TypeInType first_error_line}}: the value is what fails to fit the declared type.
- "`Type` has type `Type 1`" is what Lean found. "of sort `Type 2`" adds the floor that `Type 1` itself lives on; **sort** is Lean's word for a type whose values are types, a universe. "is expected to have type `Type`" is what the declaration asked for, and "of sort `Type 1`" is that type's own floor. The two floors in the message differ by one: the value lives one floor too high.
- The cause is the request itself: a type whose values include that same type. No line elsewhere is wrong.
- No fix makes `Type` a value of `Type`, and that is the point. What Lean does accept is a declaration one floor up, `allTypes : Type 1`, because `#check Type` printed `Type 1`.
:::

Why does Lean refuse? Set theory met the same problem around 1901. Take the set R of all sets that are not members of themselves, and ask whether R is a member of R. If it is, it fails R's own test, so it is not; if it is not, it passes the test, so it is. Either answer contradicts itself (Russell's paradox), and a theory that allows R proves a contradiction. A type of all types, containing itself, lets an argument of the same family through, and with it a proof of `False`: this is Girard's paradox. That would make every theorem worthless, since `False` proves any statement at all ({{lesson 05-03}}): a checker that accepts a proof of `False` accepts a proof of everything. The tower avoids it because no floor contains itself. The fold at the end of REASON gives the sources.

### `Sort`: one name for every floor

Lean's own name for the floors is `Sort`, read "sort". `Sort u` is the floor numbered `u`, counted from 0 at the bottom. The first floors, from `demos/TypeOfTypes.lean` and `demos/WhereArrowsLand.lean`:

```lean src=chapters/41-under-the-hood/demos/TypeOfTypes.lean
/-- info: Prop : Type -/
#guard_msgs in
#check Sort 0

/-- info: Type : Type 1 -/
#guard_msgs in
#check Sort 1
```

```lean src=chapters/41-under-the-hood/demos/WhereArrowsLand.lean
universe u

/-- info: Type 1 : Type 2 -/
#guard_msgs in
#check Sort 2

/-- info: Type u : Type (u + 1) -/
#guard_msgs in
#check Sort (u + 1)
```

So `Prop` is `Sort 0`, `Type` is `Sort 1`, and `Type u` is `Sort (u + 1)`. In the last check, `u` is a **universe level**, declared by the command `universe u` at the top of the fence: a name for "some floor", the way `n` names "some number" in a theorem about every `n`.

`Prop` is the bottom floor: its values are statements, and the values of a statement are its proofs. `Prop` itself is a value one floor up, in `Type`, next to `Nat`.

### Where a `∀` lands

A function type, or a `∀`, is an expression, so it has a type too. Lean's rule has two cases (`demos/WhereArrowsLand.lean`, `demos/TypeOfTypes.lean`):

:::lean src=chapters/41-under-the-hood/demos/WhereArrowsLand.lean
- **stays:** a `∀` whose body, the part after the comma or the last arrow, is a proposition is itself a proposition, whatever it ranges over. `∀ α : Type, ∀ a : α, a = a` ranges over every type and is a `Prop`.
- **climbs:** any other function type lives on the higher of two floors: the floor where the type it ranges over lives, and the floor where its body lives. `(α : Type) → List α` ranges over the values of `Type`, and `Type` lives in `Type 1`; its body `List α` lives in `Type`; so the function type lives in `Type 1`.
:::

Read "body is a proposition" with care. `Nat → Prop` ends in `Prop`, but `Prop` is not a proposition: it is the floor of propositions, a type in `Type`. So `Nat → Prop`, the type of predicates on numbers, climbs to `Type`; `∀ n : Nat, n + 0 = n`, whose body is a proposition, stays in `Prop`. The stays rule is called **impredicativity**: `Prop` is impredicative because a `∀` over all propositions is still a proposition.

:::figure I4102 caption="What you're looking at: three floors; a ∀ over every proposition lands among the propositions it ranges over, while a function over every type lands one floor above them." misread="quantifying over a universe always climbs a floor"

:::two-handed math name="the self-applied identity"
`idProp : ∀ p : Prop, p → p` is the identity on proofs: given a proposition `p` and a proof of `p`, return that proof. Its statement is a proposition, so it is one of the `p` it accepts. Apply it to its own statement, then to itself (`demos/SelfApply.lean`):

```lean src=chapters/41-under-the-hood/demos/SelfApply.lean
/-- Every proposition implies itself. -/
theorem idProp : ∀ p : Prop, p → p := fun _ hp => hp

/-- The identity applied to its own statement, and then to its own proof. -/
theorem idSelf : ∀ p : Prop, p → p := idProp (∀ p : Prop, p → p) idProp
```

The same move one floor up fails. `idType : (α : Type) → α → α` is the identity on data, and its type lives in `Type 1`, so it is not among the `α : Type` it accepts (`demos/SelfApplyType.lean`):

{{output 41-under-the-hood/demos/SelfApplyType}}

Read the message as you read the one for `allTypes`: the argument, `(α : Type) → α → α`, has the type `Type 1`, and the parameter `α` expects a value of `Type`. One floor too high, again.
:::

:::two-handed code name="the twice helper"
`twice f a` applies `f` two times. Written once over `Sort u`, it serves every floor (`demos/UniversePoly.lean`):

```lean src=chapters/41-under-the-hood/demos/UniversePoly.lean
/-- info: UniversePoly.twice.{u} {α : Sort u} (f : α → α) (a : α) : α -/
#guard_msgs in
#check twice
```

`.{u}` in Lean's answer says that `twice` is **universe polymorphic**: one definition that Lean may use at every level `u`, with `α : Sort u`. Four uses of the same definition, at numbers, at propositions as values, at proofs and at boxes that hold types (`demos/TwiceEveryFloor.lean`):

```lean src=chapters/41-under-the-hood/demos/TwiceEveryFloor.lean
/-- info: 5 -/
#guard_msgs in
#eval twice (fun n => n + 2) 1

/-- info: twice (fun p => ¬p) True : Prop -/
#guard_msgs in
#check twice (fun p : Prop => ¬p) True

/-- info: twice (fun h => h) rfl : 2 + 2 = 4 -/
#guard_msgs in
#check twice (fun h : 2 + 2 = 4 => h) rfl

/-- info: twice (fun b => b) natBox : Box -/
#guard_msgs in
#check twice (fun b : Box => b) natBox
```

In the first use `α` is `Nat`, on the floor `Type`. In the second, `α` is `Prop` itself, also a value of `Type`. In the third, `α` is the proposition `2 + 2 = 4`, so the values are proofs and the floor is `Prop`, `Sort 0`. In the fourth, `α` is `Box`, a structure that stores a type, defined in the same file:

```lean src=chapters/41-under-the-hood/demos/TwiceEveryFloor.lean
/-- A structure that stores a type as one of its fields, and a value of that type. -/
structure Box where
  carrier : Type
  val : carrier

/-- The numbers, with the value 3. -/
def natBox : Box := ⟨Nat, 3⟩
```

Such a structure lives one floor up, because one of its fields is a type: `demos/TypeOfTypes.lean` pins its own `Box` with the same two fields:

```lean src=chapters/41-under-the-hood/demos/TypeOfTypes.lean
/-- info: TypeOfTypes.Box : Type 1 -/
#guard_msgs in
#check Box
```

Restricted to `{α : Type}`, the same body refuses a proof (`demos/TwiceTOnProof.lean`):

```lean src=chapters/41-under-the-hood/demos/TwiceTOnProof.lean
/-- Apply `f` two times; the type of the argument must live in `Type`. -/
def twiceT {α : Type} (f : α → α) (a : α) : α := f (f a)
```

```lean src=chapters/41-under-the-hood/demos/TwiceTOnProof.lean
/--
error: Application type mismatch: The argument
  2 + 2 = 4
has type
  Prop
of sort `Type` but is expected to have type
  Type
of sort `Type 1` in the application
  @twiceT (2 + 2 = 4)
-/
#guard_msgs in
example := twiceT (α := 2 + 2 = 4) (fun h => h) rfl
```

The argument `2 + 2 = 4` lives in `Prop`, and `twiceT` accepts only values of `Type`. It refuses `natBox` the same way, one floor too high instead of one too low (`demos/TwiceOnBox.lean`, whose message the read-the-state item `41-01-st` reads). The library's own types are written this way too:

```lean src=chapters/41-under-the-hood/demos/UniversePoly.lean
/-- info: List.{u} (α : Type u) : Type u -/
#guard_msgs in
#check List

/-- info: Prod.{u, v} (α : Type u) (β : Type v) : Type (max u v) -/
#guard_msgs in
#check Prod
```

A list lives on the floor of its values. A pair lives on the higher floor of its two parts: Lean writes that floor `max u v`.

You do not have to write `universe u` to get a polymorphic definition. A binder with no type, such as `{α}`, gets a fresh level from Lean, here named `u_1` (`demos/UniversePoly.lean`):

```lean src=chapters/41-under-the-hood/demos/UniversePoly.lean
/-- `twice` once more, with no type written for `α`. Which floor does Lean give it? -/
def twiceAuto {α} (f : α → α) (a : α) : α := f (f a)

/-- info: UniversePoly.twiceAuto.{u_1} {α : Sort u_1} (f : α → α) (a : α) : α -/
#guard_msgs in
#check twiceAuto
```

The `.{u_1}` in Lean's answer is the level Lean made up: `twiceAuto` serves every floor, as `twice` does. Writing `{α : Type}` instead fixes the floor to `Type`, and the definition then serves that floor only.
:::

Why may `Prop` do what `Type` may not? Part of the answer is in {{lesson 41-04}}: a proof of a proposition can be taken apart only to build another proof, never data, with a short list of exceptions there called large elimination. That restriction is what keeps a `Prop` that quantifies over itself from being turned into a type of all types. Making `Type` behave like `Prop` as well would let Girard's argument through; the fold at the end of REASON gives the sources.

### A type lives on one floor only

`Nat` lives in `Type`, and `Type` lives in `Type 1`. Is `Nat` also a value of `Type 1`? Ask Lean (`demos/NotCumulative.lean`):

:::expected 41-under-the-hood/demos/NotCumulative

No. Each type lives on exactly one floor: the universes are **not cumulative**. A definition that wants `Nat` one floor up must lift it explicitly; the library's `ULift` is a structure for that, and few proofs need it. Two consequences follow. A definition restricted to `{α : Type}` refuses anything from another floor, such as a proof or a `Box`, as `twiceT` did; that is why `twice` asks for `Sort u`. And when Lean has not yet decided a floor, its messages show a level whose name starts with `?u`; it means "some floor, still to be worked out" (the message of `demos/OrNoData.lean` has one).

:::paper
Claim: the identity on propositions can be applied to its own statement. Let I be the statement "for every proposition p, p implies p", and let i be its proof: given p and a proof of p, return that proof. I is a proposition, because a statement that ranges over all propositions is itself a proposition (impredicativity). So I is one of the p that i accepts: i applied to I gives a proof of "I implies I", and applied once more to i itself gives a proof of I. No assumption was used beyond the definition of i, and nothing about "itself" is circular, because the step "I is a proposition" was settled by the rule before i was applied.
:::

:::not-proved
Nothing new beyond {{lesson 12-05}}.
:::

:::deeper Girard's paradox and where to read about it
Jean-Yves Girard showed in his 1972 thesis (*Interprétation fonctionnelle et élimination des coupures de l'arithmétique d'ordre supérieur*, Université Paris VII) that a type system with a type of all types, containing itself, is inconsistent: it proves a contradiction. Antonius Hurkens gave a much shorter version, "A simplification of Girard's paradox" (Typed Lambda Calculi and Applications, TLCA 1995, Lecture Notes in Computer Science 902). His version runs in a system weaker than `Type : Type`: one with two levels that both allow the stays rule, one inside the other. Lean has one such level, `Prop`, at the bottom; every floor above it follows the climbs rule, and no floor contains itself. On top of that, Lean restricts what a proof can be taken apart into, so that data never depends on the inside of a proof ({{lesson 41-04}}, large elimination). The universes section and the chapter "Axioms and Computation" of [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/) describe Lean's side.
:::

:::from-code
Generics range over types: `List<T>` in Java or `Vec<T>` in Rust take a type parameter. `α : Sort u` ranges over one floor of Lean's tower at a time, and the level `u` says which, so a definition over `Sort u` works on every floor: on data, on types that hold types, and on proofs. That last one has no counterpart in a language with generics, where a type parameter never stands for a statement.
:::

:::from-math
Impredicativity is ordinary practice: the subgroup generated by a set S is the intersection of all subgroups containing S, a definition that quantifies over a collection containing the subgroup being defined, and Leibniz equality (`41-01-ex2m`) quantifies over all properties. `Prop`'s stays rule makes such definitions propositions; predicative foundations, such as Martin-Löf's type theory, forbid them.

Set theory has its own tower: the cumulative hierarchy, and Grothendieck universes, sets big enough to do ordinary mathematics inside, each one a member of the next. In that tower each level contains the levels below it. Lean's universes do not: `Nat` lives in `Type` and is not a value of `Type 1` (`demos/NotCumulative.lean`). Mathlib writes `Type*` for "a type on some floor", which you may have met on the math path; it is the same `Type u`, with a fresh level name.
:::

## IN YOUR EDITOR

Open `chapters/41-under-the-hood/demos/TwiceEveryFloor.lean` and put the cursor at the end of the line `#eval twice (fun n => n + 2) 1`. The Infoview shows the value that the `/-- info:` comment above it pins.

Copy the file first, so the course's demo stays as it is. Make your own folder once with `./prove my-proofs init` (skip it if `my-proofs/` exists), then run `cp chapters/41-under-the-hood/demos/TwiceEveryFloor.lean my-proofs/`. In the copy, change `{α : Sort u}` in the definition of `twice` to `{α : Type}`. Before you look, say which of the four uses turn red. Then look and read the first message.

:::fold Write something before opening: which uses turn red?
The third and the fourth. The first uses `Nat` and the second `Prop`, and both live in `Type`, so `{α : Type}` still accepts them; `demos/TwiceTOnProof.lean` pins both uses with `twiceT`, the restricted copy:

```lean src=chapters/41-under-the-hood/demos/TwiceTOnProof.lean
/-- info: 5 -/
#guard_msgs in
#eval twiceT (fun n => n + 2) 1

/-- info: twiceT (fun p => ¬p) True : Prop -/
#guard_msgs in
#check twiceT (fun p : Prop => ¬p) True
```

The third uses a proposition, whose values are proofs on the floor `Prop`, one floor too low (`demos/TwiceTOnProof.lean` pins that message); the fourth uses `Box`, on `Type 1`, one floor too high (`demos/TwiceOnBox.lean`). If you said all four, you read `Prop` in the second use as a statement; there `α` is `Prop` itself, a value of `Type`. If you said only the third, you forgot that a structure holding a type lives one floor up.
:::

From the repository root, check the unchanged file:

```sh
./prove check chapters/41-under-the-hood/demos/TwiceEveryFloor.lean
```

You should see:

:::expected 41-under-the-hood/demos/TwiceEveryFloor

Then check this lesson's exercises:

```sh
./prove check 41-01
```

All four start in starter state: two answer files with empty answers, and two Lean files with `sorry` in each gap.

## PRACTICE

**Warm-up** (`41-01-ex1`): seven terms, none of them in the lesson's demos. For each, write the type `#check` prints after its colon. Use the stays and climbs rules, then check your answers.

**Core, code** (`41-01-ex2`): a value with a number attached, `Tagged α`, written once over `Sort u`. Write `Tagged.map`, prove that it keeps the tag and that mapping the identity changes nothing, then use it on a proof.

**Core, math** (`41-01-ex2m`): Leibniz equality, "every property of `a` is a property of `b`", defined by a `∀` over every predicate on numbers. Prove that it agrees with `=`, and that it is symmetric by choosing the property yourself.

Do either Core variant; both count.

**Read the proof state** (`41-01-st`, off the clock): `twiceT`, restricted to `{α : Type}`, applied to a `Box`. Read Lean's message: which floor the argument lives on, which floor the parameter accepts, what the `?m` name stands for, and what to write instead of `Type`.

:::exercises

## EXPLAIN IT

Open `chapters/41-under-the-hood/NOTES.md` (run `./prove notes 41` first if it does not exist yet) and answer the three prompts under 41-01, about the Core exercise you did, `41-01-ex2` or `41-01-ex2m`.

Compare your answers with "41-01 check your explanation" in `chapters/41-under-the-hood/HINTS.md`.

## CARDS

```card
id: 41-01-a
q: What does `#check Prop` print, and what does it tell you about the tower?
a: `Prop : Type` (`demos/TypeOfTypes.lean`). `Prop` is `Sort 0`, the bottom floor, whose values are statements; `Prop` itself is a value one floor up, in `Type`, which is `Sort 1` and lives in `Type 1`, and so on with no top floor.
```

```card
id: 41-01-b
q: Why is `∀ p : Prop, p → p` a `Prop`, while `(α : Type) → α → α` lives in `Type 1`?
a: A `∀` whose body is a proposition is a proposition, whatever it ranges over: `Prop` is impredicative. Any other function type lives on the higher of two floors: the floor where the bound type lives and the floor of its body. In `(α : Type) → α → α` the bound type is `Type`, which lives in `Type 1`, and the body `α → α` lives in `Type`; the higher is `Type 1`. So the statement can be applied to itself (`idSelf`), and the type-level identity cannot.
```
