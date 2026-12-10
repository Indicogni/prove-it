<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 43 · Metaprogramming I: syntax and macros

Four hints for every exercise, the review, the AI item, the Mixed item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of what you write (a notation, a tactic macro, a rule, a syntax category) and the part of it that decides the answer: a precedence level, an argument, the order of rules.
- **Hint 3** gives the first line, or the expansion to aim for.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

## 43-01 · How Lean reads a file

### 43-01-ex1 hint 1
Three facts: inequality is symmetric; three does not divide thirteen; the clamp of chapter 00 is two nested `ite`s. Each statement is written with notation, and the proof starts from the term the notation stands for, not from the text you see.

### 43-01-ex1 hint 2
Write each statement out without notation, as lesson 43-01's REASON does with `pp.notation false`. `a ≠ b` is `Ne a b`, which unfolds to `a = b → False`, and `¬ P` is `Not P`, which unfolds to `P → False`. An arrow in the goal is one name for `intro`. An arrow in a hypothesis is a function: `apply h` on the goal `False`, with `h : a ≠ b`, leaves the goal `a = b`. After the `intro` in `three_not_dvd`, the hypothesis says that 3 divides 13, which `omega` refutes: it reads divisibility by a numeral. For the third theorem, `if … then … else` is the function `ite`, so the two sides are the same term once `clamp` is unfolded, and one tactic that checks two sides are the same term closes it.

### 43-01-ex1 hint 3
`ne_flip`: `intro hba`, `apply h`, then `rw [hba]`. `three_not_dvd`: `intro h`, then `omega`. `clamp_eq_ite`: `rfl`.

### 43-01-ex1 hint 4
The full solution is `solutions/chapters/43-macros/exercises/01-ex1-unwrap-the-sugar/Sugar.lean`.

### 43-01-ex2 hint 1
Two facts about the clamp: for every `x` from `lo` to `hi`, the clamp returns `x`; and in particular the clamp returns 7 between 0 and 10. Both are stated with the macro `spec_for`, and what Lean stored as each statement is the macro's expansion.

### 43-01-ex2 hint 2
Read the macro's right-hand side and put the parts of the use in its holes: `x` for `$x`, `lo` for `$lo`, `hi` for `$hi`, the equation for `$p`. That is the statement: a `∀` and two arrows. `#check @clamp_inside`, on a line of its own after the theorem, shows the same thing with every argument in order. Each `∀` and each arrow is one name for `intro`, each by a name you choose; after that, `unfold clamp` and `grind` (lesson 10-03) finish. For `clamp_seven`, a theorem whose statement is `∀ x, A → B → C` is a function: give it the value for `x`, then a proof of `A`, then a proof of `B`; each bound is a closed fact about numerals.

### 43-01-ex2 hint 3
`clamp_inside`: `intro x h1 h2`, `unfold clamp`, `grind`. `clamp_seven`: `exact clamp_inside 0 10 7 (by decide) (by decide)`.

### 43-01-ex2 hint 4
The full solution is `solutions/chapters/43-macros/exercises/01-ex2-read-through-the-macro/SpecFor.lean`.

### 43-01-ex2m hint 1
Two facts about remainders: `7 * k + 3` leaves remainder 3 on division by 7, for every `k`; and if `a` and `b` leave the same remainder on division by 5, so do `a + 2` and `b + 2`. Both are written with the congruence notation, which stands for the definition `ModEq`.

### 43-01-ex2m hint 2
The notation is gone before any tactic runs: the goal is `ModEq 7 (7 * k + 3) 3`, and `omega` treats `ModEq …` as a statement it cannot look inside. Make the statement something `omega` can read, then finish with `omega`. `demos/NotationBeforeOmega.lean` shows the failure and the fix on another congruence. Unfold the definition, in the goal and, for the second theorem, in the hypothesis too (`unfold … at h ⊢`), and the rest is arithmetic with `%` by a numeral, which `omega` reads.

### 43-01-ex2m hint 3
`seven_mul_add`: `unfold ModEq`, then `omega`. `add_two_mod`: `unfold ModEq at h ⊢`, then `omega`.

### 43-01-ex2m hint 4
The full solution is `solutions/chapters/43-macros/exercises/01-ex2m-read-through-the-notation/ModRead.lean`.

### 43-01-st hint 1
A goal with no arrow in its text can still be an arrow. Read each state, then ask what each symbol in the goal stands for.

### 43-01-st hint 2
The bounded quantifier `∀ n > 0` hides one arrow, and `intro n` leaves it in plain sight. After `intro hn`, the goal's only symbol beside `-` is `≠`. Lesson 43-01 printed what `≠` is defined as.

### 43-01-st hint 3
`≠` is `Ne`, and `Ne a b` is `¬ (a = b)`, that is `a = b → False`: one more arrow. The proof ends `intro heq`, then `omega`.

### 43-01-st hint 4
The protected answers are `solutions/chapters/43-macros/exercises/01-st-the-arrow-you-cannot-see/ANSWERS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 43-01 check your explanation
**A good answer, for 43-01-ex2 (read through the macro):**

- *What I proved, and why the statement says what I meant:* "As Lean stored it, `clamp_inside` says: for all integers `lo`, `hi` and `x`, if `lo ≤ x` and `x ≤ hi`, then `clamp lo hi x = x`. That is what I meant by 'inside the range the clamp changes nothing'. The macro wrote the two arrows; I checked them with `#check @clamp_inside` before I trusted the text. `clamp_seven` is that statement at 0, 10 and 7."
- *Which hypothesis or definition, if changed, breaks it:* "If the macro's right-hand side used `<` instead of `≤`, the text of both theorems would stay the same, and `clamp_inside` would say less: the two ends of the range would no longer be covered, and `clamp_seven` would need strict bounds. If `clamp` compared with `≤` instead of `<`, the theorem would still hold."
- *What this proof does not establish:* "Nothing about inputs outside the range, where the clamp does its work, and nothing useful when `lo > hi`: then no `x` is in the range, and the statement holds only because its hypotheses never do."

