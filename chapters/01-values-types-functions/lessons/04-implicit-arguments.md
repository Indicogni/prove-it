---
id: 01-04
title: Implicit arguments
minutes: 36
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: ["{α}", "@f", (α := Nat), set_option, autoImplicit, Type]
requires: []
lens: both
lab: none
figures: [I45, I153]
recall: [01-03-a, 01-03-b, 01-02-a]
skills: [reading-goals, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: two from {{lesson 01-03}}, about what a space between arguments does and what `average 4` is, and one about types from {{lesson 01-02}}. The `average 4` card matters most today. A function can be given some of its arguments and wait for the rest; this lesson adds arguments that you do not write at all.

## COMMIT

The `twice` of {{lesson 01-03}} works on natural numbers only. Hand it `exclaim`, a function that adds `!` to a piece of text, and Lean refuses: the slot wants `Nat → Nat`, and `exclaim` is `String → String`. Yet nothing in the body `f (f x)` needs numbers. This lesson writes functions that work for values of any type, by making the type itself an argument, named with a Greek letter: `α`, read "alpha" and typed `\a`. `Type` is the type that `Nat`, `String` and `Bool` have, so `(α : Type)` says "`α` is some type". Curly braces, `{α : Type}`, mark an argument that Lean fills in itself.

```commit
id: a
kind: choice
prompt: `def always {α : Type} (n : Nat) : α → Nat := fun _ => n` is the constant function: `always n` takes one more argument of type `α`, ignores it (`_`), and returns `n`. Then `def five := always 5`. What happens?
choice: x | Lean accepts it and sets `α` to `Nat`, the default type for a number. | misc=M10
choice: z | Lean accepts it, and `five` is the number 5. | misc=implicit-ignored
choice: y | An error: nothing in `always 5` says what `α` is. | correct
choice: w | An error: `always` needs both of its arguments at once. | misc=partial-app-error
feedback: x | A bare numeral does become a `Nat` ({{lesson 01-02}}), but that rule is about the numeral, and here the numeral is `n`, whose type is already `Nat`. `α` is the type of the ignored argument. Lean has no default for it, and nothing in `always 5` mentions it.
feedback: y | Right. Lean fills `α` by looking at the other arguments and at the type you declared. Here there are neither, so it has nothing to fill `α` from, and it stops.
feedback: z | `always 5` has not been given the argument it ignores, so it is a function still waiting for one ({{lesson 01-03}}), not a number. And to say what that function's type is, Lean needs `α`.
feedback: w | Lean accepts a function applied to only some of its arguments: {{lesson 01-03}} showed that `average 4` is a function. The trouble here is a different argument, the one in braces.
```

The second prediction is about a slip of the keyboard.

```commit
id: b
kind: choice
prompt: With Lean's default settings, you write `def firstOf {α : Type} (x : α) (_ : a) : α := x`, typing `a` where you meant `α`. What does Lean do with this definition?
choice: x | It stops with an error: `a` is a name Lean does not know. | misc=M11
choice: y | It accepts it: `a` quietly becomes a second type argument. | correct
choice: z | It accepts it, but a call that mixes a number and a text is refused. | misc=typo-type-check
feedback: x | That is what this course's files do, because they switch a default off. Lean starts with an option on, `autoImplicit`, that turns an unknown name in a signature into one more implicit argument instead of an error.
feedback: y | Right, and without a word of warning. The slip changed what `firstOf` accepts. REASON shows the demo and the course's setting.
feedback: z | That refusal needs both arguments to have the type `α`. After the slip, the second argument has the type `a`, a separate type argument. Lean sets `α` from the first value and `a` from the second, and nothing is left to clash.
```

## LAB

The worked file `examples/Generic.lean` defines one `twice` for every type, beside `always`, `firstOf` and two helpers: `exclaim` adds `!` to the end of a text (`++` is read "append"), and `square n` is `n * n`. Open it in your editor, or in the browser: {{live 01-values-types-functions/examples/Generic}}

```lean
namespace Generic

/-- Apply `f` two times, for values of any type `α`. -/
def twice {α : Type} (f : α → α) (x : α) : α := f (f x)

/-- The constant function: `always n` takes one more argument, of any type `α`, ignores it, and
returns `n`. -/
def always {α : Type} (n : Nat) : α → Nat := fun _ => n

/-- The first of two values of the same type `α`. The second, `_`, is an argument the function
never uses. -/
def firstOf {α : Type} (x _ : α) : α := x

/-- Add an exclamation mark to the end of a piece of text. -/
def exclaim (s : String) : String := s ++ "!"

/-- `square n` is `n * n`. -/
def square (n : Nat) : Nat := n * n

-- Which type is `α` here?
#eval twice (· + 3) 10 -- @at nums

-- And here?
#eval twice exclaim "hi" -- @at text

-- `twice square` squares the square.
#eval twice square 3 -- @at fourth

-- The text is ignored. Which type is `α`?
#eval always 7 "ignored" -- @at always

-- Both arguments must have the same type.
#eval firstOf "one" "two" -- @at first

/-- Ignores a `Bool` and returns 7. No argument fixes `α` here; what does? -/
def sevenForBool : Bool → Nat := always 7

#eval sevenForBool false -- @at declared

end Generic
```

Do these four things, in order, and write each answer down before you look.

1. For each `#eval` line, say which type `α` is at that call, and what told Lean so. Then read the value Lean prints.
2. Below the last line, add `#check twice exclaim`. Lean prints the type of that partial call. Where did `α` go?
3. Add `#check (twice)`. Now nothing fixes `α`. What does Lean print in its place?
4. Add `def five := always 5` and read the message. Then change the line to `def five := always (α := String) 5`.

:::fold Write something before opening: what do the first two `#eval` lines print, and which type is `α` in each?
{{fact 01-values-types-functions/examples/Generic#nums eval}} and {{fact 01-values-types-functions/examples/Generic#text eval}}: one `twice`, two types. In the first, `α` is `Nat`; in the second, `String`. REASON shows how Lean found each.
:::

:::reveal a
An error. `def five := always 5` fails, with two messages (`demos/ImplicitNothingToGoOn.lean`):

```lean
/--
error: don't know how to synthesize implicit argument `α`
  @always ?m.3 5
context:
⊢ Type
---
error: Failed to infer type of definition `five`
-/
#guard_msgs in
def five := always 5
```

Read the first message line by line.

- "don't know how to synthesize implicit argument `α`": to *synthesize* is to build. Lean needed a value for `α` and found nothing to build it from.
- `@always ?m.3 5`: the call, written with every argument shown. `@`, read "at", makes the hidden arguments visible, and `?m.3` is the hole where `α` should go. As in {{lesson 01-03}}, a name that starts with `?m` stands for something Lean has not worked out.
- `context:` and the line under it: `⊢` is read "the goal is" ({{lesson 00-03}}), and what follows it is what Lean was looking for, a value of type `Type`, that is, some type.

The second message follows from the first. `def five := …` declares no type, so Lean must infer the type of `five`, and that type would contain `α`. The fix is to say what `α` is. Here it is the named argument `(α := String)`, read "alpha is String"; then `always (α := String) 5` ignores a text and returns 5.
:::

:::misconception M10 src=chapters/01-values-types-functions/demos/ImplicitNothingToGoOn.lean
Braces do not make an argument optional, and Lean keeps no default type for it. At every call `α` is filled by matching types, or the definition is refused.
:::

:::reveal b
Plain Lean accepts it, and nothing warns you. Its option `autoImplicit` makes the unknown name `a` one more implicit argument, placed first, so the slip gives `firstOf` two type arguments where you meant one, each filled on its own. A call such as `firstOf 1 "one"`, which you meant to refuse, is accepted. REASON shows the demo that pins this, and what Lean says with the course's setting.
:::

## REASON

### One twice for every type

If you picked "Lean accepts it and sets `α` to `Nat`", you read the braces as a default, a value Lean falls back on when you say nothing. Lean has no such fallback. To see what the braces do instead, start from the problem they solve.

The `twice` of {{lesson 01-03}} has type `(Nat → Nat) → Nat → Nat`. Hand it a function on text, and Lean refuses (`demos/TypeAsArgument.lean`):

```lean
/--
error: Application type mismatch: The argument
  exclaim
has type
  String → String
but is expected to have type
  Nat → Nat
in the application
  twiceNat exclaim
-/
#guard_msgs in
#eval twiceNat exclaim "hi"
```

Read it as in {{lesson 01-03}}: the argument `exclaim` has type `String → String`, and the slot wants `Nat → Nat`. Yet nothing in the body `f (f x)` needs numbers. It works for any `f` that returns the same type it takes. So make that type an argument of its own:

```lean
/-- `twice` with the type as an ordinary argument, in round brackets. -/
def twiceExplicit (α : Type) (f : α → α) (x : α) : α := f (f x)

/-- info: 16 -/
#guard_msgs in
#eval twiceExplicit Nat (· + 3) 10

/-- info: "hi!!" -/
#guard_msgs in
#eval twiceExplicit String exclaim "hi"
```

`(α : Type)` is a parameter like `(n : Nat)`: a name and its type. Its type, `Type`, is the type of types:

```lean
/-- info: Nat : Type -/
#guard_msgs in
#check Nat
```

`Nat` is a value of type `Type` in the way that 5 is a value of type `Nat`.

This version works, but each call repeats what its other arguments already say. In `twiceExplicit String exclaim "hi"`, the word `String` adds nothing: `exclaim` works on text, so `α` can only be `String`.

### Curly braces: Lean fills the argument

Put the type in curly braces, and Lean fills it in at each call:

```lean
/-- Apply `f` two times, for values of any type `α`. -/
def twice {α : Type} (f : α → α) (x : α) : α := f (f x)
```

An argument in braces is an **implicit argument**. It is part of the function like any other, but you do not write it at the call. Before Lean checks a line, it **elaborates** it: it works out everything you left unwritten, such as the type of each numeral and each implicit argument. It works out an implicit argument by **unification**: it solves for the unknown type by matching the types it sees. In `twice exclaim "hi"`, the slot for `f` has type `α → α` and `exclaim` has type `String → String`. The two match only if `α` is `String`. The slot for `x` agrees, since `"hi"` is a `String`. One unknown, one answer, and every `α` in the signature becomes `String`:

:::figure I45 caption="What you're looking at: the signature of twice as four slots holding one unknown α. Matching the arguments' types against the slots settles α once and fills every slot; with nothing to match, the slot stays empty." misread="implicit arguments have defaults"

You can ask Lean for the result of the matching:

```lean
/-- info: twice exclaim : String → String -/
#guard_msgs in
#check twice exclaim
```

When nothing fixes `α`, Lean shows the unknown itself (`demos/ImplicitTwice.lean`):

```lean
/-- info: twice : (?m.1 → ?m.1) → ?m.1 → ?m.1 -/
#guard_msgs in
#check (twice)
```

`#check` only reports a type, so an unsolved `?m.1` is not an error there. A definition is different: it must be complete, which is why `def five := always 5` failed.

:::fold Write something before opening: in twice (· + 3) 10, which argument fixes α, and how?
Neither argument names a type. `10` is a numeral, and a numeral can stand for a number of several types; so can the `3` inside `(· + 3)`. With nothing else to settle them, numerals become `Nat` ({{lesson 01-02}}), and then `α` must be `Nat`. That default belongs to the numerals, not to `α`. In `always 5` the numeral is the argument `n`, whose type is already `Nat`, so it says nothing about `α`.
:::

:::two-handed math name="composing maps"
On paper, if f : A → B and g : B → C, the composite g ∘ f : A → C sends x to g(f(x)). Nobody writes A, B and C next to the ∘; you read them off f and g. `twice f` is the case f ∘ f, with A = B = C. With `square`, the map x ↦ x², `twice square` is x ↦ (x²)² = x⁴:

```lean
#eval twice square 3 -- @at fourth
```

Lean prints {{fact 01-values-types-functions/examples/Generic#fourth eval}}, which is 3⁴. It read the set, the type `Nat`, off `square`, as you read A off f. The math Core exercise writes ∘ itself, for three types at once.
:::

:::two-handed code name="the generic twice"
One definition serves numbers and text:

```lean
-- Which type is `α` here?
#eval twice (· + 3) 10 -- @at nums

-- And here?
#eval twice exclaim "hi" -- @at text
```

The values are {{fact 01-values-types-functions/examples/Generic#nums eval}} and {{fact 01-values-types-functions/examples/Generic#text eval}}. At the call with numbers, `α` is `Nat`; at the call with text, it is `String`. The definition is written and checked once, and each call gets its own `α`. Other languages call this a generic function.
:::

### Implicit does not mean optional

`always` is the constant function: it returns `n` and ignores its other argument, so `α` appears only in the type of the argument it ignores. In `always 5` that argument is missing, and so is every clue to `α`. The reveal of commit a read Lean's two messages. There are three ways to supply the missing information.

**Declare the type.** Lean matches the type you declare, too. In `examples/Generic.lean`, `def sevenForBool : Bool → Nat := always 7` passes: the declared `Bool → Nat` must match `α → Nat`, so `α` is `Bool`, and `sevenForBool false` is {{fact 01-values-types-functions/examples/Generic#declared eval}}.

**Name the argument.** `(α := String)` fills the implicit argument `α` by its name:

```lean
def fiveForText := always (α := String) 5
```

**Make every argument explicit with `@`.** `@twice`, read "at twice", is `twice` with its braces turned into ordinary arguments, in order. `#check @twice` shows the full type, braces included, and after `@` the type comes first (`demos/ImplicitTwice.lean`):

```lean
/-- info: @twice : {α : Type} → (α → α) → α → α -/
#guard_msgs in
#check @twice
```

```lean
/-- info: 20 -/
#guard_msgs in
#eval @twice Nat (· * 2) 5
```

:::lean src=chapters/01-values-types-functions/demos/ImplicitNothingToGoOn.lean
An implicit argument is filled at each use, by unification with the types of the other arguments and the expected type. If nothing determines it, Lean stops with "don't know how to synthesize implicit argument"; it never chooses a type for you.
:::

### Every clue must agree

Unification can also find two answers that clash. `firstOf` takes two values of the same type `α` and returns the first (`demos/ImplicitMustAgree.lean`):

```lean
/--
error: failed to synthesize instance of type class
  OfNat String 1
numerals are polymorphic in Lean, but the numeral `1` cannot be used in a context where the expected type is
  String
due to the absence of the instance above

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs in
#eval firstOf 1 "one"
```

The text `"one"` can only be a `String`, so `α` is `String`, and then the numeral `1` must be read as a `String`. *Polymorphic* means "of many types": a numeral can be read as a number of any type that says how. `OfNat String 1` is the name of the missing rule, "how to read the numeral 1 as a `String`", and no such rule exists. So Lean reports that it failed to find one. The line that starts with "Hint" points at a tracing option you do not need yet. The real cause is the mix of a number and a text in a function whose two arguments share one type.

### Three kinds of brackets

An argument in a signature sits in brackets, and you have now seen two of the three kinds you will use for now. Each kind says who fills the argument:

:::figure I153 caption="What you're looking at: the three bracket shapes of a signature, ( ), { } and [ ], and who fills each kind of argument at a call: you, Lean by unification, or Lean by instance search." misread="implicit means optional"

Round brackets, `( )`, mark an explicit argument: you fill it at the call. Curly braces, `{ }`, mark an implicit argument: Lean fills it by unification, and you may still fill it by hand with `(α := …)` or `@`. Square brackets, `[ ]`, mark an argument that Lean fills by searching a table of known answers, called instances; {{lesson 02-05}} teaches them. The brackets say who fills an argument. Braces are not defaults: an implicit argument gets its value from the call it sits in, every time, or the call is refused.

A default is something else, and it lives in round brackets. `(tip : Nat := 10)` is an explicit argument that a call may leave out (`demos/DefaultArgument.lean`):

```lean
/-- A bill with a tip added; the tip is 10 unless the call gives another. -/
def withTip (bill : Nat) (tip : Nat := 10) : Nat := bill + tip
```

`withTip 50` is {{fact 01-values-types-functions/demos/DefaultArgument#tipDefault eval}}, and `withTip 50 5` is {{fact 01-values-types-functions/demos/DefaultArgument#tipGiven eval}}. One more kind exists: double curly brackets, `⦃ ⦄`, read "strict implicit". Mathlib, the mathematics library, uses them in some statements; you will not need to write them in this course's early chapters.

### A typo that becomes an argument

From {{lesson 01-05}} on, you write statements about your functions, and soon statements are the center of the course. If a misspelled variable in a statement quietly became a new variable, you would prove a different statement from the one you meant, and Lean would not say a word.

That is what plain Lean's `autoImplicit` option does to signatures. If you picked "it stops with an error" in commit b, you expected Lean to catch the slip: with the course's setting it does; with plain Lean's setting it does not. An **option** is a setting that changes how Lean reads your file, and `set_option` changes one: until the end of the enclosing section or namespace (or the file), or, with `in`, for the next command only. With `autoImplicit` on, any unknown name in a signature becomes an extra implicit argument:

:::preview the slip with the option on
From `demos/AutoImplicitOn.lean`, the only course file that turns the option on:

```lean
set_option autoImplicit true in
/-- Meant: the first of two values of the same type. The slip: `a` where `α` was meant. -/
def firstOf {α : Type} (x : α) (_ : a) : α := x

/-- info: @firstOf : {a : Sort u_1} → {α : Type} → α → a → α -/
#guard_msgs in
#check @firstOf

/-- info: 1 -/
#guard_msgs in
#eval firstOf 1 "one"
```

The line is commit b's, letter for letter. `firstOf` gets one more implicit argument, `a`, placed first, and the call that mixes a number and a text passes. (`Sort u_1` is a type of types; `CONCEPTS.md` says more.)
:::

This course turns the option off in every file, in your editor and in `./prove` alike. The same slip then stops at once (`demos/AutoImplicitOff.lean`):

```lean
/--
error: Unknown identifier `a`

Note: It is not possible to treat `a` as an implicitly bound variable here because the `autoImplicit` option is set to `false`.
-/
#guard_msgs in
def firstOf {α : Type} (x : α) (_ : a) : α := x
```

The price is that every type argument is written out, `{α : Type}`, as in every file of this lesson.

:::misconception M11 src=chapters/01-values-types-functions/demos/AutoImplicitOff.lean
A misspelled name in a signature is caught only when `autoImplicit` is off. With it on, the name quietly becomes a new implicit argument, and the definition accepts calls you meant to refuse.
:::

:::from-code
`{α : Type}` plays the part of a generic type parameter, such as `<T>` in Java, TypeScript or Rust, which the compiler infers at each call. In Lean it is an ordinary argument of the function: you can pass it by name, `(α := String)`, or in order after `@`. When inference fails, Lean does not fall back to a catch-all type; an unfilled `α` is an error.
:::

:::from-math
Implicit arguments are the formal version of "where the domain is clear from context": the sets in g ∘ f stay unwritten, and Lean fills them by unification, or complains when the context does not determine them. A type is not a set, though: every value has exactly one type, and `x : α` is not a statement that could be false, as `x ∈ S` is. {{lesson 32-01}} shows what Lean uses for a set.
:::

:::not-proved
Every value in this lesson is an evaluation at the inputs written: `twice exclaim "hi"` says nothing about other texts. The types say more. Lean checked `twice` once, for every `α`, so every call it accepts gives `f` and `x` matching types. But a type says what goes in and what comes out, not what is computed: `demos/TypeAsArgument.lean` gives a function that returns `x` unchanged the same type as `twice`. What a function computes at every input is the subject of proofs, from {{lesson 01-05}} on.
:::

## IN YOUR EDITOR

Open `chapters/01-values-types-functions/examples/Generic.lean` and put the cursor at the end of line {{fact 01-values-types-functions/examples/Generic#text line}}, the `#eval twice exclaim "hi"` line. The Infoview shows {{fact 01-values-types-functions/examples/Generic#text eval}}. Below it, add `#check twice exclaim` and `#check (twice)`, and compare the two types; then add `def five := always 5`, read the message, and undo your changes.

Check this lesson's exercises from the repository root:

```sh
./prove check 01-04
```

Before you fill any GAP, each exercise reports its starter state, the file as shipped. For the warm-up it looks like this:

:::expected 01-values-types-functions/exercises/04-ex1-who-fills-alpha/FillAlpha

## PRACTICE

**Warm-up** (`01-04-ex1`, about five minutes): four one-line definitions from `always` and `twice`. In two of them you fill `α` yourself, once by name and once with `@`; in the other two you let Lean fill it. In the browser: {{live 01-values-types-functions/exercises/04-ex1-who-fills-alpha/FillAlpha}}

**Core**, in two variants of the same skill, writing the body of a function that works for every type. Do either; both count.

- Code (`01-04-ex2`): two helpers a library would keep, `pickIf` (choose one of two values with a `Bool`) and `flipArgs` (swap the arguments of a function). The hidden checks call each at two types. In the browser: {{live 01-values-types-functions/exercises/04-ex2-generic-helpers/GenericHelpers}}
- Math (`01-04-ex2m`): write composition, g ∘ f, once for all types, and the third iterate `thrice f`. The hidden checks compose `square` and `double` in both orders. In the browser: {{live 01-values-types-functions/exercises/04-ex2m-composing-maps/ComposeMaps}}

Write only inside the GAP regions.

:::exercises

## EXPLAIN IT

Open `chapters/01-values-types-functions/NOTES.md` (run `./prove notes 01` first if it does not exist yet) and answer the three prompts under 01-04, about the generic `twice`:

1. What this code computes, in my own words. Say who fills `α` at each of the two calls in the generic twice, and from what.
2. On which inputs it might surprise me. Think of a call where nothing fixes `α`, and of a call whose clues disagree.
3. What a test of it can and cannot tell me.

Compare your answers with "01-04 check your explanation" in `chapters/01-values-types-functions/HINTS.md`.

## CARDS

```card
id: 01-04-a
q: Who fills an argument written `{α}`, and what if nothing determines it?
a: Lean, by unification from the other arguments and the expected type; if nothing fixes α, elaboration fails: it does not know how to synthesize the implicit argument.
```

```card
id: 01-04-b
q: Why does the course turn `autoImplicit` off?
a: With it on, a misspelled name in a signature silently becomes a new implicit argument, so the definition or statement means something else.
```
