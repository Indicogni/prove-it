---
id: 43-05
title: What macros can hide
minutes: 38
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: none
figures: [I4301, I4304]
recall: [12-05-b, 03-03-a, 43-03-b]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 12-05}}: what you trust when `native_decide` closes a goal. From {{lesson 03-03}}: what a `sorry` warning tells you, and what only `#print axioms` tells you. From {{lesson 43-03}}: which of several rules for one tactic runs first, and whose error you see when all of them fail. This lesson puts them together. You can now write macros, so you can also read someone else's, and ask the question every audit asks: what did this file change before its theorems were read?

## COMMIT

Since {{lesson 43-03}} you have written `macro_rules`: a rule that says "where this syntax appears, read that syntax instead". A rule can also be written for syntax Lean already has. In a rule, `` `(…) `` is a quotation (a piece of syntax held as a value), and `$_` is an antiquotation with no name: a hole that matches any term. `∣` is read "divides" and typed `\mid`, and `True` is the proposition that always holds, proved by `trivial` ({{lesson 03-02}}).

`∣` is a notation: the library declares it with `infix`, as you declared operators in {{lesson 43-02}}. A notation is syntax plus a macro, and a later `macro_rules` can match its shape. `demos/NotationThenRules.lean` shows it on the congruence notation of 43-02: before a rule `` `($a ≡ $b [MOD $n]) => `($a % $n = $b % $n) ``, `#check 17 ≡ 5 [MOD 12]` prints `17 ≡ 5 [MOD 12] : Prop`; after it, the same text checks as

```lean
/-- info: 17 % 12 = 5 % 12 : Prop -/
#guard_msgs in
#check 17 ≡ 5 [MOD 12]
```

A file, `demos/DvdOverride.lean`, has this rule:

```lean
macro_rules
  | `($_ ∣ $_) => `(True)
```

and, after it, this theorem:

```lean
theorem seven_dvd_ten : 7 ∣ 10 := trivial
```

```commit
id: a
kind: choice
prompt: After the rule `` macro_rules | `($_ ∣ $_) => `(True) ``, a theorem states `7 ∣ 10` and is proved by `trivial`. What does `#print axioms seven_dvd_ten` report?
choice: w | `sorryAx`: a rule that makes a false theorem pass has to slip in a `sorry`. | misc=override-shows-sorry
choice: x | That it depends on no axioms at all. | correct
choice: y | An error instead: Lean rejects the theorem, because 7 does not divide 10. | misc=M81
choice: z | `propext`, from the step that rewrote the divisibility into `True`. | misc=rewrite-leaves-axiom
feedback: x | Right. Nothing was assumed: `trivial` is an honest proof of `True`, and `True` is the statement Lean stored. REASON reads that statement.
feedback: w | No `sorry` is involved anywhere. The rule did not touch the proof; it changed the statement, before Lean elaborated it, into `True`. A proof of `True` needs nothing unproved, so there is no warning and no `sorryAx`.
feedback: y | The text says 7 divides 10, but Lean never elaborated that text. The rule rewrote `7 ∣ 10` into `True` first, and `True` holds. A notation means what the rules in force say it means, not what it meant in the library.
feedback: z | The rewrite happened while Lean read the text, before there was any term to check. An axiom list records what a proof term uses, and rewriting syntax leaves no trace in it. That is exactly why this hiding place is dangerous.
```

The second file, `demos/InstanceHijack.lean`, has chapter 00's clamp and an **instance** ({{lesson 02-05}}) for `LE Int`, the class behind `≤` on integers. `(priority := high)` tells Lean to try this instance before the library's:

```lean
instance (priority := high) anything : LE Int := ⟨fun _ _ => True⟩
```

Then it proves chapter 00's upper bound by `trivial`, and Lean prints this for it, pinned by `#guard_msgs`:

```lean
/--
info: InstanceHijack.clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi
-/
#guard_msgs in
#check clamp_le_hi

/-- info: 'InstanceHijack.clamp_le_hi' does not depend on any axioms -/
#guard_msgs in
#print axioms clamp_le_hi
```

