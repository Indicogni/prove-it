---
id: 43-01
title: How Lean reads a file
minutes: 39
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [macro, "`(…)", notation]
requires: [10-03]
lens: both
lab: none
figures: [I4, I122]
recall: [04-05-a, 04-05-b, 03-03-a]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what `#print` shows for a theorem proved by tactics ({{lesson 04-05}}), who checks the finished term ({{lesson 04-05}}), and what a `sorry` warning does and does not tell you ({{lesson 03-03}}). The first two carry this lesson. Lean turns your text into a term in stages, and the last stage, the kernel, checks only that term. Today looks at the first stages: how Lean reads your text at all, and where notation goes on the way.

## COMMIT

A **macro** is a rule that says: wherever this new piece of syntax appears, read this other syntax instead. Its declaration has the shape ``macro "name" : term => `(…)``. The part in quotes is the new syntax. The part after `=>` is what it stands for, written between `` `( `` and `)`, read "quotation": a piece of Lean syntax held as a value. You write macros from {{lesson 43-03}} on; in this lesson you only read them.

Here is one, from `demos/DeadBranch.lean`, and a function that uses it:

```lean
/-- `oops!` stands for `1 + "one"`: a number plus a string. -/
macro "oops!" : term => `(1 + "one")

def neverOops (n : Nat) : Nat :=
  if n = n then n else oops!
```

```commit
id: a
kind: choice
prompt: `oops!` stands for `1 + "one"`, a number plus a string. Nothing else in the file mentions `neverOops`: no later definition, no lemma, no program. Does Lean object to the file, and if so, where?
choice: w | Yes, at `oops!` inside `neverOops`, while it reads the file: the definition does not elaborate. | correct
choice: x | No: nothing uses `neverOops`, so Lean has no reason to look inside it. | misc=unused-is-unchecked
choice: y | Only once something uses `neverOops`: a later proof, or a program that runs it. | misc=M70
choice: z | Yes, on the `macro` line, where `oops!` is declared. | misc=macro-checked-at-declaration
feedback: w | Right. Lean replaces `oops!` by `1 + "one"` and checks the result while it reads the definition, whether or not anything uses it, and whichever branch an input would take. REASON reads the message.
feedback: x | Lean checks every declaration in full when it reads it, used or not, the way a referee reads every lemma in a paper and not only the ones the main theorem cites. `oops!` is replaced by `1 + "one"` during that check, and the check fails.
feedback: y | A definition is checked once, where it is written, before anything can use it: a later proof could not even mention `neverOops` until Lean had accepted it. And `neverOops` itself never runs: Lean reads it and checks it, and no input ever reaches it. Lean expands `oops!`, checks the expansion, and reports the error there.
feedback: z | The `macro` line is parsed and compiled into a function that builds syntax, but the quoted `1 + "one"` is not type-checked: it needs a type only once it stands somewhere. Lean accepts the line, and checks the expansion where it is used, inside `neverOops`.
```

A `notation` command declares new syntax for a term. `demos/UseBeforeDeclare.lean` declares `≡₅`, read "is congruent mod 5 to", so that `a ≡₅ b` stands for `a % 5 = b % 5`. Its first `#check` comes before the declaration:

```lean
#check (8 ≡₅ 3)

notation:50 a " ≡₅ " b => a % 5 = b % 5
```

After the `notation` line, the file repeats the same command, `#check (8 ≡₅ 3)`, and nothing else.

```commit
id: b
kind: number
prompt: The file is three commands: `#check (8 ≡₅ 3)`, then `notation:50 a " ≡₅ " b => a % 5 = b % 5`, then `#check (8 ≡₅ 3)` again. How many errors does Lean report for the whole file?
answer: {{fact 43-macros/demos/UseBeforeDeclare errors}}
band: exact | Right. The reveal says which use fails, and why the other one works.
band: low | None would mean Lean reads the whole file first, collects every declaration, and only then reads each line. It does not: it reads one command at a time, and a command can use only the syntax that the commands before it added. | misc=parser-reads-whole-file
band: =2 | If you said two, you expected both uses to fail, as if a notation became usable only in another file that imports this one. Inside one file, each command can use the syntax that every earlier command added, including a `notation` two lines up. | misc=notation-only-after-import
band: high | The `notation` line is a correct declaration, and the use after it is correct too. Only one command meets `≡₅` before it exists. | misc=notation-only-after-import
band: other | Count the commands that meet `≡₅` before the `notation` line has run: only those can fail. | misc=parser-reads-whole-file
```

## LAB

Your lab is the terminal, then the editor. From the repository root, check both files:

```sh
./prove check chapters/43-macros/demos/DeadBranch.lean
./prove check chapters/43-macros/demos/UseBeforeDeclare.lean
```

The first reports an error inside `neverOops`; REASON reads it line by line. The second prints:

:::expected 43-macros/demos/UseBeforeDeclare

:::reveal a
While Lean reads the file. It reports an error at `oops!` inside `neverOops`, on line {{fact 43-macros/demos/DeadBranch first_error_line}}, and the message is about `1 + "one"`, a term that appears nowhere in `neverOops`. Nothing called `neverOops`: Lean only read the file. The `macro` line itself has no error.
:::

:::reveal b
{{fact 43-macros/demos/UseBeforeDeclare errors}}, a parse error on line {{fact 43-macros/demos/UseBeforeDeclare first_error_line}}, inside the first `#check`, at `≡₅`: "expected token". When Lean read that command, `≡₅` was not yet syntax. The `#check` after the `notation` line has no error, and the file pins what it prints, `8 % 5 = 3 % 5`, under `#guard_msgs`: by then the notation existed.
:::

Then open `chapters/43-macros/demos/SugarUnfolded.lean` in your editor. Each command sits under a comment that starts `/-- info:`, which holds Lean's answer; `#guard_msgs` fails the file if Lean ever prints something else. Cover each comment, predict, then put the cursor at the end of the command and compare with the Infoview.

**What you're looking at:** the same statement printed twice, once as Lean shows it by default and once with notation switched off. The second print is the term Lean stored; the first is that term written back into notation.

## REASON

### One command at a time

If you said no error, you pictured Lean reading the whole file before checking anything; if you said two, a notation that works only in other files. The rule: Lean reads a file one **command** at a time, top to bottom, with the syntax that exists at that moment.

A command is one top-level item: a `def`, a `theorem`, a `#check`, a `notation`, a `macro`. To read a command, Lean first **parses** it: it turns the characters into a **syntax tree**, a tree whose nodes are the pieces of the command, such as a function applied to arguments, a numeral, or an operator with its two sides.

:::familiar code
A syntax tree is the abstract syntax tree of a compiler course. The difference is that Lean's grammar is not fixed: commands in the file extend it.
:::

The parser knows a fixed core of syntax plus whatever earlier commands added. Inside the first `#check`, after `(8`, the parser expected a token that could continue the term, such as `+` or `)`, and met `≡₅`, which was not syntax at all. It stopped there with "expected token", gave up on that command, and went on to the next one. The `notation` command added `≡₅` to the syntax known so far, and the second `#check` parsed.

So a file changes how the rest of itself is read. `import` does the same at the top of a file, with the syntax of every imported file; that is how `∣` and `≤` exist before your first line, from Lean's core library, which every file imports without saying so. The consequence for trust is {{lesson 43-05}}'s subject: a line near the top of a file you did not write can change how every statement below it is read.

### Where macros are expanded

{{lesson 04-05}} drew the stages a theorem passes through:

:::figure I4 caption="What you're looking at: the stages from your text to an accepted theorem, as lesson 04-05 drew them. The parser and the elaborator report almost every error; the kernel checks the finished term." misread="errors all come from the kernel"

Macros live inside the elaborator box. The elaborator works through the syntax tree piece by piece. Each time it reaches a piece, it first asks: is this a macro? If it is, the elaborator replaces it by its expansion and asks again about the result, because an expansion may contain other macros. Only when the piece is not a macro does the elaborator give it a meaning. A macro inside a tactic proof is expanded when that tactic runs. So every macro is gone before the piece that held it is elaborated, and none survives into the term. A `notation` command is a short way to declare syntax together with a macro for it ({{lesson 43-02}} shows both halves), so notation is expanded the same way.

:::figure I122 caption="What you're looking at: one command's way from your file to the kernel. Each macro is expanded when the elaborator reaches it (a tactic macro when its tactic runs); a notation or macro command changes how later commands are parsed." misread="macros run at run time"

The **elaborator** works out the type of every part, finds **instances** (such as the way to add two `Nat`s), runs tactics, and produces a term, which the kernel checks. So the kernel never sees a macro or a notation, and none of these stages runs your program: they are all part of reading the file.

### What notation stands for

Most symbols you have written since the spine are notation. The option `pp.notation false` asks Lean's printer to show the term underneath. From `demos/SugarUnfolded.lean`:

```lean
/-- info: 3 ∣ 12 : Prop -/
#guard_msgs in
#check 3 ∣ 12

/-- info: Dvd.dvd 3 12 : Prop -/
#guard_msgs in
set_option pp.notation false in
#check 3 ∣ 12

/-- info: ¬3 ∣ 13 : Prop -/
#guard_msgs in
#check ¬ 3 ∣ 13

/-- info: Not (Dvd.dvd 3 13) : Prop -/
#guard_msgs in
set_option pp.notation false in
#check ¬ 3 ∣ 13

/-- info: 2 + 3 * 4 : Nat -/
#guard_msgs in
#check 2 + 3 * 4

/-- info: HAdd.hAdd 2 (HMul.hMul 3 4) : Nat -/
#guard_msgs in
set_option pp.notation false in
#check 2 + 3 * 4
```

Each symbol names a function or a predicate. `∣` (read "divides", typed `\mid`) is `Dvd.dvd`; `¬` is `Not`; `≠` is `Ne`; `>` is `GT.gt`; `if … then … else` is `ite`; `+` is `HAdd.hAdd`. Their `#check` cards, from `demos/CheckCards.lean`:

```lean
/-- info: Dvd.dvd.{u_1} {α : Type u_1} [self : Dvd α] : α → α → Prop -/
#guard_msgs in
#check Dvd.dvd

/-- info: Not (a : Prop) : Prop -/
#guard_msgs in
#check Not

/-- info: Ne.{u} {α : Sort u} (a b : α) : Prop -/
#guard_msgs in
#check Ne

/-- info: GT.gt.{u} {α : Type u} [LT α] (a b : α) : Prop -/
#guard_msgs in
#check GT.gt

/-- info: ite.{u} {α : Sort u} (c : Prop) [h : Decidable c] (t e : α) : α -/
#guard_msgs in
#check ite
```

`Dvd.dvd a b` is "a divides b", for any type with a `Dvd` instance; `ite c t e` is "if `c` then `t` else `e`", for a condition with a `Decidable` instance ({{lesson 03-01}}), and in a file that opens `Classical` (or inside the `classical` tactic), every proposition has one; `HAdd.hAdd` (its card is in the same file) adds two values whose types may differ. The braces and square brackets are the implicit arguments of {{lesson 01-04}} (or {{lesson 01-00}} on the fast lane) and the instance arguments of {{lesson 02-05}}, which the elaborator fills in. `.{u}`, `.{u_1}` and `Sort u` name universe levels ({{lesson 41-01}}), and `@[reducible]` and `@[implicit_reducible]` below are transparency settings ({{lesson 41-04}}); you can read past both here. Three of the constants are short definitions (`demos/BehindTheSymbols.lean`):

```lean
/--
info: @[reducible] def Ne.{u} : {α : Sort u} → α → α → Prop :=
fun {α} a b => ¬a = b
-/
#guard_msgs in
#print Ne

/--
info: @[reducible] def GT.gt.{u} : {α : Type u} → [LT α] → α → α → Prop :=
fun {α} [LT α] a b => b < a
-/
#guard_msgs in
#print GT.gt

/--
info: @[implicit_reducible] def Not : Prop → Prop :=
fun a => a → False
-/
#guard_msgs in
#print Not
```

`a ≠ b` is `¬ (a = b)`, and `¬ p` is `p → False` ({{lesson 05-03}}): both are arrows. `a > b` is `b < a`.

Why care? Because a tactic sees the term, not the text. Two examples of the same idea:

:::two-handed code name="the clamp's if"
Chapter 00's clamp, printed twice (`demos/SugarUnfolded.lean`):

```lean
/--
info: def SugarUnfolded.clamp : Int → Int → Int → Int :=
fun lo hi x => if x < lo then lo else if hi < x then hi else x
-/
#guard_msgs in
#print clamp

/--
info: def SugarUnfolded.clamp : Int → Int → Int → Int :=
fun lo hi x => ite (LT.lt x lo) lo (ite (LT.lt hi x) hi x)
-/
#guard_msgs in
set_option pp.notation false in
#print clamp
```

The clamp is two calls of one function, `ite`. Every `if` you write is that function, so a tactic or a lemma that works on `ite` works on every `if`, whatever the condition. After `unfold clamp`, the goal holds `ite` terms, even when the Infoview prints them as `if`.
:::

:::two-handed math name="the bounded quantifier"
The statement "every positive `n` differs from 3", printed twice (`demos/SugarUnfolded.lean`):

```lean
/-- info: ∀ (n : Nat), n > 0 → n ≠ 3 : Prop -/
#guard_msgs in
#check ∀ n > 0, n ≠ 3

/-- info: ∀ (n : Nat), GT.gt n 0 → Ne n 3 : Prop -/
#guard_msgs in
set_option pp.notation false in
#check ∀ n > 0, n ≠ 3
```

This one is false (take `n = 3`), and Lean states it without complaint: a statement need not be true to be read. The binder `∀ n > 0` is shorthand for "for every `n`, if `n > 0` then …": one arrow you never typed. `Ne n 3` unfolds to `n = 3 → False`: a second. On paper you would write "suppose `n = 3`" without a second thought. In Lean, the term tells you that the step exists.
:::

The bounded quantifier is worth watching in a real proof. `examples/HiddenArrows.lean` proves `above_three_ne`, the true statement of the same shape, `∀ n > 3, n ≠ 3`, one `intro` at a time. After `intro n` and `intro hn`, the goal shows no arrow:

:::state 43-macros/examples/HiddenArrows@h2 after

Still, `intro heq` works, because `≠` is an arrow underneath:

:::state 43-macros/examples/HiddenArrows@h3 after

### Watching an expansion

You can watch Lean expand a macro. `demos/ExpansionTrace.lean` declares `twice! x`, which stands for `x + x`, and turns on the elaborator's log, `trace.Elab.step`, for `#check twice! 3`. The log names the syntax the elaborator met at each call, and three of those lines tell the story:

1. `twice! 3`: the text you wrote;
2. `3 + 3`: the macro's expansion, met by the elaborator on the next call;
3. `binop% HAdd.hAdd✝ 3 3`: the expansion of `+`, which is itself a macro. `binop%` is the elaborator's own form for arithmetic.

Only then are the numerals elaborated. Macros expand into other macros until only forms the elaborator handles itself are left. The mark `✝` (read "dagger") marks an **inaccessible name**, a name no text you type can reach. Lean gives a name this mark in two cases: it invented the name because you gave none, as for the hypotheses of {{lesson 04-01}}; or a macro wrote it, as here, where the macro behind `+` wrote `HAdd.hAdd` (hygiene, {{lesson 43-03}}, explains why macros mark their names). In both cases writing `h✝` or `HAdd.hAdd✝` in your own proof does not reach it. This one still refers to the library's `HAdd.hAdd`: the mark keeps the macro's copy of the name apart from yours, and you reach the same constant by typing its plain name. The full log is in the deeper fold at the end of REASON.

### When macros run

If you picked "no" or "only once something uses it" in the first prediction, you pictured Lean checking a definition lazily, the way a program runs a branch only when it is reached. Here is what Lean reported for `neverOops`:

:::read-the-error 43-macros/demos/DeadBranch
- Lean underlines `oops!` on line {{fact 43-macros/demos/DeadBranch first_error_line}}, inside `neverOops`: where the macro is used, not the `macro` line where it is declared.
- "failed to synthesize instance of type class" means the elaborator looked for an instance and found none. `HAdd Nat String Nat` is the instance it wanted: a way to add a `String` to a `Nat` and get a `Nat`. The first `Nat` is the type of the `1`, `String` is the type of `"one"`, and the last `Nat` is the type the `else` branch must have.
- `neverOops` contains no `+` and no string. The term in the message is the expansion: Lean replaced `oops!` by `1 + "one"` and elaborated that, in a branch no input ever takes.
- The cause is the macro's right-hand side, not the definition. The fix is an expansion that has a type wherever it is used.
:::

A macro is itself a small program, one that turns syntax into syntax, and Lean runs it while it reads the file. That is why the course asks you to read any macro you did not write before you check the file that holds it.

:::misconception M70 src=chapters/43-macros/demos/DeadBranch.lean
Macros run while Lean reads the file: a macro's use is replaced by its expansion, and the expansion is elaborated where it is used, branch taken or not. Your program does not run at all.
:::

What does Lean keep after the expansion? `demos/MacroGoneAfter.lean` defines a number with `twice!`, prints what Lean stored, and evaluates it:

```lean
/-- `twice! x` stands for `x + x`. -/
macro "twice! " x:term:max : term => `($x + $x)

def six : Nat := twice! 3

/--
info: def MacroGoneAfter.six : Nat :=
3 + 3
-/
#guard_msgs in
#print six

/-- info: 6 -/
#guard_msgs in
#eval six
```

The stored definition is `3 + 3`, with no `twice!`. `#eval` runs that stored term, so a running program never meets the macro, and neither does the kernel.

:::lean src=chapters/43-macros/demos/MacroGoneAfter.lean
A definition stores the expansion of every macro in it. `#print` shows no macro, and `#eval` runs the stored term.
:::

### What you see is printed back

The Infoview and `#check` never show your text. They show the stored term, printed back into notation by Lean's **pretty-printer**: `Dvd.dvd 3 12` is written as `3 ∣ 12`, and `pp.notation false` turns that step off. {{lesson 43-05}} adds `pp.explicit true`, which also prints the arguments Lean filled in. The display is a translation of the statement, not the statement.

:::paper
`above_three_ne`. Claim: no natural number above 3 is 3, `∀ n > 3, n ≠ 3`. With its arrows written out: for every natural number `n`, if `n > 3`, then (if `n = 3`, then a contradiction). Proof. Let `n` be a natural number (`intro n`). Suppose `n > 3` (`intro hn`: the first hidden arrow). Suppose `n = 3` (`intro heq`: the second hidden arrow, from `≠`; the goal is now `False`). Replacing `n` by `3` in `n > 3` gives `3 > 3`, which is false. So `n ≠ 3`. Each "let" or "suppose" is one `intro`, and each takes one arrow off the goal, as the three states in REASON show.
:::

:::not-proved
`above_three_ne` and the Warm-up are statements about `Nat`: the same text read over `Int` is a different statement, using a different `>`. The clamp facts are about this lesson's `clamp`, whose `if` is the library's `ite`, as `#print` showed; a file that overrides a notation can print the same text and mean something else ({{lesson 43-05}}). The kernel checks the term the parser and elaborator built, not your text, and whether that term says what you meant is yours to read. Axioms of `above_three_ne`: {{fact 43-macros/examples/HiddenArrows axioms}}.
:::

:::from-code
C's preprocessor pastes text before the compiler parses anything, which is why `#define SQ(x) x*x` turns `SQ(a+1)` into `a+1*a+1`. Lean's macros act on syntax trees after parsing, like Rust's `macro_rules!` and Scheme's `syntax-rules`: an argument is a subtree, so it stays one piece in the expansion, and names a macro introduces are kept apart from yours ({{lesson 43-03}}). The design is in Sebastian Ullrich and Leonardo de Moura, "Beyond Notations: Hygienic Macro Expansion for Theorem Proving Languages" (IJCAR 2020). <!-- lint-allow: number reason=a publication year, not a count -->
:::

:::from-math
A paper fixes its notation in a preliminaries section, and the notation holds from there on; a symbol used before it is defined is something a referee marks. Lean's rule is the same, made mechanical: a `notation` command applies to the commands after it, and its expansion must elaborate wherever it is used. One difference from paper: a tactic sees only the definition behind a notation. In `demos/NotationBeforeOmega.lean`, `omega` fails on a congruence written `a ≡ b [MOD n]` (read "a is congruent to b modulo n", `≡` typed `\==`) and proves the same goal once the definition behind it is unfolded. The math-lens Core is built on that.
:::

:::deeper The whole expansion log
Here is the log of "Watching an expansion", pinned in `demos/ExpansionTrace.lean`:

```lean
/-- `twice! x` stands for `x + x`. -/
macro "twice! " x:term:max : term => `($x + $x)

/--
info: 3 + 3 : Nat
---
trace: [Elab.step] ✅️ expected type: <not-available>, term
    twice! 3
  [Elab.step] ✅️ expected type: <not-available>, term
      3 + 3
    [Elab.step] ✅️ expected type: <not-available>, term
        binop% HAdd.hAdd✝ 3 3
      [Elab.step] ✅️ expected type: <not-available>, term
          3
        [Elab.step.result] 3
      [Elab.step] ✅️ expected type: <not-available>, term
          3
        [Elab.step.result] 3
      [Elab.step.result] 3 + 3
    [Elab.step.result] 3 + 3
  [Elab.step.result] 3 + 3
-/
#guard_msgs in
set_option trace.Elab.step true in
#check twice! 3
```

How to read it on your own terms. Write `set_option trace.Elab.step true in` before one command, and the Infoview shows a tree. Each `[Elab.step]` node is one call of the elaborator; its first line names the expected type (`<not-available>` when nothing constrains it, as for a bare `#check`) and the kind of syntax. Lean marks each finished step with a check symbol before that line. Its children are the calls it made. `[Elab.step.result]` is the term the call returned. A macro shows up as a node whose only child is its expansion, and its result is the expansion's result. `binop%` is the node worth knowing. It collects the whole tree of `+`, `*` and similar operators before it elaborates any leaf, so that it can pick one type for all of them and put conversions at the leaves. In `demos/BehindTheSymbols.lean`, `fun (n : Nat) (x : Int) => n + 1 + x` prints as `fun n x => ↑n + 1 + x`: the cast `↑` sits on the leaf `n` alone, and `1` is an `Int`. Elaborating from left to right would have fixed `n + 1` as a `Nat` before it reached `x`.
:::

## IN YOUR EDITOR

Open `chapters/43-macros/demos/SugarUnfolded.lean` and put the cursor at the end of the first `#print clamp` line, then at the end of the second, the one under `set_option pp.notation false in`. The Infoview shows the two prints of the clamp from REASON.

Then open `chapters/43-macros/examples/HiddenArrows.lean` and put the cursor at the end of line {{fact 43-macros/examples/HiddenArrows#h1 line}}, the `intro n` step. The Infoview shows:

:::state 43-macros/examples/HiddenArrows@h1 after

Count the arrows you can see, then step down one line at a time.

Then check this lesson's exercises from the repository root:

```sh
./prove check 43-01
```

Each item reports "starter state" until you fill its GAPs. The Warm-up, for example:

:::expected 43-macros/exercises/01-ex1-unwrap-the-sugar/Sugar

## PRACTICE

**Warm-up** (`43-01-ex1`, about 5 minutes): three statements written with spine notation, one of them with `≠` in a hypothesis; the first move of each proof comes from the term behind the notation.

**Core, code** (`43-01-ex2`, about 8 minutes): two facts about the clamp, stated with a supplied macro, `spec_for x in [lo, hi], p`. Read the expansion to see what to introduce, and to apply one theorem in the other.

**Core, math** (`43-01-ex2m`, about 8 minutes): two congruences written `a ≡ b [MOD n]`. `omega` cannot read them until you unfold the definition the notation stands for.

Do either Core variant; both count.

**Read the proof state** (`43-01-st`, off the clock): a teammate introduced two names, saw a goal with no arrow, and stopped. How many arrows were left?

:::exercises

## EXPLAIN IT

Open `chapters/43-macros/NOTES.md` (run `./prove notes 43` first if it does not exist yet) and answer the three prompts under 43-01, about the Core exercise you did (`43-01-ex2` or `43-01-ex2m`). Under "What I proved", write the statement as Lean stored it, without the macro or the notation. Under "Which hypothesis or definition, if changed, breaks it", name one change to the macro or to the notation line that changes what the theorem says while its text stays the same.

Compare your answers with "43-01 check your explanation" in `chapters/43-macros/HINTS.md`.

## CARDS

```card
id: 43-01-a
q: In what order does Lean handle one command, and when is a macro expanded?
a: It parses the command with the syntax known so far. The elaborator then works through the syntax tree: each macro or notation is expanded when the elaborator reaches it (a tactic macro when its tactic runs), and everything else is elaborated into a term. The kernel checks the term. Macros act while the file is read, never when a program runs.
```

```card
id: 43-01-b
q: A notation is used on one line and declared two lines further down. What does Lean report?
a: A parse error ("expected token") inside the command that uses it before the declaration, at the unknown symbol. Lean reads one command at a time, so a command can change only how the commands after it are read.
```
