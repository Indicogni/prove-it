---
id: 43-04
title: Syntax categories
minutes: 40
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [declare_syntax_cat]
requires: []
lens: both
lab: none
figures: [I125]
recall: [43-03-b, 43-02-a, 43-01-b]
skills: [abstraction]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: how `macro_rules` chooses between several rules for one piece of syntax ({{lesson 43-03}}), how a chain of one operator groups under `infixl` and under `infixr`, which decides the tree a line becomes ({{lesson 43-02}}), and when Lean reads a command and what the commands before it can change ({{lesson 43-01}}). This lesson uses all three at once.

## COMMIT

So far every `syntax` line you wrote ended in `: term` or `: tactic`, and every rule turned your syntax into Lean syntax that already existed. This lesson gives a file a small language of its own. A logic text writes `¬ p₀ ∨ p₁` for "not p₀, or p₁"; in Lean you will write `[prop| ¬ 0 ∨ 1]`, and Lean will read it as a value of a data type, a tree it can compute with.

Three commands set this up. `declare_syntax_cat formula` creates a new **syntax category** called `formula`: a new kind of thing the parser can be asked to read, as it reads terms and tactics. `syntax:max num : formula` says that a numeral is a formula. `syntax "[prop| " formula "]" : term` adds a term that holds a formula between `[prop|` and `]`, so that formulas can appear where Lean expects a term. `demos/DoorNoRules.lean` has exactly these three lines and nothing else: no `macro_rules`.

```lean
declare_syntax_cat formula
syntax:max num : formula
syntax "[prop| " formula "]" : term
```

```commit
id: a
kind: choice
prompt: A file has only three lines, `declare_syntax_cat formula`, `syntax:max num : formula` and `syntax "[prop| " formula "]" : term`, and then `#check [prop| 0]`. What does Lean report?
choice: w | `0 : Nat`: the numeral inside the brackets is an ordinary term. | misc=text-is-already-data
choice: x | A parse error at `[prop|`: a new category needs a parser of its own. | misc=dsl-needs-own-parser
choice: y | An error that nothing gives `[prop| 0]` a meaning. | correct
choice: z | A term built from the numeral, since the `syntax` lines describe what a formula is. | misc=syntax-gives-meaning
feedback: y | Right. The parser read the text: the three lines taught it the shapes. Nothing told the elaborator what the shape means, so `#check` stops there. LAB shows the message.
feedback: w | Inside `[prop| …]`, the parser reads a formula, not a term: the third line says so. The `0` is a formula-numeral, a shape with no meaning yet, and the brackets around it are a new term form that Lean has no rule for.
feedback: x | The lines extend Lean's own parser from inside the file ({{lesson 43-01}}): rules declared in one command change how the commands after it are read. `[prop| 0]` parses. The trouble comes one stage later.
feedback: z | A `syntax` line gives the parser a shape and nothing more ({{lesson 43-03}}): no rule says what `[prop| 0]` stands for. Meaning comes from `macro_rules` or an elaborator.
```

The second commit is about precedence inside the language. A production written with a level, such as `syntax:max num`, has that level. A production written **without** a level still gets one: Lean gives it a level by default.

Here is a cut-down formula language, from `demos/DslPrecedence.lean`. `¬` is read "not" (typed `\not`), `∨` "or" (`\or`).

```lean
declare_syntax_cat formula
syntax num : formula
syntax:max "¬" formula:max : formula
syntax:30 formula:31 " ∨ " formula:30 : formula
syntax "(" formula ")" : formula
syntax "[prop| " formula "]" : term
```

```commit
id: b
kind: choice
prompt: A formula language has the productions `syntax num : formula`, `syntax:max "¬" formula:max : formula`, `syntax:30 formula:31 " ∨ " formula:30 : formula` and `syntax "(" formula ")" : formula`, the door `[prop| …]`, and a `macro_rules` rule for each. What does Lean do with `[prop| ¬ 0 ∨ 1]`?
choice: w | A parse error at the numeral after `¬`. | correct
choice: x | It reads `(¬ 0) ∨ 1`. | misc=default-level-fits-anywhere
choice: y | It reads `¬ (0 ∨ 1)`. | misc=prefix-takes-rest
choice: z | An error from `macro_rules`: no rule for `¬`. | misc=syntax-gives-meaning
feedback: w | Right. The slot after `¬` asks for level `max`, and the numeral production, written without a level, got a default level below `max`. LAB shows the message and the one-line fix; REASON gives the rule for default levels.
feedback: x | That is what the language means to say, and it is what Lean reads once the numeral line says `syntax:max`. Without it, the numeral production gets a default level below `max`, so a numeral cannot fill the slot after `¬`.
feedback: y | `¬` takes only what its slot allows: a formula of level `max`, which `0 ∨ 1` (level 30) is not. Without parentheses, `¬` cannot reach past the `∨`, whatever the level of the numeral production.
feedback: z | Lean never gets as far as the rules. Parsing comes first ({{lesson 43-01}}), and the parse fails at the numeral; `macro_rules` only see syntax that parsed.
```

## LAB

The file of commit a pins its one message:

```lean
/--
error: elaboration function for `DoorNoRules.«term[prop|_]»` has not been implemented
  [prop| 0]