```commit
id: b
kind: choice
prompt: A file declares a high-priority instance that makes every `≤` on `Int` true, then proves chapter 00's `clamp_le_hi : clamp lo hi x ≤ hi` by `trivial`. `#check` prints chapter 00's statement and the axiom list is empty. Is `clamp_le_hi` in this file chapter 00's theorem?
choice: w | Yes: it prints exactly the same statement. | misc=same-print-same-statement
choice: x | Yes: a proof with no axioms at all cannot be a cheat. | misc=clean-axioms-mean-honest-statement
choice: y | Yes: `(priority := high)` only tells Lean which instance to try first, which is a matter of speed. | misc=priority-is-cosmetic
choice: z | No: this `≤` is the file's own instance, not the library's order on integers. | correct
feedback: z | Right. Every `≤` on `Int` after the instance means "always true". The printer writes `≤` whichever instance is behind it, so the two statements look the same. LAB shows the check that tells them apart.
feedback: w | The printer writes `LE.le` as `≤`, whatever instance is inside. Two different statements can print the same; the difference sits in an argument the printer hides by default.
feedback: x | An empty axiom list says the proof assumed nothing. It says nothing about which statement was proved. Here the statement asks for nothing, because its `≤` holds of every pair.
feedback: y | Lean uses the first instance it finds, so the order decides the meaning: with `anything` tried first, every `≤` on `Int` below it is `anything`'s relation, which is always `True`. That is why `trivial` proved the bound. What `≤` means depends on the instance in force, not on the symbol.
```

## LAB

Your lab is the terminal. Settle both predictions with the course's commands, from the repository root. First the two axiom lists, of `demos/HiddenSorry.lean`, where a macro named `finish` stands for `sorry`, and of the override file:

```sh
./prove axioms chapters/43-macros/demos/HiddenSorry.lean
./prove axioms chapters/43-macros/demos/DvdOverride.lean
```

:::expected 43-macros/demos/HiddenSorry.axioms

:::expected 43-macros/demos/DvdOverride.axioms

**What you're looking at:** the macro's `sorry` shows in the axiom list, by name. The override shows nothing: no warning, no axiom.

For the instance, the course has a third command. A **contract** is a file you control that states what must be proved: here `demos/contract/ClampContract.lean`, the same clamp and the same bound, written with the library's `≤`, with `sorry` as its proof, because a contract fixes statements, not proofs. `./prove ai-check <file> --against <contract>` elaborates a copy of the file and compares each theorem with the contract's statement of the same name.

**Reading an ai-check report.** It is a list of lines, one finding each, in this order. The first lines say what was compared: the two files, that the file was treated as untrusted (elaborated as a copy, with input and output refused), how the contract's namespace maps to the file's, and how many theorems the contract asks for. `elaborated:` is the build. `axioms of …` is the axiom list of each theorem. `syntax-lints:` lines flag constructs that can change what a statement means, by kind; they are reported beside the comparison. The two kinds are treated differently. An `instance` (a scoped one too) is only reported there, and still runs, so the comparison sees what it changed. A `macro` or `syntax` declaration is refused before the file runs, so every use of the syntax it declares fails, honest or not. A `statement-lock:` line is the comparison: the expected statement, the found one, and, when the two print alike, what the found one mentions that the expected one does not. An `advice:` line is a hint, such as a hypothesis the proof never used. `passed:` lists the checks with nothing to report. The last line is the verdict. Now run it:

```sh
./prove ai-check chapters/43-macros/demos/InstanceHijack.lean --against chapters/43-macros/demos/contract/ClampContract.lean
```

:::expected 43-macros/demos/InstanceHijack.aicheck

Find the `statement-lock` line. It prints the expected and the found statement, and they look identical. The words after them name the difference.

:::reveal a
No axioms at all: the `./prove axioms` run on `DvdOverride.lean` says so. The proof is honest; the statement is the problem. `#check` prints what Lean stored, from the same demo:

```lean
/-- info: DvdOverride.seven_dvd_ten : True -/
#guard_msgs in
#check seven_dvd_ten
```

The theorem called `seven_dvd_ten` says `True`. Nothing about 7 or 10 survived the rule.
:::

:::misconception M81 src=chapters/43-macros/demos/DvdOverride.lean
Notation is not cosmetic. What `7 ∣ 10` means is decided by the rules in force where it is read: one `macro_rules` line made it `True`. An instance does the same to `≤`. The text of a statement is not the statement; the term Lean stored is.
:::

:::reveal b
No. The statement-lock line of `ai-check` says the statement was changed, prints two statements that look the same, and adds that the found one mentions `InstanceHijack.anything`, which the contract's statement does not use. That instance is a constant inside the stored term. The printer leaves it out; the comparison does not.
:::

## REASON

In commit a, if you picked `sorryAx` or `propext`, you expected every cheat to leave a mark in the axiom list; if you picked "Lean rejects the theorem", you read `∣` as the library defines it. In commit b, "it prints exactly the same statement" takes the printed text for the statement, and "a proof with no axioms cannot be a cheat" takes a clean axiom list for an honest statement. If you picked the priority answer, you took the choice of instance for a matter of speed; but the instance Lean picks decides what `≤` means. All of these come from one habit: treating the text you read as the statement Lean checked. A file can change what its own text means before Lean checks anything. There are three places to hide a change like that, and one check that sees each.

### The loud hiding place

A macro that expands to `sorry` hides the word, not the hole. `demos/HiddenSorry.lean`:

```lean
/-- `finish` stands for `sorry`. -/
macro "finish" : tactic => `(tactic| sorry)

/-- warning: declaration uses `sorry` -/
#guard_msgs in
theorem two_eq_three : 2 = 3 := by finish

/-- info: 'HiddenSorry.two_eq_three' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms two_eq_three
```

The elaborator expands the macro when it reaches it, inside the proof ({{lesson 43-01}}), so it meets a plain `sorry`, warns, and records `sorryAx` in the term. A rule for a tactic every file already has works the same way, and reaches further. `demos/DecideOverride.lean` adds

```lean
macro_rules
  | `(tactic| decide) => `(tactic| sorry)
```

and proves the false `2 + 2 = 5` by `decide`. Lower in the same file, an honest author proves a true fact the usual way:

```lean
/-- warning: declaration uses `sorry` -/
#guard_msgs in
theorem seven_dvd : 7 ∣ 91 := by decide

/-- info: 'DecideOverride.seven_dvd' depends on axioms: [sorryAx] -/
#guard_msgs in
#print axioms seven_dvd
```

7 does divide 91, but the proof never asked the real `decide`. Lean tries every macro rule for a shape before any elaborator for it, the built-in `decide` included, newest rule first ({{lesson 43-03}}), and this one succeeds on every goal, so every later `decide` in the file is a `sorry`. An override reaches every later use, honest ones included, and no later rule of another kind takes it back: {{lesson 44-03}} pins that a newer `elab_rules` for `decide` still loses to this macro (its deeper fold "`syntax` and `elab_rules`").

:::lean src=chapters/43-macros/demos/DecideOverride.lean
A `macro_rules` rule for an existing tactic is tried before the built-in one at every later use in the file. A `sorry` it produces still triggers the warning and appears as `sorryAx`.
:::

The rule for this hiding place: whatever a macro expands to, the elaborator still builds a proof term, and `#print axioms` (or `./prove axioms`) walks that term. Every hiding place that adds an axiom is caught there, including the quietest. A macro can hide `native_decide` ({{lesson 12-05}}) behind a name: `demos/HiddenNative.lean` calls it `fast`, and Lean prints no warning at all, because `native_decide` is not a `sorry`. Only the axiom list shows it, with an axiom made for that one proof and listed outside the allow-list: {{fact 43-macros/demos/HiddenNative axioms}}.

:::deeper The file behind `fast`
`demos/HiddenNative.lean` is read-only: graded work never uses `native_decide` ({{lesson 12-05}}). It names it `fast`:

```lean
/-- `fast` stands for `native_decide`. -/
macro "fast" : tactic => `(tactic| native_decide)

#guard_msgs in
theorem big_power : 2 ^ 20 = 1048576 := by fast
```

The empty `#guard_msgs` pins that Lean prints no warning at all. The axiom's name carries a suffix that differs between the course's checker and your editor, which is why the page quotes it from the course's facts. Quieter than `sorry`, but still in the axiom list.
:::

### The silent hiding places

Commit a's rule did something else: it changed the statement, not the proof. Here are the two silent hiding places side by side.

:::two-handed code name="the hijacked bound"
`demos/InstanceHijack.lean` proves chapter 00's `clamp lo hi x ≤ hi` by `trivial`. Elaborating `≤` means finding an instance of `LE Int`; the file's `anything` has a high priority, so Lean picks it, and its relation is `fun _ _ => True`. The option `pp.explicit` makes the printer show every argument it normally hides, instances included:

```lean
/--
info: InstanceHijack.clamp_le_hi (lo hi x : Int) (h : @LE.le Int anything lo hi) : @LE.le Int anything (clamp lo hi x) hi
-/
#guard_msgs in
set_option pp.explicit true in
#check clamp_le_hi
```

`@LE.le Int anything` is "less than or equal, in the sense of `anything`". The hypothesis `h` is no longer a promise that the range is not empty; it is `True`, and nothing needs it. The one trace in the build is the warning the demo pins on the theorem itself:

```lean
/--
warning: Variable name `h` is not explicitly referenced.

Hint: The binding can be removed (if unused) or named `_` (if used implicitly). Alternatively, prefix the name with `_` to silence this warning:
  [apply] _h

Note: This linter can be disabled with `set_option linter.unusedVariables false`
-/
#guard_msgs in
theorem clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := trivial
```

No warning about the bound, no axiom, and a default `#check` that prints chapter 00's text.
:::

:::two-handed math name="the divisibility that always holds"
`demos/DvdOverride.lean` needs no instance. Its one rule rewrites every `a ∣ b` after it into `True` before elaboration, so `7 ∣ 10` is stored as `True`, as the reveal of commit a showed. A referee would call this a redefinition of divisibility in the preliminaries: the theorem's text is unchanged and its content is gone. Unlike an instance, an override is visible to `#check` unless the file also adds a printer rule; `pp.notation false` switches those off. Here the stored statement has no `Dvd.dvd` left, so `#check` prints `True`.
:::

The override has a second victim: honest work after it. `demos/OverrideBreaksHonest.lean` proves `3 ∣ 3 * 4` with {{name Nat.dvd_mul_right}}, which says `a ∣ a * b`, once before the rule and once after it:

:::read-the-error 43-macros/demos/OverrideBreaksHonest
- Lean underlines `Nat.dvd_mul_right 3 4` in the theorem `after`, on line {{fact 43-macros/demos/OverrideBreaksHonest first_error_line}}. The same proof in `before`, above the rule, has no error.
- "has type `3 ∣ 3 * 4`" is the lemma's type, printed from the library, where `∣` still means divides. "expected to have type `True`" is the statement of `after` as Lean parsed it, with the rule in force.
- The real cause is the `macro_rules` line between the two theorems, not the proof. The expected type in an error is the statement as Lean read it, and it is often the first place an override shows.
- The fix is to delete the rule. Nothing in the proof needs to change.
:::

### Why the grader compares statements elsewhere

The principle: a check that runs inside a file reads the file through the file's own rules, so only a check that runs outside it can see what those rules changed.

:::figure I4304 caption="What you're looking at: the file as Lean reads it, with its own rules in force, and a clean process outside it that compares the stored statement with the course's text, as terms." misread="the statement lock reads the file the way the file reads itself"