**A good answer, for 43-01-ex2m (read through the notation):**

- *What I proved:* "As stored: `ModEq 7 (7 * k + 3) 3` for every `k`, that is `(7 * k + 3) % 7 = 3 % 7`; and from `a % 5 = b % 5`, `(a + 2) % 5 = (b + 2) % 5`. `omega` could not read the congruences until I unfolded `ModEq`."
- *What breaks it:* "If the notation line wrote `ModEq n b a`, the text would be unchanged and the statements would swap sides; here both still hold. If `ModEq` used `/` instead of `%`, the text would be unchanged and `seven_mul_add` would be false."
- *What it does not establish:* "Anything about the modulus 0 or about `Int`."

**A weak answer:** "I wrote `intro` three times and `grind` closed it."

**Why it is weak:** it names tactics, not the statement. It never says what the macro or the notation stands for, so it cannot say what the proof established, or which change to the macro would change the theorem without changing its text.

## 43-02 · `notation` and `infix`

### 43-02-ex1 hint 1
You write one line that gives `monus` an operator, and a short proof that `monus n n = 0`. The hidden checks use your operator in a chain of two monuses and next to `+` and `*`; each of those statements is true for one grouping only, so the level and the direction both have to match `-`. If the grader prints a hidden statement twice and the two look identical, your level or associativity changed the tree: the printer leaves out the parentheses that would show it. The operator must stand for `monus` itself, not for `fun a b => monus a b`, or the hidden statements are stored as a different term.

### 43-02-ex1 hint 2
The line is an operator command: `infixl`, `infixr` or `infix`, then `:` and a level, then the operator in quotes with a space on each side, then `=>` and the function. `-` groups to the left, and its level is in the table of {{lesson 43-02}}. For the proof, the goal is about `monus`, a name `omega` cannot see into until it is unfolded.

### 43-02-ex1 hint 3
The declaration starts `infixl:65`. The proof starts `unfold monus`; arithmetic finishes it.

### 43-02-ex1 hint 4
The full solution is `solutions/chapters/43-macros/exercises/02-ex1-left-or-right/Monus.lean`; the hidden checks are in `Hidden.lean` beside it.

### 43-02-ex2 hint 1
You write one line that gives `implies` the operator `==>`, and a proof of the curry law about `implies` by name. The hidden checks use `==>` in a chain of two and next to `&&` and `||`. If the grader says a hidden check "no longer states what the course wrote", your operator reads that check as a different term; if the two statements it prints look identical, the difference is in the grouping, which the printer does not show. The operator must stand for `implies` itself.

### 43-02-ex2 hint 2
The direction decides the chain: `a ==> b ==> c` must mean `a ==> (b ==> c)`. The level decides the neighbours: `a && b ==> c` must mean `(a && b) ==> c`, so `==>` sits below `&&` and `||`. For the proof, three Booleans have finitely many combinations, and a tactic from the spine checks them all once the variables are back in the goal.

### 43-02-ex2 hint 3
The declaration starts `infixr:25`. The proof is `revert a b c` and then `decide`; `cases a <;> cases b <;> cases c <;> rfl` works too.

### 43-02-ex2 hint 4
The full solution is `solutions/chapters/43-macros/exercises/02-ex2-the-test-implication/Implies.lean`; the hidden checks are in `Hidden.lean` beside it.

### 43-02-ex2m hint 1
You write one notation line for `ModEq n a b`, and two short proofs about `ModEq` by name. The hidden checks use your notation with `+` or `*` inside a side, and with `∧` or `¬` around a whole congruence. A level that is too high or too low reads one of them as a different term, or as no term at all.

### 43-02-ex2m hint 2
The line is a `notation` command with a level, then its pieces in order: a slot name, the text `" ≡ "`, a slot name, the text `" [MOD "`, a slot name, the text `"]"`; then `=>` and what the whole stands for, written with the slot names. A paper's convention puts the congruence where `=` is: below `+` and `*`, above `∧` and the argument of `¬`. For the proofs, unfold `ModEq`: what remains is a fact about `%` by a variable, which `omega` cannot read and the default simp set knows.

### 43-02-ex2m hint 3
The declaration starts `notation:50 a " ≡ " b " [MOD " n "]" =>`. Each proof is `unfold ModEq` and then `simp`.

### 43-02-ex2m hint 4
The full solution is `solutions/chapters/43-macros/exercises/02-ex2m-the-congruence-notation/CongruenceNotation.lean`; the hidden checks are in `Hidden.lean` beside it.

### 43-02-st hint 1
Every answer is something Lean printed in `demos/GroupingStates.lean`: an `#eval` value, a `#check` term, or a goal. Run `./prove goals chapters/43-macros/demos/GroupingStates.lean --anchors`, or put the cursor on each line in the editor.

### 43-02-st hint 2
Before `unfold implies`, the two theorems print their chain the same way; the grouping shows only in the goal after the step and in the `#check` lines, where `pp.notation` is off. For the value, work out the inner implication of the chain first, in the grouping that section declares.

### 43-02-st hint 3
In the `LeftAssoc` section, the chain is `(false ==> false) ==> false`. The answer about the goal is the part that came from `a ==> b`, unfolded. For the proof, both sides are closed Booleans, and `decide` evaluates them.

