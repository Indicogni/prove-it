---
id: 01-06
title: Names and where they live
minutes: 34
track: core
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [open, open … in, protected, private, section … end, variable, Nat.add, Nat.succ, Nat.gcd, Nat.gcd_comm, Nat.add_comm]
requires: []
lens: both
lab: none
figures: [I147, I196]
recall: [01-03-b|01-00-b, 01-04-a|01-00-a, 00-05-a]
skills: [reading-goals]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: one from {{lesson 01-03}} about how a function takes its arguments, one from {{lesson 01-04}} about the arguments Lean fills in for you, and the workbench card from {{lesson 00-05}}. On the fast lane, {{lesson 01-00}} taught the first two. The first matters most today: in this lesson one definition gains an argument that its own line never lists.

## COMMIT

Every course file you have opened starts with a line such as `namespace FirstEvals` and ends with `end FirstEvals`. In {{lesson 01-01}} (or {{lesson 01-00}} on the fast lane) you read that a **namespace** is a named area for definitions, and that inside `namespace FirstEvals` the definition `double` is really `FirstEvals.double`. This lesson is about what that buys you, and what it costs: when Lean accepts a short name such as `double`, and when it insists on the long one.

Two predictions. Both need only that one idea and your intuition about names.

```commit
id: a
kind: choice
prompt: A file has `namespace Shop`, then `def withTax (price : Nat) : Nat := …`, then `end Shop`. Below that, outside the namespace: `#eval withTax 50`. What happens?
choice: y | An error: outside `Shop`, the short name `withTax` is unknown. | correct
choice: x | It runs `Shop.withTax`: any definition in the file can be used by its short name. | misc=names-global
choice: z | It runs, with a warning to write `Shop.withTax`. | misc=name-warning
feedback: x | The file is not one big pool of names. Inside `namespace Shop … end Shop`, the definition is named `Shop.withTax`, and that full name is the only one it has. Outside the namespace, nothing tells Lean to try the `Shop.` prefix.
feedback: y | Right. The definition's name is `Shop.withTax`. Outside `Shop`, Lean looks for something named `withTax` and finds nothing.
feedback: z | Lean does not guess which namespace you meant and carry on. A name it cannot find is an error, and the line does not run.
```

Now a second namespace, `Library`, also defines a `withTax`: books carry no tax. The command `open Shop Library in` before a line tells Lean to accept the short names of both namespaces on that line.

```commit
id: b
kind: choice
prompt: Two namespaces, `Shop` and `Library`, each define `withTax`. What does `open Shop Library in #eval withTax 50` do?
choice: x | It uses `Library.withTax`: the namespace opened last wins. | misc=last-open-wins
choice: y | It uses `Shop.withTax`: the namespace opened first wins. | misc=first-open-wins
choice: z | An error: the name is ambiguous, and Lean lists both candidates. | correct
feedback: x | Lean does not rank opened namespaces by their order on the line. Both `Shop.withTax` and `Library.withTax` take a `Nat`, so both fit `withTax 50` equally well, and Lean refuses to choose.
feedback: y | Being opened first gives a namespace no priority. Both `Shop.withTax` and `Library.withTax` take a `Nat`, so both fit `withTax 50` equally well, and Lean refuses to choose between them.
feedback: z | Right. Both definitions take a `Nat`, so both fit the line, and Lean will not pick one for you. It names both, and you write the full name of the one you meant.
```

## LAB

### Predict which names resolve

Here are the definitions from the file `chapters/01-values-types-functions/demos/NamesResolve.lean`. A definition between `namespace Shop` and `end Shop` gets the prefix `Shop.`, and `namespace Cart` inside `Shop` adds a second prefix.

```lean
namespace Shop

/-- The tax rate, in percent. -/
def taxRate : Nat := 20

namespace Cart

/-- The number of items in a cart, kept as a plain count. -/
def size (items : Nat) : Nat := items

end Cart

/-- A price with tax added, rounded down. -/
def withTax (price : Nat) : Nat := price + price * taxRate / 100

end Shop

namespace Library

/-- A different `withTax`: books carry no tax. -/
def withTax (price : Nat) : Nat := price

end Library
```

A second file, `demos/ProtectedNames.lean`, adds a wallet. The word `protected` in front of `def` is new; predict what it changes.

```lean
namespace Wallet

/-- Add an amount to a balance. `protected` keeps this name from being used without `Wallet.`. -/
protected def add (balance amount : Nat) : Nat := balance + amount