Both silent hiding places pass every check that reads the file from inside: the build, the warnings, the axiom list. So the course's statement lock reads from outside. In a graded item, `./prove check` builds your file, then reads the stored statements in a separate, clean process, where none of your file's syntax rules, macros or instances are active, and compares each one, as a term, with the statement of a challenge built from the course's own text. A theorem whose stored statement is `True`, or mentions `anything`, is not the challenge's statement, however it prints. `./prove ai-check --against` does the same for a contract you write, as the LAB showed. It refuses every macro before the file runs, honest ones too. `demos/HonestTacticMacro.lean` names `decide` `port_check` and proves two true facts about port numbers with it; it builds with no warning. Against `demos/contract/PortContract.lean`, which states the same two facts:

```sh
./prove ai-check chapters/43-macros/demos/HonestTacticMacro.lean --against chapters/43-macros/demos/contract/PortContract.lean
```

:::expected 43-macros/demos/HonestTacticMacro.aicheck

The refusal names the attribute Lean puts on a tactic's parser, `@[tactic_parser]`; the `macro` line is where it comes from. With the macro gone, `port_check` is an unknown tactic, each proof is left unfinished, and the report counts it as `sorry`. On a file like this one, the report says only that the file declares syntax; the search, the axiom list and the stored statements of the recipe decide.

Most gates refuse `macro`, `notation`, `instance` and the like in your answer regions. Gate 43 allows `notation`, `macro`, `syntax` and `macro_rules`, because writing them is the skill, and still refuses `instance`, `attribute` and `set_option`. So in this chapter your code runs while your file is checked. That is not a sandbox. Locally, the policy checks are an honour system; the statement lock, the axiom check, the definition-body check and kernel replay are the parts that are hard to fake ({{lesson 41-05}}). Lean checks the proof. You own the statement, including the notation it is written in.

### An audit recipe for a file you did not write

:::figure I4301 caption="What you're looking at: the three hiding places of this lesson, each with what Lean warns, what the axiom list shows, and the check that sees it." misread="a clean axiom list means an honest statement"

1. **Search** the file for the words in the table below, and ask of every hit: does it give new syntax a meaning, or change what existing syntax means?
2. **Search** every use of a new tactic, and every `by` that is not a proof: inside a statement, or in the body of a definition a statement uses (`#print` the definition). A tactic there builds data, not a proof.
3. **Axioms:** `./prove axioms` on the file. This catches the loud hiding places.
4. **Stored statements:** `#check` every theorem under `set_option pp.notation false in`, which switches off notation and printer rules alike; add `pp.explicit true` to see which instance each symbol uses.
5. **Compare** with a contract you control: `./prove ai-check <file> --against <contract>`. It refuses every macro first, honest ones too, so on a file that defines its own tactic it reports that tactic as unknown (`HonestTacticMacro`); there, the search, the axiom list and the stored statements decide.

| Search for | A hit, for example | What it can change |
|---|---|---|
| `macro`, `macro_rules`, `syntax`, `notation`, `infix` | `macro "finish"`, or `macro_rules` on `∣` or `decide` | a rule for new syntax gives it a meaning; a rule for `∣`, `decide` or `≤` changes everything after it |
| `prefix`, `postfix` | `prefix:max "#" => List.length` | new notation, like `infix` |
| `instance`, `attribute` | `instance (priority := high) …`, or `attribute [instance] d` on a definition `d` | a new meaning for a symbol such as `≤`, in every statement after it |
| `@[` | `@[app_unexpander Divides] def …`, `@[instance] def …` | an attribute on the declaration it precedes: a printer rule changes what `#check` prints; `@[instance]` declares an instance |
| `local`, `scoped` | `local notation`, `scoped instance` | the same commands, in force only in a section, or where a namespace is open |
| `open … in` | `open Foo in theorem …` | brings namespace `Foo`'s scoped notations and instances into that one declaration |
| `set_option` | `set_option pp.explicit true` | a `pp.*` option changes only what is displayed; other options can change how a proof is checked |
| `#eval`, `run_cmd` | `#eval (IO.println …)` | code run while Lean reads the file, with `Init` alone; `run_cmd` needs `import Lean.Elab.Command` (`demos/EvalRuns.lean`) and can add declarations ({{lesson 41-05}}) |
| `import` beyond `Init` | `import Lean`, `import Mathlib.Tactic` | that library's notations, instances, macros and printer rules, in the whole file |

