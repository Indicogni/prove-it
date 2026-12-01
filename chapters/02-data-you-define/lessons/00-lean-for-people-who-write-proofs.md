---
id: 02-00
title: Lean for people who write proofs, part 2
minutes: 41
track: core
branch: spine
lane: math-fast
for_paths: []
experimental: false
explain: program
introduces: []
constructs: []
requires: []
lens: math
lab: none
figures: [I21, I44]
recall: [01-00-a, 01-00-b, 00-04-a]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: two from {{lesson 01-00}}, on how Lean's numbers and function calls behave, and one from {{lesson 00-04}}, on what a check settles. This lesson uses all of it. It evaluates functions with `#eval`, tests them with `#guard` and `example … := rfl`, and keeps apart what a test settles (the inputs it tried) and what a proof settles (every input its statement allows).

This is the second half of the fast lane for readers who already write proofs. It replaces {{lesson 02-01}} to {{lesson 02-04}}: the same ideas, in one sitting, each one mapped to mathematics you know. The programming side is explained from zero. {{lesson 02-05}} and {{lesson 02-06}} are not replaced, and they assume the two types this lesson builds, `Session` and `Phase`.

## COMMIT

The two predictions below are a placement check: they test how Lean reads programs, which proof experience alone does not teach. The reveal of the second one says what to do with your result.

In Lean you make your own types. An **inductive type** is given by its **constructors**, the ways to build a value. This one, from the course file `demos/ConstructorsStore.lean`, describes arithmetic expressions. Each line that starts with `|` (read "the case") is one constructor, and the names in parentheses are the data it holds:

```lean src=chapters/02-data-you-define/demos/ConstructorsStore.lean
/-- An arithmetic expression: a number, a sum of two expressions, or a product of two. -/
inductive Expr where
  | num (n : Nat)
  | add (a b : Expr)
  | mul (a b : Expr)
```

`rfl`, from {{lesson 01-00}}, accepts an equation when both sides compute to the same value.

```commit
id: a
kind: choice
prompt: Does Lean accept `example : Expr.add (Expr.num 2) (Expr.num 3) = Expr.num 5 := rfl`?
choice: x | Yes, because `Expr.add` adds the two numbers when the value is built, so the left side is `Expr.num 5`. | misc=ctor-computes
choice: y | No, because the left side is a node `add` holding two smaller expressions, and no function has computed anything with it. | correct
choice: z | Yes, because `rfl` checks that the two sides stand for the same number, whatever they are made of. | misc=M32
feedback: x | A constructor stores its arguments and computes nothing. `Expr.add (Expr.num 2) (Expr.num 3)` is a tree with `add` at the top; what it means is up to a function, such as an evaluator, written later.
feedback: y | Right. Both sides are finished trees of constructors, and they are different trees. Nothing computes, so `rfl` has nothing to work with.
feedback: z | `rfl` knows nothing about what you meant by `add`. It computes both sides, and here neither side computes: each is already a tree of constructors, and the trees differ.
```

