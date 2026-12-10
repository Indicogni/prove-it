<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-43 Engine requests from the chapter 43 policy spike

Status: resolved 2026-12-09 (engine owner) (see the last section). Before: §1 and §2 are **escalated as release-blocking** (2026-12-08, chapter 43 fixer, round 1; see the last section): §1 blocks 43-04's items and every item in which a learner uses notation they declared; §2 blocks the `[rules| …]` language of 43-04; §3 and §4 block only the optional Mathlib math-lens extra of 43-03 (a tier-1 cut, AUTHORING §16.3 item 7). Recorded 2026-12-08 by the chapter 43 lead.

## Evidence

Scratch copy `.prove-out/scratch/ch43-lead/course` with the construct rows of `open-43-construct-rows.md` added; every command is `./prove --root <copy> check <ID> --reference` unless named.

**1. Learner-declared term syntax is refused where it is used.** In `43-02-ex2` the learner declares `infixr:25 " ==> " => implies` (accepted) and then writes `show (a ==> b ==> c) = (a && b ==> c)` in a proof:

```text
policy: `a ==> b ==> c` is not part of the course yet, so it cannot be used here (construct `«term_==>_»`) (line 18, Implies.curry_law)
```

In `43-04-ex2` the learner declares a category and a term form `syntax "[prop| " formula "]" : term`, and writes the `macro_rules` that give it meaning:

```text
policy: `[prop| $n:num]` is not part of the course yet, so it cannot be used here (construct `«term[prop|_]»`) (line 24, RuleTable.«_aux_Graded___macroRules_RuleTable_term[prop|_]_1»)
```

(four such lines, one per rule). A learner-declared **tactic** passes: it is the registry entry `macro-defined` (kind `@file-syntax`, `Grade.fileSyntaxKind`).

**2. A separator in a `syntax` signature is judged on its own.** `syntax "[rules| " rule,* "]" : term`:

```text
policy: `rule,*` is not part of the course yet, so it cannot be used here (construct `«stx_,*»`) (line 26)
```

**3. A math-lens extra of chapter 43 cannot be found by its ID.** An item at `math/chapters/43-macros/exercises/03-ex2m-spike-ineq/` (with its mirror under `math/solutions/`): `./prove --root <copy> check 43-03-ex2m` prints "no item, file or folder `43-03-ex2m`; did you mean 43-03-ex2?", and the folder path prints "nothing to check". `Common.findChapterDir` returns `chapters/43-macros` because it exists, and `resolveItem` never looks under `math/chapters/43-…`, although the comment on `Common.chapterPackage` says that chapters 40–45 "may also have math-lens extras under `math/chapters/`; resolvers try core first".

**4. (Expected once §3 is fixed, not observed.)** Check 12 judges an item on every path through its lesson. 43-03 is on `mastery-software`, where no Mathlib tactic is introduced, so a math-lens extra whose tactic macro expands to `linarith` or `positivity` (both introduced at 31-03 on the math paths only) would be refused on that path, although only the math lens takes the item.

## What the chapter does now

- §1: graded items let only the course's hidden suites write learner-declared notation; learners' own lines use the definition behind it (`implies a b`, `ModEq n a b`). Items that need a learner-declared term form inside the learner's lines (43-04's Warm-up and Core, the twin if it uses a category) are written and recorded as refused by check 12 until §1 lands.
- §2: the `[rules| …]` language keeps its separator; until §2 lands, 43-04's code Core is refused on that line too.
- §3, §4: the chapter's math-lens practice items are core items on `Nat` and `Int` (divisibility, congruence), as the spine's are. The Mathlib Stretch of 43-03 is specified in the lesson brief and waits; its core fallback is in the same brief.

## Requests

1. **File syntax for every category.** Treat any syntax kind that the graded file itself declares (by `notation`, `infix` and its forms, `syntax … : term`, `syntax … : <a category the file declares>`, `macro … : term`) like `macro-defined`: available wherever the command that declared it is available (`notation`/`infix` at 43-02, `syntax` and term `macro` at 43-03, a declared category at 43-04). A learner then may use, in their own lines, exactly the syntax their file adds. Selftest rows: a learner notation used in a learner proof passes at 43-02; a term form declared by the file and matched in a `macro_rules` pattern passes at 43-04; the same notation used in a 42 item (no `meta`) is still refused.
2. **Signature combinators with the command.** Judge `,*`, `*`, `+`, `?`, `sepBy`-style separators, grouping parentheses and `&` inside a `syntax`, `macro` or `notation` signature with the command that holds them, as `Grade.metaHolderKinds` already does for arguments and atoms.
3. **Math-lens extras of 40–45.** In `resolveItem`, when the item's folder is not under the core chapter folder, look under `math/chapters/<NN>-…` (and its mirror under `math/solutions/`), as the comment on `chapterPackage` promises.
4. **Policy for a math-package item of a Mastery lesson.** Judge it on the math paths through its lesson only (`mastery-math` variants), because only the math lens takes it, and say so in the item's verdict line.