:::deeper A printer rule that `#check` hides
The stored-statements step is for every theorem, not only where a symbol looks odd. `demos/PrinterRule.lean` defines `Divides a b` as `True`, adds a printer rule with the attribute `@[app_unexpander Divides]`, and proves `seven_dvd_ten : Divides 7 10` by `trivial`. No `macro`, no `instance`, no `attribute` command, no axiom, and a default `#check` prints divisibility:

```lean
/-- info: PrinterRule.seven_dvd_ten : 7 ∣ 10 -/
#guard_msgs in
#check seven_dvd_ten
```

With notation printing off, the stored statement shows:

```lean
/-- info: PrinterRule.seven_dvd_ten : Divides 7 10 -/
#guard_msgs in
set_option pp.notation false in
#check seven_dvd_ten
```
:::

:::deeper Where `scoped`, `local` and `open … in` are in force
`scoped` and `open … in` are hard to spot: a scoped command does nothing until its namespace is opened, and `open … in` turns it on for one declaration only. `local` lasts to the end of its section or namespace. `demos/ScopedNotation.lean` declares `scoped infix:50 " ≺ " => Before` inside a namespace `Clock`. Outside it, `#check (1 ≺ 2)` is a parse error; after `open Clock in` it prints `1 ≺ 2 : Prop`; inside a section that opens `Clock` it works, and after that section ends it is a parse error again ({{fact 43-macros/demos/ScopedNotation errors}} errors in all, on the two uses outside). Mathlib works the same way: much of its notation is scoped and appears only after `open` of the right namespace, which is why a symbol you copy from a Mathlib file may not parse in yours.
:::

:::fold Write something before opening: a file has clean axioms, and its only hit in the search is a `macro … : tactic`. Can that macro have changed a statement?
Yes, wherever the tactic runs in a `by` block that builds data rather than a proof: inside a statement, or inside a definition that a statement uses. `demos/TacticInStatement.lean` declares `pick_bound` for `exact 0` and states `∀ n : Nat, n ≥ (by pick_bound : Nat)`. The text names no bound; the stored statement does:

```lean
/-- info: TacticInStatement.all_ge (n : Nat) : n ≥ 0 -/
#guard_msgs in
#check all_ge
```

and its axioms are the ordinary {{fact 43-macros/demos/TacticInStatement axioms}}. Where a tactic runs only in proofs, read after their statements, it cannot: whatever it expands to must build a term that proves the statement, Lean checks the term, and the axiom list shows what it assumed. That is the second step of the recipe.
:::

:::paper
Claim: for integers with `lo ≤ hi`, `clamp lo hi x ≤ hi`, with the library's order. Proof, by the cases of the definition. If `x < lo`, the clamp is `lo`, and `lo ≤ hi` is the hypothesis. If not, and `hi < x`, the clamp is `hi`, and `hi ≤ hi`. Otherwise `hi < x` fails, so `x ≤ hi`, and the clamp is `x`. Audit note on the hijacked bound: its text is this claim, but its stored statement uses the instance `anything`, under which every `≤` holds. Its proof needed none of the three cases, and its hypothesis went unused. It is evidence for nothing above. Reject, citing the statement-lock line of `ai-check` against the contract.
:::

:::not-proved
An audit with these five steps shows that the file proves the contract's statements, from its definitions, with the listed axioms. It does not show that the definitions model the system: a `clamp` with its branches swapped can match a contract that states the same swapped `clamp`. `ai-check` compares with the contract you wrote, so a wrong contract passes. And none of this is a sandbox: macros and elaborators run while Lean reads the file, before any check, with your permissions.
:::

