<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 43 · Metaprogramming I: syntax and macros

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the outputs and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

Lean reads a file one command at a time. Each command is parsed into a syntax tree with the syntax known so far. The elaborator then works through the tree: each time it reaches a macro or a notation, it replaces it by its expansion and looks again (a tactic macro when its tactic runs), and everything else it turns into a term; the kernel checks the term. Notation, `macro`, `macro_rules` and syntax categories all act while the file is read, and each one changes how the commands after it are read. So the text of a statement is not the statement: the statement is the term Lean stored, and the checks that matter (`#print axioms`, `#check` with the printing options off, a statement lock against a contract you control) read that term.

## 43-01 · How Lean reads a file

Lean reads a file one **command** at a time, top to bottom: a `def`, a `theorem`, a `#check`, a `notation`, a `macro`. The **parser** turns a command's characters into a **syntax tree**, using the syntax known at that moment. The **elaborator** then turns the tree into a term: it works out types, fills in implicit and instance arguments, and runs tactics. **Macro expansion** happens inside the elaborator: each time it reaches a macro or a notation, it replaces it by what it stands for and looks again, until the piece is no macro, and only then elaborates it; a macro inside a tactic proof is expanded when that tactic runs. The **kernel** checks the finished term. A `notation` or `macro` command adds syntax, so it changes how the commands after it are read, and only those; `import` brings in the syntax of other files at the top.

Two consequences. Macros act while the file is read: a macro's expansion is elaborated where the macro is used, in every branch, before anything runs, and what Lean stores contains no macro, so neither the kernel nor a running program ever meets one. And the display is not your text: the Infoview and `#check` print the stored term back into notation. `set_option pp.notation false in` shows the term underneath: `3 ∣ 12` is `Dvd.dvd 3 12`, `¬ P` is `Not P`, which is `P → False`, `a ≠ b` is `Ne a b`, which is `¬ (a = b)`, and `if c then t else e` is `ite c t e`.

**If you program:** Lean's macros are closer to Rust's `macro_rules!` or Scheme's `syntax-rules` than to C's preprocessor. They rewrite syntax trees after parsing, not text before it, and they keep the names they introduce apart from yours (43-03).

**If you write proofs:** notation in Lean is fixed the way a paper fixes it in its preliminaries, from its declaration on. The difference is that a tactic sees only the definition behind the notation: to `omega`, a congruence is a statement it cannot read until the definition is unfolded.

**Worked example.** `demos/MacroGoneAfter.lean` declares `twice! x` for `x + x` and defines `six` as `twice! 3`. `#print six` shows the stored body, `3 + 3`, with no macro in it, and `#eval six` gives 6. `demos/ExpansionTrace.lean` turns on `trace.Elab.step` for `twice! 3` and shows the chain `twice! 3`, then `3 + 3`, then `binop% HAdd.hAdd✝ 3 3`: `+` is a macro too, and each expansion is met by the elaborator on its next call.

**Real mistakes.** Using a notation before its declaration. Lean reports a parse error inside the command, at the unknown symbol, and the same command after the declaration works (`demos/UseBeforeDeclare.lean`):

```text
chapters/43-macros/demos/UseBeforeDeclare.lean:11:10: error: expected token
```

Expecting a broken macro to stay silent in a branch that never runs. The expansion is elaborated where it is used, and the message names a term you never typed (`demos/DeadBranch.lean`, where `oops!` stands for `1 + "one"`):

```text
chapters/43-macros/demos/DeadBranch.lean:15:23: error: failed to synthesize instance of type class
  HAdd Nat String Nat
```

Expecting a tactic to see the notation. `omega` on a congruence written `a ≡ b [MOD n]` sees only `ModEq n a b`, a definition it does not open (`demos/NotationBeforeOmega.lean`):

```text
No usable constraints found. You may need to unfold definitions so `omega` can see linear arithmetic facts about `Nat` and `Int`, which may also involve multiplication, division, and modular remainder by constants.
```

After `unfold ModEq`, `omega` proves it.

**Read more.** The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) for this course's Lean: its chapters on notations and macros and on elaboration. Sebastian Ullrich and Leonardo de Moura, "Beyond Notations: Hygienic Macro Expansion for Theorem Proving Languages" (IJCAR 2020), on how Lean 4's macros were designed. <!-- lint-allow: number reason=a publication year, not a count -->

