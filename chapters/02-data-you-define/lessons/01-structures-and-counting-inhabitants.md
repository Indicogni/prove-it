---
id: 02-01
title: Structures, and counting inhabitants
minutes: 37
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [structure, "{ x := … }", ⟨…⟩, s.f, .1, .2, open, "{ s with x := … }", α × β, "&&", "||", "!"]
requires: []
lens: both
lab: none
figures: [I43, I147]
recall: [01-03-a, 01-04-a, 01-05-a]
skills: [abstraction, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back from chapter 01: functions and their arrow types, the `@` that shows a function with all its arguments, and tests that settle one input. This lesson leans on all three. A field of a structure turns out to be a function, `#check @…` shows its type, and the tests at the end of the lesson settle the inputs they try.

## COMMIT

The chapter opens with a login session. A **login service** is the program that checks who you are before it lets you in, and a **session** is its record that you signed in; this one is stored as three yes-or-no flags. A **structure** is a type whose values bundle several named parts, called **fields**. Here each field has the type `Bool`, so each holds `true` or `false`:

```lean src=chapters/02-data-you-define/demos/SessionHook.lean
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
```

The service was designed for four situations: signed out, active, expired and revoked.

```commit
id: a
kind: choice
prompt: How many different values does the type `Session` have? Count every value Lean accepts as a `Session`, whether or not it makes sense to the service.
choice: x | Three, because a structure has one value for each of its fields. | misc=count-fields
choice: y | Four, because the service was designed for four situations. | misc=count-situations
choice: z | Six, because each of the three fields adds its two values. | misc=count-fields
choice: v | Eight, because each field independently takes one of two values, and the choices multiply. | correct
choice: w | Twenty-seven, because each flag can be `true`, `false` or not set yet. | misc=bool-has-unset
feedback: x | A value of a structure is not one of its fields: it is a choice for every field at once.
feedback: y | The type has every value its definition allows, and the definition says nothing about situations; the service's meaning is not in the type.
feedback: z | The counts of the fields multiply, they do not add: for each choice of the first field, every choice of the second, and so on.
feedback: v | Right: 2 ⋅ 2 ⋅ 2.
feedback: w | A `Bool` holds `true` or `false` and nothing else: there is no third value such as "not set yet".
```

The next two lines build sessions. The first gives every field a value. The second builds `afterRevoke` from `current`, with the field `revoked` set to `true`.

```lean
/-- Signed in, still in time, not cancelled. -/
def current : Session := { loggedIn := true, expired := false, revoked := false }

/-- `current`, with one field replaced. -/
def afterRevoke : Session := { current with revoked := true }
```

In many programming languages a **method** is a function that belongs to an object and is called with a dot, as in `account.close()`.

```commit
id: b
kind: choice
prompt: After both definitions, what does `current.revoked` evaluate to?
choice: x | `true`: building `afterRevoke` set the flag inside `current`. | misc=M57
choice: y | An error: `current.revoked` calls a method, and `Session` declares no methods. | misc=M91
choice: z | `false`: `afterRevoke` is a new value, and `current` keeps the fields it was given. | correct
choice: w | `true`: `current` and `afterRevoke` are one session under two names. | misc=M57
feedback: x | That is how an object with a mutable field behaves in many languages. A Lean value has no field you can change: `{ current with … }` reads `current` and builds another value from it.
feedback: y | `current.revoked` reads a field. A structure creates one function per field, and the dot calls that function on `current`; no method has to be declared.
feedback: z | Right. Nothing in Lean changes a value after it is built. The second line read `current` and built a second value.
feedback: w | Two names for one changeable object is how references work in many languages. A Lean value is not shared that way: `afterRevoke` names a new value, and `current` still names the old one.
```

## LAB

Open the lesson's file in the Lean playground, with nothing installed:

{{live 02-data-you-define/examples/Sessions}}

The file `examples/Sessions.lean` defines `Session` and one value for each situation: `signedOut`, `current` (active), `timedOut` (expired) and `afterRevoke` (revoked). It also defines `zombie`, a value nobody designed: revoked, though nobody is signed in. Then it defines `Session.mayAct`, which answers "may this session act right now?":

```lean
/-- May this session act right now? Signed in, in time, and not cancelled. -/
def Session.mayAct (s : Session) : Bool := s.loggedIn && !s.expired && !s.revoked
```

`&&` is read "and" and `!` is read "not": the session may act when it is logged in, and not expired, and not revoked. A third operator, `||`, is read "or": `a || b` is `true` when at least one of `a` and `b` is `true`, so `s.expired || s.revoked` is `true` for a session that has timed out, or has been cancelled, or both. This lesson does not use `||`, but exercise 02-01-ex2 does. The file also defines `label`, the word a status page shows for a session. Predict each answer below before you run the lines: `current.revoked` and `afterRevoke.revoked` (commit b), `mayAct` on each session, and `zombie.label`, which REASON uses.

| Value | `loggedIn` | `expired` | `revoked` | Your prediction for `mayAct` |
|---|---|---|---|---|
| `signedOut` | `false` | `false` | `false` | |
| `current` | `true` | `false` | `false` | |
| `timedOut` | `true` | `true` | `false` | |
| `afterRevoke` | `true` | `false` | `true` | |
| `zombie` | `false` | `false` | `true` | |

:::fold Write something before opening: your predictions, then compare with what Lean printed
| Value | `mayAct` |
|---|---|
| `signedOut` | {{fact 02-data-you-define/examples/Sessions#maySignedOut eval}} |
| `current` | {{fact 02-data-you-define/examples/Sessions#mayActive eval}} |
| `timedOut` | {{fact 02-data-you-define/examples/Sessions#mayExpired eval}} |
| `afterRevoke` | {{fact 02-data-you-define/examples/Sessions#mayRevoked eval}} |
| `zombie` | {{fact 02-data-you-define/examples/Sessions#mayZombie eval}} |

`#eval current.revoked` prints {{fact 02-data-you-define/examples/Sessions#currentRevoked eval}}, and `#eval afterRevoke.revoked` prints {{fact 02-data-you-define/examples/Sessions#afterRevoked eval}}. `zombie.label` is in REASON's table.
:::

:::reveal a
"Eight" is right. A value of `Session` is one choice for `loggedIn`, one for `expired` and one for `revoked`, each `true` or `false`: 2 ⋅ 2 ⋅ 2. The service meant four of them. The fold below shows how the course lists the values and has Lean count them.
:::

:::preview how the course lists the sessions
Read, do not write yet. This is from `demos/CountSessions.lean`. It uses lists, which {{lesson 02-02}} builds, and list functions from later lessons.

```lean
/-- Every value of `Session`: for each choice of `loggedIn`, each choice of `expired`, and each
choice of `revoked`, build one session. -/
def allSessions : List Session :=
  bools.flatMap fun a => bools.flatMap fun b => bools.map fun c => ⟨a, b, c⟩
```

`bools` is the list of both `Bool` values. Read the line from the left: for each choice `a`, for each choice `b`, for each choice `c`, build the session `⟨a, b, c⟩`. That nesting is the multiplication. The author wrote this list; Lean computes its length, and the length of a hand-written list of the four situations:

```lean
/-- info: 8 -/
#guard_msgs in
#eval allSessions.length

/-- info: 4 -/
#guard_msgs in
#eval situations.length
```

That the list of eight holds every value of `Session`, and none twice, is a separate claim. The same file proves the first half, `every_session_listed`, with tactics from chapters 04 and 05, and `decide allSessions.Nodup` ("the list has no duplicates") evaluates to {{fact 02-data-you-define/demos/CountSessions#noDuplicates eval}}.
:::

:::reveal b
"`false`: `afterRevoke` is a new value" is right. Lean prints {{fact 02-data-you-define/demos/StructUpdate#currentRevoked eval}} for `current.revoked` and {{fact 02-data-you-define/demos/StructUpdate#afterRevoked eval}} for `afterRevoke.revoked`. The structure update built a second value and left the first one as it was.
:::

## REASON

Two callouts from the course's register of common misconceptions come first. In them, **identity** means what it means for objects in many programming languages: two objects with the same contents can still be two different objects, and a change made through one name shows through every other name for the same object. A **method**, as in the commit, is a function that belongs to an object. In the M91 callout, `xs` stands for a list, a type that {{lesson 02-02}} builds; `xs.length` works the way `current.revoked` does.

:::misconception M57 src=chapters/02-data-you-define/demos/StructUpdate.lean
If you picked an answer where `current.revoked` became `true`, you pictured `current` as an object that the second line changed. Lean values are not changed after they are built, and two values with the same fields are the same value.
:::

:::misconception M91 src=chapters/02-data-you-define/demos/FieldsAreFunctions.lean
If you picked the error, you read the dot as a method call. The dot calls a function whose name starts with the value's type, `Session.revoked`, on the value written before it.
:::

### A structure is a record of named fields

`structure Session where` declares a new type, `Session`, and the three lines below it are its fields: a name, a colon, and the field's type. Read `loggedIn : Bool` as "`loggedIn` has type `Bool`", as in chapter 01.

There are three ways to write a value, and the file `demos/ThreeWaysToBuild.lean` shows them side by side:

```lean
/-- Fields by name, in any order. -/
def byName : Session := { expired := true, loggedIn := true, revoked := false }

/-- Fields by position, in the order of the declaration. -/
def byPosition : Session := ⟨true, true, false⟩

/-- The constructor applied to the three fields, in the order of the declaration. -/
def byConstructor : Session := Session.mk true true false
```

- `{ loggedIn := true, … }` names each field; `:=` is read "is set to". The fields may come in any order.
- `⟨true, true, false⟩` gives the fields by position, in the order the declaration lists them. `⟨ ⟩` is read "angle brackets", or "the anonymous constructor", and typed `\<` and `\>`.
- `Session.mk true true false` calls the **constructor**, the function that `structure` created to build values. Its type says it takes three `Bool`s and returns a `Session`:

```lean
/-- info: Session.mk : Bool → Bool → Bool → Session -/
#guard_msgs in
#check @Session.mk
```

All three are the same value: the demo checks `byName = byPosition` and `byPosition = byConstructor` with `rfl`, the test of {{lesson 01-05}}.

To read a field, write the value, a dot and the field's name: `current.loggedIn`. To read by position, write `.1` for the first field, `.2` for the second and `.3` for the third; `byPosition.2` is the field `expired`, and the same demo pins the third:

```lean
/-- info: false -/
#guard_msgs in
#eval byPosition.3
```

`#eval` prints a whole structure value with its field names:

```lean
/-- info: { loggedIn := true, expired := false, revoked := false } -/
#guard_msgs in
#eval current
```

### Counting inhabitants

The values of a type are called its **inhabitants**. If you said three, or six, you counted fields. But a value is not one field: it is one choice for every field, made all at once. Two choices for `loggedIn`, and for each of them two for `expired`, and for each of those two for `revoked`: 2 ⋅ 2 ⋅ 2 values. All eight are below; the situation column is the service's meaning, not Lean's:

| `loggedIn` | `expired` | `revoked` | situation |
|---|---|---|---|
| false | false | false | signed out |
| true | false | false | active |
| true | true | false | expired |
| true | false | true | revoked |
| false | true | false | none |
| false | false | true | none |
| false | true | true | none |
| true | true | true | none |

For any structure, the number of values is the product of its fields' numbers of values: a fourth `Bool` field would multiply by 2, giving 16, not add 2.

:::familiar math
The product rule for finite sets: |A × B × C| = |A| ⋅ |B| ⋅ |C|.
:::

If you said twenty-seven, you gave each flag a third value, "not set yet"; a `Bool` has only `true` and `false`. If you said four, you counted the situations. The type has every value its definition allows, and the definition says nothing about situations. The four rows marked "none" are **zombie sessions**: values the type allows that match no situation. "Revoked, though nobody is signed in" is one of them, and the LAB's `zombie` is that value.

:::figure I43 caption="What you're looking at: the eight values of Session as cards, four marked with a situation and four hatched with no situation; below them, the four constructors of a type with one value per situation." misread="more fields means more safety"

The flag panel of figure I43 shows the eight cards; the hatched ones are the zombies. The lower panel is a preview of {{lesson 02-02}}: a type `Phase` with one constructor per situation, which allows exactly four values and no zombie.

### Why zombies cost

Lean accepts `zombie` as a `Session` like any other value, so every function that takes a `Session` must give an answer for it. Each function decides on its own what a zombie means, and nothing makes them agree. The LAB file has two more functions: `label` returns the word a status page shows, and `needsSignIn` says whether to send the user to the sign-in page. On the zombie:

| Function | Answer for `zombie` | What it treats the zombie as |
|---|---|---|
| `mayAct` | {{fact 02-data-you-define/examples/Sessions#mayZombie eval}} | a session that may not act |
| `label` | {{fact 02-data-you-define/examples/Sessions#labelZombie eval}} | a revoked session |
| `needsSignIn` | {{fact 02-data-you-define/examples/Sessions#signInZombie eval}} | a signed-out session |

The status page shows a revoked session while the app sends the user to sign in. Neither function is wrong about its own flags; they read different flags first. Every extra value is an input some code must handle, and that is where the skill `adversarial-inputs` looks: at the values nobody planned for. {{lesson 02-02}} writes a type with exactly four values, and {{lesson 02-04}} redesigns the session so that zombies cannot be written at all.

### Values have no identity

If you have never programmed, read this section as a fact about values like the number 3: you cannot change 3, only compute a new number from it. Programmers expect otherwise, from objects.

Back to commit b. `{ current with revoked := true }` is a **structure update**, read "`current` with `revoked` set to `true`". It builds a new value with the other fields copied from `current`. Nothing in Lean changes a value after it is built, so `current` keeps the fields it was given.

The other half of M57: a value is its fields and nothing more. In `demos/StructUpdate.lean`, a session built elsewhere, with the angle brackets, is equal to `current`, and `rfl` checks it:

```lean
/-- The same fields, written with the anonymous constructor in another place. -/
def sameFields : Session := ⟨true, false, false⟩

example : current = sameFields := rfl
```

Equal fields, equal values.

### The dot is a function call

Where does `current.revoked` come from? `structure` created one function per field, and `#check` shows the one for `revoked` (the `@` of {{lesson 01-04}} shows a function with all of its arguments):

```lean
/-- info: Session.revoked : Session → Bool -/
#guard_msgs in
#check @Session.revoked
```

Read it as {{lesson 01-03}} taught: `Session.revoked` takes a `Session` and returns a `Bool`. So `current.revoked` is `Session.revoked current`, a function applied to a value.

:::lean src=chapters/02-data-you-define/demos/FieldsAreFunctions.lean
For a value `s` whose type is `T`, Lean reads `s.f` as `T.f s`: the dot looks in the namespace named after the value's type, for a function named `f`, and passes `s` as the argument of type `T`.
:::

That needs one more idea. A **namespace** is a prefix for names, so that names from different places do not clash. `Session.revoked` is the name `revoked` in the namespace `Session`. Every course file wraps its contents in a namespace named after the file: `examples/Sessions.lean` starts with `namespace Sessions` and ends with `end Sessions`, so every name defined in it gets `Sessions.` in front. That is why the same `Session` can appear in many files without a clash.

:::figure I147 caption="What you're looking at: namespaces as nested regions with names inside them; a full name is the path to a name. Below, the order in which Lean searches for a short name, and how the search can end." misread="dot notation is a method call on an object"

Figure I147 draws namespaces as regions. In a full name such as `Session.revoked`, the dot joins the parts of one name, the region and the name inside it; it is not a call. The dot after a value, `current.revoked`, is the other use of the dot: Lean finds the full name from the value's type.

The rule finds any function in the right namespace, wherever and whenever it was written. `Session.mayAct` is defined after the structure, by an ordinary `def`, and `current.mayAct` finds it because its name starts with `Session.`. Both names are made inside the file's namespace, so their full names are `Sessions.Session` and `Sessions.Session.mayAct`: the type and the function carry the same extra prefix, and the dot still finds the function. Nothing has to be declared inside the structure. The fold below shows the case where the prefixes do not match: a type, such as `Nat`, that was defined outside the file's namespace.

With the rule, you can evaluate `current.mayAct` by hand, the way {{lesson 01-01}} rewrote expressions one step at a time:

1. `current.mayAct` is `Session.mayAct current`: the dot rule.
2. Replace `Session.mayAct` by its body, with `s` replaced by `current`: `current.loggedIn && !current.expired && !current.revoked`.
3. Each field reads one part of `current`, which was built as `{ loggedIn := true, expired := false, revoked := false }`: `true && !false && !false`.
4. `!false` is `true`, and `true && true && true` is `true`.

Lean's answer for `#eval current.mayAct` in the LAB is {{fact 02-data-you-define/examples/Sessions#mayActive eval}}. No object was asked to run a method; a function was applied to a value, and the value was read.

`open Session` lets you drop the prefix. After it, `revoked current` means `Session.revoked current`, as `demos/FieldsAreFunctions.lean` shows:

```lean
open Session

/-- info: false -/
#guard_msgs in
#eval revoked current
```

`open` changes how names are written, not what they mean.

:::fold Write something before opening: inside the file's namespace `NamespaceDot`, you define `def Nat.triple (n : Nat) : Nat := 3 * n`. Why does `(4 : Nat).triple` fail?
The definition sits inside `namespace NamespaceDot`, so its full name is `NamespaceDot.Nat.triple`. The value `4` has type `Nat`, so the dot looks for `Nat.triple`, which does not exist. Lean says so:

```lean
/--
error: Invalid field `triple`: The environment does not contain `Nat.triple`, so it is not possible to project the field `triple` from an expression
  4
of type `Nat`
-/
#guard_msgs in
#eval (4 : Nat).triple
```

The **environment** is everything Lean knows at that point: every name defined so far. The full name works, in the same demo:

```lean
/-- info: 12 -/
#guard_msgs in
#eval NamespaceDot.Nat.triple 4
```

The dot looked in `Nat`, the namespace named after `4`'s type. `Session` was defined inside the file's namespace, so the type and its functions share the prefix; `Nat` was not, so a function defined inside the file gets a prefix the type does not have.
:::

### The same shape in code and in mathematics

:::two-handed code name="the session example"
Three `Bool` flags allow {{fact 02-data-you-define/demos/CountSessions#count eval}} values, and the service meant {{fact 02-data-you-define/demos/CountSessions#situations eval}}. The four extra values are zombie sessions. Every function that reads a `Session` meets them, and `label` and `needsSignIn` disagree about what one means.
:::

:::two-handed math name="the fraction example"
Store a fraction as two natural numbers, numerator and denominator:

```lean
/-- A fraction `num / den` with natural-number parts. Nothing stops `den` from being 0. -/
structure Frac where
  num : Nat
  den : Nat
```

`half := ⟨1, 2⟩` and `alsoHalf := ⟨2, 4⟩` have different fields, so they are different values of `Frac`, though they name the same number. A function that compares by cross-multiplication says they agree: a/b and c/d name the same number when a ⋅ d = c ⋅ b, which is a/b = c/d with both sides multiplied by b ⋅ d, allowed when b and d are not 0. Here it compares 1 ⋅ 4 with 2 ⋅ 2 and says {{fact 02-data-you-define/demos/FracJunk#halves eval}}. And `⟨0, 0⟩`, which names no number at all, passes the same test against every fraction: against 5/7 it compares 0 ⋅ 7 with 5 ⋅ 0, both 0, and says {{fact 02-data-you-define/demos/FracJunk#zeroZero eval}}. The rule needed denominators that are not 0, and `⟨0, 0⟩` has one. That makes `⟨0, 0⟩` a junk value, the fraction example's zombie.
:::

Both types have more values than the things they are meant to describe. In the session example the extra values describe nothing. In the fraction example several values describe the same number, and one describes none. Either way, the functions have to cope with them.

:::from-code
A structure is like a record, a `struct`, or a data class with its fields only. `{ s with revoked := true }` is like a copy with one field changed: Kotlin's `copy(revoked = true)`, C#'s `with` expression, Python's `dataclasses.replace`. The analogy breaks in three places. A Lean value has no identity: there is no reference to compare, only fields. No value is ever changed after it is built, so there is no setter. And functions do not live inside the declaration: any function named `Session.f`, written anywhere, works with the dot.
:::

:::from-math
A structure with fields of types A, B and C is the product A × B × C (`×` is read "times", typed `\x`), and its number of values is the product of theirs. Lean takes the product literally. It never identifies two values for you: `⟨1, 2⟩` and `⟨2, 4⟩` are different values of `Frac` until you build a type where they are not, by a normal form or by a quotient. A representation can have more values than the objects it is meant to name, and the pair (0, 0) is a value whether or not you meant it.
:::

### What the tests in this lesson cover

`#eval` and `rfl` settle the values they are given. The LAB's table settles `mayAct` on five sessions, and the hidden checks of the exercises below try a handful of inputs each. Here every input can be listed, so you could check all of them; that is no longer true once a field is a number. Chapter 03 starts writing statements that cover every input at once.

:::not-proved
Nothing new beyond {{lesson 01-05}}.
:::

## IN YOUR EDITOR

Open `chapters/02-data-you-define/examples/Sessions.lean` and put the cursor at the end of the line `#eval zombie.mayAct` (line {{fact 02-data-you-define/examples/Sessions#mayZombie line}}). The Infoview shows {{fact 02-data-you-define/examples/Sessions#mayZombie eval}}. Change `zombie` to `current` and watch the answer change, then undo the change.

From the repository root, check this lesson's exercises:

```sh
./prove check 02-01
```

Each exercise starts in starter state: its `sorry` is a placeholder for the body you write. To check the lesson's example file on its own, run `./prove check chapters/02-data-you-define/examples/Sessions.lean`. You should see:

:::expected 02-data-you-define/examples/Sessions

## PRACTICE

**Warm-up** (`02-01-ex1`, about 5 minutes): write `expire`, which returns the session `s` with its `expired` flag set and the other two flags unchanged.

**Core**, in two variants of the same skill; do either one:

- `02-01-ex2` (code, about 8 minutes): write `isSituation`, which is `true` for the four situations and `false` for the four zombie sessions.
- `02-01-ex2m` (math, about 8 minutes): write the product of two fractions and the test "is at most", `≤` (read "is at most", typed `\le`), by cross-multiplication.

Each item asks for a function body, not a proof, and hidden checks evaluate your function on a few inputs. Write values with field names or angle brackets, as this lesson does.

Off the clock: the AI item `02-ai1` shows an assistant's fix for the session type. Judge it before you change anything.

:::exercises

## EXPLAIN IT

Open `chapters/02-data-you-define/NOTES.md` (run `./prove notes 02` first if it does not exist yet) and answer the three prompts under 02-01, about `Session.mayAct` from the LAB, in the order of the prompts:

1. What this code computes, in my own words.
2. On which inputs it might surprise me. (Think of the zombie sessions.)
3. What a test of it can and cannot tell me.

Then open "02-01 check your explanation" in `chapters/02-data-you-define/HINTS.md`.

## CARDS

```card
id: 02-01-a
q: How many values does a structure with three Bool fields have, and why?
a: Eight: one choice of true or false for each field, 2 ⋅ 2 ⋅ 2.
```

```card
id: 02-01-b
q: After `def t := { s with revoked := true }`, what has happened to s?
a: Nothing: t is a new value; s keeps its fields.
```