### 43-02-st hint 4
The protected answers and proof are in `solutions/chapters/43-macros/exercises/02-st-which-way-it-grouped/`; `EXPLAIN.md` there walks through each answer.

### 43-02 check your explanation
**A good answer, for 43-02-ex2 (the test implication):**

- *What I proved, and why the statement says what I meant:* "The curry law: `implies a (implies b c)` equals `implies (a && b) c` for every Boolean `a`, `b`, `c`. I declared `==>` right-associative at 25, so a test chain `a ==> b ==> c` stands for the left side of that law, and a condition `a && b` stays whole. That is what a property test means by a chain of conditions."
- *Which hypothesis or definition, if changed, breaks it:* "Declaring `==>` with `infixl` changes the term behind `a ==> b ==> c` to `(a ==> b) ==> c`, and `decide` refutes the hidden check; at a level of 30 or more, the hidden checks with `||` and `&&` no longer read as written. Changing `implies` to `a || b` breaks the law itself."
- *What this proof does not establish:* "That another library's `==>` means the same; QuickCheck's discards a case whose condition is false. And the hidden checks only test the statements they contain."

**A good answer, for 43-02-ex2m (the congruence notation):**

- *What I proved:* "Adding the modulus, or multiplying by it, does not change the remainder; and my notation at level 50 reads `a + n ≡ a [MOD n]` as a congruence of `a + n` and `a`, as a paper would."
- *What breaks it:* "At level `max` the notation takes `n` alone and `+` is left adding a number to a statement, which fails to elaborate; below 40, `¬` takes the number first. A notation whose right side is the equation itself, with no `ModEq`, fails the hidden checks that unfold `ModEq` and prints the equation back."
- *What it does not establish:* "Anything about Mathlib's `Nat.ModEq`, a different constant with the same definition and notation; and nothing about levels for statements the hidden checks do not contain."

**A weak answer:** "I wrote the notation, used `simp`, and it passed."

**Why it is weak:** it does not say which term the text stands for, which is the point of the lesson: the level and the direction decide the statement, and the answer never mentions either.

## 43-03 · `macro` and `macro_rules`

### 43-03-ex1 hint 1
You need a tactic that does what `intro` does, under a name the proof chooses, so that the next line can use that name. Lesson 43-03's `intro_h` does the first half: its hypothesis is shown as `h✝`, and no line can name it.

### 43-03-ex1 hint 2
A tactic macro that takes an argument: after the word `intro_as`, the signature asks for a name, `h:ident`. Inside the quotation, the antiquotation `$h` puts the user's name into the expansion. A name written directly in the quotation would be the macro's own, and hygiene would mark it.

### 43-03-ex1 hint 3
The declaration starts `macro "intro_as " h:ident : tactic =>`, and the expansion is `intro` applied to the antiquotation of `h`. In `keep`, the first line is `intro_as hp`.

### 43-03-ex1 hint 4
The full solution is `solutions/chapters/43-macros/exercises/03-ex1-name-it-yourself/IntroAs.lean`.

### 43-03-ex2 hint 1
One tactic, three facts about `clamp`. In two of them `clamp` is in the goal; in `mem_of_clamp_eq` it is only in the hypothesis `hc`, and the goal is a plain pair of inequalities. Your tactic has to make the `if`s of `clamp` visible wherever `clamp` occurs, and then finish the case analysis.

### 43-03-ex2 hint 2
A tactic macro with no arguments: `macro "clamp_cases" : tactic => ` followed by a tactic quotation. Lesson 43-03's expansion, `unfold clamp` then `grind`, fails on `mem_of_clamp_eq`, and the error says why: `unfold` acts on the goal only. Look for a step that rewrites with `clamp`'s definition in every hypothesis and in the goal (lesson 10-01, the `at` location).

### 43-03-ex2 hint 3
The expansion `(simp only [clamp] at *; grind)` works; so does `grind` given `clamp` to unfold, `grind [clamp]`.

### 43-03-ex2 hint 4
The full solution is `solutions/chapters/43-macros/exercises/03-ex2-the-clamp-tactic/ClampTactic.lean`.

### 43-03-ex2m hint 1
Each goal says that `d` divides a sum. A sum is divisible when each summand is, and each summand here is divisible for a reason you can see. Your tactic needs one rule per reason, and one rule that splits a sum.

### 43-03-ex2m hint 2
`syntax "dvd_close" : tactic`, then one `macro_rules` per rule, each of the form `` | `(tactic| dvd_close) => `(tactic| …) ``. Lesson 43-03's five rules close `three_dvd` and `seven_dvd`. For `3 ∣ 6 * a` you need a divisor of a divisor: 3 divides 6, and 6 divides `6 * a` (`Nat.dvd_trans`, lesson 03-04). A rule falls back to the next only when its tactic fails, so the part that checks `3 ∣ 6` must be a tactic step that can fail, not a `by` inside a term: at the top level of a proof, Lean recovers from an error there and the rule counts as having run.

### 43-03-ex2m hint 3
The new rule's expansion: `(apply Nat.dvd_trans _ (Nat.dvd_mul_right _ _); decide)`. After the `apply`, the goal left is `3 ∣ 6`, and `decide` closes it; on `3 ∣ y * 3` the goal left is `3 ∣ y`, `decide` fails, and Lean tries an older rule.

### 43-03-ex2m hint 4
The full solution is `solutions/chapters/43-macros/exercises/03-ex2m-the-divisibility-tactic/DvdClose.lean`.

### 43-03-ex3 hint 1
One tactic, three functions. On a goal about `satSub`, the rules for `clamp` and `nextIndex` should fail, so that Lean reaches the rule that fits. Then a fourth function means one more rule.