## 43-02 · `notation` and `infix`

Before Lean knows what a symbol means, its parser has decided which operator takes which arguments. One rule decides every case: a piece of syntax has the level of the rule that built it (a name or a numeral has `max`), and a slot written `:k` accepts only a piece of level at least `k`. Two settings in every operator declaration feed that rule. The **precedence level** says how tightly an operator takes its arguments: higher binds tighter, so `*` (70) takes `3` and `4` in `2 + 3 * 4` before `+` (65) can. The **associativity** says how a chain of one operator groups: `infixl` to the left, `infixr` to the right, and `infix` refuses to chain, which is why `2 + 2 = 4 = True` is a parse error (`=` is `infix:50`). `prefix` and `postfix` declare one-argument operators. `notation` is the general form: fixed text in quotes, slots for terms, a level, and what the whole stands for after `=>`. Lean's source turns `infixl:N` into a notation whose right slot demands level N + 1, which is what makes a chain group left; `demos/SlotLevels.lean` writes `notation:25 a:25 " ==> " b:26` by hand and gets the same tree as `infixl:25`. A notation is three things at once: a `syntax` rule for its shape, a `macro_rules` rule for its meaning (`demos/NotationAsSyntax.lean` builds the congruence from those two), and a rule for the printer, made only when the right-hand side is a named constant applied to arguments, each slot used at most once (`Lean/Elab/Notation.lean`, `mkUnexpander`). Because a notation is syntax with a rule, a later `macro_rules` can take over its shape (`demos/NotationThenRules.lean`).

So a declaration is not cosmetic: the same characters can stand for two different terms, one a true theorem and one false (M81). Under `infixr:25`, `a ==> b ==> c` is `a ==> (b ==> c)` and equals `a && b ==> c`; under `infixl:25` it is `(a ==> b) ==> c`, and `decide` refutes the same line. The printer does not help: it prints both chains without parentheses.

**If you program:** Haskell's `infixl`, `infixr` and `infix` are the same three commands with levels 0 to 9; Lean's levels are open numbers, so a new operator can sit between two old ones. Unlike C++ overloading, a Lean declaration sets precedence and grouping as well as meaning.

**If you write proofs:** the convention you use on paper, that `a + n ≡ a (mod n)` is a congruence of `a + n` and `a`, becomes the number 50 in the declaration. Put a definition behind a notation (`ModEq`): Lean then prints statements back in your notation, and `unfold ModEq` has a target.

**Worked example.** `demos/PrecedenceProbe.lean` locates `+` without reading any source. It declares copies of addition at levels 64 and 66 and checks each next to `+` with `pp.notation` off. The copy at 64 comes out as `Nat.add 1 (HAdd.hAdd 2 3)`: `+` took its arguments first. The copy at 66 comes out as `HAdd.hAdd (Nat.add 1 2) 3`. A third probe, an operator at 65, comes out as `HAdd.hAdd (probe 1 2) 3`, so `+` is exactly 65, as Lean's `Init/Notation.lean` says. The same file brackets every operator of the lesson's table.

**Real mistakes.** A level that is too high. At `max`, the congruence takes `7` alone in `10 + 7 ≡ 5 [MOD 12]`, and `+` is left adding a number to a statement (`demos/PrecedenceTooHigh.lean`):

```text
error: failed to synthesize instance of type class
  HAdd Nat Prop Prop
```

The second error prints the expected type as `10 + 7 ≡ 5 [MOD 12]`: printed with the same wrong level, the text reads back the same wrong way, so it looks right.

Chaining an operator declared with `infix`, such as `=` (`demos/EqualsDoesNotChain.lean`):

```text
error: unexpected token '='; expected ':=', 'where' or '|'
```

Giving one symbol two meanings. Lean refuses to choose, and both interpretations print alike (`demos/AmbiguousNotation.lean`).