end Wallet
```

Each line below sits after these definitions, outside every namespace but the file's own. For each one, write down which definition it uses, or "error". {{name Nat.succ}} is a library function that adds one to a natural number, and {{name Nat.add}} is the library's addition.

1. `#eval Shop.withTax 50`
2. `#eval withTax 50`
3. `open Shop in #eval withTax 50`
4. `open Shop in #eval Cart.size 3`
5. `open Shop Library in #eval withTax 50`
6. `open Nat in #eval succ 4`
7. `open Nat in #eval add 2 3`
8. `open Wallet in #eval add 10 5`

The comment above each line below is what Lean printed, and `#guard_msgs` makes the course's build fail if that ever changes. An `info:` comment is a value; an `error:` comment is an error.

:::reveal a
Items 1 to 4, from `NamesResolve.lean`. The full name always works, and the short name fails outside `Shop`:

```lean
/-- info: 60 -/
#guard_msgs in
#eval Shop.withTax 50

/-- error: Unknown identifier `withTax` -/
#guard_msgs in
#eval withTax 50
```

`open Shop in` puts the short names of `Shop` within reach for one line, including the shorter path `Cart.size` to `Shop.Cart.size`:

```lean
/-- info: 60 -/
#guard_msgs in
open Shop in
#eval withTax 50

/-- info: 3 -/
#guard_msgs in
open Shop in
#eval Cart.size 3
```
:::

:::reveal b
Item 5. Lean refuses, and lists both definitions that fit, each applied to 50:

```lean
/--
error: Ambiguous term
  withTax
Possible interpretations:
  Library.withTax 50 : Nat
  
  Shop.withTax 50 : Nat
-/
#guard_msgs in
open Shop Library in
#eval withTax 50
```

The fix is the full name of the one you meant. It works whatever is open:

```lean
/-- info: 50 -/
#guard_msgs in
open Shop Library in
#eval Library.withTax 50
```
:::

:::fold Write something before opening: what do items 6 to 8 print?
`open Nat` makes `succ` work but not `add`, and `open Wallet` does not make `add` work either (`ProtectedNames.lean`):

```lean
/-- info: 5 -/
#guard_msgs in
open Nat in
#eval succ 4

/-- error: Unknown identifier `add` -/
#guard_msgs in
open Nat in
#eval add 2 3
```

```lean
/-- error: Unknown identifier `add` -/
#guard_msgs in
open Wallet in
#eval add 10 5

/-- info: 15 -/
#guard_msgs in
open Wallet in
#eval Wallet.add 10 5
```

The library's `Nat.add` is protected, like `Wallet.add`. REASON explains what that means.
:::

### Run it

`chapters/01-values-types-functions/examples/ShopNames.lean` is the same shop with every name written so that it resolves. Open it in your editor, or in the browser: {{live 01-values-types-functions/examples/ShopNames}}. Before you put the cursor on each `#eval` line, say which definition it finds.

## REASON

### A namespace is a prefix

A small program can give every definition a different name. A course of hundreds of files, or a library of thousands of definitions, cannot: many authors want short, plain names such as `add`, `size` or `withTax`, for different things. Lean's answer is the namespace. It matters for proofs as much as for programs: every theorem you will use has a namespaced name, and you can use it only once you can write a name that Lean finds. "The Nat namespace" example in this lesson names two such theorems.