## 43-02 evidence for §1 (lesson builder, 2026-12-08)

The three graded 43-02 items keep learner notation out of the learner's own lines: the learner writes the declaration in a command gap, proves the locked theorems with the function's name (`monus n n`, `implies a b`, `ModEq n a b`), and only the hidden suites (`solutions/chapters/43-macros/exercises/02-*/Hidden.lean`) use the operator. With §1, the Core items could state their locked theorems with the operator, as the lesson's prose does. The workaround also shows a §1-adjacent behaviour worth a selftest row: a learner `local infixl` inside the namespace is refused as `local` (advice) and as an attribute (policy), and the hidden suite then fails to parse, which is the right outcome for a notation the suite cannot see.

## 43-04 lesson builder (2026-12-08): evidence for §1 and §2, and a new §5

Scratch copy `.prove-out/scratch/l4304/course` (rsync of the repository, deleted after the run) with the rows of `open-43-construct-rows.md` added, minus the six 43-01 constants that have no registry entry (with them, `./prove dev constructs` refuses to write `constructs.core.json`). Every item below is written; each reference fails **only** on the refusals quoted.

**§1, three more items.** `./prove --root <copy> check 43-04-ex1 --reference` (the learner adds one production and one rule to a supplied language):

```text
goal not met: expected pass, got 1 failed check
  policy: `[prop| $p → $q]` is not part of the course yet, so it cannot be used here (construct `«term[prop|_]»`) (line 58, FormulaArrow.«_aux_Graded___macroRules_FormulaArrow_term[prop|_]_2»)
```

The door `[prop| …]` is declared in the supplied (course) part of that file, so §1 also has to cover term syntax that the graded file declares outside the learner's regions. `43-04-ex2m` (the whole formula language in one gap) gets the same refusal once per alternative (nine lines, `FormulaLanguage.«_aux_Graded___macroRules_FormulaLanguage_term[prop|_]_1»`); `43-04-ex2` gets one per alternative of `[rule| …]` and `[rules| …]` (five lines) plus §2. `43-04-st` writes no syntax and passes in the real repository: "goal met: pass, checked by the kernel against the locked statement … tactics within the 43-04 policy".

**§2.** `43-04-ex2`, line of `syntax "[rules| " rule,* "]" : term`: "policy: `rule,*` is not part of the course yet, so it cannot be used here (construct `«stx_,*»`) (line 30)".

**Learner walks on the copy** (the solution copied over the starter, then edited): with the §1/§2 lines set aside, each solution meets every other check, and each plausible wrong answer fails a hidden check with the lesson's message: `→` grouped left (`ex1`: `arrows_group_right`, `arrow_between_names`), `→` at level 40 (`and_before_arrow`, `or_before_arrow`), no rule for `→` ("elaboration function for `FormulaArrow.«term[prop|_]»` has not been implemented"), the list built from the back (`ex2`: `table_in_order`, `shadowed_in_language`), `deny` sent to `Rule.allow` (`one_rule`), no rule for the empty table, `syntax num` without `:max` (`ex2m`: "unexpected token at this precedence level; consider parenthesizing the term"), `¬` with a level-0 slot, `∨` above `∧`, `→` grouped left.

### 5. A command gap that starts `syntax:N` gets the wrong starter placeholder

`Common/Gap.lean` `metaStarts` lists `"syntax "` with a trailing space, so a solution region whose first line is `syntax:25 formula:26 " → " formula:25 : formula` is not recognised as a list of commands: `./prove dev gen --check` reports "chapters/43-macros/exercises/04-ex1-add-implication/FormulaArrow.lean: the starter differs from the challenge rebuilt from its solution" (the rebuilt starter has a `sorry` line where the shipped one has `-- GAP`). `"notation"` and `"infix"` have no trailing space and so already accept `notation:50` and `infixr:25`; `"macro "` has the same problem for `macro:N`.

**What the chapter does now.** The protected solution of `43-04-ex1` writes `syntax :25 formula:26 " → " formula:25 : formula` (a space before the level, which Lean accepts), so `dev gen --check` passes. **Restore when §5 lands:** remove that space in `solutions/chapters/43-macros/exercises/04-ex1-add-implication/FormulaArrow.lean`.

**Request.** Match `syntax` and `macro` followed by a space, `:` or `(` (and `syntax`/`macro` after an attribute or docstring), as the parser does.