The second type lists the situations of a login session. `Phase` has four constructors and nothing else. The function `label` gives each phase a word to print, by cases: `match p with` looks at which constructor built `p` and uses that row, and `=>` is read "gives".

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
id: b
kind: choice
prompt: The `match` in `label` lists three of the four constructors of `Phase`. What does Lean do with this definition?
choice: x | It accepts it, and `label Phase.revoked` fails when it is run. | misc=missing-case-runtime
choice: y | It accepts it, with a warning that a case is missing. | misc=missing-case-warning
choice: z | It refuses the definition, and names the constructor that is missing. | correct
choice: w | It accepts it, and `label Phase.revoked` returns the empty string as a default. | misc=missing-case-default
feedback: x | That is how many programming languages behave, and Lean does not. Lean asks a function to give a value for every input of its type before it accepts the definition; with one case missing there is no function, so there is nothing to run.
feedback: y | A missing case is an error in Lean, not a warning. A definition that leaves an input without a value is not a function from `Phase` to `String`, and Lean does not accept it.
feedback: z | Right. A function must give a value for every input, so Lean checks the cases against the constructors before it accepts the definition, and the error names the one that is missing.
feedback: w | Lean invents no default value. A missing case is reported where the definition is written, and the definition is refused.
```

## LAB

Open the lesson's file in the Lean playground, with nothing installed:

{{live 02-data-you-define/examples/ProofWritersTour}}

`ProofWritersTour.lean` is this whole chapter in one file: two structures (fractions and sessions), three inductive types (`Phase`, Peano's natural numbers `MyNat`, and binary trees `BinTree`), and functions defined by cases and by recursion. The lines below use three of its functions. A fraction `Frac` holds a numerator `num` and a denominator `den`; `half` is the fraction with numerator 1 and denominator 2, and `alsoHalf` has 2 and 4. `Frac.sameValue` asks whether two fractions name the same number:

```lean src=chapters/02-data-you-define/examples/ProofWritersTour.lean
/-- Do `f` and `g` name the same number? Cross-multiply: a/b = c/d when a ⋅ d = c ⋅ b. -/
def Frac.sameValue (f g : Frac) : Bool := f.num * g.den == g.num * f.den
```

A session is three flags (signed in, expired, revoked); `current` is signed in with the other two flags off, and `afterRevoke` is `current` with `revoked` turned on. `Session.mayAct` asks whether a session may act now (`&&` is "and", `!` is "not"):

```lean src=chapters/02-data-you-define/examples/ProofWritersTour.lean
/-- May this session act right now? Signed in, in time, and not cancelled. -/
def Session.mayAct (s : Session) : Bool := s.loggedIn && !s.expired && !s.revoked
```

`Phase.canAct` answers the same question for a phase, by cases, as `label` did in commit b:

```lean src=chapters/02-data-you-define/examples/ProofWritersTour.lean
/-- Can a session in this phase act? One row per constructor, and no wildcard. -/
def Phase.canAct (p : Phase) : Bool :=
  match p with
  | Phase.signedOut => false
  | Phase.active => true
  | Phase.expired => false
  | Phase.revoked => false
```

The last line adds Peano's two and three with `MyNat.add`, which REASON defines, and `toNat` reads the result as an ordinary number. Read each `#eval` line and write down your prediction before you look at Lean's answers:

| Line | Your prediction |
|---|---|
| `#eval half.sameValue alsoHalf` | |
| `#eval half.den == alsoHalf.den` | |
| `#eval (⟨0, 0⟩ : Frac).sameValue half` | |
| `#eval current.mayAct` | |
| `#eval afterRevoke.mayAct` | |
| `#eval Phase.revoked.canAct` | |
| `#eval (MyNat.add two three).toNat` | |