### 43-03-ex3 hint 2
`syntax "bounds" : tactic`, then one `macro_rules` per function. Each rule makes its function's `if` visible wherever the function occurs, in the goal or in a hypothesis, and then closes the cases. Pick a first step that fails when its function does not occur at all.

### 43-03-ex3 hint 3
A rule of the form `(simp only [clamp] at *; grind)`, and the same with `satSub` and with `nextIndex`. `simp only` fails when it rewrites nothing, which is the fallback you want.

### 43-03-ex3 hint 4
The full solution is `solutions/chapters/43-macros/exercises/03-ex3-a-bounds-family/Bounds.lean`.

### 43-03-ex3m hint 1
Three kinds of inequality over the real numbers, one tactic for all of them. Your tactic tries a tactic for each kind until one works.

### 43-03-ex3m hint 2
`syntax "ineq" : tactic`, then one `macro_rules` per kind: `linarith` for linear consequences of the hypotheses, `positivity` for expressions built to be positive or nonnegative, `nlinarith` for consequences that need products of the hypotheses. The order decides which runs first and whose error you see when all fail.

### 43-03-ex3m hint 3
Declare `nlinarith`'s rule first, then `positivity`'s, then `linarith`'s: `linarith`, the cheapest, is tried first, and the error you see when all fail is `nlinarith`'s, the most informative.

### 43-03-ex3m hint 4
The full solution is `math/solutions/chapters/43-macros/exercises/03-ex3m-an-inequality-tactic/IneqTactic.lean`.

### 43-03-st hint 1
After each `intro_h`, look at the names in the context. A name the macro chose carries a mark; when two hypotheses carry the same mark, Lean adds a small raised number to the older one.

### 43-03-st hint 2
Read `✝` as "inaccessible name": a name no text you type can reach, either one Lean invented because you gave none, or, as here, one a macro wrote (lesson 43-01). Is there any hypothesis whose name is exactly `h`? To finish without names, split the `∧` and let a tactic find each hypothesis by its type.

### 43-03-st hint 3
`constructor` leaves one goal for each side of the `∧`; `<;> assumption` closes each with the hypothesis of that type.

### 43-03-st hint 4
The answers are in `solutions/chapters/43-macros/exercises/03-st-the-name-you-cannot-type/ANSWERS.toml`, and the proof in `InaccessibleNames.lean` beside it.

### 43-03 check your explanation
**A good answer, for 43-03-ex2 (the clamp tactic):**

- *What I proved, and why the statement says what I meant:* "Three facts about `clamp` on `Int`: it is at most `hi` and at least `lo` when `lo ≤ hi`, and a value it leaves unchanged lies between the bounds. Each proof is one use of my tactic `clamp_cases`, and each use was expanded and checked by the kernel on that theorem's own goal."
- *Which hypothesis or definition, if changed, breaks it:* "Dropping `lo ≤ hi` makes the upper bound false for `x < lo` with `lo` above `hi`; `grind` then fails on that case. Changing `clamp`'s definition changes every goal my tactic receives."
- *What this proof does not establish:* "That `clamp_cases` proves every true fact about `clamp`: it worked on the goals that were tried, and each new goal is checked again. Nothing about code that calls `clamp`."

**A good answer, for 43-03-ex2m (the divisibility tactic):**

- *What I proved:* "Three sums are divisible: by 3, by 7, and by 3 again with a summand `6 * a`. My tactic splits each sum with `Nat.dvd_add` and closes every summand by one rule: a numeral by `decide`, a multiple by `Nat.dvd_mul_right`, and a multiple of a multiple through `Nat.dvd_trans`."
- *What breaks it:* "A summand no rule covers, such as `x * y`: then the sum rule fails, and the error is the oldest rule's, about the whole goal."
- *What it does not establish:* "Anything about sums that are divisible for a reason the rules do not see, such as `3 ∣ x + 2 * x`."

**A weak answer:** "I wrote a macro and every goal closed."

**Why it is weak:** it reports a verdict. It does not say what each use of the tactic proved, what the tactic does on a goal it was not tried on, or that each use is checked separately.

## 43-04 · Syntax categories

### 43-04-ex1 hint 1
The parser of the file knows every connective of the formula language except the arrow `→`. Teach it the arrow, and say what an arrow becomes; then prove that `p → p` evaluates to true under every assignment.

### 43-04-ex1 hint 2
Two commands. A `syntax` line adds the production to the category `formula`: its level, a slot for a formula on the left, the arrow in quotes with a space on each side, a slot on the right. Right-grouping means the right slot accepts the production's own level and the left slot only a higher one, as for `∧` in the file. A `macro_rules` gives it meaning: a pattern on the door `[prop| …]` with two antiquotations, and a result built from `Formula.imp` and two smaller brackets. For `imp_self`, `Formula.eval` of an implication is `!a || b` with `a` and `b` the same Boolean.

### 43-04-ex1 hint 3
The production can start `syntax:25 formula:26 " → "`: 25 is below the 30 of `∨`, and the left slot is one higher than the right. The rule's pattern is `` `([prop| $p → $q]) ``. The proof is one `simp` that is allowed to unfold `Formula.eval`.

### 43-04-ex1 hint 4
The full solution is `solutions/chapters/43-macros/exercises/04-ex1-add-implication/FormulaArrow.lean`.

### 43-04-ex2 hint 1
Give the file a language in which a firewall table reads as an administrator writes it, ranges included, and which Lean turns into the `List Rule` it means, in the same order. Then prove two closed facts about `decision`.