-/
#guard_msgs in
#check [prop| 0]
```

`DoorNoRules.«term[prop|_]»` is the name Lean made for the term form `[prop| …]`; the `_` stands for the formula inside. Now run the demo of commit b, then the same file with the numeral line changed to `syntax:max num : formula`:

```sh
./prove check chapters/43-macros/demos/DslPrecedence.lean
./prove check chapters/43-macros/demos/DslPrecedenceFixed.lean
```

What you're looking at: the first command elaborates the cut-down formula language with the numeral production at its default level; the second, the same language with that one line changed. Each printout is generated on this course's Lean version.

:::expected 43-macros/demos/DslPrecedence

:::expected 43-macros/demos/DslPrecedenceFixed

:::reveal a
An error that nothing gives `[prop| 0]` a meaning: "elaboration function … has not been implemented", the message pinned above. The parser read `[prop| 0]` without complaint, because the three lines taught it the shape. The elaborator then found no rule for the door. REASON writes the rules.
:::

:::reveal b
A parse error, with the position at the numeral `0` after `¬`: the default level of `syntax num : formula` is below `max`, the level the slot after `¬` asks for (REASON gives the rule). Once the numeral line says `syntax:max`, the fixed file passes: its pinned `#check` lines show `[prop| ¬ 0 ∨ 1]` read as `Formula.or (Formula.not (Formula.var 0)) (Formula.var 1)`, that is `(¬ 0) ∨ 1`, the reading the language meant, because the numeral production now has level `max`.
:::

## REASON

If you expected `0 : Nat` or a term built by itself, you gave the `syntax` lines a meaning they do not have; if you expected a parse error, you placed the reading of a small language outside Lean. Lean's own parser reads it, with the rest of the file, and the rules you write turn it into data before anything runs.

### Categories, from zero

Lean's parser never asks "what is this text?" in general. It asks a narrower question: "is there a term here?", "a tactic?", "a command?". Each question names a **syntax category**: a set of shapes the parser accepts at that point. `term` and `tactic` are categories, and so is `command`, the category of a file's top-level lines. Every `syntax` line of {{lesson 43-03}} ended by naming one of them, and a rule's pattern `` `(tactic| …) `` said which category to read the quotation in.

`declare_syntax_cat formula` creates an empty category named `formula`. Each `syntax … : formula` line then adds a **production**, one shape the category accepts. A production is built from three kinds of pieces: fixed text in quotes, such as `"¬"`; ready-made pieces Lean provides, such as `num` (a numeral), `ident` (an identifier, a name) and `str` (a string literal); and slots for other categories, such as `formula:max`.

The language needs something to translate into. `examples/PropFormula.lean` first defines the data, an inductive type with one constructor per kind of formula, and the function that computes a formula's truth value:

```lean src=chapters/43-macros/examples/PropFormula.lean
/-- Propositional formulas: numbered atoms, the constants true and false, and the connectives
not, and, or, implies. -/
inductive Formula where
  | var : Nat → Formula
  | tt : Formula
  | ff : Formula
  | not : Formula → Formula
  | and : Formula → Formula → Formula
  | or : Formula → Formula → Formula
  | imp : Formula → Formula → Formula

/-- The truth value of a formula when atom `n` has the truth value `v n`. -/
def Formula.eval (v : Nat → Bool) : Formula → Bool
  | Formula.var n => v n
  | Formula.tt => true
  | Formula.ff => false
  | Formula.not p => !(p.eval v)
  | Formula.and p q => p.eval v && q.eval v
  | Formula.or p q => p.eval v || q.eval v
  | Formula.imp p q => !(p.eval v) || q.eval v
```

`Formula.var n` is the atom a logic text writes `pₙ`, and `v : Nat → Bool` is a **valuation**: it gives each atom `pₙ` the truth value `v n`. Here is the full formula language of this lesson, from the same file. `⊤` is read "top" and typed `\top`; `⊥` is read "bottom", `\bot`; they stand for true and false. `→` is read "implies", `\to`, and `∧` "and", `\and`.

```lean
declare_syntax_cat formula
syntax:max num : formula
syntax:max ident : formula
syntax:max "⊤" : formula
syntax:max "⊥" : formula
syntax:max "¬" formula:max : formula
syntax:35 formula:36 " ∧ " formula:35 : formula
syntax:30 formula:31 " ∨ " formula:30 : formula
syntax:25 formula:26 " → " formula:25 : formula
syntax "(" formula ")" : formula
syntax "[prop| " formula "]" : term
```

Levels work exactly as in {{lesson 43-02}}. `syntax:35 formula:36 " ∧ " formula:35` says: this production has level 35; its left slot accepts only formulas of level 36 or more, its right slot formulas of level 35 or more. So `0 ∧ 1 ∧ 2` can only group as `0 ∧ (1 ∧ 2)`: right-associative, the shape `infixr` builds for you. `∧` at 35 takes its arguments before `∨` at 30, which takes them before `→` at 25. `max` is the highest level; a production at `max` fits in any slot.

:::figure I125 caption="What you're looking at: one formula, numerals declared syntax:max. Lean's extended parser reads it into a parse tree under the door [prop| _ ] (the dashed region); the rules, one step shown, translate it node by node into data." misread="a DSL needs a separate parser"

### The door and the translation

A category on its own is invisible to the rest of Lean: nothing in the `term` category mentions `formula`. The last line of the block is the **door**: `syntax "[prop| " formula "]" : term` adds one production to `term` that holds a formula. Through it, a formula can appear wherever a term can.

Parsing gives syntax, not meaning, as commit a showed. Each production needs a translation, and `macro_rules` gives it, one alternative per production, written on the door. All nine sit in one command, which is one pattern match ({{lesson 43-03}}), so each shape gets exactly one alternative:

```lean
macro_rules
  | `([prop| $n:num]) => `(Formula.var $n)
  | `([prop| $x:ident]) => `($x)
  | `([prop| ⊤]) => `(Formula.tt)
  | `([prop| ⊥]) => `(Formula.ff)
  | `([prop| ¬ $p]) => `(Formula.not [prop| $p])
  | `([prop| $p ∧ $q]) => `(Formula.and [prop| $p] [prop| $q])
  | `([prop| $p ∨ $q]) => `(Formula.or [prop| $p] [prop| $q])
  | `([prop| $p → $q]) => `(Formula.imp [prop| $p] [prop| $q])
  | `([prop| ($p)]) => `([prop| $p])
```

`$p` is read "antiquotation p": a hole in the quotation that matches any formula. `$n:num` is a hole that matches only a numeral, and `$x:ident` only a name. Each alternative takes one node of the parse tree, builds a constructor of `Formula`, and puts `[prop| …]` around each part, so the expansion happens again on the parts until only constructors are left. Parentheses disappear: they only steered the parse. The `ident` alternative expands to the name itself: a name stands for a whole Lean formula, as a schematic letter such as φ does in a logic text, so in `examples/PropFormula.lean`, `[prop| bothAtoms ∨ ⊤]` uses the Lean definition `bothAtoms`. The name is looked up where you wrote it; hygiene ({{lesson 43-03}}) keeps the macro's own names apart from it.

