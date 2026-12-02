---
id: 02-05
title: How Lean finds `+`, `==` and a printer: classes and instances
minutes: 40
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [class, instance, deriving, "[C α]", "#synth", OfNat, Add, Mul, BEq, Repr, ToString, Hashable]
requires: []
lens: both
lab: none
figures: [I18, I34, I153]
recall: [02-01-a|02-00-b, 02-03-b|02-00-a, 01-04-b|01-00-a]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: from {{lesson 02-01}}, how many values a structure has; from {{lesson 02-03}}, why a recursion on a list stops; and from {{lesson 01-04}}, why the course turns `autoImplicit` off. On the math fast lane, {{lesson 01-00}} and {{lesson 02-00}} taught the same ideas. Two of them meet this lesson directly. A class is a structure, and an instance is one value of it. And next to the implicit arguments of {{lesson 01-04}}, which Lean fills in for you, comes a new kind, written in square brackets, which Lean fills in by searching.

## COMMIT

Two structures from this chapter come back, one for each lens, and commit a asks the same question of both. Each has two values and no `deriving` clause.

:::two-handed code name="the session lines"
A **session** is a login session stored as three yes-or-no flags, the structure from {{lesson 02-01}} (or {{lesson 02-00}} on the fast lane). Here it is again, with two values, as `demos/ReprMissing.lean` writes it:

```lean
/-- A login session as three independent flags, with no `deriving` clause. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

/-- Signed in, still in time, not cancelled. -/
def current : Session := ⟨true, false, false⟩

/-- Cancelled by an administrator. -/
def revokedOne : Session := ⟨true, false, true⟩
```
:::

:::two-handed math name="the fraction lines"
A **fraction** is stored as two natural numbers, the structure `Frac` from {{lesson 02-01}} (or {{lesson 02-00}} on the fast lane). Here it is again, with one half written two ways, as `demos/FracMissing.lean` writes it:

```lean
/-- A fraction `num / den` with natural-number parts, with no `deriving` clause. -/
structure Frac where
  num : Nat
  den : Nat

/-- One half. -/
def half : Frac := ⟨1, 2⟩

/-- Two quarters. -/
def alsoHalf : Frac := ⟨2, 4⟩
```
:::

`⟨ ⟩` is read "angle brackets" and builds a structure value from its fields in order; type it as `\<` and `\>`. As in {{lesson 02-01}} and {{lesson 02-00}}, the line `#eval current` prints the session with its three fields, and `#eval half` prints the fraction with its two. Now two more lines for each type. A **phase**, which comes back later, is one of the four situations of a session, the enum `Phase` from {{lesson 02-02}} (or {{lesson 02-00}}): signed out, active, expired or revoked.

```commit
id: a
kind: choice
prompt: `#eval current` prints the fields of the session `current`, and `#eval half` the fields of the fraction `half`. Which other lines does Lean accept: a list of the two values of a type (`#eval [current, revokedOne]`, `#eval [half, alsoHalf]`), and `==` between them (`#eval current == revokedOne`, `#eval half == alsoHalf`)?
choice: x | Both kinds, because Lean can print any value and compare any two values of the same type. | misc=everything-printable
choice: y | Only the lists, because a list prints each element the way Lean printed the single value. | misc=M55
choice: z | Only the comparisons, because `==` compares the fields one by one. | misc=beq-builtin
choice: w | Neither, because one printed value gave its type no printer, and nothing gave the type `==`. | correct
feedback: x | Lean can do neither out of the box. Printing a value needs a printer for its type, and `==` needs a comparison for its type. Neither `Session` nor `Frac` was given one; the LAB shows what Lean says.
feedback: y | A list does print its elements with its elements' printer. But neither type has a printer: Lean made one up for the single line `#eval current` or `#eval half`, and kept nothing. When the list asks for a printer for the element type, there is none to find. Nothing is inherited from that one line.
feedback: z | Comparing field by field is what a derived `==` would do, but nobody asked Lean to write one. `==` is not built into every type; a type gets it from an instance.
feedback: w | Right. Lean refuses both kinds of line, with two different messages. One printed value did not give its type a printer, and no line gave the type `==`.
```

Commit b is about a type of your own for remainders. Divide a natural number by 5 and the remainder is 0, 1, 2, 3 or 4. `n % 5` (read "n mod 5") computes it. `Mod5` stores one remainder in its field `val` (not the five-constructor `Mod5` that {{lesson 02-00}} builds on the math fast lane); `deriving Repr` gives it a printer, which REASON explains.

```lean
/-- A remainder modulo 5, stored as a natural number. -/
structure Mod5 where
  val : Nat
  deriving Repr