If you picked "any definition in the file can be used by its short name", you pictured a file as one pool of names. It is not. `def withTax` written between `namespace Shop` and `end Shop` defines a **constant** (Lean's word for any named definition) whose **full name** is `Shop.withTax`. A **short name** is the full name with some prefix left off: `withTax`, or `Cart.size` for `Shop.Cart.size`. The dot in `Shop.withTax` is read "dot". It joins two parts of one name, the way a slash joins the folders of a file path; nothing is called, and nothing is looked up while the program runs (at run time).

Namespaces nest. `namespace Cart` inside `namespace Shop` gives `size` the full name `Shop.Cart.size`. And every course file wraps itself in a namespace named after the file, so the full name of that function is really `NamesResolve.Shop.Cart.size`. That is how several files in this chapter can each define a `double` or a `withTax` without a clash: their full names differ in the first part.

Library names are built the same way. `Nat.succ`, the function that adds one, is the name `succ` in the namespace `Nat`, where the library keeps its functions on natural numbers. {{lesson 02-01}} adds a second use of the dot, on values rather than names: there, `s.loggedIn` finds `Session.loggedIn` through the namespace of the type of `s`. Until then, a dot in a name is part of the name.

:::figure I147 caption="What you're looking at: namespaces as nested fenced regions, two files with the names inside them, and below, the order in which Lean searches for a short name and how the search ends." misread="dot notation is a method call on an object"

Inside a namespace you may use the short names of everything in it: `withTax` inside `namespace Shop` finds `Shop.withTax`. That is why `double` worked inside every course file you have read.

:::fold Write something before opening: inside namespace Shop, the namespace Library is opened as well. Which withTax does the short name find?
The shop's. `demos/LookupOrder.lean` has the two `withTax` definitions of the shop file, then this:

```lean
namespace Shop

/-- info: 60 -/
#guard_msgs in
open Library in
#eval withTax 50

end Shop
```

There is no ambiguity here, although two definitions are named `withTax` and both are within reach. The next section gives the rule that decides.
:::

### How Lean finds a short name

The figure's lower half is the whole rule. Given a short name, Lean searches in two steps.

1. **The namespaces you are inside**, from the innermost out. Inside `namespace Shop`, `withTax` is tried as `Shop.withTax`. The first namespace that has the name wins, and the search stops there.
2. **If none of them has it, the namespaces you opened**, all at once, together with names that have no namespace at all.

The search then ends one of three ways. One match: found. No match: the error `Unknown identifier` (an identifier is a name as you wrote it). Two or more matches in the same step: Lean tries each of them on the line. If exactly one fits, because its types work out with the arguments, Lean uses it and says nothing. If several fit, the error is `Ambiguous term`, with every candidate listed. In the LAB both `withTax` take a `Nat`, so both fit `withTax 50`. When the two take different types, the argument decides (`demos/OverloadByType.lean`, where `Labels.withTax` takes a piece of text):

```lean
/-- info: 60 -/
#guard_msgs in
open Shop Labels in
#eval withTax 50

/-- info: "Dune (no tax)" -/
#guard_msgs in
open Shop Labels in
#eval withTax "Dune"
```

No error and no warning: each line had exactly one candidate that fits. This is why the full name is the safe habit. A short name that works today can start to mean something else when someone opens one more namespace.

Here is the rule at work on the LAB's items. The file's own namespace, `NamesResolve`, is the outermost namespace you are inside, so the first step always tries it; it has no `withTax` and no `Cart` of its own.

| You write | Where | First step finds | Second step finds | Outcome |
|---|---|---|---|---|
| `withTax` | nothing opened | nothing | nothing (no namespace opened) | unknown |
| `withTax` | after `open Shop in` | nothing | `Shop.withTax` | found |
| `Cart.size` | after `open Shop in` | nothing | `Shop.Cart.size` | found |
| `withTax` | after `open Shop Library in` | nothing | `Shop.withTax` and `Library.withTax` | ambiguous |
| `withTax` | inside `namespace Shop`, after `open Library in` | `Shop.withTax` | not searched | found |


:::lean src=chapters/01-values-types-functions/demos/LookupOrder.lean
The namespaces you are inside are searched before the namespaces you opened, and the first step that finds the name decides. Inside `namespace Shop`, with `Library` opened as well, `withTax` finds `Shop.withTax` and is not ambiguous.
:::

If you picked "it runs, with a warning", Lean's answer is the second outcome: it does not guess, it stops. If you picked "the namespace opened last wins" or "opened first wins", Lean's answer is the third: opened namespaces form one step, with no order inside it, and both candidates fit the line. In the `LookupOrder` question, the namespace you were inside settled it in the first step, before the opened `Library` was searched.

`open` comes in two sizes. `open Shop in` followed by one command opens `Shop` for that command only. `open Shop` on its own line opens it from there until the end of the enclosing section or namespace (or the file); sections come below. Opening a namespace changes how you may write names, never what they mean: `withTax` after `open Shop` is the same constant as `Shop.withTax`.

A short name may keep part of its path. After `open Shop`, `Cart.size` is tried as `Shop.Cart.size`, and it is found, as item 4 of the LAB showed.

### Protected names

In the LAB, `open Nat` made `succ` work but not `add`. Both live in the namespace `Nat`; with the name in parentheses, `#check` prints each one's type as an arrow, as in {{lesson 01-03}} or {{lesson 01-00}}:

```lean
/-- info: Nat.succ : Nat → Nat -/
#guard_msgs in
#check (Nat.succ)

/-- info: Nat.add : Nat → Nat → Nat -/
#guard_msgs in
#check (Nat.add)
```

The difference is that `Nat.add` is **protected**. A protected name is never found by its last part alone: you must write at least `Nat.add`, whatever you opened. That holds even inside its own namespace (`demos/ProtectedInside.lean`):

```lean
namespace Wallet

/-- Add an amount to a balance. -/
protected def add (balance amount : Nat) : Nat := balance + amount

/-- error: Unknown identifier `add` -/
#guard_msgs in
#eval add 10 5

/-- info: 15 -/
#guard_msgs in
#eval Wallet.add 10 5

end Wallet
```

Why protect a name? Short, common names such as `add` exist in many namespaces. If `open Nat` made `add` mean `Nat.add`, then a file that already used some other `add` through an `open` would get an ambiguity error on every such line the moment someone added `open Nat`. Protection keeps the prefix where it carries meaning.

### Private names

`private def` makes a definition usable only inside its own file, like a symbol a module does not export. `demos/PrivateNames.lean` uses one, and `#print`, which prints a definition as Lean stores it, shows the mark:

```lean
/--
info: private def PrivateNames.secretFactor : Nat :=
3
-/
#guard_msgs in
#print secretFactor
```

Graded files in this course avoid `private`; `CONCEPTS.md` says why.

### Sections and variable

A **section** is a stretch of a file between `section Pricing` and `end Pricing`. Unlike a namespace, it adds no prefix. It limits two things: an `open` inside it ends at `end Pricing`, and so does a `variable`. `variable (rate : Nat)` declares an argument once, for every definition in the section that uses it (`demos/SectionVariable.lean`):

```lean
section Pricing

variable (rate : Nat)

/-- `price` with `rate` percent added, rounded down. -/
def applyRate (price : Nat) : Nat := price + price * rate / 100

/-- info: SectionVariable.applyRate (rate price : Nat) : Nat -/
#guard_msgs in
#check applyRate

end Pricing
```

`applyRate` lists only `price`, but `#check` shows two arguments, with `rate` first. The section saved typing; it did not hide the argument.

:::figure I196 caption="What you're looking at: the section's variable rate, declared once, flowing into the signature of applyRate as its first argument, ahead of the price that its own line lists." misread="a section variable is a global setting that every call shares"

Every call passes the rate first, then the price (`demos/RateFirst.lean`):

```lean
/-- info: 60 -/
#guard_msgs in
#eval applyRate 20 50

/-- info: 30 -/
#guard_msgs in
#eval applyRate 50 20
```

A call with one number is a function still waiting for the price, as in {{lesson 01-03}} or {{lesson 01-00}}, so it does not fit where a number is expected. Below, `example : Nat := …` asks Lean to check a value against the type `Nat` without naming it; in {{lesson 01-05}} and {{lesson 01-00}} the type after the colon was a claim, and here it is a plain type.

```lean
/--
error: Type mismatch
  applyRate 80
has type
  Nat → Nat
but is expected to have type
  Nat
-/
#guard_msgs in
example : Nat := applyRate 80
```

### Two examples, one shape

:::two-handed math name="the Nat namespace"
Theorems have names too, and the library files them by namespace. That addition on natural numbers is commutative is {{name Nat.add_comm}}; that the greatest common divisor is symmetric is `Nat.gcd_comm`. One is protected and one is not (`demos/TheoremNames.lean`):

```lean
/-- error: Unknown identifier `add_comm` -/
#guard_msgs in
open Nat in
#check add_comm

/-- info: Nat.gcd_comm (m n : Nat) : m.gcd n = n.gcd m -/
#guard_msgs in
open Nat in
#check gcd_comm
```

Commutativity of addition is a general law: Mathlib, the mathematics library, proves it once as `add_comm` for every number system with a commutative addition. The short name belongs to that general theorem, so `Nat.add_comm` is protected and keeps its prefix, as does the integers' `Int.add_comm`; after `open Nat`, `add_comm` cannot clash with the general one. In the output, `m.gcd n` is another way to write `Nat.gcd m n`, a notation {{lesson 02-01}} explains.
:::

:::two-handed code name="the shop namespaces"
`Shop.withTax` and `Library.withTax` are two functions with one short name, and both take a `Nat`. Inside `namespace Shop`, `withTax` means the shop's. After `open Shop`, outside it, it means the shop's too. With both namespaces opened and neither one entered, it means nothing until you write a prefix. `Wallet.add` is protected, so it is always written with its `Wallet.` prefix, and no other `add` can be confused with it.
:::

:::from-code
A namespace is like a module or package path, but for names only: it groups and prefixes them, and nothing else. `open` is like importing every name of a module into scope; `open … in` scopes that import to one command. The only restrictions are `private` (this file only) and `protected` (the prefix is required), and there is no runtime object behind the dot in a full name.
:::

:::from-math
A namespace is the qualifier you add when one word means different things, such as the gcd of two natural numbers and the gcd of two polynomials. Lean writes the qualifier as a prefix, {{name Nat.gcd}}, and theorem names follow suit: `Nat.gcd_comm` reads "gcd is symmetric, for ℕ" (ℕ is written `Nat` in Lean). Opening `Nat` is like saying "in this section, gcd means the gcd of natural numbers", so you may drop the qualifier. It changes no numeral's type, and Lean still refuses a short name that two such conventions would both claim.
:::

:::deeper
`export` makes names of one namespace reachable through another. `demos/ExportNames.lean` exports the shop's `withTax` into a namespace `Store`:

```lean
namespace Store

export Shop (withTax)

end Store

/-- info: 60 -/
#guard_msgs in
#eval Store.withTax 50

/-- info: ExportNames.Shop.withTax (price : Nat) : Nat -/
#guard_msgs in
#check Store.withTax
```

`#check` prints the original full name: `Store.withTax` is a second path to the same constant, not a copy. Libraries use `export` to make a name available under the namespace where readers look for it. This course does not ask you to write it.
:::

:::not-proved
Nothing new beyond {{lesson 01-05}} (or {{lesson 01-00}} on the fast lane).
:::

## IN YOUR EDITOR

Open `chapters/01-values-types-functions/examples/ShopNames.lean` and put the cursor at the end of line {{fact 01-values-types-functions/examples/ShopNames#library line}}, the `#eval withTax 50` inside `section Books`, below `open Library`. The Infoview shows {{fact 01-values-types-functions/examples/ShopNames#library eval}}: the library's price, with no tax. Now move that `#eval` line down, below `end Books`, and read what Lean says there: the `open` ended with the section. Then undo. Try one more change: delete `Shop.` from the line `#eval Shop.withTax 50`, read the error, and undo.

Check this lesson's exercises from the repository root:

```sh
./prove check 01-06
```

To check the worked file on its own, run `./prove check chapters/01-values-types-functions/examples/ShopNames.lean`. You should see:

:::expected 01-values-types-functions/examples/ShopNames

## PRACTICE

**Warm-up** (`01-06-ex1`): two functions called `fee`, the clinic's in `Clinic.Billing` and the vet's in `Vet.Clinic.Billing`. Name the clinic's from three places, one of them inside `namespace Vet`. In each place, write the shortest name that Lean resolves to the clinic's fee; the name alone is the answer. In the browser: {{live 01-values-types-functions/exercises/06-ex1-names-in-place/NamesInPlace}}

**Core** (`01-06-ex2`): a teammate's four names under `open Shop Library Wallet`, none of which compiles. Write each one so that it compiles and means the function its comment asks for. In the browser: {{live 01-values-types-functions/exercises/06-ex2-fix-the-call-sites/CallSites}}

:::exercises

## EXPLAIN IT

Open `chapters/01-values-types-functions/NOTES.md` (run `./prove notes 01` first if it does not exist yet) and answer the three prompts under 01-06, about the call sites of the Core exercise:

1. What this code computes, in my own words.
2. On which inputs it might surprise me.
3. What a test of it can and cannot tell me.

For the first prompt, say which definition each call site uses and why Lean finds that one. For the second, the "inputs" are the lines around the code: which call would stop compiling, or change meaning, if someone added or removed an `open`.

Compare your answers with "01-06 check your explanation" in `chapters/01-values-types-functions/HINTS.md`.

## CARDS

```card
id: 01-06-a
q: When can you write `withTax` instead of `Shop.withTax`?
a: Inside `namespace Shop`, whatever else is opened. Or after `open Shop` (or `open Shop in` for one command), unless another opened namespace has a `withTax` that also fits the line.
```

```card
id: 01-06-b
q: Why does `add 2 3` fail after `open Nat`, while `succ 4` works?
a: `Nat.add` is protected: it must be written with at least `Nat.`.
```