**Read more.** Lean's own declarations, in [`src/Init/Notation.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Init/Notation.lean) and the expansion of `infixl` and its relatives in [`src/Lean/Elab/Mixfix.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Elab/Mixfix.lean), both at the v4.36.0 tag; the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) for this course's Lean, its chapter on notations and macros; the Haskell 2010 Report, [§4.4.2](https://www.haskell.org/onlinereport/haskell2010/haskellch4.html#x10-820004.4.2), on fixity declarations.

## 43-03 · `macro` and `macro_rules`

A **macro** names an expansion: a new piece of syntax, a term or a tactic, that Lean rewrites into syntax it already has, at each place it is used, while it reads the file. `macro "name" args : category => quotation` has four parts: the **atom** in quotes; the **arguments**, each a name and the kind of syntax it accepts (`x:term`, `h:ident`, `n:num`, `t:tactic`); the **category** after the colon, `term` or `tactic`; and the **quotation**, `` `(…) `` for a term or `` `(tactic| …) `` for a tactic, a piece of syntax held as a value. Inside it, `$x` (read "antiquotation x") is the hole the argument fills. A notation is a macro of one fixed shape.

`syntax` declares a shape with no meaning; each `macro_rules` adds one meaning, a rule from the shape to a quotation. `macro` does both at once, and later `macro_rules` add to it. For one shape Lean keeps every rule, and what it does with them depends on the category. For a **tactic**, on each use it runs the rule declared last; if running it throws an error, it undoes it and runs the next older rule; the first rule that runs without an error is used, even if it leaves goals open (`demos/TacticRuleKeepsGoals.lean`: a newer `skip` wins over an older `rfl`). When every rule throws, it reports the oldest rule's error, the last one tried. For a **term**, a rule is skipped only when its pattern does not match; once a pattern matches, its expansion is used, and if it does not elaborate, that is the error (`demos/TermRuleNoFallback.lean`). `trivial` is built this way in Lean's own source.

**Hygiene** marks every name a macro writes in its quotation as the macro's own, so it never meets a name written where the macro is used. A hypothesis the macro introduces is shown with `✝` (read "dagger"), and writing `h✝` in your own proof does not reach it; when two such hypotheses share a name, Lean tells them apart with a raised number, as in `h✝¹`. To let the user choose a name, take it as an `ident` argument.

**If you program:** C's preprocessor pastes text and captures names; Lean's macros, like Rust's `macro_rules!`, build syntax trees and keep their names apart from yours.

**If you write proofs:** a tactic macro is a "similarly" that is expanded and checked on every goal it is used on; it proves nothing by itself.

**Worked example.** `demos/MacroThenRules.lean` declares `close_eq` with `macro` as `rfl`, then adds a rule `assumption` with `macro_rules`. On `p` with `hp : p` in the context, the stored proof is `fun p hp => hp`: the newer rule ran. On `n + 0 = n`, with no hypothesis to use, `assumption` fails and Lean falls back to `rfl`: the stored proof is `fun n => Eq.refl (n + 0)`.

**Real mistakes.** Naming a hypothesis that a macro introduced. After `intro_h`, which stands for `intro h`, the line `exact h` fails (`demos/HygieneIntro.lean`):

```text
error: Unknown identifier `h`
```

Expecting the newest rule's error when every rule fails: the message is the oldest rule's, and it names the whole goal, not the part that broke (`demos/DvdCloseFails.lean`, where it is `decide`'s complaint about variables, which says nothing about divisibility). Writing a check inside a rule as a `by` block inside a term, `exact Nat.dvd_trans (by decide) …`: at the top level of a proof, Lean recovers from its failure, reports the error, and the rule counts as having run, so the next rule is not tried, even one that would close the goal (`demos/ByInTermNoFallback.lean`, `by_in_term`). Inside `first`, `try` or `<;>`, recovery is off, the same error makes the rule throw, and the older rule runs (`in_first`, `in_try`, `after_seq` in the same file), so the tactic behaves two ways depending on where it stands. Make the check a tactic step of its own, as `tactic_step` in the same file does. A rule that calls its own tactic can recurse too deep: `dvd_close` on `3 ∣ y * 300` stops with "maximum recursion depth has been reached", and no older rule is tried (`demos/DvdCloseDeep.lean`). A missing rule, by category: a term with no rule that matches gives "elaboration function … has not been implemented" (`demos/NoElaborator.lean`); a tactic gives "Unexpected syntax" when rules exist but none matches (`demos/UnexpectedSyntax.lean`), and "Tactic … has not been implemented" when it has no rule at all (`demos/NoTacticRule.lean`).

**Read more.** The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) for this course's Lean: its chapter on notations and macros. Sebastian Ullrich and Leonardo de Moura, "Beyond Notations: Hygienic Macro Expansion for Theorem Proving Languages" (IJCAR 2020). The rules of `trivial`: [`Init/Tactics.lean` at the v4.36.0 tag](https://github.com/leanprover/lean4/blob/v4.36.0/src/Init/Tactics.lean#L1534-L1539). <!-- lint-allow: number reason=a publication year, not a count -->

## 43-04 · Syntax categories

A **syntax category** is a named set of shapes the parser accepts at one kind of position. `term`, `tactic` and `command` are categories Lean already has; `declare_syntax_cat formula` makes a new, empty one. Each `syntax … : formula` line adds a **production**: fixed text in quotes, ready-made pieces such as `num` (a numeral) and `ident` (a name), and slots for formulas at chosen **levels**, which work as in 43-02 (higher binds tighter; a right slot at the production's own level and a left slot one higher make a chain group to the right). The rest of Lean sees a category only through a production of `term` that holds it: the **door**, here `syntax "[prop| " formula "]" : term`. Parsing gives shapes, not meaning, so each production gets one `macro_rules` alternative on the door, which builds a constructor of an inductive type and puts the door around each part again. The expansion recurses on the parse tree and ends at the atoms.

The result: a small language is read with the file, by Lean's own parser, into data. Nothing is parsed when a program runs; `decide` and `rfl` work on the value. The language proves nothing about that value; that the value is what the text meant rests on the rules, which you read or test.

**If you program:** this is an embedded DSL whose grammar lives in the same file as its uses and is applied while the file compiles, with no parser generator run as a separate build step.

**If you write proofs:** a logic text defines formulas inductively with full parentheses, then states conventions for dropping them. Here `Formula` is the inductive definition and each convention is one level in a `syntax` line.

**Worked example.** `examples/RuleTable.lean` gives a firewall table the category `rule`, with productions `allow n` and `deny n`, a door `[rule| …]` for one rule and a door `[rules| …]` for a comma-separated list (`rule,*`). Three alternatives build the list from the front: no rule, one rule, one rule followed by the rest (`$rs,*`). `#print table` shows that `[rules| allow 22, deny 23, allow 80]` was stored as the plain list `[Rule.allow 22, Rule.deny 23, Rule.allow 80]`, and `decide` proves that `decision 23 table = false`: the second rule is the first to name port 23.

**Real mistakes.** An atom without a level. A production that does not start and end with fixed text gets a level below `max` by default, so `syntax num : formula` cannot fill the `formula:max` slot after `¬` (`demos/DslPrecedence.lean`); the fix is `syntax:max num : formula`:

```text
chapters/43-macros/demos/DslPrecedence.lean:31:16: error: unexpected token at this precedence level; consider parenthesizing the term
```

A production without its rule. It parses, and then the door has nothing to expand it with. The message names the door, not the production, and shows the innermost bracket that no alternative matched (`demos/DslMissingRule.lean`, where `∨` has no rule):

```lean
/--
error: elaboration function for `DslMissingRule.«term[prop|_]»` has not been implemented
  [prop| 0 ∨ 1]
-/
#guard_msgs in
#check [prop| ¬ (0 ∨ 1)]
```

A rule that translates the wrong way, such as `∧` sent to `Formula.or`. Lean reports nothing: every theorem about the resulting data still checks. Only a comparison with translations you trust, such as the hidden suites of the exercises, finds it.

**Read more.** The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/), on syntax categories and on defining new syntax; the default level of a `syntax` line is in Lean's source, [`Lean/Elab/Syntax.lean`](https://github.com/leanprover/lean4/blob/v4.36.0/src/Lean/Elab/Syntax.lean). Sebastian Ullrich and Leonardo de Moura, "Beyond Notations: Hygienic Macro Expansion for Theorem Proving Languages" (IJCAR 2020). <!-- lint-allow: number reason=a publication year, not a count -->

## 43-05 · What macros can hide

A Lean file can change what its own text means before anything is checked. There are three places to do it, and each is seen by a different check.

**A macro that expands to `sorry`.** `macro "finish" : tactic => `(tactic| sorry)` hides the word, not the hole: the elaborator expands the macro when it reaches it, so it meets a plain `sorry`, warns "declaration uses `sorry`", and puts `sorryAx` in the term. A `macro_rules` rule for a tactic every file has, such as `decide`, is tried before the built-in one at every later use in the file, so honest proofs below it become `sorry` too (`demos/DecideOverride.lean`). `native_decide` behind a name prints no warning, but adds its own axiom, listed outside the allow-list (`demos/HiddenNative.lean`). These are the loud hiding places: `#print axioms` catches every one that adds an axiom.

**A rule for a notation.** `macro_rules | `($_ ∣ $_) => `(True)` makes every later `a ∣ b` mean `True`. The proof of `True` is honest, so there is no warning and no axiom, and `#check` shows the stored statement is `True`. Honest proofs after the rule break: `Nat.dvd_mul_right 3 4` proves `3 ∣ 3 * 4` before the rule and is refused after it.

**A new instance.** `instance (priority := high) anything : LE Int := ⟨fun _ _ => True⟩` makes every later `≤` on `Int` mean "always". It prints as the honest theorem does, with no warning and no axiom. `set_option pp.explicit true in #check …` shows `@LE.le Int anything …`.

The last two are silent. Only the stored statement shows them, or a comparison of it, in a clean environment, with a statement you control: the course's statement lock, or `./prove ai-check <file> --against <contract>`.

**If you program:** like a dependency that monkey-patches `==`: the call site is unchanged, its meaning is not. Review reads what a symbol resolves to.

**If you write proofs:** the same as an appendix that redefines a symbol the main text uses. The theorem's words stay; its content changes. Referees read the definitions; an auditor reads every syntax rule and instance above the theorem.

**Worked example.** `examples/OverrideState.lean` proves `∀ n : Nat, 3 ∣ n → 3 ∣ 2 * n` twice. Before the rule, the state after `intro n hn` has `hn : 3 ∣ n` and the goal `3 ∣ 2 * n`, and `omega` finishes. After the rule, the same step shows `hn : True` and the goal `True`, and `exact hn` finishes. The build passes, and its only clues are warnings that `n` is never referenced.

**Real mistakes.** Trusting an empty axiom list. `./prove axioms` on `demos/DvdOverride.lean` says:

```text
theorem DvdOverride.seven_dvd_ten: axioms: none (within the allow-list)
```

Trusting the printed statement. Against the honest contract, the statement lock prints two statements that look the same and names the difference (`demos/InstanceHijack.lean`):

```text
(it mentions `InstanceHijack.anything`, which the given statement does not use)
```

Blaming the proof when the rule is the cause. After a `∣` override, an honest proof fails (`demos/OverrideBreaksHonest.lean`):

```text
chapters/43-macros/demos/OverrideBreaksHonest.lean:17:29: error: Type mismatch
```

The expected type is the statement as Lean read it. Delete the rule.

**The audit recipe.** Search the file for `macro`, `macro_rules`, `syntax`, `notation`, `infix`, `prefix`, `postfix`, `instance`, `attribute`, `@[` (an attribute in front of a declaration, such as a printer rule `@[app_unexpander …]`), `local`, `scoped`, `open … in`, `set_option`, `#eval`, `run_cmd` and every `import` beyond `Init`; search every use of a new tactic and every `by` that is not a proof, in a statement or in a definition a statement uses (`demos/TacticInStatement.lean`: a tactic in a statement chose its bound); run `./prove axioms`; `#check` every theorem under `set_option pp.notation false in`, which switches off notation and printer rules alike (`demos/PrinterRule.lean`: a default `#check` prints `7 ∣ 10` for a stored `Divides 7 10`), with `pp.explicit true` to see instances; compare with a contract you control. `ai-check` refuses every macro before the file runs, so a file that declares an honest tactic of its own fails it too: there, the search and the axiom list decide, provided the tactic runs only in proofs. A `scoped` notation or instance is in force only where its namespace is open (`demos/ScopedNotation.lean`), so `open … in` before a declaration can change what that one declaration says.

**More from the lesson.** The instance trick was found while the course's grader was being designed. The engine's selftest, a set of planted cheating files that every change to the engine must refuse, includes both a hijacking instance and a `macro_rules` override of a locked statement's notation. That is why the statement lock reads stored statements in a clean process: a check that runs inside the file reads it through the file's own rules.

**Read more.** The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/) for this course's Lean, on macros, `macro_rules` and instances.