:::fold Write something before opening: the rule for `∧` produces `[prop| $p]` again. Why does the expansion stop?
Each new `[prop| …]` holds a strictly smaller piece of the parse tree than the one that produced it, and the atoms (numerals, names, `⊤`, `⊥`) expand to terms with no bracket left. So every path down the tree ends. It is recursion on the parse tree, the same shape as `Formula.eval`'s recursion on the data.
:::

### Same shape, two worlds

:::two-handed math name="the formula language"
With the rules in place, a formula written the way a logic text writes it becomes the tree it means:

```lean
/-- info: Formula.imp (Formula.and (Formula.var 0) (Formula.var 1)) (Formula.var 0) : Formula -/
#guard_msgs in
set_option pp.fieldNotation false in
#check [prop| 0 ∧ 1 → 0]
```

(`pp.fieldNotation false` makes Lean print `Formula.not p` instead of `p.not`.) That tree is data, so `eval` computes on it, and `rfl` checks the result:

```lean
example : [prop| 0 → 0].eval (fun _ => false) = true := rfl
```

`0` here is the atom p₀, not the truth value false; the valuation supplies truth values (this one gives every atom the value `false`).

This is where {{lesson 44-04}} starts, and with it the `reflect` capstone, one of the metaprogramming projects that end the Mastery path: a tactic that reads a goal into a `Formula`, decides it by computing, and proves that the decision is sound.
:::

:::two-handed code name="the rule table"
A firewall is a program that decides, for each network connection, whether to let it through; a **port** is the number that says which service a connection is for (22 for remote shells, 80 for the web). A firewall's table lists rules in order. `examples/RuleTable.lean` declares the data and the decision:

```lean src=chapters/43-macros/examples/RuleTable.lean
/-- One line of a firewall table: allow or deny traffic to a port. -/
inductive Rule where
  | allow : Nat → Rule
  | deny : Nat → Rule

/-- Whether traffic to `port` gets through: the first rule that names the port decides, and a
port that no rule names is refused. -/
def decision (port : Nat) : List Rule → Bool
  | [] => false
  | Rule.allow p :: rest => if p == port then true else decision port rest
  | Rule.deny p :: rest => if p == port then false else decision port rest
```

`decision port table` reads the table from the front, as a firewall does: the first rule that names the port decides, and a port no rule names is refused. Its category has two productions and two doors, one for a single rule and one for a list:

```lean
declare_syntax_cat rule
syntax "allow " num : rule
syntax "deny " num : rule
syntax "[rule| " rule "]" : term
syntax "[rules| " rule,* "]" : term

macro_rules
  | `([rule| allow $n:num]) => `(Rule.allow $n)
  | `([rule| deny $n:num]) => `(Rule.deny $n)

macro_rules
  | `([rules| ]) => `(([] : List Rule))
  | `([rules| $r]) => `([[rule| $r]])
  | `([rules| $r, $rs,*]) => `([rule| $r] :: [rules| $rs,*])
```

`rule,*` means "rules separated by commas, possibly none", and `$rs,*` matches the rest of that list. The three alternatives build the list from the front: no rules, one rule, one rule followed by more. In the second, `[[rule| $r]]` is Lean's list literal with one element, the translation of that one rule; `::` puts a rule in front of a list. What Lean stores is a plain list:

```lean
/-- info: def RuleTable.table : List Rule :=
[Rule.allow 22, Rule.deny 23, Rule.allow 80] -/
#guard_msgs in
#print table
```

So `decide` evaluates `decision 23 table`, and `port_23_refused` is a theorem about that list. The table in the file is data, checked when the file is read; the running program never parses text.
:::

### Precedence inside a category

Commit b's file declares the numeral production without a level, and Lean stops:

:::read-the-error 43-macros/demos/DslPrecedence
- Lean reports a parse error on line {{fact 43-macros/demos/DslPrecedence first_error_line}}, the `#check [prop| ¬ 0 ∨ 1]` line, at the numeral `0` after `¬`.
- "unexpected token at this precedence level" means: a numeral is a shape the category knows, but the slot it stands in asks for a higher level than that shape has. The slot is `formula:max`, after `¬`.
- "consider parenthesizing the term" is Lean's general advice; parentheses would hide the cause, not remove it.
- The real cause is the line `syntax num : formula`, far above the error. The fix is `syntax:max num : formula`, the one change in `demos/DslPrecedenceFixed.lean`.
:::

:::lean src=chapters/43-macros/demos/DefaultLevel.lean
A `syntax` line without a level gets one by default, by a rule in Lean's source ([`Lean/Elab/Syntax.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Elab/Syntax.lean), "atom-like syntax"): a production that starts and ends with fixed text, as `"(" formula ")"` does, gets `max`; any other, as `num` does, gets `lead`, a level below `max` (`lead` is 1022 and `max` 1024; `arg`, 1023, lies between: [`Init/Notation.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Init/Notation.lean#L117-L121)). `demos/DefaultLevel.lean` pins both cases: a bracketed production with no level fits a slot that asks for `max`, while a bare numeral with no level fails there, as one declared `syntax:lead` does. Give every atom of a language `:max` by hand.
:::

### Missing rules

A production without its rule parses and then fails. `demos/DslMissingRule.lean` declares `∨` but leaves its alternative out of `macro_rules`:

```lean
/--
error: elaboration function for `DslMissingRule.«term[prop|_]»` has not been implemented
  [prop| 0 ∨ 1]
-/
#guard_msgs in
#check [prop| ¬ (0 ∨ 1)]
```

The message names the door, `«term[prop|_]»`, not the `∨` production, and shows the innermost bracket that no alternative matched: the rules for `¬` and for parentheses ran, and `[prop| 0 ∨ 1]` found nothing. It is the message of commit a, and of {{lesson 43-03}}'s `NoElaborator`: for a term, "has not been implemented" whether the rules are missing altogether or only miss this shape. A tactic says "Unexpected syntax" when rules exist but none matches ({{lesson 43-03}}). The checklist: every production gets an alternative, and every alternative ends in constructors or in smaller brackets.

### What a language buys, and what it does not

A language turns text into a value, while the file is read, through rules you can read. It proves nothing about the value, and nothing proves that the value is what the text meant: you trust the translation as far as you have read the rules. A rule that sent `∧` to `Formula.or` would compile, and every theorem about the resulting data would still check. The exercises test that gap rather than close it: their hidden checks compare your translations with the course's on formulas and tables you have not seen.

:::paper
Two claims, one for each half of the lesson.

De Morgan's law for the evaluator, the math Core's theorem: for every valuation `v` and formulas `p` and `q`, `¬ (p ∧ q)` and `¬ p ∨ ¬ q` have the same value. Write `a` for the value of `p` and `b` for the value of `q`. If `a` is false, then `p ∧ q` is false, so `¬ (p ∧ q)` is true; and `¬ p` is true, so `¬ p ∨ ¬ q` is true. If `a` is true, then `p ∧ q` has the value `b`, so `¬ (p ∧ q)` is `¬ b`; and `¬ p` is false, so `¬ p ∨ ¬ q` is `¬ q`, which is also `¬ b`. The two agree in both cases. Nothing about `p` and `q` was used beyond their values, which is why `eval` can be unfolded and the Boolean goal finished by cases.

The rule table: `decision 23 [rules| allow 22, deny 23, allow 80]` is `false`. The language turns the table into the list `allow 22`, `deny 23`, `allow 80`, in that order. `decision` reads it from the front. The first rule names port 22, not 23, so it decides nothing, and `decision` moves to the rest of the list. The second rule names port 23 and denies it, so it decides: the result is `false`. The third rule, which would allow port 80, is never reached.
:::

:::not-proved
`port_23_refused` is a fact about the list `[Rule.allow 22, Rule.deny 23, Rule.allow 80]`, and its axioms are {{fact 43-macros/examples/RuleTable axioms}}. That this list is what the text `allow 22, deny 23, allow 80` means is not proved anywhere: it rests on the `macro_rules`, which you trust by reading them or by testing them, as the hidden suites of this lesson's exercises do. Nor does the theorem say anything about packets, addresses or a deployed firewall: `decision` is a model, and the kernel is the trusted base.
:::