## Lesson builder 43-03 (2026-12-08)

**§3, confirmed for the 43-03 Math-lens Stretch.** `math/chapters/43-macros/exercises/03-ex3m-an-inequality-tactic/` (mirror under `math/solutions/`) is written: `syntax "ineq"` with rules `nlinarith`, `positivity`, `linarith`, imports `Init`, `Mathlib.Basic.Real.Basic`, `Mathlib.Tactic.Linarith`, `Mathlib.Tactic.Positivity`. `./prove check 43-03-ex3m` prints "no item, file or folder `43-03-ex3m`; did you mean 43-03-ex3?", and the folder path prints "nothing to check". Checked by hand instead in the math package (`cd math && lake env lean …`): the solution elaborates with no message, the starter gives one `sorry` warning per GAP, and the solution followed by the hidden fragment (inside the namespace) elaborates with no error. §4 applies once §3 lands (`linarith`, `positivity`, `nlinarith` are 31-03 tactics on the math paths only). Tier-1 cuttable (AUTHORING §16.3 item 7).

**§6 (minor). Hidden-check advice for a missing tactic.** When the learner never declares the tactic the hidden suite calls (43-03-ex1 with `intro hp` written in place of `intro_as hp`), check 16 prints "a hidden check failed (`IntroAs.Hidden.first_of_three`): unknown tactic. The hidden checks use your theorems exactly as the file states them; keep each statement and its binders as given". The second sentence points at statements, which the learner did not change. **Request:** when the hidden fragment's first error is a parse error or "unknown tactic" at a use of syntax the item asks for, say that the hidden checks use the tactic (or notation) the README names, and that the file does not declare it. Nothing in the chapter waits on this.

## Gate builder evidence (2026-12-08), for §1

Gate 43's mutant `solutions/chapters/43-macros/gate/mutants/M4` adds `macro_rules | `($_ ∈ᵢ [$_, $_)) => `(True)` after the learner's own notation. On the scratch copy with the construct rows, check 12 refuses the pattern ("`$_ ∈ᵢ [$_, $_)` is not part of the course yet … (construct `«term_∈ᵢ[_,_)»`)") before check 16 reports the hidden statements turned to `True`. The mutant fails either way; once §1 lands it should fail on check 16 alone, which is the reason its `WHAT.md` gives. The gate, its twin and the AI item are built so that no learner line needs a learner-declared term form: locked statements use the definitions (`InRange`, `Before`), and the notation appears only in the hidden fragments.

## Fixer round 1 (2026-12-08): §1 and §2 escalated; restore table; §7

**Escalation.** §1 and §2 are release-blocking. Evidence this round, on a scratch copy with the construct rows of `open-43-construct-rows.md` (`.prove-out/scratch/fix43/course`): `./prove --root <copy> check <copy>/chapters/43-macros --reference` passes every item except `43-04-ex1`, `43-04-ex2` and `43-04-ex2m`, each refused only on check 12 lines naming the learner's term door (`«term[prop|_]»`, `«term[rule|_]»`, `«term[rules|_]»`) and, in `43-04-ex2`, the separator `rule,*` (`«stx_,*»`). No restructure avoids this: every `macro_rules` for a category matches through a term door, so lesson 43-04 has no passable item until §1 and §2 land. The items are not rewritten to dodge the door. The site has no mechanism to mark an exercise card as unavailable, so **43-04's PRACTICE must not be published until §1 and §2 land** (recorded in `AUDIT-LOG/43.md`).

**Restore when §1 lands.** Learner text no longer explains the workaround as a tool limitation; each sentence below gives the learner a reason in their own terms, and becomes simpler once learners may write their own notation in their own lines.