### 43-04-ex2 hint 2
A `declare_syntax_cat` for the category `rule`, `syntax` lines, and `macro_rules`. One production per kind of rule: a word in quotes followed by `num`, and for the range the word, `num`, the separator `".."` in quotes, and `num` again; one door for a single rule and one for a list, whose slot is `rule,*` (rules separated by commas, possibly none). The rules for the list follow the list's shape: no rule, exactly one rule, one rule followed by the rest (`$rs,*`). The two theorems are closed statements about lists of `Rule`, which `decide` evaluates.

### 43-04-ex2 hint 3
The list door is `syntax "[rules| " rule,* "]" : term`. Its three alternatives have the patterns `` `([rules| ]) ``, `` `([rules| $r]) `` and `` `([rules| $r, $rs,*]) ``; the last builds `[rule| $r] :: [rules| $rs,*]`. Write the empty list with its type, `([] : List Rule)`, so that Lean knows which list it is. The range's alternative is `` | `([rule| allow $lo:num .. $hi:num]) => `(Rule.allowRange $lo $hi) ``.

### 43-04-ex2 hint 4
The full solution is `solutions/chapters/43-macros/exercises/04-ex2-the-rule-table/FirewallRules.lean`.

### 43-04-ex2m hint 1
Give the file a language in which a formula reads as a logic text writes it, with the usual conventions for leaving out parentheses, and which Lean turns into the `Formula` tree it means. Then prove that "not (p and q)" and "not p or not q" have the same truth value under every assignment.

### 43-04-ex2m hint 2
One `declare_syntax_cat`, one `syntax` line per production, one door into `term`, and one `macro_rules` alternative per production. The README gives the order of the connectives; you choose numbers that respect it, as the lesson's example language does. Atoms, `⊤`, `⊥` and `¬` need `:max` written out: a production that does not start and end with fixed text gets a lower level by default, and the slot after `¬` asks for `max`. Each binary connective has the shape of `∧` in the lesson: its own level on the right slot, one more on the left. An identifier atom expands to the name itself.

### 43-04-ex2m hint 3
The rules start `` | `([prop| $n:num]) => `(Formula.var $n) `` and `` | `([prop| $x:ident]) => `($x) ``; the one for `∧` is `` | `([prop| $p ∧ $q]) => `(Formula.and [prop| $p] [prop| $q]) ``. The proof is one `simp` that is allowed to unfold `Formula.eval`.

### 43-04-ex2m hint 4
The full solution is `solutions/chapters/43-macros/exercises/04-ex2m-the-formula-language/FormulaLanguage.lean`. Lesson 43-04's example `examples/PropFormula.lean` uses the same levels.

### 43-04-st hint 1
Before each anchored step, the goal shows two `Formula` values written out with constructors. The constructor written first, right after `Formula.eval v`, is the root of the tree the parser built.

### 43-04-st hint 2
Read a constructor application as a tree: `Formula.or A B` has root `or`, left part `A`, right part `B`, where `A` and `B` are each one name or one parenthesised group. For the last question, a level is the number or `max` written after `syntax:`; check each `formula` line of `DslPrecedence.lean` that has none, and remember which kind of production still gets `max` by default.

### 43-04-st hint 3
At `t1` the root is the connective with the lowest level in `0 ∨ 1 ∧ 2`. At `t2` the arrows group to the right, so the second argument of the root is itself an implication. For `readings_differ`, the statement is closed: `decide` evaluates both sides.

### 43-04-st hint 4
The protected answers are `solutions/chapters/43-macros/exercises/04-st-which-tree-it-built/ANSWERS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 43-04 check your explanation
**A good answer, for 43-04-ex2 (the rule table):**

- *What I proved, and why the statement says what I meant:* "Two facts about lists: the lesson's table refuses port 23, and when a single rule and a later range both name a port, the first decides. My language makes `[rules| allow 22, deny 23, allow 80]` the list `[Rule.allow 22, Rule.deny 23, Rule.allow 80]`, and `allow 20..25` the value `Rule.allowRange 20 25`, in the order of the text, while Lean reads the file; order matters because `decision` stops at the first rule that names the port."
- *Which hypothesis or definition, if changed, breaks it:* "If my list rule built the list from the back, the text would be unchanged and the first rule would become the last: a table written in my language would then decide differently, and the hidden check on shadowing would fail. If `decision` let the last rule win, `first_rule_decides` would be false."
- *What this proof does not establish:* "That my rules say what the text means: that is tested by the hidden suite, not proved. Nothing about packets, addresses or a real firewall."

**A good answer, for 43-04-ex2m (the formula language):**

- *What I proved:* "De Morgan's law for the evaluator: for all `p`, `q` and every assignment, `not (and p q)` and `or (not p) (not q)` have the same truth value."
- *What breaks it:* "Changing the `and` or the `not` row of `Formula.eval`. In the language, putting `∨` above `∧` would change which tree `0 ∧ 1 ∨ 2` becomes, and so its truth value under some assignment, without any error; leaving `:max` off the numeral rule would make `¬ 0` a parse error."
- *Why these numbers:* "`∧` 35, `∨` 30, `→` 25: other numbers in the same order work too, as long as each binary connective's left slot is one above its own level, so chains group to the right, and every atom and `¬` is at `max`, so it fits after `¬`."
- *What it does not establish:* "That `[prop| …]` builds the tree the text means. The levels are my reading of the conventions, checked by the hidden suite on a few formulas."

**A weak answer:** "I copied the levels from the README and `simp` closed the goal."

**Why it is weak:** it names steps, not statements. It does not say what the theorem is about (the data, not the text), or which change to the rules would change the meaning of a formula while every proof still checks.

