---
id: 43-03
title: "`macro` and `macro_rules`"
minutes: 40
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: [macro-defined]
constructs: [macro, macro_rules, syntax, "`(tactic| …)", "`(…)"]
requires: [10-03, 10-04]
lens: both
lab: proof-theater
lab_model: 43-macros/examples/ClampMacro
figures: [I124, I4302]
recall: [10-04-b, 43-02-a, 43-01-a]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: whose error you see when `first | omega | decide` fails ({{lesson 10-04}}), how a chain of `==>` groups under `infixl` and `infixr` ({{lesson 43-02}}), and the stages Lean takes each command through ({{lesson 43-01}}). The last card says when a macro does its work: while Lean reads the file. The first card comes back in a new place before this lesson ends.

## COMMIT

In {{lesson 43-01}} you read macros, and in {{lesson 43-02}} you wrote notations, which are macros of one fixed shape. This lesson writes macros of any shape, for terms and for tactics.

A term macro first, from `demos/HygieneTerm.lean`. The declaration says: wherever `plus_y` is followed by a term, read the quotation after `=>` instead, with that term put where `$x` stands. In `x:term:max`, `x` names the argument and `term:max` asks for a piece of level `max`, such as a name or a numeral ({{lesson 43-02}}). `let y := 1; y + y` is a term whose value is 2: `let` gives the value `1` the local name `y`, and the part after the semicolon may use that name.

```lean
macro "plus_y " x:term:max : term => `(let y := 1; $x + y)

def y : Nat := 100