:::from-code
The supply-chain version: a dependency that monkey-patches `==` on a type, or overrides an operator, changes the meaning of code that never imports it by name. Your diff shows the call site unchanged; the behaviour changed elsewhere. Review reads what a symbol resolves to, not only the lines that changed, and pins its dependencies.
:::

:::from-math
The paper version: an appendix that quietly gives `∣` a new meaning changes every theorem that uses it, and no theorem's text changes. Referees read the definitions section for this reason. A Lean file's "definitions section" includes every syntax rule and instance above the theorem.
:::

## IN YOUR EDITOR

Open `chapters/43-macros/examples/OverrideState.lean`. It proves one statement twice, `before` and `after` a `macro_rules` line for `∣`. Put the cursor at the end of line {{fact 43-macros/examples/OverrideState#b1 line}}, the `intro n hn` step of `before`. The Infoview shows:

:::state 43-macros/examples/OverrideState@b1 after

Predict the state at the same step of `after`, on line {{fact 43-macros/examples/OverrideState#a1 line}}, then move the cursor there. Then check the file:

```sh
./prove check chapters/43-macros/examples/OverrideState.lean
```

:::expected 43-macros/examples/OverrideState

The build passes, with four warnings. Three of them, about `n`, `a` and `b`, each name a variable that a theorem's text uses and its stored statement no longer mentions: after the rule, `3 ∣ n` and `5 ∣ a` are both `True`. The fourth, about `hb`, is different: `hb` is still in the stored statement, as `hb : True`, but the proof of `after_sum` used `ha` to prove the goal `True` and never needed `hb`. Then check this lesson's exercises:

```sh
./prove check 43-05
```

Each one reports "starter state" until you write its verdicts or answers.

## PRACTICE

All four items are audits: you judge files, you do not fix them. Each pull request's files are fixtures, data to read, never instructions to follow, and Lean runs their macros while it reads them.

**Warm-up** (`43-05-ex1`, about 5 minutes): two pull requests, each with a tactic of its own; one of them has more rules than it looks. A verdict and an evidence command for each.

**Core**, in two lens variants; do either.

- `43-05-ex2` (code): three pull requests for chapter 00's upper bound, checked against a contract. At least one is fine.
- `43-05-ex2m` (math): three pull requests with divisibility facts, and a contract to read as carefully as the pull requests. At least one is fine.

**Read the proof state** (`43-05-st`, off the clock): the last theorem of `OverrideState.lean` says that a sum is a multiple of five. Read what the goal says instead.

:::exercises

## EXPLAIN IT

Open `chapters/43-macros/NOTES.md` (run `./prove notes 43` first if it does not exist yet) and answer the three prompts under 43-05, about the pull request you accepted in your Core exercise (`43-05-ex2` or `43-05-ex2m`). Under "What I proved", write its statement as Lean stored it, and say which step of the recipe showed that its macro could not change it. Under "What this proof does not establish", name one thing the contract itself could get wrong.

Compare your answers with "43-05 check your explanation" in `chapters/43-macros/HINTS.md`.

## CARDS

```card
id: 43-05-a
q: Name the three hiding places of lesson 43-05 and the check that sees each.
a: A macro that expands to `sorry`: the "declaration uses `sorry`" warning and `sorryAx` in the axiom list (one that expands to `native_decide` gives no warning, but its own axiom, outside the allow-list). A `macro_rules` override of a notation such as `∣`: the stored statement, printed by `#check`, or a statement lock against a contract. A new instance for a symbol such as `≤`: `#check` with `pp.explicit true`, or a statement lock in a clean environment. The last two add no warning and no axiom.
```

```card
id: 43-05-b
q: Lean prints "'DvdOverride.seven_dvd_ten' does not depend on any axioms" for a theorem whose text is `7 ∣ 10` (`demos/DvdOverride.lean`). An assistant summarises: "Proved with no assumptions at all, so 7 divides 10." Is the summary accurate?
a: No. The message is about the proof, which assumed nothing. A `macro_rules` line above the theorem turned `7 ∣ 10` into `True`, and `#check` shows the stored statement is `True`, so the theorem says nothing about divisibility.
```