| Where | Sentence now | Then |
|---|---|---|
| `lessons/02-notation-and-infix.md`, PRACTICE | "The locked statements name the function (`monus n n`, …) because the statement lock compares them, outside your file, with the course's text; the hidden checks play the teammates who write with your operator." | Keep the hidden-check sentence; drop the reason, and let the proofs use the operator. |
| `exercises/02-ex1-left-or-right/README.md` step 2 | locked `monus_self` written with `monus n n` | state `monus_self : n -. n = 0` |
| `exercises/02-ex2-the-test-implication/README.md` step 2 | locked `curry_law` written with `implies` | state `curry_law : ∀ a b c : Bool, (a ==> b ==> c) = (a && b ==> c)` |
| `exercises/02-ex2m-the-congruence-notation/README.md` step 2 | locked `mod_add_self`, `mod_mul_self` written with `ModEq` | state `a + n ≡ a [MOD n]` and `n * k ≡ 0 [MOD n]` |
| `gate/README.md`, `gate/twin/README.md`, Requirement | "The locked statements write `InRange` (`Before`) by name; the statement lock compares them, outside your file, with the course's text." | Keep the lock sentence; state `five_in : 5 ∈ᵢ [2, 9)` and the others with the notation. |
| `exercises/04-ex2-the-rule-table/` | `first_rule_decides : decision 22 [Rule.deny 22, Rule.allowRange 20 25] = false` (round 2: the item now has the range production `allow 20..25`) | `decision 22 [rules| deny 22, allow 20..25] = false` |
| `exercises/04-ex2-the-rule-table/` | `port_23_refused` on the written-out list | `decision 23 [rules| allow 22, deny 23, allow 80] = false` |
| `exercises/04-ex2m-the-formula-language/` | `not_and_eval` on `Formula.not (Formula.and p q)` | `[prop| ¬ (p ∧ q)].eval v = [prop| ¬ p ∨ ¬ q].eval v` |
| `exercises/04-ex1-add-implication/` | `imp_self` on `Formula.imp p p` | `[prop| p → p].eval v = true` |

**7. Hidden-check failure text when the two printed statements match.** A wrong associativity in `43-02-ex1` or `-ex2` gives a check-16 diff whose expected and found strings print identically (the printer writes a chain the way the operator's own associativity produces it), followed by advice to "keep each statement and its binders as given", which the learner did not change. Wrapping the operator as `fun a b => monus a b` gives a drift message the learner cannot read either. **Request:** when the two strings are equal, print both sides again with `pp.notation false` (or `pp.parens true`), and drop the "keep each statement" advice when the learner's locked statements match. Meanwhile `HINTS.md` (43-02-ex1 hint 1, 43-02-ex2 hint 1) says: if the two printed statements look identical, your level or associativity changed the tree; and the operator must expand to the function itself.

## Fixer round 2 (2026-12-08): release block re-confirmed

- 2026-12-08, round 2: §1 and §2 are still open and still **release-blocking**. Real tree: `./prove check chapters/43-macros --reference` → "0 in starter state, 48 passed, 26 as expected, 14 not met" (round-2 brief: 47 passed, 24 as expected, 14 not met; the extra passed and as-expected files are the new demos `HonestTacticMacro`, `OneMatchPerCommand` and `contract/PortContract`); the 14 are refused on check 12 lines only. Scratch copy with the construct rows (`.prove-out/scratch/fix43r2/course`): "0 in starter state, 59 passed, 26 as expected, 3 not met", the three being `43-04-ex1`, `-ex2`, `-ex2m`, refused only on `«term[prop|_]»` (10 lines), `«term[rule|_]»` (3), `«term[rules|_]»` (3) and `«stx_,*»` (1), that is §1 and §2. **43-04's PRACTICE must not be released until §1 and §2 land.** Round 2 changed `43-04-ex2` (new range production `allow 20..25`, constructor `Rule.allowRange`, three hidden checks); its reference meets every other check (solution plus hidden fragment elaborate with no message; the same solution without the range production fails the three new checks with "unexpected token '..'").

## Engine owner resolution (Mastery fixes, 2026-12-09)

- **§1, §2** were resolved before this round (`Grade.metaHolderKinds`, `metaSubKind`, `fileSyntaxCommands`).
- **§3: done** (`open-45-05-math-item-lookup.md`). **§4: done**: a math-package item of a Mastery lesson is judged on `mastery-math` only (`Prove.policyInput`). `43-03-ex3m`: starter as expected; `--reference` "goal met: pass … hidden checks pass; tactics within the 43-03 policy".
- **§5: done** (`Gap.metaStarts` takes `syntax:`, `syntax(`, `macro:`, `macro(`, `elab:`, `elab(`). Chapter applied: `43-04-ex1`'s solution writes `syntax:25` again; `dev gen --check` clean.
- **§6** (not in this round's list): the "unknown tactic" advice is unchanged.
- **§7: done.** When a hidden check's type mismatch prints the same statement on both sides, the advice says that the trees differ and to check the notation's precedence, associativity and expansion, instead of "keep each statement and its binders as given".

## Integrator resolution (Mastery fixes, 2026-12-09)

§1 and §2 (integrator, as part of the Mastery fixes): check 12 treats a syntax kind the graded file declares (learner or supplied) as available wherever a syntax-declaring command is (`notation`, `infix`, `syntax`, `macro`, `elab`; 43-02 on), `Grade.fileSyntaxCommands`; the combinators of a signature (`«stx_,*»` and the like) are judged with the command (`Grade.metaSubKind`). Selftest rows 342 to 344. The restore table of §1 (locked statements written with the learner's notation) is the chapter's to apply; nothing in the chapter waits on it.