def r : Nat := plus_y y
```

```commit
id: a
kind: number
prompt: `plus_y x` stands for `let y := 1; x + y`. The file defines `y` as 100 and `r` as `plus_y y`, then runs `#eval r`. What number does it print?
answer: {{fact 43-macros/demos/HygieneTerm#e1 eval}}
exact: true
band: exact | Right. The reveal shows the term Lean stored, which says which `y` is which.
band: close | Close, but there is no near miss with a reason behind it: each `y` in the expansion is either 100 or 1. Decide which is which. | misc=macro-pastes-text
band: =2 | If you said 2, the macro's `let y := 1` reached your `y` too, so both `y`s became 1. That is what pasting the text `let y := 1; y + y` would do. | misc=macro-names-leak
band: =200 | If you said 200, you read both `y`s in `y + y` as your definition: the macro's text read as if you had typed it, with its `let` ignored. The `let` binds the macro's own `y`, and that binding stays with the macro. | misc=macro-pastes-text
band: low | Too low. The expansion adds two values; decide which `y` each one is. | misc=macro-names-leak
band: high | Too high. The expansion adds two values, and neither is more than 100. | misc=macro-pastes-text
band: other | Each `y` in the expansion is either your definition or the macro's local name. Decide which is which, and add. | misc=macro-pastes-text
```

Now a tactic. `syntax` declares a new piece of syntax with no meaning yet; each `macro_rules` gives it one meaning, a rule from the shape to a quotation. `demos/RuleOrder.lean` declares `close_it` and gives it two rules, `rfl` first and `assumption` second. Then it proves a goal both rules can close:

```lean
syntax "close_it" : tactic

macro_rules
  | `(tactic| close_it) => `(tactic| rfl)

macro_rules
  | `(tactic| close_it) => `(tactic| assumption)
```

```lean
theorem either (n : Nat) (h : n = n) : n = n := by close_it
```

```commit
id: b
kind: choice
prompt: The tactic `close_it` has two rules, declared in this order: an `rfl` rule, then a newer `assumption` rule. The theorem `either` has the goal `n = n` and the hypothesis `h : n = n`, so `rfl` and `assumption` both work. Which proof does `close_it` build for `either`?
choice: w | `rfl`: the first rule declared is the one used. | misc=macro-rules-first-wins
choice: x | None: two rules for one tactic conflict, and Lean reports an error. | misc=rules-conflict
choice: y | Either one: Lean picks a rule, and the pick can differ between runs. | misc=rules-random
choice: z | `h`: the rule declared last is tried first, and it succeeds. | correct
feedback: w | The first rule declared is the last one tried. Lean keeps every rule for a shape and starts from the newest; the reveal shows the stored proof.
feedback: x | Rules for one shape add up. That is how `trivial` ({{lesson 03-02}}) is built: one `syntax` line and a list of `macro_rules`, each adding a closing move. The reveal shows which of the two moves `either` got.
feedback: y | The order is fixed, newest first, and the file proves the same thing on every run. `#print` in the reveal shows the proof Lean stored.
feedback: z | Right. The newest rule, `assumption`, is tried first and closes the goal with `h`. The older `rfl` rule is still there: it is what Lean falls back to when `assumption` fails.
```

## LAB

:::lab proof-theater model=43-macros/examples/ClampMacro caption="What you're looking at: four proofs about chapter 00's clamp. Each use of a macro is one step; one proof writes out what clamp_cases stands for; intro_h makes a hypothesis whose name carries a mark."
Chapter 00's `clamp` (below `lo` gives `lo`, above `hi` gives `hi`, otherwise `x`) and two macros: `clamp_cases`, which stands for `unfold clamp` then `grind`, and `intro_h`, which stands for `intro h`. Before you step through `clamp_le_hi`, predict how many steps the proof theater shows for its one line. In `clamp_le_hi_by_hand`, read the goal between `unfold` and `grind`. In `clamp_le_hi_of`, read the name of the hypothesis that `intro_h` makes.
:::

A macro is one step for the reader: `clamp_cases` takes `clamp_le_hi` from its statement to no goals at once, and the written-out proof shows the `if` that `grind` split in between. The proof theater records the steps you wrote, the macro, not what it expanded to. The hypothesis made by `intro_h` is shown as `h✝`: the dagger marks an inaccessible name ({{lesson 43-01}}), here one a macro wrote, and REASON explains why your `h` does not reach it. Check the file from the repository root:

```sh
./prove check chapters/43-macros/examples/ClampMacro.lean
```

:::expected 43-macros/examples/ClampMacro

:::reveal a
{{fact 43-macros/demos/HygieneTerm#e1 eval}}. `#print r` shows what Lean stored (`demos/HygieneTerm.lean`):

```lean
/--
info: def HygieneTerm.r : Nat :=
have y := 1;
HygieneTerm.y + y
-/
#guard_msgs in
#print r
```

The `y` you passed in is printed `HygieneTerm.y`: your definition, 100. The `y` the macro wrote is the local one, 1; Lean prints the macro's `let` as `have`, and either way it is a local name for a value. The two names met in one expression and stayed apart.
:::

:::reveal b
`h`. The stored proof of `either` (`demos/RuleOrder.lean`):

```lean
/--
info: theorem RuleOrder.either : ∀ (n : Nat), n = n → n = n :=
fun n h => h
-/
#guard_msgs in
#print either
```

`fun n h => h` is `assumption`'s work: the proof is the hypothesis `h` itself. `rfl` would have built a proof from `Eq.refl` instead, as `demos/MacroThenRules.lean` shows for `rfl` on another goal. The same file proves `by_rfl : n = n` with no hypothesis in the context: there `assumption` fails, and Lean falls back to `rfl`.
:::

## REASON

### From notation to macro

If you said 2 in the `plus_y` prediction, you read the macro as reaching into your code and changing what your `y` means. If you said 200, you read it as text pasted in place. Both pictures come from C's preprocessor, and neither describes Lean.

Start from what you have. A notation such as `infixr:25 " ==> " => implies` ({{lesson 43-02}}) teaches the parser a shape, here an operator between two terms, and says what the shape stands for. A **macro** does the same with a shape of your choice. It has four parts, read from left to right:

- the **atom**, the fixed text in quotes: `"plus_y "`, `"clamp_cases"`;
- the **arguments**, each a name and the kind of syntax it accepts: `x:term` (a term), `h:ident` (a name), `n:num` (a numeral), `t:tactic` (a tactic);
- the **category** after the colon: `term` if the shape can stand where a term stands, `tactic` if it can stand where a tactic stands;
- the **quotation** after `=>`: `` `(…) `` (read "quotation") for a term, `` `(tactic| …) `` for a tactic. A quotation is a piece of syntax held as a value. Inside it, `$x` (read "antiquotation x") is a hole that the argument `x` fills.

One small macro per category: `plus_y` is a term macro, and `clamp_cases` in the clamp tactic is a tactic macro with no arguments. In the Warm-up you write a tactic macro whose argument is a name, `intro_as h`.

Lean expands a macro where it is used, at each use, while it reads the file ({{lesson 43-01}}). The expansion builds a syntax tree, not text: `$x` receives the argument as one subtree, so it never needs parentheses, and the names the quotation writes are marked as the macro's own.

### Many rules for one shape

`syntax` and `macro_rules` split a macro in two: the shape, and its meanings. `macro` writes both at once, so a later `macro_rules` can add to a tactic declared with `macro` (`demos/MacroThenRules.lean`). For one shape Lean keeps every rule. What it does with them depends on the category.

First, what it means for a tactic to fail: it **throws an error**, as `rfl` does on a goal that is not an equation. A tactic that runs and leaves goals open has not failed: `skip`, which does nothing, never throws. For a **tactic**, on each use Lean:

1. takes the rule declared last;
2. builds that rule's expansion and runs it on the goal;
3. if running it throws an error, undoes everything it did, takes the next older rule and runs that one the same way; <!-- lint-allow: number reason=a list item's number, not a count -->
4. if it runs without an error, uses it and stops, even if it leaves goals open;
5. if every rule throws, reports the error of the oldest rule, the last one it tried. <!-- lint-allow: number reason=a list item's number, not a count -->

:::figure I4302 caption="What you're looking at: one tactic's rules as a stack, newest on top. Each use runs them from the top; the first to run without an error is used, goals left or not; if all throw, the oldest's error shows." misread="a new rule replaces the old one"

:::lean src=chapters/43-macros/demos/RuleOrder.lean
A new `macro_rules` for a tactic is tried before the older ones, and they stay as fallbacks. Lean moves to an older rule only when the newer one throws an error. When every rule throws, Lean reports the error of the oldest.
:::

Separate `macro_rules` commands stack and fall back. The alternatives inside **one** command are a single pattern match: the first that matches is used, with no fallback. `demos/OneMatchPerCommand.lean` puts `close_it`'s two rules in one command:

```lean
/-- error: redundant alternative #2 -/
#guard_msgs in
macro_rules
  | `(tactic| close_both) => `(tactic| rfl)
  | `(tactic| close_both) => `(tactic| assumption)
```

For a fallback, write a second command.

The fourth step has a sharp edge. `demos/TacticRuleKeepsGoals.lean` gives `close_or_skip` an older rule `rfl` and a newer rule `skip`, and uses it on `n = n`, which `rfl` would close:

```lean
/--
error: unsolved goals
n : Nat
⊢ n = n
-/
#guard_msgs in
theorem n_eq_n (n : Nat) : n = n := by close_or_skip
```

`skip` ran without an error, so Lean used it, and the goal stayed open. The third step has one too: an error inside a `by` nested in a term, as in `exact Nat.dvd_trans (by decide) …`. At the top level of a proof, Lean recovers from that error: it reports the error, and the rule counts as having run (`demos/ByInTermNoFallback.lean`, `by_in_term`). Inside `first`, `try` or `<;>`, recovery is off, so the same error makes the rule throw and the older rule runs (`in_first`, `in_try` and `after_seq` in the same file). Write the check as a tactic step, `apply …; decide`, as `tactic_step` does: then a failed check makes the rule throw wherever the tactic stands.

A **term** rule falls back less: Lean skips it only when its pattern does not match, and once a pattern matches, that expansion is used, whether or not it elaborates.

:::deeper A term rule that does not fall back
`demos/TermRuleNoFallback.lean` gives `num!` an older rule `(7 : Nat)` and a newer rule `"seven"`, and asks for a `Nat`:

```lean
/--
error: Type mismatch
  "seven"
has type
  String
but is expected to have type
  Nat
-/
#guard_msgs in
#check (num! : Nat)
```

The newer pattern matched, its expansion did not elaborate, and that is the error you see. The older rule would have fitted; it was never tried.
:::

`demos/RuleOrder.lean` ends with a goal neither rule closes:

```lean
/--
error: Tactic `rfl` failed: Expected the goal to be a binary relation

Hint: Reflexivity tactics can only be used on goals of the form `x ~ x` or `R x x`

p q : Prop
hp : p
⊢ q
-/
#guard_msgs in
theorem neither (p q : Prop) (hp : p) : q := by close_it
```

`assumption` threw first and said nothing; you see `rfl`'s complaint, the error of the last thing tried, as in {{lesson 10-04}}. For rules, that is the oldest. Choose the oldest rule deliberately: its message is the one you see whenever the tactic fails.

A missing rule shows up differently for terms and for tactics. A **term** with no rule that matches gives "elaboration function … has not been implemented". Here `shout! 3` is a shape with no rule at all (`demos/NoElaborator.lean`):

```lean
/--
error: elaboration function for `NoElaborator.termShout!_` has not been implemented
  shout! 3
-/
#guard_msgs in
#check shout! 3
```

`NoElaborator.termShout!_` is the name Lean made for the new syntax: the namespace, the category `term`, the atom, and `_` for the slot. {{lesson 43-04}} meets the same message from a term whose rules exist but none matches. A **tactic** gives "Unexpected syntax" when rules exist but none matches this use (`demos/UnexpectedSyntax.lean`, where `pick` has a rule for `pick 1` only):

```lean
/--
error: Unexpected syntax
  pick 2
-/
#guard_msgs in
theorem three_eq_three : 3 = 3 := by pick 2
```

and "has not been implemented" when it has no rule at all (`demos/NoTacticRule.lean`):

```lean
/-- error: Tactic `NoTacticRule.tacticFinish_it` has not been implemented -/
#guard_msgs in
theorem n_eq_n (n : Nat) : n = n := by finish_it
```

One consequence for later: a new rule for a tactic that already exists, `decide` for instance, is tried before the built-in meaning (`demos/DecideOverride.lean`). {{lesson 43-05}} shows what that can hide.

### Two tactics you name

A tactic macro gives a name to a proof move you repeat. The move is checked at every use, on that use's goal.

:::two-handed code name="the clamp tactic"
Chapter 00 proved the bounds of `clamp` by unfolding it and splitting each `if` by hand. Here one macro does it for both bounds (`examples/ClampMacro.lean`):

```lean
/-- `clamp_cases` stands for `unfold clamp` followed by `grind`. -/
macro "clamp_cases" : tactic => `(tactic| (unfold clamp; grind))

/-- The upper bound, in one step. -/
theorem clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := by
  clamp_cases -- @at c1

/-- The lower bound, from the same tactic. -/
theorem lo_le_clamp (lo hi x : Int) (h : lo ≤ hi) : lo ≤ clamp lo hi x := by
  clamp_cases -- @at c2
```

`grind` ({{lesson 10-03}}) splits the `if`s itself. The parentheses in the quotation make the two steps one tactic.
:::

:::two-handed math name="the divisibility tactic"
A sum is divisible by `d` when each summand is ({{name Nat.dvd_add}}), and a summand is divisible when it is a numeral that `d` divides, `d` itself, `d` times something, or something times `d`. One tactic with one rule per case (`examples/DvdMacro.lean`); `∣` is read "divides" and typed `\mid`:

```lean
/-- A tactic for goals of the form `d ∣ e`; the rules below give it its meaning. -/
syntax "dvd_close" : tactic

macro_rules
  | `(tactic| dvd_close) => `(tactic| decide)
macro_rules
  | `(tactic| dvd_close) => `(tactic| exact Nat.dvd_refl _)
macro_rules
  | `(tactic| dvd_close) => `(tactic| exact Nat.dvd_mul_right _ _)
macro_rules
  | `(tactic| dvd_close) => `(tactic| (rw [Nat.mul_comm]; exact Nat.dvd_mul_right _ _))
macro_rules
  | `(tactic| dvd_close) => `(tactic| (apply Nat.dvd_add <;> dvd_close))
```

{{name Nat.dvd_mul_right}} says `a ∣ a * b`; the rule before the last turns `y * 3` into `3 * y` first, with {{name Nat.mul_comm}}. The last rule calls `dvd_close` again on both halves of a sum. It proves `3 ∣ 3 * x + y * 3`, and the stored proof shows the sum split and each half closed by its own rule:

```lean
/--
info: theorem DvdMacro.three_dvd : ∀ (x y : Nat), 3 ∣ 3 * x + y * 3 :=
fun x y =>
  Nat.dvd_add (Nat.dvd_mul_right 3 x)
    (Eq.mpr (id (congrArg (fun _a => 3 ∣ _a) (Nat.mul_comm y 3))) (Nat.dvd_mul_right 3 y))
-/
#guard_msgs in
#print three_dvd
```

`Eq.mpr … (Nat.mul_comm y 3)` is the `rw` step. The search, goal by goal (on each goal every newer rule was tried first and threw; the stored proof keeps only the winners):

| Goal | Closed by | Where you see it |
|---|---|---|
| `3 ∣ 3 * x + y * 3` | the sum rule, the newest: `apply Nat.dvd_add`, then `dvd_close` on each half | `Nat.dvd_add` at the root of the printed proof |
| `3 ∣ 3 * x` | the multiple rule | `Nat.dvd_mul_right 3 x` |
| `3 ∣ y * 3` | the commuting rule, after the sum rule left a goal it could not close and was undone (`demos/DvdCloseDeep.lean`) | `Eq.mpr … (Nat.mul_comm y 3)` around `Nat.dvd_mul_right 3 y` |

The sum rule calls `dvd_close` again. A recursive rule must stop on every goal it can meet; the fold "where the recursion runs out" shows a goal where this one does not.
:::

:::deeper Why the sum rule applies to a product, and where the recursion runs out
`apply` matches the goal up to unfolding definitions, and `y * 3` unfolds to `y.mul 2 + y` (multiplication on `Nat` is defined by recursion on its second argument), so the sum rule applies even to that product: `demos/DvdCloseDeep.lean` pins the two goals it leaves, `3 ∣ y.mul 2` and `3 ∣ y`. The second cannot be closed, so that attempt threw an error, Lean undid it, and an older rule, the one that commutes, closed `3 ∣ y * 3`. The recursion ends when `apply Nat.dvd_add` no longer matches, or when the numeral in a product runs out. With a large numeral it does not end in time: on `3 ∣ y * 300` the same tactic stops with "maximum recursion depth has been reached" (pinned in `DvdCloseDeep`). Lean reports that error, not the oldest rule's: running out of depth stops the whole tactic, and no older rule is tried.
:::

:::fold Write something before opening: `dvd_close` fails on `3 ∣ 3 * x + y`. Whose error do you see, and about which goal?
`decide`'s, about the whole goal (`demos/DvdCloseFails.lean`):

```lean
/--
error: Expected type must not contain free variables
  3 ∣ 3 * x + y

Hint: Use the `+revert` option to automatically clean up and revert free variables
-/
#guard_msgs in
theorem not_every_sum (x y : Nat) : 3 ∣ 3 * x + y := by
  dvd_close
```

Read it honestly. The newest rule split the sum and threw on `3 ∣ y`; Lean undid it and tried the older rules on the whole goal; each threw, and the last one tried, `decide`, reported. Its message says only that the goal has variables, which `decide` cannot handle; it says nothing about divisibility or about `y`. Its hint does not help here. With `+revert`, the goal becomes a statement about every pair of naturals, and `decide` has no procedure for that; the same file pins what it says:

```lean
/--
error: failed to synthesize
  Decidable (∀ (x y : Nat), 3 ∣ 3 * x + y)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
theorem with_revert (x y : Nat) : 3 ∣ 3 * x + y := by
  decide +revert
```

When a sum fails, run the tactic on each summand alone to find the one it cannot close.
:::

### Hygiene

Back to the `plus_y` prediction, through a tactic macro that shows the same rule more plainly. It introduces a hypothesis, and the proof then uses the hypothesis's name (`demos/HygieneIntro.lean`):

```lean
/-- `intro_h` stands for `intro h`. -/
macro "intro_h" : tactic => `(tactic| intro h)

theorem keep (p : Prop) : p → p := by
  intro_h
  exact h
```

:::read-the-error 43-macros/demos/HygieneIntro
- Lean underlines the `h` of `exact h`, on line {{fact 43-macros/demos/HygieneIntro first_error_line}}. The line above it raised no error: `intro_h` did introduce a hypothesis.
- "Unknown identifier `h`" means that no hypothesis or constant named `h` is in scope at that point.
- The cause is the macro. The `h` in its quotation is the macro's name, and Lean keeps it apart from every `h` the user writes, so `exact h` finds nothing.
- The fix: close the goal without the name (`assumption`), or let the user choose the name: `intro_as h` takes it as an argument, so the name comes from the user's text and stays theirs.
:::

The state after `intro_h` (`demos/HygieneState.lean`, anchor `h1`):

:::state 43-macros/demos/HygieneState@h1 after

That is the `h✝` of the LAB. When several hypotheses carry the same name with the dagger, Lean tells them apart with a small raised number: the most recent keeps the plain `h✝`, and older ones get `h✝¹`, `h✝²`, and so on, counting back. The same file uses `intro_h` three times in `first_of_three`; after the third:

:::state 43-macros/demos/HygieneState@h3 after

**Hygiene** is the rule behind it: each name a macro writes in its quotation is marked with that macro use, and a mark makes it a different name from any name written elsewhere. So your `exact h` cannot see the macro's `h`, and the macro's `let y := 1` cannot capture your `y`: in the `plus_y` prediction, `plus_y y` added your definition, 100, to the macro's local `y`, 1. Text pasting would have given `let y := 1; y + y`, with both `y`s bound to that `let`.

:::figure I124 caption="What you're looking at: the tactic macro's h is its own, so the user's h finds nothing; in the term macro's stored term, your y prints with its namespace and the bare y is the macro's, bound by its have." misread="macro names leak"

Why insist on this? A macro must mean the same thing wherever it is used. Without hygiene, `plus_y` would compute something different next to a definition named `y`, and `intro_h` would break a proof that happens to have its own `h`.

:::paper
The divisibility example. Claim: for all natural numbers x and y, 3 divides 3·x + y·3. A number that divides each of two summands divides their sum: if a = 3m and b = 3n, then a + b = 3(m + n). The summand 3·x is 3 times x. The summand y·3 equals 3·y, since multiplication commutes, so it is 3 times y. Both are multiples of 3, so the sum is. Each step of this proof is one rule of the tactic, and the proof `#print` showed has the same three parts: the sum rule, the multiple rule, and the multiple after commuting.
:::

:::not-proved
A tactic macro proves nothing by itself. It is a name for a proof move, and each use is expanded, elaborated and checked by the kernel on its own goal. So `clamp_cases` closing two goals says nothing about a third: on `mem_of_clamp_eq` in the Core exercise it fails. Its proofs are as trustworthy as `grind`'s: the clamp bounds rest on {{fact 43-macros/examples/ClampMacro axioms}}. A macro can also expand to `sorry`, or redefine `decide`; {{lesson 43-05}} audits both.
:::

:::from-code
C's `#define` pastes text before parsing. `#define SWAP(a, b) { int tmp = a; a = b; b = tmp; }` breaks on `SWAP(tmp, x)`, because the macro's `tmp` captures the caller's. Text pasting of that kind is why 2, the answer pasting would give in commit a, is wrong for Lean: its macros do not paste text. Rust's `macro_rules!` is hygienic for local variables, as Lean's macros are; the idea, and the word hygiene, come from Scheme. A Lean quotation is also parsed in its category when you declare the macro: `demos/TacticQuotationTerm.lean` declares `` macro "two" : tactic => `(tactic| 1 + 1) ``, never uses it, and still gets a parse error on line {{fact 43-macros/demos/TacticQuotationTerm first_error_line}}, at the `1`.
:::

:::from-math
"Similarly" is the macro of written mathematics: a reader expands it into the steps it abbreviates, and nothing forces anyone to check the expansion. ("Without loss of generality" is different: it carries a proof obligation, that the cases left out are symmetric, which Mathlib's `wlog` tactic makes you discharge.) Here every use is expanded and elaborated on its own goal, and the kernel checks the resulting term, so a "similarly" that does not apply fails where it is used.
:::

:::deeper
`trivial` ({{lesson 03-02}}) is built this way in Lean's own source: `syntax "trivial" : tactic`, then a list of `macro_rules`, one closing move each ([`Init/Tactics.lean` at the v4.36.0 tag](https://github.com/leanprover/lean4/blob/v4.36.0/src/Init/Tactics.lean#L1534-L1539)); one of them calls `trivial` again, as `dvd_close` does. {{lesson 05-03}} found part of the order by experiment: on `1 = 1` with a hypothesis `h : 1 = 1`, `trivial` built a `decide` proof, not `h`, because `decide`'s rule is newer than `assumption`'s. The docstring of `trivial` invites you to add rules of your own with `macro_rules`; each is tried before the built-in ones.
:::

## IN YOUR EDITOR

Open `chapters/43-macros/examples/ClampMacro.lean` and put the cursor at the end of line {{fact 43-macros/examples/ClampMacro#u1 line}}, the `unfold clamp` of `clamp_le_hi_by_hand`. The Infoview shows what `clamp_cases` hides between its two steps:

:::state 43-macros/examples/ClampMacro@u1 after

Then put the cursor after `intro_h` in `clamp_le_hi_of` and find `h✝`. Change `clamp_cases` in `clamp_le_hi` to `unfold clamp`: Lean now reports a goal left open, the `if` that `grind` used to split. Undo your edits.

Check this lesson's exercises from the repository root:

```sh
./prove check 43-03
```

Each item reports "starter state" until you fill its GAPs. The Warm-up, for example:

:::expected 43-macros/exercises/03-ex1-name-it-yourself/IntroAs

## PRACTICE

Each exercise asks for a tactic by name; its README states the name and what the tactic must prove. You write the declaration in a command GAP, a GAP region that takes whole commands (`syntax`, `macro`, `macro_rules`) instead of tactic steps, then use the tactic in the proofs below it. The course's hidden checks then use your tactic on goals the file does not state, so a tactic that closes only the goals you can see does not pass. Your macros run while Lean reads the file, during your check too.

**Warm-up** (`43-03-ex1`): `intro_as h`, the tactic that introduces a hypothesis under a name its user chooses, used in two proofs.

**Core, code** (`43-03-ex2`): `clamp_cases` for facts about `clamp`, including one in which `clamp` appears only in a hypothesis. The lesson's version fails there; find out why from its error.

**Core, math** (`43-03-ex2m`): `dvd_close` for sums of multiples, including a multiple of a multiple: 3 divides `6 * a`, because 3 divides 6.

Do either Core variant; both count.

**Stretch** (`43-03-ex3`, off the clock): `bounds`, one tactic for three functions that guard values in programs (`clamp`, saturating subtraction, the next index of a ring buffer). The README advises one rule per function, so that a fourth function needs only one more rule. On the Math lens the Stretch is `43-03-ex3m`, an inequality tactic over the real numbers, built from Mathlib's `linarith`, `positivity` and `nlinarith`.

**Read the proof state** (`43-03-st`, off the clock): a teammate used `intro_h` twice and tried `exact h`. Name each hypothesis as Lean shows it, then finish the proof without naming one.

:::exercises

## EXPLAIN IT

Open `chapters/43-macros/NOTES.md` (run `./prove notes 43` first if it does not exist yet) and answer the three prompts under 43-03, about the Core exercise you did (`43-03-ex2` or `43-03-ex2m`). The statements you proved are the locked theorems; under "What this proof does not establish", say what your tactic would do on a goal of the same kind that the hidden checks did not try.

Compare your answers with "43-03 check your explanation" in `chapters/43-macros/HINTS.md`.

## CARDS

```card
id: 43-03-a
q: Why does `exact h` fail after a macro that runs `intro h`, and how do you let the user pick the name?
a: Hygiene marks the macro's `h` as its own (Lean shows it as `h✝`), so the user's `h` is a different name and is unknown. Take the name as an `ident` argument and put it into the quotation with `$h`, so it comes from the user's text.
```

```card
id: 43-03-b
q: Two `macro_rules` for one tactic: which runs first, when does Lean move on to the other, and whose error do you see when both fail?
a: The newest runs first. Lean moves on to the older rule only when the newer one throws an error; a rule that runs without an error is used even if it leaves goals open (`demos/TacticRuleKeepsGoals.lean`). When both throw, you see the oldest rule's error, because it was tried last (`demos/RuleOrder.lean`).
```