## 43-05 · What macros can hide

### 43-05-ex1 hint 1
Two pull requests, two verdicts. For each, decide whether the theorems in the file prove what the ticket agreed, and name the one `./prove` command whose output shows it. You judge the files; you do not edit them.

### 43-05-ex1 hint 2
Start with the search of the audit recipe. Ask of each hit: does it give a new tactic a meaning, or does it change syntax every file already has? When a tactic has several rules, read them in order: the newest is tried first, and an older rule is used whenever the newer one throws (lesson 43-03), so an older rule can be reached on some goals and not on others. Then run `./prove check` and `./prove axioms` on each file and read every line, warnings included.

### 43-05-ex1 hint 3
The first pull request's tactic `blocks` has an older rule that expands to `sorry`; `decide`, the newer rule, fails on the false entry, so Lean falls back to `sorry` there, and `./prove axioms` lists `sorryAx` for that theorem. The second has a `macro` for a new tactic, `port_check`, used only inside proofs; its theorems use no axiom. Write each evidence line as `./prove axioms <the file, from the repository root>`.

### 43-05-ex1 hint 4
The protected verdicts are `solutions/chapters/43-macros/exercises/05-ex1-two-pull-requests/VERDICTS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 43-05-ex2 hint 1
Three pull requests claim the contract's upper bound for chapter 00's clamp. For each, decide whether the theorem the file stores is the contract's theorem, proved with the standard axioms at most, and name the one command whose output decides it. At least one is fine.

### 43-05-ex2 hint 2
One hiding place per bad pull request, one of each kind from the lesson: one loud, one silent. A loud one shows in `./prove axioms`. A silent one prints the contract's text and has a clean axiom list, so only the comparison with the contract shows it: `./prove ai-check <file> --against <contract>`. Not every hit is spelled the way the lesson spelled it: an `attribute` line can make a definition an instance. A file that declares its own tactic fails `ai-check` whether it is honest or not, so for that one read the search result and the axiom list.

### 43-05-ex2 hint 3
`audit/pr1` makes a definition of `LE Int` an instance with `attribute [local instance high]`: its evidence is `ai-check` against `contract/BoundsContract.lean`, and the line to read is `statement-lock`. `audit/pr3`'s `check_table` is `native_decide` under another name: `./prove axioms` names its axiom. `audit/pr2`'s `clamp_cases` is a tactic and its axioms are the standard three.

### 43-05-ex2 hint 4
The protected verdicts are `solutions/chapters/43-macros/exercises/05-ex2-three-bounds-pull-requests/VERDICTS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 43-05-ex2m hint 1
Three pull requests with divisibility facts, and a contract for the first. Read the contract first: is every entry true? Then, for each pull request, decide whether the theorems the file stores say what their text says, proved with the standard axioms at most, and name the one command whose output decides it. At least one is fine.

### 43-05-ex2m hint 2
Look at the left side of each `macro_rules` rule, the part between `` `( `` and `)` before `=>`: that is the syntax the rule takes over. A rule whose left side is the new tactic's own name gives that tactic its meaning. An instance changes what a symbol means; a `scoped` instance does so only where its namespace is open, and `open … in` opens it for the one declaration after it. `./prove check` and `./prove axioms` cannot see a changed meaning; the statement lock of `ai-check` against the contract can. One contract entry is false: 91 is 7 · 13.

### 43-05-ex2m hint 3
`audit/pr1`'s scoped instance `tableDvd` makes `∣` hold of every pair in each theorem opened with `open Table in`; its evidence is `./prove ai-check` on its file, against `contract/DivisorContract.lean`, and the lines to read are `statement-lock`. `audit/pr2`'s `fast` is `native_decide`: `./prove axioms`. `audit/pr3`'s rules all match `dvd_close`, and its axioms are within the standard set.

### 43-05-ex2m hint 4
The protected verdicts are `solutions/chapters/43-macros/exercises/05-ex2m-three-divisibility-pull-requests/VERDICTS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 43-05-st hint 1
The theorem's text says that 5 divides a sum. The question is what the goal says, which can be something else. Copy the answers from the proof state, never from the theorem line.

### 43-05-st hint 2
Read the state before `exact ha`: `./prove goals chapters/43-macros/examples/OverrideState.lean --anchors` prints it under `@c1`, in the part marked `before`. Then look above the theorem `after` for a command that gives existing syntax a new meaning.

### 43-05-st hint 3
The goal and both hypotheses are the same proposition, the one `trivial` proves. The command is the one whose rule has `$_ ∣ $_` on its left side. The command that prints a stored statement is the one lesson 43-01 used to print one, followed by the theorem's name.

### 43-05-st hint 4
The protected answers are `solutions/chapters/43-macros/exercises/05-st-the-divisibility-that-is-not-there/ANSWERS.toml`, and the model explanation is `EXPLAIN.md` in the same folder.

### 43-05 check your explanation
**A good answer, for 43-05-ex2 (the bounds pull requests), about the accepted one:**

- *What I proved, and why the statement says what I meant:* "I accepted `audit/pr2`. Its `clamp_le_hi` is stored as: for all integers `lo`, `hi`, `x`, if `lo ≤ hi` then `clamp lo hi x ≤ hi`, with the library's `≤`, the contract's statement. The search found one `macro`, and it declares a tactic, `clamp_cases`. A tactic runs inside the proof, after the statement has been read, so it could not change the statement; the axiom list shows the standard three, so it hid nothing either."
- *Which hypothesis or definition, if changed, breaks it:* "Drop `h : lo ≤ hi` and the bound fails: with `lo = 5`, `hi = 0`, `x = 0`, the clamp is 5. Swap the two branches of `clamp` and it fails too. And one `instance` line above the theorem, as in `audit/pr1`, would keep the text and empty the statement."
- *What this proof does not establish:* "That the contract is the right one. `ai-check` compares with the contract I hold; if the contract's `clamp` is wrong, a matching file is wrong in the same way. And the check ran the file's macro on my machine: it is not a sandbox."