```

The next lines, also from `demos/NumeralsOfNat.lean`, tell Lean what a numeral written at type `Mod5` means: for every natural number `n`, the numeral `n` at type `Mod5` is the `Mod5` holding `n % 5`. `OfNat Mod5 n` is a class, a structure whose one field `ofNat` says which value the numeral `n` stands for at type `Mod5`; `instance (n : Nat)` gives that value for every `n` at once, and `where` gives the field `ofNat` its value. `(7 : Mod5)` asks for the numeral 7 at type `Mod5`.

```lean
/-- How to read a numeral `n` as a `Mod5`: keep its remainder after division by 5. -/
instance (n : Nat) : OfNat Mod5 n where
  ofNat := ⟨n % 5⟩
```

```commit
id: b
kind: choice
prompt: What does `#eval (7 : Mod5)` print?
choice: x | `{ val := 7 }`, because the numeral 7 is the number seven, whatever type it is written at. | misc=numeral-is-nat
choice: y | `{ val := 2 }`, because the instance says what the numeral 7 means at this type. | correct
choice: z | `7`, because a numeral has no type of its own, so Lean prints it as written. | misc=M9
choice: w | An error, because 7 is not a remainder after division by 5, so it cannot be a `Mod5`. | misc=numeral-is-nat
feedback: x | A numeral is not one fixed number. It means whatever the expected type's numeral instance says, and this instance keeps only the remainder.
feedback: y | Right. The numeral 7 at type `Mod5` means `⟨7 % 5⟩`, and `7 % 5` is 2.
feedback: z | Every numeral gets a type before anything runs. Here the type is `Mod5`, written in the brackets, and Lean prints a `Mod5` value with its field.
feedback: w | The instance accepts every natural number `n` and keeps its remainder, so 7 is allowed and becomes 2. Without the instance, Lean would refuse the numeral; REASON shows that message.
```

## LAB

This lesson has two example files. Open each in the Lean playground, with nothing installed:

{{live 02-data-you-define/examples/Vectors}}

{{live 02-data-you-define/examples/Remainders}}

**Printing and comparing.** Here is what Lean says to the lines of commit a. As in chapter 01, the comment above each `#eval` is what Lean printed, and `#guard_msgs` makes the course's build fail if Lean ever prints something else.

:::two-handed code name="the session lines"
From `demos/ReprMissing.lean`:

```lean
/-- info: { loggedIn := true, expired := false, revoked := false } -/
#guard_msgs in
#eval current

/--
error: could not synthesize a `Repr` or `ToString` instance for type
  List Session
-/
#guard_msgs in
#eval [current, revokedOne]

/--
error: failed to synthesize instance of type class
  BEq Session

Hint: Adding the command `deriving instance BEq for ReprMissing.Session` may allow Lean to derive the missing instance.
-/
#guard_msgs in
#eval current == revokedOne
```

Now the same structure with one more line, from `demos/DerivingFixes.lean`. The values `current` and `revokedOne` are defined as before.

```lean
/-- A login session as three independent flags, with derived instances. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
  deriving Repr, BEq
```

The same two lines now print:

```lean
/--
info: [{ loggedIn := true, expired := false, revoked := false }, { loggedIn := true, expired := false, revoked := true }]
-/
#guard_msgs in
#eval [current, revokedOne]

/-- info: false -/
#guard_msgs in
#eval current == revokedOne
```
:::

:::two-handed math name="the fraction lines"
From `demos/FracMissing.lean`:

```lean
/-- info: { num := 1, den := 2 } -/
#guard_msgs in
#eval half

/--
error: could not synthesize a `Repr` or `ToString` instance for type
  List Frac
-/
#guard_msgs in
#eval [half, alsoHalf]

/--
error: failed to synthesize instance of type class
  BEq Frac

Hint: Adding the command `deriving instance BEq for FracMissing.Frac` may allow Lean to derive the missing instance.
-/
#guard_msgs in
#eval half == alsoHalf
```