:::from-code
Parser generators (yacc, ANTLR) and embedded DSLs solve the same problem with a separate grammar file or a library of parser combinators, run at build time or at run time. Racket's `#lang` comes closest: it replaces the reader that turns a file's characters into syntax. Rust's procedural macros are a different tool: they map a stream of tokens to a stream of tokens ([The Rust Reference, "Procedural Macros"](https://doc.rust-lang.org/reference/procedural-macros.html)), so their input must already be made of Rust's own tokens, and they cannot add a new one, such as `∨`. In Lean the grammar sits in the same file as its use, the parse happens while that file compiles, and the output is checked data, so a theorem can mention it.
:::

:::from-math
Logic texts define formulas inductively, in BNF style: atoms, then "if φ and ψ are formulas, so is (φ ∧ ψ)", always with parentheses, and then add conventions for leaving them out (¬ binds tightest, ∧ before ∨ before →, chains to the right). Here the inductive definition is `Formula`, and the conventions are the levels: each convention you would state in a preface is one number in a `syntax` line.
:::

## IN YOUR EDITOR

Open `chapters/43-macros/examples/PropFormula.lean` and put the cursor at the end of line {{fact 43-macros/examples/PropFormula#e1 line}}, the `simp only [Formula.eval]` step of `zero_or_not_zero`. Before the step, the goal holds the `Formula` value the bracket became; after it, the Boolean expression that value computes:

:::state 43-macros/examples/PropFormula@e1 both

No `[prop| …]` is left in either state: by the time Lean shows you a goal, the language has been read and expanded. Change `syntax:max num` to `syntax num` near the top of the file and read the error Lean now reports on the statement of `zero_or_not_zero`, where `¬` stands before a numeral; then change it back. Then run this lesson's checks from the repository root:

```sh
./prove check 43-04
```

Each exercise reports "starter state" until you fill its GAPs. The worked example checks clean:

:::expected 43-macros/examples/PropFormula

## PRACTICE

**Warm-up** (`43-04-ex1`): the formula language without its arrow. Add the production for `→`, which binds more loosely than every other connective and chains to the right, and its rule; then prove a fact about `Formula.eval` without the language.

**Core, code** (`43-04-ex2`): the firewall table, with one production this lesson does not show, a range of ports. Write the whole `rule` category, both doors and their rules, from an interface given in prose; then prove two facts about `decision`, one of them that the first rule naming a port wins.

**Core, math** (`43-04-ex2m`): the formula language from a blank region, from the conventions a logic text states: the category, every production at levels you choose, the door and the rules; then prove De Morgan's law for `Formula.eval`. Do either Core variant; both count.

**Read the proof state** (`43-04-st`, off the clock): from the goals of `examples/FormulaTrees.lean`, read which tree the parser built for three formulas, find the production without a level in `demos/DslPrecedence.lean`, and prove that two readings of one formula have different truth values.

The course's hidden checks use your language on formulas and tables you have not seen.

:::exercises

## EXPLAIN IT

Open `chapters/43-macros/NOTES.md` (run `./prove notes 43` first if it does not exist yet) and answer the three prompts under 43-04, about the Core exercise you did (`43-04-ex2` or `43-04-ex2m`). For the second prompt, think about the levels and the rules as well as the theorem.

Compare your answers with "43-04 check your explanation" in `chapters/43-macros/HINTS.md`.

## CARDS

```card
id: 43-04-a
q: What does `declare_syntax_cat` give you, and what must you still write before `[prop| 0 ∧ 1]` means anything?
a: An empty category. You still need its productions (`syntax … : formula`), a door into `term` (`syntax "[prop| " formula "]" : term`), and one `macro_rules` alternative per production; without the alternative, Lean reports "elaboration function … has not been implemented".
```

```card
id: 43-04-b
q: Why `syntax:max num : formula` rather than `syntax num : formula`?
a: Without a level, a production that does not start and end with fixed text gets a level below `max`, so a numeral could not fill the `formula:max` slot after `¬`: a parse error at the numeral.
```
