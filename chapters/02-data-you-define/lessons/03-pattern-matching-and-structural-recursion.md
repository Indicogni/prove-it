---
id: 02-03
title: Pattern matching and structural recursion
minutes: 35
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: [match … with, "|", _, ∘, "|>"]
requires: []
lens: both
lab: none
figures: [I44]
recall: [02-02-a, 02-02-b, 01-03-b]
skills: [abstraction, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: two from {{lesson 02-02}}, on values built from constructors, and one from {{lesson 01-03}}, on a function as a value. In {{lesson 02-02}} you built values. This lesson takes them apart: a function looks at which constructor built its input and answers for that case. When a piece of the input has the same type as the whole, the function calls itself on the piece.

## COMMIT

Here is `Phase` from {{lesson 02-02}}, the four situations of a login session, and a function that turns a phase into a short text for a log line:

```lean
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked
```

```lean
def label (p : Phase) : String :=
  match p with
  | Phase.signedOut => "signed out"
  | Phase.active => "active"
  | Phase.expired => "expired"
```

```commit
id: a
kind: choice
prompt: `match p with` means: look at which constructor built `p` and use that row. `label` has rows for three of the four constructors and none for `Phase.revoked`. What does Lean do with this definition?
choice: x | It accepts `label`, and `label Phase.revoked` fails when the program reaches it. | misc=missing-case-runtime
choice: y | It accepts `label` and prints a warning about the missing row. | misc=missing-case-warning
choice: z | It refuses `label` and names the constructor that has no row. | correct
choice: w | It accepts `label`; for `Phase.revoked` the result is the empty string, as a default. | misc=missing-case-default
feedback: x | That is how many languages treat a `switch` without a default: the gap shows up when an input reaches it, maybe in production. Lean checks the rows against the type's constructors before anything runs.
feedback: y | A warning would let the definition through, and then `label Phase.revoked` would have no answer at all. Lean does not accept a function that has no answer for some input of its type.
feedback: z | Right. Lean knows every constructor of `Phase`, so it can check that each one has a row, and it does that before anything runs.
feedback: w | Lean never invents an answer for a missing row: there is no default value it could pick for every type. A function in Lean has an answer for every input, or it is not accepted.
```

Now a function that uses itself. A list is `[]`, the empty list, or `x :: rest`, an element `x` in front of a shorter list `rest` (`::` is read "cons"). `_` in a pattern is read "anything". This `length` counts the elements:

```lean
def length (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | _ :: rest => length rest + 1
```

```commit
id: b
kind: choice
prompt: The second row of `length` uses `length` itself, on the right of `=>`. What does Lean do with this definition?
choice: x | It refuses it, because a definition that uses its own name is circular. | misc=recursion-is-circular
choice: y | It refuses it, because a function that calls itself needs a counter that says when to stop. | misc=recursion-needs-counter
choice: z | It accepts it, because the call gets `rest`, a smaller piece of the list, and the pieces end at `[]`. | correct
choice: w | It accepts it, because Lean does not check whether a function that calls itself ever stops. | misc=termination-unchecked
feedback: x | It would be circular if the row asked for `length (x :: rest)` again. It asks for `length rest`, the length of a strictly smaller list, which the same rows answer in turn.
feedback: y | Nothing needs to count down. Each call gets a list with one element fewer, and the list itself runs out at `[]`, where the first row answers without a call.
feedback: z | Right. Lean checks that every call is on a piece of the input, and a list has finitely many pieces.
feedback: w | Lean does check: a definition whose call does not get a smaller piece is refused, as REASON shows. That is why every accepted `length` stops.
```

## LAB

Open the lesson's file in the Lean playground, with nothing installed:

{{live 02-data-you-define/examples/ListLength}}

It defines two functions on lists of natural numbers, each with one row for each way a list can be built: `length` from commit b, and

```lean
def append (xs ys : List Nat) : List Nat :=
  match xs with
  | [] => ys
  | x :: rest => x :: append rest ys
```

{{lesson 02-02}} drew lists as trees of `[]` and `::`. Read `|` at the start of a row as "the case", `=>` as "gives", and `_` as "anything": the row `_ :: rest` matches every list with a first element, and does not name that element because the answer does not need it.

Now evaluate `length [10, 20, 30]` by hand, one frame at a time. At each frame, find the row whose pattern fits and replace the call by that row's right-hand side. Here is the first frame, as a model:

1. `length [10, 20, 30]` becomes `length [20, 30] + 1`. Row `_ :: rest`, with `rest = [20, 30]`.

Write frames 2 to 5 yourself, on paper or in a comment, each with the row it uses, until no call of `length` is left and the additions give a number. Then open the fold.

:::fold Write something before opening: frames 2 to 5 of length [10, 20, 30]
2. `length [20, 30] + 1` becomes `(length [30] + 1) + 1`. The same row, on the tail.
3. `(length [30] + 1) + 1` becomes `((length [] + 1) + 1) + 1`. The same row; this time `rest` is `[]`.
4. `((length [] + 1) + 1) + 1` becomes `((0 + 1) + 1) + 1`. Row `[]`: no call is left.
5. The additions give {{fact 02-data-you-define/demos/LengthSteps#lengthValue eval}}.

The course's demo `LengthSteps.lean` writes each frame and the next as an equation, and `rfl`, the test from {{lesson 01-05}}, accepts each line:

```lean
example : length [10, 20, 30] = length [20, 30] + 1 := rfl
example : length [20, 30] + 1 = (length [30] + 1) + 1 := rfl
example : (length [30] + 1) + 1 = ((length [] + 1) + 1) + 1 := rfl
example : ((length [] + 1) + 1) + 1 = ((0 + 1) + 1) + 1 := rfl
example : ((0 + 1) + 1) + 1 = 3 := rfl
```

Each line is a true equation because both sides compute to {{fact 02-data-you-define/demos/LengthSteps#lengthValue eval}}. `rfl` does not check that the right side is one rewriting step away from the left: the same demo has two more lines it accepts, one that skips three frames and one that is no step of `length` at all.

```lean
example : length [10, 20, 30] = ((0 + 1) + 1) + 1 := rfl
example : length [10, 20, 30] = length [7, 8, 9] := rfl
```

So the frames are your reading of the rows, and the `rfl` lines confirm only that no frame changed the value.
:::

Do the same for `append [1, 2] [3]`. The first frame, as a model:

1. `append [1, 2] [3]` becomes `1 :: append [2] [3]`. Row `x :: rest`: keep `x` in front, append the tail.

Write the remaining frames yourself before you open the fold.

:::fold Write something before opening: the remaining frames of append [1, 2] [3]
2. `1 :: append [2] [3]` becomes `1 :: 2 :: append [] [3]`. The same row.
3. `1 :: 2 :: append [] [3]` becomes `[1, 2, 3]`. Row `[]` gives `ys`, here `[3]`, and `1 :: 2 :: [3]` is written `[1, 2, 3]`.

```lean
example : append [1, 2] [3] = 1 :: append [2] [3] := rfl
example : 1 :: append [2] [3] = 1 :: 2 :: append [] [3] := rfl
example : 1 :: 2 :: append [] [3] = [1, 2, 3] := rfl
```
:::

In the playground, the line `#eval append [1, 2] [3]` prints {{fact 02-data-you-define/examples/ListLength#appendValue eval}}. Then try commit a for yourself: delete the row `| [] => 0` from `length` and read what Lean says before you put it back.

:::reveal a
"It refuses `label` and names the constructor that has no row" is right. Compare it with what the playground said when you deleted the `[]` row of `length`. REASON reads the course's pinned message line by line.
:::

:::reveal b
"It accepts it, because the call gets `rest`" is right. The playground file defines `length` exactly so, and the frames above end at `length []`, which the first row answers with no call. REASON shows what Lean says when a call does not get a smaller piece.
:::

## REASON

### One row per constructor

A `match` is a definition by cases. In `match p with`, Lean looks at the value `p`, finds the first row whose **pattern** fits it, and the row's right-hand side is the answer. A pattern looks like a value built from constructors, with names in the places you do not know yet. When the pattern `x :: rest` fits the list `[10, 20, 30]`, it **binds** `x` to `10` and `rest` to `[20, 30]`, so the right-hand side can use the pieces. A pattern takes a value apart the way its constructor put it together.

Patterns can be nested, and a constructor inside a pattern fits only values built with it. For a list of phases:

| Pattern | Fits | Binds |
|---|---|---|
| `[]` | the empty list only | nothing |
| `x :: rest` | every list with a first element | `x`, the first phase; `rest`, the others |
| `_ :: rest` | every list with a first element | `rest` only |
| `Phase.active :: rest` | lists that start with `Phase.active` | `rest` |
| `Expr.add a b` (on an `Expr` of {{lesson 02-02}}) | sums only | `a` and `b`, the two parts |

Mathematicians write the same thing as a function defined piecewise, one line per case, with the cases covering every input. Lean insists on that last part.

If you picked "it fails when the program reaches it" or "a warning", here is what Lean says about `label`, as the course's demo `MissingCase.lean` pins it:

```lean
/--
error: Missing cases:
Phase.revoked
-/
#guard_msgs in
def label (p : Phase) : String :=
  match p with
  | Phase.signedOut => "signed out"
  | Phase.active => "active"
  | Phase.expired => "expired"
```

Read it from the top. The comment between `/--` and `-/` is the message Lean printed; `#guard_msgs in` makes the course's checks fail if that message ever changes, and it catches the messages of the command under it, the definition of `label`. The first word is `error`, not `warning`. `Missing cases:` is followed by one line for each constructor with no row, here only `Phase.revoked`. So Lean does not accept `label`. It prints the error and keeps the name `label` with a placeholder in place of the refused body, so that the rest of the file can still be checked. The same demo pins `#print axioms label`, which lists `sorryAx`: the placeholder is the `sorry` of chapter 00.

Lean can do this check because an inductive type lists all its constructors, and a value of `Phase` is built by exactly one of them. "Every constructor has a row" therefore means "every value has an answer". This is called an **exhaustive** match, and Lean accepts no other kind. Nothing is tested at run time: the check reads the type and the rows.

### Rows are tried in order

Rows are tried from the top, and the first pattern that fits wins. The same holds for a `match` on two values at once. In `match p, q with`, each row has two patterns separated by a comma, read pairwise: the first against `p`, the second against `q`. The first row whose patterns all fit answers, and `_, _` fits every pair. From the course's demo `PairMatch.lean`:

```lean
/-- Of two sessions, which one is active: the first, the second, or neither? -/
def whichActive (p q : Phase) : String :=
  match p, q with
  | Phase.active, _ => "first"
  | _, Phase.active => "second"
  | _, _ => "neither"

/-- info: "first" -/
#guard_msgs in
#eval whichActive Phase.active Phase.active
```

Two active sessions fit both of the first two rows, and the first row answers.

Trying rows in order makes two mistakes possible, and both compile more often than you would like.

The first is a wildcard row that catches more than you meant. Here is a `Phase` that has grown a fifth constructor, `locked`, after two functions were written. The course's demo `WildcardSwallows.lean` pins what happens to each. A function that lists every phase stops the build:

```lean
/--
error: Missing cases:
Phase.locked
-/
#guard_msgs in
def labelListed (p : Phase) : String :=
  match p with
  | Phase.signedOut => "signed out"
  | Phase.active => "active"
  | Phase.expired => "expired"
  | Phase.revoked => "revoked"
```

A function whose last row is `_` compiles without a word (the empty comment `/-- -/` pins "no message"), and it lets a locked session act:

```lean
/-- -/
#guard_msgs in
def mayAct (p : Phase) : Bool :=
  match p with
  | Phase.signedOut => false
  | Phase.expired => false
  | Phase.revoked => false
  | _ => true

/-- info: true -/
#guard_msgs in
#eval mayAct Phase.locked
```

The wildcard was written for `Phase.active`, the one phase left. It also caught a constructor that did not exist when the row was written, and it turned off the missing-case check for that constructor. A wildcard is not only "the cases I forgot today"; it is every case anyone adds later. So when a type may grow, list every constructor in the functions that grant something, and Lean will name each place to update.

The second mistake is a misspelled constructor. The fold below shows it; try to predict first.

:::fold Write something before opening: you write the pattern `revokd` instead of `Phase.revoked`. Does Lean report an unknown name?
No. A name in a pattern that is not a constructor is a new variable, and a variable matches anything, like `_` with a name. So `revokd` catches every phase that reaches its row. When a row comes after it, Lean notices that the later row can never be used, and refuses (demo `TypoPattern.lean`):

```lean
/--
error: Redundant alternative: Any expression matching
  Phase.expired
will match one of the preceding alternatives
-/
#guard_msgs in
def canAct (p : Phase) : Bool :=
  match p with
  | Phase.active => true
  | revokd => false
  | Phase.expired => false
```

When the misspelled row comes last, nothing after it is unreachable. The only message is a warning that the variable `revokd` is never used, and `Phase.signedOut` falls into that row:

```lean
/--
warning: Variable name `revokd` is not explicitly referenced.

Hint: The binding can be removed (if unused) or named `_` (if used implicitly). Alternatively, prefix the name with `_` to silence this warning:
  [apply] _revokd

Note: This linter can be disabled with `set_option linter.unusedVariables false`
-/
#guard_msgs in
def canActLast (p : Phase) : Bool :=
  match p with
  | Phase.active => true
  | Phase.expired => false
  | revokd => false

/-- info: false -/
#guard_msgs in
#eval canActLast Phase.signedOut
```

Here the answer `false` happens to be right for a signed-out session. With a `true` in that row it would be wrong, with the same single warning. Writing constructors with their type's name makes a typo an error, because a variable must be a single name:

```lean
/--
error: Invalid pattern variable: Variable name must be atomic, but `Phase.revokd` has multiple components
-/
#guard_msgs in
def canActQualified (p : Phase) : Bool :=
  match p with
  | Phase.active => true
  | Phase.revokd => false
  | _ => false
```
:::

:::from-code
A `match` on an inductive type is a `switch` whose cases Lean checks against the type: Rust's `match` and Swift's `switch` on an enum work the same way; C's and Java's classic `switch` on an int do not. The analogy breaks in two places. A missing case is a compile error, not a run-time fall-through. And a `default` row (`_`) is not free: it silences that check for every constructor added later, which is how `mayAct` came to grant a locked session.
:::

### Recursion on the pieces

`length` uses `length` in its own definition: `length (x :: rest)` is `length rest + 1`. Is that circular? It would be if the right-hand side asked for `length (x :: rest)` again. It asks for `length rest`, the length of a piece that is strictly smaller: one cons fewer. That piece is again `[]` or another cons, so the same rows apply, each call gets a shorter list, and after as many calls as the list has elements, the call is `length []`, which the first row answers with `0` and no further call.

:::figure I44 caption="What you're looking at: the calls of a function on a list going down, each on a smaller piece, until the call on [] stops; the answers come back up. Below, a tree: one call per subtree." misread="recursion needs a loop counter"

Nothing in `length` counts. There is no loop variable and no "stop when i reaches n". The data stops the recursion: a list has finitely many conses, and every call removes one. This is **structural recursion**: each recursive call gets a piece that the input was built from. Lean checks this when you define the function, by looking for an argument that gets smaller at every call. If it finds one, the definition is accepted and is sure to stop on every input.

:::fold Write something before opening: what does Lean say if the recursive call gets the whole list back, `badLength (x :: rest) + 1`?
Lean refuses the definition, before any code runs. Its message, from the course's demo `NotSmaller.lean`, is below. "Failed to infer structural recursion" says that no argument is passed a piece of itself, and "failed to eliminate recursive application" names the call that is not on a piece: `x :: rest` is the input itself. Lean then tries a second method: it looks for a **measure**, a number computed from the arguments that gets smaller at every call. That fails too, and the last lines are a proof goal Lean could not close, `False` (chapter 04 teaches how to read one). The "possible solutions" in the message are tools of lesson 09-03, for a decrease that is real but not structural. A function that would loop forever is refused before it exists.

{{output 02-data-you-define/demos/NotSmaller}}
:::

:::from-math
This is definition by recursion, which you know from sequences: give a₀, and give aₙ₊₁ in terms of aₙ. The recursion theorem (Dedekind, *Was sind und was sollen die Zahlen?*, 1888) says that such a definition has exactly one solution, because every natural number is reached from the first one by finitely many successors. Lean's structural recursion is the same theorem for every inductive type: lists, trees and your own types. Each comes with a recursion principle, and a definition whose calls are on constructor pieces is an instance of it.
:::

### The same shape on lists and on numbers

:::two-handed code name="the length example"
```lean
def length (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | _ :: rest => length rest + 1
```

Two constructors, two rows. The row for `[]` makes no call; the row for `_ :: rest` makes one call, on `rest`. `append` has the same shape, and recurses on its first list only: the second list, `ys`, is passed along unchanged and comes out at the end. So the cost of `append xs ys` grows with the length of `xs` and does not depend on `ys`. Which argument a function takes apart is part of its design.
:::

:::two-handed math name="the Peano addition example"
Peano's natural numbers, from {{lesson 02-02}}: `MyNat.zero`, and `MyNat.succ n`, the successor of `n`. Addition by recursion on the second argument says m + 0 = m and m + succ(k) = succ(m + k):

```lean
def MyNat.add (m n : MyNat) : MyNat :=
  match n with
  | MyNat.zero => m
  | MyNat.succ k => MyNat.succ (MyNat.add m k)
```

Each call peels one `succ` off `n`, as `length` peels one cons off a list. The course's demo `MyNatPeano.lean` checks the two equations on `two` and `three`:

```lean
example : MyNat.add two MyNat.zero = two := rfl

example : MyNat.add two three = MyNat.succ (MyNat.add two two) := rfl
```

and `(MyNat.add two three).toNat` evaluates to {{fact 02-data-you-define/demos/MyNatPeano#twoPlusThree eval}}. Chapter 07 shows why it matters which side the recursion is on, when you prove facts about addition.
:::

In both, a value is a finite tree of constructors, and each call works on a subtree. The same holds for trees with two subtrees: the lower panel of figure I44 shows a function on a tree, with one call per subtree. Read each leaf of a tree as a player in a knockout tournament and each node as a match. The course's demo `BinTreeCount.lean` uses the `BinTree` of {{lesson 02-02}} and builds three knockout trees:

```lean
/-- A binary tree: a leaf, or a node with a left and a right subtree. -/
inductive BinTree where
  | leaf
  | node (l r : BinTree)
```

```lean src=chapters/02-data-you-define/demos/BinTreeCount.lean
/-- Two players, one match. -/
def final : BinTree := BinTree.node BinTree.leaf BinTree.leaf

/-- Three players: one waits for the final. -/
def threePlayers : BinTree := BinTree.node final BinTree.leaf

/-- Five players, unbalanced. -/
def five : BinTree := BinTree.node (BinTree.node final BinTree.leaf) final
```

It defines two functions by recursion on the tree: `leaves` counts the leaves (the players) and `nodes` counts the nodes (the matches). Their definitions are not shown here, because the math variant of the core exercise asks you to write them. On each of the three trees there is one more player than there are matches:

```lean
#guard final.leaves == final.nodes + 1
#guard threePlayers.leaves == threePlayers.nodes + 1
#guard five.leaves == five.nodes + 1
```

The five-player tree has {{fact 02-data-you-define/demos/BinTreeCount#fiveNodes eval}} matches. Three trees are three tests, and tests cover the inputs tried. "For every tree, leaves equal nodes plus one" is a theorem, which chapter 08 proves by induction on trees. The total number of constructors in a tree, leaves plus nodes, is called its **size**; chapter 08 proves facts about the size of a tree.

### What the checks here cover

Every `rfl` line and `#guard` in this lesson checks the inputs written in it. They show that `length [10, 20, 30]` computes to the value Lean printed, and say nothing about another list. Two things do cover every input: the exhaustiveness check (every value has a row) and the termination check (every call stops). Whether each row gives the *right* answer for every input is a statement about all lists; chapter 08 proves statements like that by induction.

:::not-proved
The exercises of this chapter end in a green check from hidden `#guard` and `rfl` checks. Each check evaluates your function on the inputs it names and compares the result with one value; it establishes behaviour on those inputs only. It says nothing about the next list, the next tree or the next phase, and nothing about whether the function does what you intended, only that it computes what the check expects. Exhaustiveness and termination do hold for every input, because Lean checked the rows and the calls when it accepted the definition. That the answers are right for every input needs a theorem.
:::

:::deeper chaining functions: ∘ and |>
Two small functions from the course's demo `ChainFunctions.lean`, `double n = n + n` and `addOne n = n + 1`, are often chained. `∘` (read "composed with", typed `\comp`) builds the chain as one function: `(f ∘ g) x` is `f (g x)`, first `g`, then `f`, as composition in mathematics, read right to left.

`|>` (read "pipe into", typed as the two characters `|` and `>`) passes a value into a function, so `x |> g |> f` is also `f (g x)`, written in the order the functions run. The course's demo `ChainFunctions.lean` pins all four orders:

```lean
/-- info: 8 -/
#guard_msgs in
#eval (double ∘ addOne) 3

/-- info: 7 -/
#guard_msgs in
#eval (addOne ∘ double) 3

/-- info: 8 -/
#guard_msgs in
#eval 3 |> addOne |> double

/-- info: 7 -/
#guard_msgs in
#eval 3 |> double |> addOne
```

A composed function is a value you can hand to another function. `.map` applies a function to every element of a list:

```lean
/-- info: [4, 6, 8] -/
#guard_msgs in
#eval [1, 2, 3].map (double ∘ addOne)
```
:::

## IN YOUR EDITOR

Open `chapters/02-data-you-define/examples/ListLength.lean` and put the cursor at the end of the line `#eval length [10, 20, 30]` (line {{fact 02-data-you-define/examples/ListLength#lengthValue line}}). The Infoview shows {{fact 02-data-you-define/examples/ListLength#lengthValue eval}}. Change the list to `[]` and watch the answer change; then undo the change.

From the repository root, check this lesson's exercises:

```sh
./prove check 02-03
```

Each exercise starts in starter state: a `sorry` stands where you write a function body. To check the lesson's example file on its own, run `./prove check chapters/02-data-you-define/examples/ListLength.lean`. You should see:

:::expected 02-data-you-define/examples/ListLength

## PRACTICE

**Warm-up** (`02-03-ex1`, about 5 minutes): write `Phase.mayAct` with one row per phase and no wildcard.

**Core**, either variant (about 8 minutes):

- `02-03-ex2`, code: count the active sessions in a list of phases, by recursion on the list.
- `02-03-ex2m`, math: count the players and the matches of a tournament tree, by recursion on the tree.

Each file supplies the types; you write function bodies, each a `match`. Write each constructor with its type's name, `Phase.active`, as this lesson does.

Off the clock: the Stretch `02-03-ex3` writes an evaluator for arithmetic expressions, the tree `Expr` from {{lesson 02-02}}; the chapter's review, `02-review`, is an access table whose wildcard hides a case.

:::exercises

## EXPLAIN IT

Open `chapters/02-data-you-define/NOTES.md` (run `./prove notes 02` first if it does not exist yet) and answer the three prompts under 02-03, about `countActive` from the core exercise (the code variant; if you did the math variant, about `BinTree.nodes`), in the order of the prompts:

1. What this code computes, in my own words.
2. On which inputs it might surprise me. (Think of the empty list, and of a list with no active phase.)
3. What a test of it can and cannot tell me.

Then open "02-03 check your explanation" in `chapters/02-data-you-define/HINTS.md`.

## CARDS

```card
id: 02-03-a
q: What does Lean do with a match that leaves out a constructor?
a: It refuses the definition and names the missing case.
```

```card
id: 02-03-b
q: Why does length (x :: rest) = length rest + 1 stop?
a: Each call gets the tail, a smaller piece; the pieces end at [], which returns 0.
```