Now the same structure with one more line, from `demos/FracDerived.lean`. The values `half` and `alsoHalf` are defined as before.

```lean
/-- A fraction `num / den` with natural-number parts, with derived instances. -/
structure Frac where
  num : Nat
  den : Nat
  deriving Repr, BEq
```

Before you read on, predict `#eval half == alsoHalf`: both values name one half. The same two lines now print:

```lean
/-- info: [{ num := 1, den := 2 }, { num := 2, den := 4 }] -/
#guard_msgs in
#eval [half, alsoHalf]

/-- info: false -/
#guard_msgs in
#eval half == alsoHalf
```
:::

:::reveal a
"Neither" is right. Without instances, Lean prints one value of each type and refuses both lists and both `==` lines. With the `deriving` line all four work. The lists print each value with its fields as stored: two quarters stay `{ num := 2, den := 4 }`. `current == revokedOne` answers `false`, since the two sessions differ in `revoked`. `half == alsoHalf` answers `false` too, though both name one half: the derived `==` compares the fields, and 1 is not 2. If you picked "only the lists", REASON's M55 callout is for you.
:::

**Numerals at a type of your own.** The file `examples/Remainders.lean` defines `Mod5` with three instances: what a numeral means, how to add, and how to multiply. In each, the result is the remainder after division by 5. Predict each line:

| Line | Your prediction |
|---|---|
| `#eval (7 : Mod5)` | |
| `#eval (5 : Mod5)` | |
| `#eval (4 : Mod5) + 4` | |
| `#eval (3 : Mod5) * 4` | |
| `#eval (2 : Mod5) * 3` | |
| `#eval [(1 : Mod5) * 2, 2 * 2, 3 * 2, 4 * 2]` | |
| `#eval (7 : Nat)` | |
| `#eval 3 * 4` | |
| `#eval (⟨7⟩ : Mod5)` | |

:::reveal b
`{ val := 2 }` is right, because `7 % 5` is 2. Lean's answers for the table:

| Line | Lean prints |
|---|---|
| `#eval (7 : Mod5)` | {{fact 02-data-you-define/examples/Remainders#seven eval}} |
| `#eval (5 : Mod5)` | {{fact 02-data-you-define/examples/Remainders#five eval}} |
| `#eval (4 : Mod5) + 4` | {{fact 02-data-you-define/examples/Remainders#fourPlusFour eval}} |
| `#eval (3 : Mod5) * 4` | {{fact 02-data-you-define/examples/Remainders#threeTimesFour eval}} |
| `#eval (2 : Mod5) * 3` | {{fact 02-data-you-define/examples/Remainders#twoTimesThree eval}} |
| `#eval [(1 : Mod5) * 2, 2 * 2, 3 * 2, 4 * 2]` | {{fact 02-data-you-define/examples/Remainders#timesTwo eval}} |
| `#eval (7 : Nat)` | {{fact 02-data-you-define/examples/Remainders#sevenNat eval}} |
| `#eval 3 * 4` | {{fact 02-data-you-define/examples/Remainders#threeTimesFourNat eval}} |
| `#eval (⟨7⟩ : Mod5)` | {{fact 02-data-you-define/examples/Remainders#rawSeven eval}} |

The first row is commit b. The same numeral at type `Nat` is {{fact 02-data-you-define/examples/Remainders#sevenNat eval}}, and `3 * 4` is {{fact 02-data-you-define/examples/Remainders#threeTimesFourNat eval}} at `Nat` but {{fact 02-data-you-define/examples/Remainders#threeTimesFour eval}} at `Mod5`. The numeral and the `*` are written the same way; the type decides what they mean. The last row builds a value with angle brackets instead of a numeral, so no instance runs, and it stores 7.
:::

**Adding vectors.** The file `examples/Vectors.lean` defines `Vec2`, a vector in the plane with integer coordinates, the vectors `v` (one step right, two up) and `w` (three right, five down), and one `instance` declaration that says how to add two vectors. It also defines `double`, a function that adds a value to itself for any type that has `+`. Before you read the table, predict `v + w`.

| Line | Your prediction |
|---|---|
| `#eval v + w` | |
| `#eval w + v` | |
| `#eval v + v + v` | |
| `#eval v + w == ⟨4, -3⟩` | |
| `#eval double v` | |
| `#eval double 21` | |

:::fold Write something before opening: your predictions, then compare with what Lean printed
| Line | Lean prints |
|---|---|
| `#eval v + w` | {{fact 02-data-you-define/examples/Vectors#sum eval}} |
| `#eval w + v` | {{fact 02-data-you-define/examples/Vectors#sumSwapped eval}} |
| `#eval v + v + v` | {{fact 02-data-you-define/examples/Vectors#threeV eval}} |
| `#eval v + w == ⟨4, -3⟩` | {{fact 02-data-you-define/examples/Vectors#sumCheck eval}} |
| `#eval double v` | {{fact 02-data-you-define/examples/Vectors#doubleV eval}} |
| `#eval double 21` | {{fact 02-data-you-define/examples/Vectors#doubleNat eval}} |
:::

In the playground, delete the `instance` declaration of `Vectors.lean`, all three of its lines: the doc comment `/-- How to add two vectors … -/`, the line `instance : Add Vec2 where`, and the line `add a b := …` under it. Then look at what `#eval v + w` says. REASON reads that message.

## REASON

The course keeps a register of common misconceptions, and two of its entries belong to this lesson. Both mention **elaboration**: Lean's first pass over what you wrote, in which it works out the type of every piece and fills in what you left out, before anything runs.

:::misconception M9 src=chapters/02-data-you-define/demos/NumeralsOfNat.lean
If you picked `{ val := 7 }` or `7` in commit b, you read the numeral as one fixed number. In Lean a numeral gets its meaning from its type: at `Nat`, 7 is seven; at `Mod5`, it is whatever the `OfNat` instance says, here the remainder 2.
:::

:::misconception M55 src=chapters/02-data-you-define/demos/AddInstance.lean
If you picked "only the lists" in commit a, you expected a list to inherit a printer from `Session` or `Frac`. Lean's classes are not classes in the object-oriented sense: a class is a structure of operations, and Lean finds a value of it by search, separately for every type it needs. An instance for a type is never inherited by a list of it; the list's printer has to find the element's printer anew, and one printed value leaves nothing behind to find.
:::

### How Lean finds `+`

Here is what `v + w` says before `Vec2` has an `instance` line, from `demos/AddInstance.lean`:

```lean
/--
error: failed to synthesize instance of type class
  HAdd Vec2 Vec2 ?m.4

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#eval v + w
```

Read it a phrase at a time. "Failed to synthesize" means Lean searched for something and found nothing. What it searched for is an **instance of a type class**, the subject of this lesson. `HAdd Vec2 Vec2 ?m.4` names the class and its types. `+` is shorthand for an operation of the class `HAdd`, which adds a value of one type to a value of another type and returns a third. `?m.4` is a placeholder Lean made for the result type, which it had not worked out yet. The hint names a setting that prints the search step by step; a fold below shows that printout.

A **class** is a structure whose fields are operations. The library's `Add α` has one field, `add : α → α → α`. An **instance** is a value of that structure for one type. Here is the instance the demo adds:

```lean
/-- Add two vectors coordinate by coordinate. -/
instance : Add Vec2 where
  add v w := ⟨v.x + w.x, v.y + w.y⟩
```

`where` builds a structure value one field per line. The same instance can be written with angle brackets, `⟨fun v w => ⟨v.x + w.x, v.y + w.y⟩⟩`: the outer pair builds the `Add` structure, whose one field is the function, and the inner pair builds the vector. After this line, `v + w` prints {{fact 02-data-you-define/examples/Vectors#sum eval}}.

:::fold Write something before opening: the error asked for `HAdd`, and the instance gives `Add`. How do the two meet?
The library connects the two classes: from any `Add α` it builds an `HAdd α α α`. `Vectors.lean` asks which instance does that:

```lean
/-- info: instHAdd -/
#guard_msgs in
#synth HAdd Vec2 Vec2 Vec2
```
:::

`#synth` runs the search on its own and prints the instance it found. Lean names an instance you leave unnamed after its class and type, so `#synth Add Vec2` prints `instAddVec2`, and `#synth Add Nat` prints the library's `instAddNat`. Every `+` you have written, from chapter 01 on, went through such a search.

Where does Lean search? Among the instances declared so far: the library's, and those above the current line of your file. That is why the demo's first `v + w` failed and the same line after the instance printed a vector. And why not write a function `Vec2.add` and call it? You could. The instance buys two things a plain function cannot: the shared symbol `+`, and every function already written for "any type with `+`", which you meet next.

:::familiar code
If you program, you know this shape: a class is an interface, a named set of operations, and an instance is its implementation for one type.
:::

:::fold Write something before opening: can you write a class of your own, and what does its operation's type look like?
Yes. It looks like a structure, with the word `class` in place of `structure`, and its instances look like structure values:

```lean
/-- A class of our own: types whose values have a size. -/
class Size (α : Type) where
  size : α → Nat

/-- The size of a string is its number of characters. -/
instance : Size String where
  size s := s.length
```

`String` is a type from Lean's library, and the instance gives it a `size` anyway. Now look at the type of `Size.size` with every argument shown:

```lean
/-- info: @Size.size : {α : Type} → [self : Size α] → α → Nat -/
#guard_msgs in
#check @Size.size
```

Read it as: for a type `α`, given an instance of `Size α`, from a value of `α` to a `Nat`.
:::

Square brackets in a type, such as `[Add α]` in `double` below, mark a new kind of argument. `[ ]` is read "instance-implicit": an argument that Lean fills in by instance search. In {{lesson 01-04}} (or {{lesson 01-00}} on the fast lane) you met the other two binder kinds:

| Binder | Read | Who fills the argument |
|---|---|---|
| `( )` | explicit | you |
| `{ }` | implicit | Lean, from the types of the other arguments (unification) |
| `[ ]` | instance-implicit | Lean, by searching its instances |

:::figure I153 caption="What you're looking at: the three bracket shapes of a signature, ( ), { } and [ ], and who fills each kind of argument at a call: you, Lean by unification, or Lean by instance search." misread="implicit means optional"

Figure I153, from {{lesson 01-04}} on the core paths, draws the same three rows. Its last row is the new one: an argument in square brackets is required like the others, and the search fills it.

You can write the brackets yourself. `Vectors.lean` defines `double` once, for every type that has `+`:

```lean
/-- Add a value to itself, for any type `α` that has `+`. -/
def double {α : Type} [Add α] (a : α) : α := a + a
```

The LAB showed `double v` and `double 21`.

:::fold Write something before opening: `double` is written once. Which instance does Lean use for `double v`, and when does it choose it?
`instAddVec2`, chosen while Lean reads `double v`, before anything runs. The type of `v` fixes `α` to `Vec2` (the `{ }` argument), and then the search fills the `[Add α]` argument with the instance for `Vec2`. For `double 21` the same two steps give `Nat` and `instAddNat`. `double` itself never looks at which type it got.
:::

For a type with no instance the search fails, and Lean says so before anything runs:

```lean
/--
error: failed to synthesize instance of type class
  Add String

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#eval double "ab"
```

:::from-code
A class is close to an interface in Java or C#: a named set of operations a type can provide. The analogy breaks in three places. An instance belongs to a type, not to an object: no value carries its own `+`, and Lean picks the instance while it reads `v + w`, from the types alone. You can give an instance to a type you did not write, as `Size String` does. And an instance is not inherited from a value: `Session` had no printer until a line gave it one, and a list of sessions found none. Haskell's type classes, where the idea comes from, and Rust's traits are closer.
:::

### Numerals mean what an instance says

A numeral is a class operation too. `7` is shorthand for `OfNat.ofNat 7`, and Lean asks for an instance of `OfNat T 7`, where `T` is the type the numeral is wanted at. When nothing says which type, Lean falls back to `Nat`, from `demos/NumeralsOfNat.lean`:

```lean
/-- info: 2 : Nat -/
#guard_msgs in
#check 2

/-- info: 0 -/
#guard_msgs in
#eval 2 - 3

/-- info: -1 -/
#guard_msgs in
#eval (2 - 3 : Int)
```

`2 - 3` is 0 at `Nat`, which has no negative numbers, and -1 at `Int`. Same text, two types, two answers. Before `Mod5` had its instance, the same demo asked for `(7 : Mod5)`:

```lean
/--
error: failed to synthesize instance of type class
  OfNat Mod5 7
numerals are polymorphic in Lean, but the numeral `7` cannot be used in a context where the expected type is
  Mod5
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#check (7 : Mod5)
```

Line by line: the search for `OfNat Mod5 7` found nothing. "Numerals are polymorphic" means one numeral can stand for values of many types. This one cannot stand for a `Mod5`, "due to the absence of the instance above", the instance named on the second line. With `instance (n : Nat) : OfNat Mod5 n`, the search succeeds for every numeral at once, and 7 means `⟨7 % 5⟩`.

:::fold Write something before opening: in `Remainders.lean`, `(7 : Mod5) == 2` is {{fact 02-data-you-define/examples/Remainders#sevenIsTwo eval}}. What is `(⟨7⟩ : Mod5) == 2`, and why?
{{fact 02-data-you-define/examples/Remainders#rawSevenIsTwo eval}}. Angle brackets build the structure value directly, so no numeral instance runs and the field holds 7. The numeral `2` on the right still goes through the instance and holds 2, and the derived `==` compares the fields. The type allows the value `⟨7⟩`; only the instances keep their own results below 5.
:::

:::familiar math
If you write proofs, this is arithmetic modulo 5: numerals name residues, and 3 ⋅ 4 = 12 leaves remainder 2. The new part is who decides: a written instance, not a convention of the reader.
:::

### `==`, a printer, and `deriving`

Back to the session and the fraction. Their messages in the LAB name the missing instances: `Repr` or `ToString` for printing, `BEq` for `==`. The `BEq` message even names the fix. A `deriving` clause asks Lean to write such instances from the type's definition:

| You write | Lean writes an instance of | Which gives you |
|---|---|---|
| `deriving Repr` | `Repr Session` | a printer for `#eval`, also inside lists |
| `deriving BEq` | `BEq Session` | `==`, comparing field by field |

The same rows hold for `Frac`. "Field by field" is the whole of a derived `==`: it compares what is stored, not what the value stands for, which is why `half == alsoHalf` answered `false`. A `BEq Frac` that cross-multiplies can be written by hand, and Lean checks no law for it; on this type it would also answer `true` for `⟨0, 0⟩` against every fraction, the junk value of {{lesson 02-01}} (or {{lesson 02-00}} on the fast lane).

The same clause can derive more classes; {{lesson 03-01}} adds the one that lets Lean decide a statement `s = t`.

Two classes print. `Repr` writes a value the way Lean code would write it, and `deriving Repr` writes it for you. `ToString` turns a value into text for people, through the function `toString`, and you write it by hand, since Lean has no `deriving` for it. `demos/TwoPrinters.lean` gives one vector both printers:

```lean
/-- info: { x := 3, y := -5 } -/
#guard_msgs in
#eval w

/-- info: "(3, -5)" -/
#guard_msgs in
#eval toString w
```

The same demo shows the `deriving` attempt for `ToString` failing, and `#eval` falling back to a hand-written `ToString` for a type with no `Repr`. Lists get either printer from their elements. The core exercise writes a `ToString` for `Phase`.

Why did one session, and one fraction, print with no instance? For a single value whose type has no printer, `#eval` tries to build one for that one command. For `Session` and `Frac` that works, and Lean keeps nothing for later lines. The list line gets no such help: it asks for a printer for `List Session`, and the library's list printer asks in turn for a printer for `Session`.

### Instance search is a search

That last sentence is the heart of instance search. Lean starts from a goal, "a printer for `List Session`", and looks for instances that could produce it. The list instance can, if a smaller goal is met first: a printer for each element. If the smaller goal has no instance, the whole search fails, even though the list instance exists.

:::figure I34 caption="What you're looking at: the search for a printer for a list. While the element has no printer, both candidates fail. Once it has one, candidate 1 still fails on one more instance it needs, and candidate 2 succeeds." misread="instances are inherited like OOP classes"

Nothing in the list instances changed between the two panels. Only the answer to the smaller goal did; the library has two candidate list printers, and the fold below shows Lean trying both. That is also why your printer for `Phase` in the core exercise prints lists of phases too.

:::deeper Lean's own record of the search
`demos/InstanceSearchTrace.lean` turns on the setting the hint names and asks for a printer for a list of sessions, where `Session` has no `deriving` clause. This is Lean's record, unabridged; the check marks are Lean's, and a ✅️ marks a step that ran, not a goal that was met.

```lean
/--
error: failed to synthesize
  Repr (List Session)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
---
trace: [Meta.synthInstance] ❌️ Repr (List Session)
  [Meta.synthInstance] ✅️ new goal Repr (List Session)
    [Meta.synthInstance.instances] #[@instReprList, @instReprListOfReprAtom]
  [Meta.synthInstance.apply] ✅️ apply @instReprListOfReprAtom to Repr (List Session)
    [Meta.synthInstance.tryResolve] ✅️ Repr (List Session) ≟ Repr (List Session)
    [Meta.synthInstance] ✅️ no instances for Repr Session
      [Meta.synthInstance.instances] #[]
  [Meta.synthInstance.apply] ✅️ apply @instReprList to Repr (List Session)
    [Meta.synthInstance.tryResolve] ✅️ Repr (List Session) ≟ Repr (List Session)
    [Meta.synthInstance] ✅️ no instances for Repr Session
      [Meta.synthInstance.instances] #[]
  [Meta.synthInstance] result <not-available>
-/
#guard_msgs in
set_option trace.Meta.synthInstance true in
#synth Repr (List Session)
```

Read the indentation as the tree of figure I34. The library has two list printers, and Lean tries both. Each opens the smaller goal `Repr Session`, and each time the list of candidate instances is empty, `#[]`. The same demo repeats the search for a session type that derives `Repr`, the lower panel of figure I34: the first candidate, `instReprListOfReprAtom`, finds `instReprPrintableSession` for the element and then fails on one more goal it needs, `ReprAtom PrintableSession`; the second, `instReprList`, ends the search.
:::

### Two examples of one move

:::two-handed code name="the vector example"
`Vec2` is your type; `+` is the library's symbol. One instance connects them: `instance : Add Vec2` adds coordinate by coordinate, and from then on `v + w`, `v + v + v`, and every function written for any type with `+`, such as `double`, work on vectors. Lean finds `instAddVec2` when it reads `v + w`, from the types alone, so a type with no instance fails before anything runs.
:::

:::two-handed math name="the remainder example"
`Mod5` is your type; numerals and `*` are the library's notation. Three instances give them meaning modulo 5. The numeral 7 means the remainder 2, `(3 : Mod5) * 4` evaluates to {{fact 02-data-you-define/examples/Remainders#threeTimesFour eval}}, and `(2 : Mod5) * 3` to {{fact 02-data-you-define/examples/Remainders#twoTimesThree eval}}, so 2 and 3 are inverses modulo 5. Each instance reduces its result, so the arithmetic never leaves the remainders 0 to 4. The type itself still allows `⟨7⟩`, a value no instance produces; a type that rules it out needs a proof inside it: `Residue n` in {{lesson 07-03}} (on the core and express paths) carries one, `val < n`.
:::

Both examples make the same move: the type is yours, the notation is shared, and an instance connects them.

:::from-math
"ℝ is a field" fixes an addition and a multiplication on ℝ, and every later formula uses them without saying so. A class is a signature: operations, plus, in Mathlib's algebraic classes, fields for the laws, whose proofs every instance must supply. An instance equips one type with that structure, as "ℝ with its usual addition" equips the set ℝ. The classes of this lesson carry no laws: Lean checks no associativity for `Add Vec2` and no law at all for `Mul Mod5`; Mathlib's law-carrying classes, such as `Field`, come in chapter 30. Instance search is the formal version of "with its usual structure", with one difference: a type with no instance has no `*`, as `Vec2` had no `+`.
:::

### What the checks cover

Today's exercises are graded by hidden checks such as "`-(2 : Mod5) == ⟨3⟩` evaluates to `true`". Each check settles the one expression it evaluates. Six checks on `Mod5` say nothing about the numerals they skip, and none of them tries a value such as `⟨7⟩`, which never went through an instance. The printer for `Phase` is the exception: its type has four values, and its checks try all four.

:::not-proved
Nothing new beyond {{lesson 02-03}} (or {{lesson 02-00}} on the fast lane).
:::

:::deeper Every type has a type
`#check` on a list constructor shows something new, from `demos/UniverseGlimpse.lean`:

```lean
/-- info: @List.cons : {α : Type u_1} → α → List α → List α -/
#guard_msgs in
#check @List.cons

/-- info: Nat : Type -/
#guard_msgs in
#check Nat

/-- info: List Nat : Type -/
#guard_msgs in
#check List Nat

/-- info: Type : Type 1 -/
#guard_msgs in
#check Type

/-- info: Prop : Type -/
#guard_msgs in
#check Prop

/-- info: Prop : Type -/
#guard_msgs in
#check Sort 0

/-- info: Type : Type 1 -/
#guard_msgs in
#check Sort 1
```

Values live in types: `3` in `Nat`. Types such as `Nat`, `List Nat` and `Vec2` are themselves terms, of the type `Type`. `Type` has a type too, `Type 1`, one floor up, and so on without end; the floors are called **universes**. Why not `Type : Type`? That would make the system inconsistent: Girard showed that a type of all types lets you prove `False`. `Type u_1` in {{name List.cons}} means "a type on any floor": `u_1` is a floor number Lean leaves open, so lists work on every floor. Statements live in `Prop`, one floor below `Type`: Lean's name for every floor is `Sort n`, `Prop` is `Sort 0` and `Type` is `Sort 1`, as the last two lines show, and `Prop` itself has the type `Type`. Chapter 03 meets `Prop`. Chapter 41 returns to the tower.
:::

:::figure I18 caption="What you're looking at: the tower of the fold above: values have types, ordinary types have the type Type, and Type has the type Type 1, one floor up, with no top floor." misread="you need universes to write ordinary proofs"

## IN YOUR EDITOR

Open `chapters/02-data-you-define/examples/Vectors.lean` and put the cursor at the end of the line `#eval v + w` (line {{fact 02-data-you-define/examples/Vectors#sum line}}). The Infoview shows {{fact 02-data-you-define/examples/Vectors#sum eval}}. Now put `--` at the start of each of the three lines of the `instance` declaration (its doc comment, `instance : Add Vec2 where`, and `add a b := …`), which turns them into comments, and watch the same line turn into the "failed to synthesize" error from REASON; then undo the change.

From the repository root, check this lesson's exercises:

```sh
./prove check 02-05
```

All three start in starter state: each `sorry` is a placeholder for an instance body you write. To check the lesson's example file on its own, run `./prove check chapters/02-data-you-define/examples/Vectors.lean`. You should see:

:::expected 02-data-you-define/examples/Vectors

:::fold Write something before opening: the output ends with a list of axioms. Where do they come from in a file that proves nothing?
The brackets list the basic principles the file relies on: {{fact 02-data-you-define/examples/Vectors axioms}}. They reach this file through the `==` that `deriving BEq` writes for the `Int` coordinates; {{lesson 03-03}} explains what they are, and nothing in this lesson depends on them.
:::

## PRACTICE

**Warm-up** (`02-05-ex1`, about 5 minutes): write the body of `instance : Add Vec2`, so that `v + w` works.

**Core**, one of two variants of the same skill, writing the body of an instance:

- Code (`02-05-ex2`, about 8 minutes): give `Phase` a printer, an instance of `ToString Phase` that turns each phase into the words a person would write.
- Math (`02-05-ex2m`, about 8 minutes): with the numerals and `+` of `Mod5` supplied, give `Mod5` a negative (`-a`, the remainder that adds to `a` to give 0) and a subtraction.

In each file the `instance … where` line and the start of each field are supplied, and the field's body is the GAP. Write constructors with their type's name, `Phase.active`, as this chapter does.

:::exercises

## EXPLAIN IT

Open `chapters/02-data-you-define/NOTES.md` (run `./prove notes 02` first if it does not exist yet) and answer the three prompts under 02-05, about the instances you wrote in the core exercise, the `Mod5` negative and subtraction or the `Phase` printer, in the order of the prompts:

1. What this code computes, in my own words.
2. On which inputs it might surprise me. (For `Mod5`, think of the negative of 0, and of a value built with angle brackets.)
3. What a test of it can and cannot tell me.

Then open "02-05 check your explanation" in `chapters/02-data-you-define/HINTS.md`.

## CARDS

```card
id: 02-05-a
q: What does `deriving Repr, BEq` give a type?
a: A printer for #eval (also inside lists) and ==.
```

```card
id: 02-05-b
q: Who decides what the numeral 7 means at type Mod5?
a: The OfNat Mod5 instance; with n % 5 it is the remainder 2.
```