:::fold Write something before opening: your prediction for each line, then compare with what Lean printed
| Line | Lean prints |
|---|---|
| `#eval half.sameValue alsoHalf` | {{fact 02-data-you-define/examples/ProofWritersTour#halves eval}} |
| `#eval half.den == alsoHalf.den` | {{fact 02-data-you-define/examples/ProofWritersTour#sameDen eval}} |
| `#eval (⟨0, 0⟩ : Frac).sameValue half` | {{fact 02-data-you-define/examples/ProofWritersTour#zeroHalf eval}} |
| `#eval current.mayAct` | {{fact 02-data-you-define/examples/ProofWritersTour#currentMayAct eval}} |
| `#eval afterRevoke.mayAct` | {{fact 02-data-you-define/examples/ProofWritersTour#afterRevokeMayAct eval}} |
| `#eval Phase.revoked.canAct` | {{fact 02-data-you-define/examples/ProofWritersTour#revokedCanAct eval}} |
| `#eval (MyNat.add two three).toNat` | {{fact 02-data-you-define/examples/ProofWritersTour#twoPlusThree eval}} |
:::

`#eval two` prints the number two the way it was built: {{fact 02-data-you-define/examples/ProofWritersTour#twoTree eval}}. Two things in that output are new. Every constructor carries the prefix `ProofWritersTour.`, the namespace the course file opens (a namespace is a prefix for names, {{lesson 01-06}}); in your own copy of the file the prefix is the same. And every argument is wrapped in parentheses, even `MyNat.zero`, which needs none: the printer Lean builds for a type you define writes each argument that way, which is harmless.

### One recursion, frame by frame

Here is how a recursive function computes. This `length` counts the elements of a list of natural numbers. A list is either empty, written `[]`, or an element in front of a shorter list, written `x :: rest` (`::` is read "cons"). In the second case the pattern says `_` (read "anything") instead of `x`, because `length` never looks at the element.

```lean
def length (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | _ :: rest => length rest + 1
```

Write the two cases as equations: length [] = 0, and length (x :: rest) = length rest + 1. Evaluating `length [10, 20, 30]` is rewriting with them, outermost call first. Here is the first frame, as a model:

1. length [10, 20, 30] = length [20, 30] + 1, by the second equation (x is 10, rest is [20, 30]).

Write the next frames yourself, one equation per line, each naming the equation it uses, until no call of `length` is left and only arithmetic remains. Then open the fold.

:::fold Write something before opening: frames 2 to 5 of length [10, 20, 30]
2. = (length [30] + 1) + 1, by the second equation again, inside.
3. = ((length [] + 1) + 1) + 1, by the second equation, on the list [30].
4. = ((0 + 1) + 1) + 1, by the first equation: the list is empty, and no call remains.
5. = {{fact 02-data-you-define/demos/LengthSteps#lengthValue eval}}, by arithmetic.

The course file `demos/LengthSteps.lean` states each frame and the next as an equation, and `rfl` accepts every line:

```lean
example : length [10, 20, 30] = length [20, 30] + 1 := rfl
example : length [20, 30] + 1 = (length [30] + 1) + 1 := rfl
example : (length [30] + 1) + 1 = ((length [] + 1) + 1) + 1 := rfl
example : ((length [] + 1) + 1) + 1 = ((0 + 1) + 1) + 1 := rfl
example : ((0 + 1) + 1) + 1 = 3 := rfl
```

Read those lines for what they check. Each is a true equation because both sides compute to {{fact 02-data-you-define/demos/LengthSteps#lengthValue eval}}. `rfl` does not check that the right side is one rewriting step away from the left. The same file has two more lines that `rfl` accepts, one that skips three frames and one that is no step of `length` at all:

```lean
example : length [10, 20, 30] = ((0 + 1) + 1) + 1 := rfl
example : length [10, 20, 30] = length [7, 8, 9] := rfl
```

So the frames are your reading of the definition, and the `rfl` lines confirm that no frame changed the value.
:::

`#eval length [10, 20, 30]` prints {{fact 02-data-you-define/demos/LengthSteps#lengthValue eval}}. Each call received a shorter list than the one before, and the lists ran out at `[]`. Keep that in mind for REASON.

:::reveal a
"No, because the left side is a node `add`" is right. Lean refuses, in `demos/ConstructorsStore.lean`:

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

`?m.9` is a placeholder for a value Lean has not worked out; `rfl` proves "something equals itself", and Lean could not make the two sides that same something. The left side is printed with dot notation, `(Expr.num 2).add (Expr.num 3)`, which REASON explains; it is the same tree. On paper, "2 + 3" and "5" name one number. In Lean, `Expr.add (Expr.num 2) (Expr.num 3)` is a tree, and what it means is decided later, by a function.
:::

:::reveal b
"It refuses the definition, and names the constructor that is missing" is right. Lean's message, pinned in `demos/MissingCase.lean`, is shown in REASON: it names `Phase.revoked`. Lean prints the error, and keeps the name `label` with a placeholder in place of the refused body, so that the rest of the file can still be checked.

**Placement.** If you got both a and b right, stay on this lesson. If you missed exactly one, stay too, and read its section of REASON slowly: "Inductive types are freely generated" for a, "Definitions by cases" for b; {{lesson 02-02}} and {{lesson 02-03}} teach the same two points step by step if you want more. If you missed both, take {{lesson 02-01}} to {{lesson 02-04}} instead of this lesson: the same ideas, more slowly. Your answers are recorded only in this browser.
:::

## REASON

### Structures are products

A **structure** bundles named **fields**, each with its own type, and one value of the structure holds one value for each field. Here is a login session, stored the way many services store one: as three yes-or-no flags. `Bool` is the type with two values, `true` and `false`.

```lean src=chapters/02-data-you-define/demos/SessionHook.lean
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
```

:::familiar math
A structure with fields of types A, B and C is the cartesian product A × B × C (`×` is read "times", typed `\x`), with names on the coordinates. Its values are triples, and the product rule counts them: |A × B × C| = |A| ⋅ |B| ⋅ |C|. Two triples are equal exactly when they agree in every coordinate.
:::

So `Session` has 2 ⋅ 2 ⋅ 2 values. The service means four situations by it: signed out, active, expired, revoked. The other values are **zombie sessions**: values the type allows that match no situation, such as "revoked, though nobody is signed in".

:::preview how the course lists the sessions
Read, do not write yet. This is part of `demos/CountSessions.lean`; it uses list functions that this lesson does not teach.

```lean
/-- Every value of `Session`: for each choice of `loggedIn`, each choice of `expired`, and each
choice of `revoked`, build one session. -/
def allSessions : List Session :=
  bools.flatMap fun a => bools.flatMap fun b => bools.map fun c => ⟨a, b, c⟩
```

`bools` is the list `[false, true]`. Read the line as a triple loop: for each value a of the first field, each value b of the second and each value c of the third, build the session `⟨a, b, c⟩`. The author wrote this list; Lean computes its length, {{fact 02-data-you-define/demos/CountSessions#count eval}}. That the list holds every value, and none of them twice, is a separate claim. The same file proves the first half as a theorem, `every_session_listed` (each of the three flags split into its two values), and checks the second: `decide allSessions.Nodup`, "the list has no duplicates", evaluates to {{fact 02-data-you-define/demos/CountSessions#noDuplicates eval}}.
:::

The programming side, from zero. You build a value with field names, `{ loggedIn := true, expired := false, revoked := false }` (that is `current`, the active session), or with the **anonymous constructor** `⟨true, false, false⟩`, which takes the fields in declaration order (`⟨ ⟩` is read "angle brackets", typed `\<` and `\>`). You read a field with a dot, `current.revoked`. The dot is not a method call: each field is a function from the structure to the field's type, applied to `current`:

```lean
/-- info: Session.revoked : Session → Bool -/
#guard_msgs in
#check @Session.revoked
```

The same dot finds any function whose name starts with the type's name: `current.mayAct` means `Session.mayAct current`, defined after the structure. (That is why reveal a printed `(Expr.num 2).add (Expr.num 3)`.) You can also read fields by position: `s.1` is the first field, `s.2` the second, `s.3` the third.

A value has no identity, so "changing a field" builds a new value. `{ current with revoked := true }` is `current` with one field replaced, and `current` itself is unchanged: after that line, `current.revoked` still evaluates to {{fact 02-data-you-define/demos/StructUpdate#currentRevoked eval}} and the new value's `revoked` to {{fact 02-data-you-define/demos/StructUpdate#afterRevoked eval}}. Two values with the same fields are equal, however they were built:

```lean
/-- The same fields, written with the anonymous constructor in another place. -/
def sameFields : Session := ⟨true, false, false⟩

example : current = sameFields := rfl
```

:::two-handed math name="the fraction example"
Store a fraction as two natural numbers. `half` is `⟨1, 2⟩` and `alsoHalf` is `⟨2, 4⟩`:

```lean
/-- A fraction `num / den` with natural-number parts. Nothing stops `den` from being 0. -/
structure Frac where
  num : Nat
  den : Nat
```

`Frac.sameValue` cross-multiplies: a/b and c/d name the same number when a ⋅ d = c ⋅ b, which is the equation a/b = c/d multiplied by b ⋅ d, valid when b and d are not 0. For `half` and `alsoHalf` it compares 1 ⋅ 4 with 2 ⋅ 2, and says {{fact 02-data-you-define/demos/FracJunk#halves eval}}. As values of `Frac` they differ, since two structure values are equal only when every field is. On paper, passing to equivalence classes may go unstated; in Lean it is a construction you make.

The type also holds a value that names no number: `⟨0, 0⟩`. Cross-multiplication accepts it next to every fraction: against `⟨5, 7⟩` it compares 0 ⋅ 7 with 5 ⋅ 0 and says {{fact 02-data-you-define/demos/FracJunk#zeroZero eval}}, and against `half` it says {{fact 02-data-you-define/examples/ProofWritersTour#zeroHalf eval}}. So the relation stops being transitive: 1/2 is related to 0/0, and 0/0 to 5/7, while 1 ⋅ 7 and 5 ⋅ 2 differ. The rule needed b and d not 0, and one junk value breaks exactly that.
:::

:::two-handed code name="the session example"
`Session` has {{fact 02-data-you-define/demos/CountSessions#count eval}} values and the service meant {{fact 02-data-you-define/demos/CountSessions#situations eval}}: signed out ⟨false, false, false⟩, active ⟨true, false, false⟩, expired ⟨true, true, false⟩ and revoked ⟨true, false, true⟩. The other four are zombie sessions: ⟨false, true, false⟩, ⟨false, false, true⟩, ⟨false, true, true⟩ and ⟨true, true, true⟩. The flagship is `zombie`, revoked though nobody is signed in. Every function on `Session` must decide what to do with each, or give whatever its formula happens to give: `zombie.mayAct` evaluates to {{fact 02-data-you-define/examples/ProofWritersTour#zombieMayAct eval}}, which is safe here, by luck of the formula and not by design.
:::

Both examples have the same defect: independent fields hold every combination, including meaningless ones. The last section chooses types without them.

### Inductive types are freely generated

An inductive type is given by its constructors, and nothing else is a value. `Phase` has four constructors without arguments, so it has exactly four values. Lean prints a constructor with its namespace, here the demo file's `PhaseEnum`:

```lean
/-- info: PhaseEnum.Phase.active -/
#guard_msgs in
#eval Phase.active
```

A constructor may take arguments, even of the type being defined; then values are trees.

**`Option`.** `Option Nat` is the type of "a number, or no number". It has two constructors: `none`, and `some n`, holding one `Nat`. A lookup that finds nothing returns `none`. `Option` on its own is not a type: it takes a type and returns one, so `Option Nat`, `Option Phase` and `Option String` are three types. `List` works the same way.

**`List`.** `List Nat` has two constructors: the empty list `List.nil`, written `[]`, and `List.cons x rest`, written `x :: rest`, which holds an element and a whole list. The list literal is notation for that tree:

```lean
example : [1, 2, 3] = List.cons 1 (List.cons 2 (List.cons 3 List.nil)) := rfl
```

`++` (read "append") joins two lists:

```lean
/-- info: [1, 2, 3] -/
#guard_msgs in
#eval [1, 2] ++ [3]
```

**`Nat`.** `Nat` itself is inductive, with the two constructors `Nat.zero` and `Nat.succ`, and a numeral is notation for a chain of them:

```lean
example : (3 : Nat) = Nat.succ (Nat.succ (Nat.succ Nat.zero)) := rfl
```

Compiled programs store a `Nat` in a fast binary form; the definition is still zero and successors. Define the type yourself, as Peano did, and Lean prints a value as the tree it is:

```lean
/-- info: MyNatPeano.MyNat.succ (MyNatPeano.MyNat.succ (MyNatPeano.MyNat.zero)) -/
#guard_msgs in
#eval two
```

:::familiar math
"Freely generated" has two halves. **No junk:** every value is a finite tree of constructors, so a property that holds for each constructor, assuming it of the arguments, holds for every value; that is structural induction. **No confusion:** different trees are different values, so `succ m = succ n` forces `m = n`, and `zero` is never a successor. Peano's axioms for ℕ are exactly these two halves for the type with constructors zero and succ. Reveal a shows only that the two trees do not compute to one value; a failing `rfl` alone never shows that two things differ. "No confusion" is a separate rule that Lean derives from the declaration, and the proof step `injection` (lesson 24-03) uses it.
:::

**Constructors are a disjoint union.** A value is built by exactly one constructor, and constructors with different names never build the same value. So the values of an inductive type are the disjoint union, over its constructors, of the ways to fill each one. `Option Phase` has 1 + 4 values: `none`, and `some` of each phase. A recursive constructor gives an equation instead of a number, List A ≅ 1 + A × List A, whose solution is infinite. Products for structures, sums for constructors.

:::figure I21 caption="What you're looking at: values of four inductive types drawn as trees of their constructors; each branch is an argument, every tree ends, and False has no tree at all." misread="only data types are inductive"

In figure I21, `[1, 2]` is a `cons` node holding 1 and a smaller list, ending in `nil`, and 2 is a chain of `succ` ending in `zero`. The last two panels are statements. A proof of p ∨ q (read "p or q") is built by one of two constructors, `Or.inl` from a proof of p and `Or.inr` from a proof of q: these are the ∨-introduction rules. `False` has no constructor, so it has no introduction rule and no proof can be built. Chapter 05 returns to them.

### Definitions by cases, and by recursion on the pieces

A `match` takes a value apart by its constructor. Its rows are tried from top to bottom, and the first row whose pattern fits wins; a row `_` fits anything, so it means "otherwise". Commit b asked what happens when a case is missing. Lean refuses the definition at the place it is written:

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

If you picked "fails when it is run" or "returns the empty string", you expected languages that accept partial functions. A Lean `label : Phase → String` must give a value at every input.

:::fold Write something before opening: in a pattern, is `zero` written without `MyNat.` the constructor `MyNat.zero`?
Not unless Lean can find the name. In a pattern, a bare name that is not a constructor Lean can find is a new variable, and a variable fits everything. Lean finds `zero` as `MyNat.zero` only inside a definition whose name starts with `MyNat.`, such as `def MyNat.add`: there it also looks names up in `MyNat`. Anywhere else a bare `zero` is a new variable. Here `zero` is written without `MyNat.` in a function named `isZero`, in the course file `demos/BareNamePattern.lean`:

```lean
/--
warning: Variable name `zero` is not explicitly referenced.

Hint: The binding can be removed (if unused) or named `_` (if used implicitly). Alternatively, prefix the name with `_` to silence this warning:
  [apply] _zero

Note: This linter can be disabled with `set_option linter.unusedVariables false`
---
warning: Local variable 'zero' resembles constructor 'BareNamePattern.MyNat.zero' - write '.zero' (with a dot) or 'BareNamePattern.MyNat.zero' to use the constructor.

Note: This linter can be disabled with `set_option linter.constructorNameAsVariable false`
-/
#guard_msgs in
def isZero (n : MyNat) : Bool :=
  match n with
  | MyNat.succ _ => false
  | zero => true
```

Two warnings, no error: the definition is accepted, and its last row fits every value that reaches it. Here that happens to be right; with the rows in the other order the `zero` row would catch every number. Both spellings the warning offers name the constructor: `MyNat.zero`, which this course writes, and `.zero`, which means "the constructor `zero` of the type expected here". The same file puts a bare `zero` first in a definition named `MyNat.isZeroInside`, and Lean prints nothing: there `zero` is the constructor, so the `succ` row after it is still reachable. The course writes `MyNat.zero` everywhere, so that a pattern means the same thing whatever the function is called.
:::

One exception: Lean makes `some` and `none` available everywhere as short names for `Option.some` and `Option.none`, so the course writes them bare. A row can return either (`demos/BareNamePattern.lean`):

```lean
/-- The first element of a list, if it has one. -/
def first (xs : List Nat) : Option Nat :=
  match xs with
  | [] => none
  | x :: _ => some x

/-- info: some 10 -/
#guard_msgs in
#eval first [10, 20, 30]

/-- info: none -/
#guard_msgs in
#eval first []
```

A row may also bind the arguments of its constructor and call the function being defined on them. That is **structural recursion**: each recursive call receives a piece of the input, an argument of its outermost constructor.

:::familiar math
This is the recursion theorem. On a freely generated type, a value for each constructor, given the values already computed on its arguments, determines exactly one function: define f(0) and f(n + 1) from f(n), and f exists and is unique. Every chain of calls reaches a constructor without recursive arguments, because a tree is finite.
:::

Peano's addition, by recursion on the second argument, reads like his equations m + 0 = m and m + succ k = succ (m + k):

```lean
def MyNat.add (m n : MyNat) : MyNat :=
  match n with
  | MyNat.zero => m
  | MyNat.succ k => MyNat.succ (MyNat.add m k)
```

Each row is a rewriting rule, and Lean computes with them.

:::fold Write something before opening: for a variable `n`, does `rfl` accept `MyNat.add n MyNat.zero = n`? And `MyNat.add MyNat.zero n = n`?
The first, not the second: with a variable `n`, one equation is a row of `add` and the other is not (`demos/MyNatPeano.lean`):

```lean
example (n : MyNat) : MyNat.add n MyNat.zero = n := rfl

/--
error: Type mismatch
  rfl
has type
  ?m.3 = ?m.3
but is expected to have type
  MyNat.zero.add n = n
-/
#guard_msgs in
example (n : MyNat) : MyNat.add MyNat.zero n = n := rfl
```

`add n zero` matches the first row, whatever `n` is. `add zero n` cannot be computed while `n` is unknown, because `add` looks at its second argument first. Chapter 07 explains why one side computes and the other does not, and chapter 08 proves 0 + n = n for every n by induction.
:::

:::figure I44 caption="What you're looking at: the calls of a function on a list, each on a smaller piece, and of a function on a tree, one call per subtree; the dashed calls make no further call." misread="recursion needs a loop counter"

Figure I44 draws the shape of `length` from the LAB, and of a function on a tree. Nothing counts down. The calls stop because the pieces run out.

:::fold Write something before opening: what if the recursive call gets the same list back, `badLength (x :: rest)` instead of a piece of it?
Lean refuses the definition. It runs nothing; it reads the definition and looks for an argument that shrinks. Its message, from the course file `demos/NotSmaller.lean`, is below. "Failed to infer structural recursion" says that no argument is passed a piece of itself, and "failed to eliminate recursive application" names the call that is not on a piece. Lean then tries a second method: it looks for a **measure**, a number computed from the arguments that gets smaller at every call, and the last lines show what it was left to prove, `False`. No such proof exists, since a list is not smaller than itself. The "possible solutions" in the message are tools of lesson 09-03, for a decrease that is real but not structural.

{{output 02-data-you-define/demos/NotSmaller}}
:::

The tournament tree is a second recursion, on a type with two recursive arguments. Read `BinTree` as a knockout tree: each `leaf` is a player and each `node` a match whose winner moves up. `leaves` and `nodes` count each, with one recursive call per subtree:

```lean src=chapters/02-data-you-define/examples/ProofWritersTour.lean
/-- A binary tree: a leaf, or a node with a left and a right subtree. Read it as a knockout
tournament: each leaf is a player, each node a match. -/
inductive BinTree where
  | leaf
  | node (l r : BinTree)

/-- The number of leaves (players). -/
def BinTree.leaves (t : BinTree) : Nat :=
  match t with
  | BinTree.leaf => 1
  | BinTree.node l r => l.leaves + r.leaves

/-- The number of nodes (matches). -/
def BinTree.nodes (t : BinTree) : Nat :=
  match t with
  | BinTree.leaf => 0
  | BinTree.node l r => l.nodes + r.nodes + 1
```

The tour file builds three trees from them:

```lean src=chapters/02-data-you-define/examples/ProofWritersTour.lean
/-- Two players, one match. -/
def final : BinTree := BinTree.node BinTree.leaf BinTree.leaf

/-- Three players: one waits for the final. -/
def threePlayers : BinTree := BinTree.node final BinTree.leaf

/-- Five players, unbalanced. -/
def five : BinTree := BinTree.node (BinTree.node final BinTree.leaf) final
```

:::fold Write something before opening: what do `#eval five.leaves` and `#eval five.nodes` print?
`five.leaves` prints {{fact 02-data-you-define/examples/ProofWritersTour#fiveLeaves eval}} and `five.nodes` prints {{fact 02-data-you-define/examples/ProofWritersTour#fiveNodes eval}}. Count from the inside: `final` is one match between two players, the left subtree adds a third player and a second match, and the outer `node` joins that subtree with a second `final`.
:::

It also checks a pattern on all three:

```lean src=chapters/02-data-you-define/examples/ProofWritersTour.lean
#guard final.leaves == final.nodes + 1
#guard threePlayers.leaves == threePlayers.nodes + 1
#guard five.leaves == five.nodes + 1
```

These lines are tests: they settle three trees and no others. The pattern is the fact "a full binary tree has one more leaf than internal nodes"; for every tree it is a theorem, which chapter 08 proves by induction on trees.

:::preview chaining functions: ∘ and |>
Two notations chain functions. `f ∘ g` (read "composed with", typed `\comp`) applies g first, as on paper. With `double n = n + n` and `addOne n = n + 1` (from `demos/ChainFunctions.lean`), `(double ∘ addOne) 3` evaluates to {{fact 02-data-you-define/demos/ChainFunctions#composed eval}}. `|>` (read "pipe into") writes a chain in running order: `3 |> double |> addOne` doubles first and evaluates to {{fact 02-data-you-define/demos/ChainFunctions#piped eval}}.
:::

### Choosing a type without junk

Store an integer as a sign flag and a size, and zero has two values, plus zero and minus zero. Lean's `Int` avoids that with two constructors: `Int.ofNat n` is n, and `Int.negSucc n` is −(n + 1). Because of the + 1, zero is only `Int.ofNat 0`, and every integer has exactly one value:

```lean
/-- info: -5 -/
#guard_msgs in
#eval Int.negSucc 4
```

The session gets the same treatment. Give it one constructor per situation, and let each constructor hold only the data of its situation, from `examples/SessionStates.lean`:

```lean src=chapters/02-data-you-define/examples/SessionStates.lean
inductive SessionState where
  | signedOut
  | active (user : String) (token : Nat) (expiresAt : Nat)
  | revoked (user : String) (reason : RevokeReason)
```

`RevokeReason` lists the reasons a session can be revoked. A signed-out value holds nothing; a revoked value holds a user and a reason, and no token at all. There is no "expired" constructor: expiry depends on the clock, so a function computes it from `expiresAt`. Zombie sessions are not rejected by a check; they cannot be written. {{lesson 02-04}} builds this type step by step; it is off your path, so open it if you want the software design argument in full.

:::fold Write something before opening: the team adds a fifth constructor, `locked`, to `Phase`. Which functions does Lean stop at: one that lists every phase, one that ends with a wildcard row `_`, or both?
Only the first. Exhaustiveness checking protects you only while you let it. A function that lists every phase stops the build at the new case:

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

A function that ends with a **wildcard** row `_` compiles with no message at all (the empty comment above it pins "no message"), and grants the new phase what nobody decided:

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

When a type may grow, list every constructor in the functions that grant something, and let Lean name every place to update.
:::

:::not-proved
Nothing new beyond {{lesson 01-00}}.
:::

:::deeper
**Initial algebras.** Read the constructors of `MyNat` as a signature: one constant and one unary operation. A set with a chosen constant and operation is an algebra for that signature, and `MyNat` is the initial one: for any algebra (A, a, s) there is exactly one map f with f(zero) = a and f(succ n) = s(f(n)). That unique map is definition by structural recursion, and its uniqueness is proof by structural induction. Read through the closed constructor terms: "no junk" says every value is denoted by such a term, and "no confusion" says different terms denote different values. The phrase "no junk, no confusion" comes from the algebraic specification of abstract data types, which studies data types as initial algebras of their constructors.

The same reading covers lists (a constant and an operation taking an element and a list) and binary trees (a constant and a binary operation). It also explains why `Frac` misbehaves. `Frac` has one constructor with two `Nat` arguments and no recursive argument, so the initial-algebra reading gives the plain product ℕ × ℕ: every pair is a value, and different pairs are different values. Nothing in it imposes the equation a/b = (k ⋅ a)/(k ⋅ b). Imposing equations is a quotient, which chapter 41 builds.
:::

## IN YOUR EDITOR

Open `chapters/02-data-you-define/examples/ProofWritersTour.lean` and put the cursor at the end of the line `#eval two` (line {{fact 02-data-you-define/examples/ProofWritersTour#twoTree line}}). The Infoview shows the tree {{fact 02-data-you-define/examples/ProofWritersTour#twoTree eval}}. Change `two` to `(MyNat.add two three)` and read the larger tree; then undo the change.

From the repository root, check this lesson's exercises:

```sh
./prove check 02-00
```

Both exercises start in starter state: each `sorry` holds the place of a body you write. To check the lesson's example file on its own, run `./prove check chapters/02-data-you-define/examples/ProofWritersTour.lean`. You should see:

:::expected 02-data-you-define/examples/ProofWritersTour

## PRACTICE

**Warm-up** (`02-00-ex1`, about 5 minutes): the Gaussian integers a + b i as a structure with two `Int` fields. Write their product as one value `⟨real part, imaginary part⟩`, using i ⋅ i = −1.

**Core** (`02-00-ex2`, about 8 minutes): Peano arithmetic on `MyNat`, with `add` supplied. Write the predecessor, which returns an `Option MyNat` because zero has none, and multiplication by recursion on the second argument, from the equations m ⋅ 0 = 0 and m ⋅ succ k = m ⋅ k + m.

Both items ask for function bodies, not proofs. Hidden checks evaluate your functions on a few inputs. Write every constructor with its type's name, `MyNat.succ k`, as this lesson does.

:::exercises

## EXPLAIN IT

Open `chapters/02-data-you-define/NOTES.md` (run `./prove notes 02` first if it does not exist yet) and answer the three prompts under 02-00, about `MyNat.add`, in the order of the prompts:

1. What this code computes, in my own words.
2. On which inputs it might surprise me. (Compare `MyNat.add n MyNat.zero` with `MyNat.add MyNat.zero n` for a variable `n`: REASON shows that `rfl` accepts one and refuses the other.)
3. What a test of it can and cannot tell me.

Then open "02-00 check your explanation" in `chapters/02-data-you-define/HINTS.md`.

## CARDS

```card
id: 02-00-a
q: Why does `add m (succ n) = succ (add m n)` define a function and not loop?
a: The recursive call is on n, a piece of succ n, so every chain of calls reaches zero.
```

```card
id: 02-00-b
q: A structure has a field with a values and a field with b values. How many values does it have?
a: a ⋅ b: one choice for each field.
```
