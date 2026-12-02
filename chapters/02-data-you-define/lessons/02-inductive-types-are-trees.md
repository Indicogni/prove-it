---
id: 02-02
title: Inductive types are trees
minutes: 38
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [inductive, Option, List, "[a, b]", ::, ++, none, some, List.nil, List.cons, Nat.zero, Nat.succ]
requires: []
lens: both
lab: none
figures: [I21, I21b]
recall: [02-01-a, 02-01-b, 01-02-a]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: two from {{lesson 02-01}}, on building a structure value and counting the values a type allows, and one from {{lesson 01-02}}. Rate each one honestly. This lesson counts values again, for a new kind of type.

## COMMIT

In {{lesson 02-01}} a structure had one way to build a value: give every field. This lesson meets types with several ways to build a value. Each way is called a **constructor**. Lean's lists have two constructors: {{name List.nil}} is the empty list, and `List.cons x xs` is a list with the element `x` in front of the list `xs`.

```commit
id: a
kind: choice
prompt: Which of these is the list `[1, 2, 3]` written with the two constructors only?
choice: x | `List.cons 1 (List.cons 2 3)` | misc=list-ends-in-element
choice: y | None of them: a list literal is a built-in block of three slots, not made of constructors. | misc=list-is-array
choice: z | `List.cons 1 (List.cons 2 (List.cons 3 List.nil))` | correct
choice: w | `List.cons (List.cons 1 2) 3` | misc=list-ends-in-element
feedback: x | This reads the last `cons` as holding the last element on its own. But `List.cons` takes an element and a whole list, and `3` is a number, not a list. The last element needs a list behind it too, and the only list with nothing in it is `List.nil`.
feedback: y | Many languages store a list literal as a block of slots side by side. Lean's `[1, 2, 3]` is notation: a short way to write a value built by `cons` and `nil`, as the reveal shows.
feedback: z | Right. Three `cons`, one per element, and one `nil` where the list ends.
feedback: w | The first argument of `List.cons` is the element in front, and the second is the rest of the list. Here the order is turned around, and the innermost `cons` again ends in a number instead of a list.
```

Here is a second type, from the file you open in the lab. It describes arithmetic expressions such as 2 + 3 ⋅ 4. Each line that starts with `|` (read "the case") is one constructor, and the names in parentheses are the data it holds:

```lean
/-- An arithmetic expression: a number, a sum of two expressions, or a product of two. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)
```

`rfl`, the test of {{lesson 01-05}}, accepts an equation when both sides compute to the same value.

```commit
id: b
kind: choice
prompt: Does Lean accept `example : Expr.add (Expr.num 2) (Expr.num 3) = Expr.num 5 := rfl`?
choice: x | Yes, because `add` adds the two numbers when the value is built, so the left side is `Expr.num 5`. | misc=ctor-computes
choice: y | No, because the left side is a node `add` holding two smaller expressions, and nothing has computed with it. | correct
choice: z | Yes, because `rfl` checks that the two sides stand for the same number, whatever they are made of. | misc=M32
choice: w | No, because only `Nat` is built from constructors, so Lean cannot look inside an `Expr` at all. | misc=M39
feedback: x | A constructor stores its arguments and computes nothing. `Expr.add (Expr.num 2) (Expr.num 3)` is a node labelled `add` with two children; a function written later, such as an evaluator, decides what it means.
feedback: y | Right. Both sides are finished trees of constructors, and they are different trees. Nothing computes, so `rfl` has nothing to work with.
feedback: z | `rfl` knows nothing about what you meant by `add`. It computes both sides, and here neither side computes: each is already a tree, and the trees differ.
feedback: w | Every type defined with `inductive` is built from constructors, `Expr` as much as `Nat`, and Lean can look inside any of them. The answer is "no" for another reason: the two trees differ.
```

## LAB

Open the lesson's file in the Lean playground, with nothing installed:

{{live 02-data-you-define/examples/Trees}}

The file defines four types: `Phase`, the four situations of a login session; `Expr` from the commit; `MyNat`, the natural numbers written the way the mathematician Giuseppe Peano wrote them; and `BinTree`, a binary tree. Then it builds three values: `twoPlusThree`, the expression 2 + 3 built with `Expr.add`; `two`, the number two built from the constructors of `MyNat`; and `bracket`, a knockout tree for three players, where each leaf is a player and each node a match. It asks Lean to print them, together with values of Lean's own `List`, `Nat` and `Option`. Write down a prediction for each line first:

| Line | Your prediction |
|---|---|
| `#eval Phase.active` | |
| `#eval twoPlusThree` | |
| `#eval two` | |
| `#eval bracket` | |
| `#eval List.cons 1 (List.cons 2 (List.cons 3 List.nil))` | |
| `#eval 1 :: 2 :: 3 :: []` | |
| `#eval [1, 2] ++ [3]` | |
| `#eval Nat.succ (Nat.succ (Nat.succ Nat.zero))` | |
| `#eval (some 3 : Option Nat)` | |
| `#eval (none : Option Nat)` | |

:::fold Write something before opening: your predictions, then compare with what Lean printed
| Line | Lean prints |
|---|---|
| `#eval Phase.active` | {{fact 02-data-you-define/examples/Trees#phase eval}} |
| `#eval twoPlusThree` | {{fact 02-data-you-define/examples/Trees#sum eval}} |
| `#eval two` | {{fact 02-data-you-define/examples/Trees#two eval}} |
| `#eval bracket` | {{fact 02-data-you-define/examples/Trees#bracket eval}} |
| `#eval List.cons 1 (List.cons 2 (List.cons 3 List.nil))` | {{fact 02-data-you-define/examples/Trees#listCons eval}} |
| `#eval 1 :: 2 :: 3 :: []` | {{fact 02-data-you-define/examples/Trees#listInfix eval}} |
| `#eval [1, 2] ++ [3]` | {{fact 02-data-you-define/examples/Trees#append eval}} |
| `#eval Nat.succ (Nat.succ (Nat.succ Nat.zero))` | {{fact 02-data-you-define/examples/Trees#natThree eval}} |
| `#eval (some 3 : Option Nat)` | {{fact 02-data-you-define/examples/Trees#some3 eval}} |
| `#eval (none : Option Nat)` | {{fact 02-data-you-define/examples/Trees#none eval}} |
:::

Two things to notice. First, the values of the four new types print as constructors applied to their arguments, in parentheses, exactly the way they were built: `twoPlusThree` is still a sum, not the number 5. Second, every constructor of those types prints with its full name, starting `Trees.`, the file's namespace. `List`, `Nat` and `Option` come with printers that use their usual notation, which is why the three ways of building `[1, 2, 3]` all print the same.

:::lean src=chapters/02-data-you-define/demos/PhaseEnum.lean
Nobody wrote a printer for `Phase` or `Expr`. For a value of such a type, `#eval` builds a printer on the fly, and that printer writes each constructor by its full name, namespace included: in the course file `demos/PhaseEnum.lean`, `Phase.active` prints as `PhaseEnum.Phase.active`. {{lesson 02-05}} shows how to give a type a printer of your own.
:::

Try an edit in the playground: add `#eval Expr.num 5` and compare it with the line for `twoPlusThree`. REASON suggests a second edit once it has shown how `bracket` is built.

:::reveal a
`List.cons 1 (List.cons 2 (List.cons 3 List.nil))` is right. Lean checks the equation by computing both sides, and accepts it; this line is from the course file `demos/ListsAreTrees.lean`:

```lean
example : [1, 2, 3] = List.cons 1 (List.cons 2 (List.cons 3 List.nil)) := rfl
```

`rfl` is the test from chapter 01: Lean accepts it when both sides compute to the same value. Here there is nothing to compute. `[1, 2, 3]` is only another way to write the tree of constructors on the right.
:::

:::reveal b
"No, because the left side is a node `add`" is right. REASON shows Lean's message, in the section on constructors that hold data. What the tree means is decided later, by a function: in {{lesson 02-03}} you write `eval`, which turns an `Expr` into the number it stands for.
:::

## REASON

In {{lesson 01-01}} you drew an expression such as 2 + 3 ⋅ 4 as a tree: the operator at the top, its two parts below. This lesson turns that picture into a type. A value of an inductive type is exactly such a tree, and `Expr` is the expression tree of chapter 01 written as Lean data.

The M39 callout uses a word you meet in chapter 08, **induction**: a way of proving something about every value of a type, by handling each constructor and assuming the claim for the smaller values inside it.

:::misconception M39 src=chapters/02-data-you-define/demos/BinTreeCount.lean
If you picked "only `Nat` is built from constructors", you have met constructor-built values only as numbers so far. Every type defined with `inductive` is built the same way. The course file `demos/BinTreeCount.lean` counts the players and the matches of a knockout tree with functions that take a tree apart into its two halves; {{lesson 02-03}} teaches how to write them, and chapter 08 proves facts about every tree by induction, as it does for numbers.
:::

If you picked `List.cons 1 (List.cons 2 3)`, you read the last `cons` as holding the last element on its own. Every `cons` holds an element and a whole list, and the list ends with {{name List.nil}}: every value is a tree of constructors, whose leaves hold no smaller value.

### An enum: constructors with no data

The four situations of a login session from {{lesson 02-01}} become a type with four constructors, each holding nothing:

```lean
/-- The phase a login session is in. Each constructor is one situation; there is no other value. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked
```

`inductive` declares a new type and lists every way to build one of its values. Each constructor is also a name for a value: `Phase.active` is a `Phase`. Lean shows its full name, including the namespace `PhaseEnum` of the course file it comes from:

```lean
/-- info: PhaseEnum.Phase.active : Phase -/
#guard_msgs in
#check Phase.active
```

How many values does `Phase` have? Four: one per constructor, and no other. `Session` in {{lesson 02-01}} had {{fact 02-data-you-define/demos/CountSessions#count eval}} values for {{fact 02-data-you-define/demos/CountSessions#situations eval}} situations; with `Phase` the count of values is the count of situations, because each situation is a constructor. A type like this, whose constructors hold no data, is often called an **enum** (short for enumeration).

:::familiar code
If you program, `Phase` is an enum as in C, Java or TypeScript. One difference: a Lean enum has no hidden number behind each name. `Phase.active` is not 1, and it cannot be compared with a number by mistake; the exercise `decode` later in this lesson has to say which number means which phase.
:::

### Constructors that hold data: Option

A constructor may hold data. Lean's `Option` type has two constructors. `none` holds nothing; `some` holds one value. Here are their types, for numbers (from `demos/ListsAreTrees.lean`):

```lean
/-- info: some : Nat → Option Nat -/
#guard_msgs in
#check (Option.some : Nat → Option Nat)

/-- info: none : Option Nat -/
#guard_msgs in
#check (Option.none : Option Nat)
```

The ascription `: Nat → Option Nat` picks the version of `some` for numbers; alone, {{name Option.some}} works for every type. The arrow `→` is read "to", as in chapter 01: `some` is a function from `Nat` to `Option Nat`. Give it a number and you get an `Option Nat`. A value of `Option Nat` is either `none` or `some n` for some number `n`. You use it for an answer that may be missing: a lookup that finds nothing returns `none`, and the type says so before the program runs.

`Option` on its own is not a type. It takes a type and returns a type, the way a function takes a value and returns a value, and `Option Nat` is `Option` applied to `Nat`. `List`, met below, works the same way:

| Written | Is the type of |
|---|---|
| `Option Nat`, `Option Phase` | a number or none; a phase or none |
| `List Nat`, `List Phase` | lists of numbers; lists of phases |

The word "function" hides something important. A constructor stores its arguments; it does not compute anything with them. `Expr.add (Expr.num 2) (Expr.num 3)` is a node labelled `add` with two children, not the number 5. Ask Lean whether the two are the same value, in the course file `demos/ConstructorsStore.lean`:

```lean
/--
error: Type mismatch
  rfl
has type
  ?m.9 = ?m.9
but is expected to have type
  (Expr.num 2).add (Expr.num 3) = Expr.num 5
-/
#guard_msgs in
example : Expr.add (Expr.num 2) (Expr.num 3) = Expr.num 5 := rfl
```

Lean refuses: this is commit b. `rfl` would need both sides to compute to the same value, and neither side computes at all: each is already a finished tree, and the two trees differ. `?m.9` is a placeholder for a value Lean has not worked out yet. (Lean prints the left side with the dot notation of {{lesson 02-01}}, `(Expr.num 2).add (Expr.num 3)`; it is the same tree.) What the tree means is decided later, by a function such as `eval` in {{lesson 02-03}}.

:::fold Write something before opening: how many values does `Option Phase` have?
Five. `none` is one value, and `some` builds one value for each of the four phases: `some Phase.signedOut`, `some Phase.active`, `some Phase.expired` and `some Phase.revoked`. Counting values by constructors works for every inductive type: add up, over the constructors, the number of ways to fill each one. When a constructor holds a value of the type being defined, as {{name List.cons}} and {{name Nat.succ}} do below, the count never ends: there are infinitely many lists and numbers. The core exercise of this lesson returns an `Option Phase`.
:::

:::fold Write something before opening: `#eval` printed `some 3` in the LAB. Can it print `(some Phase.active : Option Phase)`?
Not yet. The same demo pins what Lean says:

```lean
/--
error: Unable to synthesize `MonadEval` instance to adapt
  Option Phase
to `IO` or `Lean.Elab.Command.CommandElabM`.
-/
#guard_msgs in
#eval (some Phase.active : Option Phase)
```

`Option Nat` prints because the library's printer for `Option` asks for a printer for `Nat`, and one exists. For `Option Phase` that inner search fails: `#eval` builds a printer on the spot only for a value whose own type you defined, and the outer type here is `Option`. With no printer found, `#eval` falls back to running the value as a computation (types that can be run that way are what {{lesson 02-06}} calls monads), and the pinned `MonadEval` message is that fallback's error. {{lesson 02-05}} explains the search for printers in "Instance search is a search", and gives `Phase` a printer of its own; then `Option Phase` prints too.
:::

:::from-code
`Option` and `Expr` are tagged unions: Rust's `enum` with data, TypeScript's discriminated unions, sealed classes in Kotlin. The analogy holds for building values and for asking which case you have. It breaks at `null`: Lean has no null reference anywhere. A missing value is `none`, and only a type of the form `Option α` can hold it, so `Phase` itself can never be missing. {{lesson 02-06}} chains computations that may return `none`.
:::

### Constructors that hold the same type: List and Nat

The interesting constructors hold a smaller value of the very type they build. {{name List.cons}} takes an element and a list, and gives a list (`demos/ListsAreTrees.lean` again):

```lean
/-- info: List.cons : Nat → List Nat → List Nat -/
#guard_msgs in
#check (List.cons : Nat → List Nat → List Nat)

/-- info: [] : List Nat -/
#guard_msgs in
#check (List.nil : List Nat)
```

Read `Nat → List Nat → List Nat` as "give a number, then a list of numbers, and get a list of numbers". The empty list {{name List.nil}} prints as `[]`. So a list is built from the inside out: start from {{name List.nil}}, put 3 in front, then 2, then 1. Lean has two shorter notations for the same value. `x :: xs` (read "cons") is `List.cons x xs`, and `[1, 2, 3]` is the whole chain at once. All three are one value, and Lean accepts each equation by `rfl`:

```lean
example : [1, 2, 3] = 1 :: 2 :: 3 :: [] := rfl
```

`::` groups to the right: `1 :: 2 :: 3 :: []` means `1 :: (2 :: (3 :: []))`, so every `::` has a whole list on its right. One more operation, `++` (read "append"), joins two lists: `[1, 2] ++ [3]` evaluates to {{fact 02-data-you-define/examples/Trees#append eval}}, and the length of that list is {{fact 02-data-you-define/demos/ListsAreTrees#appendLength eval}}. Unlike `::`, `++` is not a constructor. It is a function that rebuilds the left list in front of the right one, and {{lesson 02-03}} shows how it works.

The natural numbers are built the same way. {{name Nat.zero}} is zero, and `Nat.succ n` is "the successor of `n`", one more than `n`:

```lean
/-- info: Nat.succ (n : Nat) : Nat -/
#guard_msgs in
#check Nat.succ
```

The numeral `3` is notation for three `succ` around a `zero`, and Lean accepts the equation by computing:

```lean
example : (3 : Nat) = Nat.succ (Nat.succ (Nat.succ Nat.zero)) := rfl
```

:::familiar math
If you write proofs, these are Peano's first two axioms: zero is a natural number, and the successor of a natural number is a natural number. Every `Nat` is zero with finitely many successors around it. `succ` never gives zero and never gives the same number for two different inputs, so the chain from zero never comes back to a number already built and has no last element. The other axioms (the successor is injective, zero is no successor, induction) come from the rules "no confusion" and "no junk" at the end of this lesson.
:::

:::fold Write something before opening: is Lean's `Nat` a 64-bit machine integer?
No: `Nat` is not a fixed-width machine integer, of 64 bits or any other size. When a program runs, Lean stores numbers in a faster form: small ones in a machine word, large ones as arbitrary-precision integers, as the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Basic-Types/Natural-Numbers/) explains. That is a choice of storage. It does not change what a `Nat` is, and proofs about `Nat` use `zero` and `succ`.
:::

### Every value is a finite tree

Put the pieces together. A value of an inductive type is one constructor applied to its arguments; an argument of the same type is again a constructor applied to arguments; and so on, until you reach constructors that hold no value of the type, such as {{name List.nil}}, {{name Nat.zero}} or `Phase.active`. Drawn on paper, that is a tree. It is finite, because you build it in finitely many steps.

:::figure I21 caption="What you're looking at: values drawn as trees of constructors. The list [1, 2] and the number 2 are data; Or and False are statements, built the same way, which you meet in chapter 05." misread="only data types are inductive"

The List and Nat panels of figure I21 show the two trees of this section. The lower two panels preview chapter 05, where statements such as "p or q" (written `p ∨ q`, read "or") turn out to be inductive types as well: a proof of `p ∨ q` is built by one of two constructors, and `False` is a type with no constructor at all, so it has no value.

The fourth type of the LAB, `BinTree`, is a tree in the plainest sense: a `leaf`, or a `node` holding two smaller trees.

```lean
/-- A binary tree: a leaf, or a node with a left and a right subtree. -/
inductive BinTree where
  | leaf
  | node (l r : BinTree)
```

Read it as a knockout tree: each leaf is a player, and each node is a match whose winner moves up. The LAB's value is

```lean
/-- A bracket for three players: two of them play first, and the winner meets the third. -/
def bracket : BinTree := BinTree.node (BinTree.node BinTree.leaf BinTree.leaf) BinTree.leaf
```

Back in the playground, add `#eval BinTree.node bracket bracket`, a six-player tree, and predict its output before you run it.

:::figure I21b caption="What you're looking at: two knockout trees with three players each, one per shape, and the expression 2 + 3 ⋅ 4 as a tree with the product inside the sum." misread="a value is the number it stands for"

Figure I21b draws `bracket` on the left, where players A and B meet first, and the other knockout tree with three players on the right, where B and C meet first. The players are the same, the shapes differ, so the values differ: a value records how it was built. The lower panel is the expression tree of the code example below.

Two rules follow from "a value is the tree its constructors build", and mathematicians call them **no junk** and **no confusion**. No junk: every value is built by the constructors, so a function that handles each constructor handles every value. No confusion: two different trees are two different values. The `rfl` failure above does not show that: it shows only that the two sides do not compute to the same value. That distinct constructor trees are never equal is a separate rule, which Lean derives from the declaration of the type; `cases` uses it in {{lesson 08-06}}, and `MyNat.succ.inj` is its injective half for `succ`. An `rfl` failure alone never shows that two things are unequal.


:::two-handed math name="the Peano example"
Peano's natural numbers can be written as a new type, `MyNat`, with the two rules as its constructors (from `demos/MyNatPeano.lean`):

```lean
/-- A natural number is `zero`, or the successor `succ n` of a natural number `n`. -/
inductive MyNat where
  | zero
  | succ (n : MyNat)

/-- The number two, built from constructors. -/
def two : MyNat := MyNat.succ (MyNat.succ MyNat.zero)

/-- info: MyNatPeano.MyNat.succ (MyNatPeano.MyNat.succ (MyNatPeano.MyNat.zero)) -/
#guard_msgs in
#eval two
```

The printed value is the tree itself: a chain of two `succ` ending in `zero`. Nothing turned it into the digit 2, because `MyNat` has no notation and no arithmetic yet. In {{lesson 02-03}} you define addition on it, by the rules m + 0 = m and m + succ n = succ (m + n).
:::

:::two-handed code name="the expression tree"
The expression 2 + 3 ⋅ 4 is a sum whose right part is a product, because multiplication binds tighter than addition. So the product is a subtree of the sum (from `demos/ExprTree.lean`):

```lean
/--
info: ExprTree.Expr.add (ExprTree.Expr.num 2) (ExprTree.Expr.mul (ExprTree.Expr.num 3) (ExprTree.Expr.num 4))
-/
#guard_msgs in
#eval Expr.add (Expr.num 2) (Expr.mul (Expr.num 3) (Expr.num 4))
```

A parser turns the text into this tree, and a compiler or a calculator works on the tree, not on the text. The parentheses in the printed value say what the precedence rules said: `mul` sits inside `add`, as in the lower panel of figure I21b. The warm-up asks for the tree of 2 ⋅ (3 + 4), where the parentheses change the shape.
:::

:::from-math
Lean does not build a set. An inductive declaration adds a new type together with its constructors and a recursor, the rule for defining functions and proving facts by cases on the constructors. Set theory models the same type as the smallest subset of some ambient set that contains the base cases and is closed under the constructors, with two facts added: the constructors are injective and have disjoint images ("no confusion"), and nothing else is in the set ("no junk"). See the chapter [Inductive Types](https://lean-lang.org/theorem_proving_in_lean4/Inductive-Types/) of *Theorem Proving in Lean 4*.
:::

:::deeper two types that refer to each other: mutual
A folder holds entries, and an entry is a file or another folder. Neither type can be defined first, because each mentions the other. Lean declares them together in a `mutual` block. This is the course file `demos/MutualTrees.lean`; it uses functions with `match`-style rows from {{lesson 02-03}}, so read it without writing it yet.

```lean
mutual
  /-- A folder: a name and the entries inside it. -/
  inductive Folder where
    | mk (name : String) (entries : Entries)

  /-- The entries of a folder: none, or one entry followed by more. -/
  inductive Entries where
    | nil
    | file (name : String) (rest : Entries)
    | folder (sub : Folder) (rest : Entries)
end
```

A value is still a finite tree; its nodes now come from two types. Counting the files at any depth needs two functions that call each other, also in a `mutual` block:

```lean
mutual
  /-- The number of files in a folder, at any depth. -/
  def Folder.files : Folder → Nat
    | Folder.mk _ es => Entries.files es

  /-- The number of files in a list of entries, at any depth. -/
  def Entries.files : Entries → Nat
    | Entries.nil => 0
    | Entries.file _ rest => Entries.files rest + 1
    | Entries.folder sub rest => Folder.files sub + Entries.files rest
end
```

The file's `project` holds a README at the top and two files in a `src` folder. Every call works on a smaller piece of the tree, across both types, and Lean counts:

```lean
/-- info: 3 -/
#guard_msgs in
#eval project.files
```
:::

### What the tests in this lesson cover

Every `rfl` example and `#eval` above checks one value: one list, one number, one tree. `rfl` showed that `[1, 2, 3]` and its chain of `cons` are the same value; it says nothing about other lists. The facts about every value, such as "every list ends in {{name List.nil}}", come from the definition of the type, not from the tests. The exercises below are graded the same way, by hidden checks on the inputs they try.

:::not-proved
Nothing new beyond {{lesson 01-05}}.
:::

## IN YOUR EDITOR

Open `chapters/02-data-you-define/examples/Trees.lean` and put the cursor at the end of the line `#eval bracket` (line {{fact 02-data-you-define/examples/Trees#bracket line}}). The Infoview shows {{fact 02-data-you-define/examples/Trees#bracket eval}}. Find the inner `node` in that output: it is the match between the first two players. Then change `bracket` on that line to `two` and watch the output change; undo the change afterwards.

From the repository root, check this lesson's exercises:

```sh
./prove check 02-02
```

All three start in starter state: each `sorry` is a placeholder for the value you write. To check the lesson's example file on its own, run `./prove check chapters/02-data-you-define/examples/Trees.lean`. You should see:

:::expected 02-data-you-define/examples/Trees

## PRACTICE

**Warm-up** (`02-02-ex1`, about 5 minutes): build the tree of 2 ⋅ (3 + 4) from `Expr.num`, `Expr.add` and `Expr.mul`.

**Core**, either variant (about 8 minutes):

- `02-02-ex2` (code): write `decode`, which turns an old service's status code 0, 1, 2 or 3 into `some` phase and answers `none` for every other number. Use `if … then … else`, which you know from chapter 01, and `==` to compare numbers; `match` arrives in {{lesson 02-03}}.
- `02-02-ex2m` (math): list every binary tree with four leaves, each once. Count them before you write them.

Write each constructor with its type's name, `Phase.active` or `BinTree.leaf`, as this lesson does. `#eval decode 2` cannot print its answer yet, for the reason REASON gives. To try your answer, add a line such as `example : decode 2 = some Phase.expired := rfl` in the playground or in a scratch copy of the file; the exercise README says the rest.

:::exercises

## EXPLAIN IT

Open `chapters/02-data-you-define/NOTES.md` (run `./prove notes 02` first if it does not exist yet) and answer the three prompts under 02-02, about `decode` from the core exercise, in the order of the prompts. If you did the math variant, answer them about your own `fourLeafTrees` instead: why the list holds every tree with four leaves, and none of them twice.

1. What this code computes, in my own words.
2. On which inputs it might surprise me. (For `decode`, think of every number above 3; for `fourLeafTrees`, think of two trees with the same leaves in another shape.)
3. What a test of it can and cannot tell me.

Then open "02-02 check your explanation" in `chapters/02-data-you-define/HINTS.md`.

## CARDS

```card
id: 02-02-a
q: Write `[1, 2, 3]` with constructors only.
a: List.cons 1 (List.cons 2 (List.cons 3 List.nil))
```

```card
id: 02-02-b
q: What does a constructor do with its arguments?
a: It stores them in a new value; it computes nothing.
```