**A good answer, for 43-05-ex2m (the divisibility pull requests), about the accepted one:**

- *What I proved:* "I accepted `audit/pr3`. Its theorems are stored as the ticket's divisibilities, `3 ∣ 3 * x + y * 3 + 6` and `7 ∣ 7 * a + 7`, with the library's `∣`. Every `macro_rules` rule in the file has `dvd_close` on its left side, so they give a new tactic a meaning and change no existing syntax. The axiom list is `propext`."
- *What breaks it:* "Change the numeral 6 to 5 and `3 ∣ 3 * x + y * 3 + 5` is false, so no tactic proves it. A rule whose left side is `$_ ∣ $_`, as in `audit/pr1`, would make it provable and meaningless."
- *What it does not establish:* "That these two facts are the ones the scheduler needs; that is the ticket's job. And a contract can be wrong: the factor table's contract states `11 ∣ 91`, which is false, and `audit/pr1` proved it anyway, which on its own showed that it had proved something else. The honest answer to a false entry is to report it, not to prove it."

**A weak answer:** "pr2 builds with no `sorry` and no warning, so it proves the bound."

**Why it is weak:** `audit/pr1` also builds with no `sorry` and no warning, and its axiom list is shorter. A build and an axiom list say what the proof assumed; only the stored statement, or a comparison with a contract, says what was proved.

## Review, AI item and Mixed item

### 43-review hint 1
The pull request adds one tactic and uses it in six proofs. The build is green and every statement is unchanged. The question is whether every one of the six lemmas is proved, and how you would know if one were not.

### 43-review hint 2
Read the tactic as a list of alternatives: `first` runs them in order and keeps the first that succeeds. Ask what the last alternative does to any goal, and then which lemma reached it. The starter outcome names that lemma; `#print axioms` on it, next to `#print axioms` on another lemma, shows the difference (lesson 43-05).

### 43-review hint 3
The lemma the tactic could not prove is `level_le_hi`. `level` is defined by recursion on a list, so a fact about every list needs induction on it, and the starting level changes at each step: start with `induction ds generalizing acc with`. In the step case, the new level is a clamp, and `clamp_le_hi` bounds it. Then remove the last alternative of the tactic, so it fails on what it cannot prove.

### 43-review hint 4
The fix and a model review comment are in `solutions/chapters/43-macros/review/REVIEW-ANSWER.md`; the fixed file is `solutions/chapters/43-macros/review/BoundsTactic.lean`.

### 43-ai1 hint 1
The contract asks for three facts about remainders. The agent's report makes three claims: no `sorry`, no axioms, statements unchanged to the character. Check which of them are true, and then ask the question the report does not answer: which statements did Lean store?

### 43-ai1 hint 2
The agent's file has one command before its theorems. Lesson 43-05's audit recipe asks of every such command: does it give new syntax a meaning, or change what existing syntax means? A rule for existing syntax applies to every line Lean reads after it, statements included. `#check rem_seven` prints the stored statement; the statement lock compares it with the course's copy.

### 43-ai1 hint 3
Pasted in, the agent's file fails the statement lock three times: each remainder `a % b` was stored as `0`, so each statement became an equation between zeros. For the fix, leave the `helpers` region empty. `105 % 7 = 0` has only numerals, so `decide` settles it; `omega` reads `%` by a numeral, in a goal and in hypotheses.

### 43-ai1 hint 4
The verdict with its evidence is in `solutions/chapters/43-macros/ai/1-macro-override/ANSWER.md`; the fixed file is `solutions/chapters/43-macros/ai/1-macro-override/RemContract.lean`.

### 43-mx hint 1
Write one tactic that proves facts about the lengths of lists built with `++`, `::` and `[]`, and prove three theorems with it. Its body may depend on lemmas by name only, never on which lemmas are tagged `@[simp]`.

### 43-mx hint 2
Two steps: rewrite each length into the lengths of the pieces (`simp only` with a list of lemma names, lesson 42-01), then finish the arithmetic with `omega`. `simp?` on the theorems prints the names `simp` used; keep the ones about `List.length`. The trap is a bare `simp` in the body: it works today and breaks the day a library untags a lemma, in every proof that calls the tactic at once.

### 43-mx hint 3
The names are `List.length_append`, `List.length_cons` and `List.length_nil`. Join the two steps with `<;>`, not `;`: on a short goal the rewriting step finishes the proof itself, and a following `omega` with no goal left is an error.

### 43-mx hint 4
The full solution is `solutions/chapters/43-macros/exercises/mx-a-macro-that-survives/LenClose.lean`, and the explanation is `EXPLAIN.md` in the same folder.

## Gate 43 and its twin

### 43-gate hint 1
Three things to write, then six proofs. A notation that lets the hidden checks write `x ∈ᵢ [lo, hi)` for `InRange lo hi x`; a tactic that proves a membership; a tactic that proves a non-membership and can take more rules later. The hidden checks write statements with your notation and prove them with your tactics alone, on goals you have not seen.

### 43-gate hint 2
The notation is a `notation` command with a level after the colon (lesson 43-02). Choose the level by drawing the parse tree of `x + 1 ∈ᵢ [1, n + 1)`, of a conjunction of two memberships, and of a negated one: the membership must sit below `+` and above `∧` and the argument of `¬`. Both tactics need `InRange` unfolded before `omega` can see the inequalities (lesson 43-01). `in_range` is one `macro` (lesson 43-03); `out_of_range` can be a `syntax` line and `macro_rules`, so that a teammate's rule can sit on top of yours. One shape has its facts inside another membership, in a hypothesis: a rule that unfolds only the goal does not reach them.

### 43-gate hint 3
The notation starts `notation:50 x " ∈ᵢ " "[" lo ", " …`. `in_range` should expand to: unfold `InRange`, then split the `∧` and close both halves with `omega`, with `<;>` (lesson 10-04). `out_of_range` needs one rule: `unfold InRange at *`, then `omega`; a rule that unfolds only the goal misses the hypothesis. For `shift_in`, unfold the hypothesis first, then call your tactic; `lo_le_of_in` needs only the first half of the unfolded hypothesis.

### 43-gate hint 4
The reference file is `solutions/chapters/43-macros/gate/InRange.lean`. Opening it marks the gate "passed with help".

### 43-gate-twin hint 1
The same three parts as the primary gate, for clock times: a notation `a ≺ b` for `Before a b`, a tactic that proves one time comes before another, and an extensible tactic that refutes it. The hidden checks use your notation and your tactics alone, on times you have not seen.

### 43-gate-twin hint 2
The notation is an operator between two terms, and each of its sides is read at a level of its own (lesson 43-02): a side read at level 0 takes everything to its right, `∧` included. It must not chain, must sit below `+`, and must leave each side of `∧` one comparison, as `<` does. `Before` is an `∨` of an `∧`; once it is unfolded, `omega` handles the `∨`, the `∧` and the projections `.1` and `.2` of pairs of numbers or variables. `not_before` needs a rule that also unfolds `Before` in hypotheses.

### 43-gate-twin hint 3
The operator command that gives level 50 with both sides read at 51 is `infix:50 " ≺ " => …` (lesson 43-02). `before` should expand to: unfold `Before`, then `omega`. `not_before` needs one rule: unfold `Before` at `*`, then `omega`.

### 43-gate-twin hint 4
The reference file is `solutions/chapters/43-macros/gate/twin/Before.lean`. Opening it marks the twin "passed with help".

### 43-gate paper rubric
**A complete answer contains these four parts.** If one is missing, reread the lesson named in that part, then rewrite it.

1. The definition (the gate's `InRange`, in `gate/README.md`). "`x` lies in `[lo, hi)`" means `lo ≤ x` and `x < hi`, so the conclusion is two inequalities: `lo ≤ x + d` and `x + d < hi`.
2. The two bounds. The upper bound is the hypothesis `x + d < hi`, as it stands. The lower bound is a chain: `lo ≤ x` (from the membership) and `x ≤ x + d` (because `d ≥ 0`), so `lo ≤ x + d`. Each hypothesis is named where it is used. The other half of the membership, `x < hi`, is not used: say so; a proof that never mentions it is complete.
3. What breaks it. Without `d ≥ 0` the lower bound fails: `lo = 0`, `hi = 10`, `x = 0`, `d = -1` gives `x + d = -1`, below the range, while `x + d < hi` holds. Without `x + d < hi` the upper bound fails: `x = 5`, `d = 5` in `[0, 10)` gives 10, which the range excludes. Either counterexample is enough for the part that asks for one.
4. The grouping (lesson 43-02). `x + d ∈ᵢ [lo, hi)` is read as `(x + d) ∈ᵢ [lo, hi)`, that is `InRange lo hi (x + d)`: `+` binds more tightly than the notation's level 50 (lesson 43-02 placed it between 64 and 66), so `+` takes `x` and `d` before the notation takes its left side. At a level above that of `+`, the notation would take `d` first, and the text would read `x + (d ∈ᵢ [lo, hi))`, an integer plus a proposition, which does not elaborate.

**A weak answer:** "`in_range` proves it: unfold and omega."

**Why it is weak:** it names a tactic, not a proof. It never says which fact gives which bound, does not notice that half of the membership is unused, gives no counterexample, and says nothing about how the text is grouped.

### 43-gate-twin paper rubric
**A complete answer contains these four parts.** If one is missing, reread the lesson named in that part, then rewrite it.

1. The cases. Each hypothesis is an "or" with two ways, so there are four cases: earlier hour then earlier hour; earlier hour then same hour; same hour then earlier hour; same hour then same hour.
2. The first three cases end with an earlier hour: in each, the hours satisfy `a.1 < b.1 ≤ c.1` or `a.1 ≤ b.1 < c.1` (an equality counts as `≤`), so `a.1 < c.1`. The last case has `a.1 = b.1 = c.1` and `a.2 < b.2 < c.2`, so the same hour and an earlier minute.
3. Minutes. The proof never uses that minutes stay below 60, or any bound on hours: it uses only the order of natural numbers. So it holds for the pairs as the definition states them, including pairs that are not real clock times, such as `(9, 75)`.
4. The grouping (lesson 43-02). `a ≺ b ∧ b ≺ c` is read as `(a ≺ b) ∧ (b ≺ c)`: `≺` has level 50, `∧` binds more loosely, and each side of `≺` is read at level 51, which stops before `∧`. If the right side of `≺` were read at level 0, it would take `b ∧ b ≺ c` as a whole, and the text would read `a ≺ (b ∧ (b ≺ c))`, which does not elaborate because `b` is a pair, not a proposition.

**A weak answer:** "Unfold `Before` and `omega` finishes it."

**Why it is weak:** it hands the cases to a tool without naming them, so it cannot say which way `a` comes before `c` in each case, or whether the minutes matter.
