<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Curriculum: Prove It

*The [CURRICULUM] sections of the authoring specification, split mechanically on 2026-11-29 (Phase 0, §16.1 step 1) from `DECISIONS/AUTHORING.full-design.md`. Section numbers are unchanged; `§` references point into `AUTHORING.md` unless the section is here.*

This file describes each chapter in prose: hooks, goals, lessons, labs, exercises, AI segments, two-handed pairs and skills. The machine-readable facts it mentions live in data files, and those files win where they differ from this prose: each chapter's `chapter.json` (lessons, tracks, lanes, introduced tactics and constructs, misconception and figure placements), `site/paths.json` (paths and the Essentials list), `site/misconceptions/M<n>.json` and the `figures/figures.json` files. Known differences between this prose and the data are recorded in `DECISIONS/0005-split-discrepancies.md`. The integrator owns this file (§16.1).

---

## 4. Curriculum (continued)

### 4.4 The spine (chapters 00–12, core package)  [CURRICULUM]

Legend: **[E]** marks an Essentials lesson. M-IDs refer to §4.9, figure IDs to §4.10, AI tags to §4.11. Every lesson also declares its `constructs` (§4.3); only notable ones are named below. "Gate" always means gate plus an isomorphic twin in another domain, graded by `./prove check --gate NN [--twin]` (§7.10). Every chapter from 03 has one Warm-up and one Core per lesson (the Core in a code and a math variant, §2.7), one Stretch, one Review, and one or two AI items; from 04 one "read the proof state" item per lesson; from 08 one unlabelled Mixed item. A hook marked `@readonly` lives in a read-only demo (§3.7). Every hook compiles as a demo with `#guard_msgs` around any message the prose quotes (§12.4).

---

#### Part 0 — Why prove

##### 00 · The claim that held for forty cases (`chapters/00-the-claim-that-held`) — spine · essentials · browser-first

- **Hook (two-handed):**
  ```lean
  #eval (List.range 40).all (fun n => isPrime (n*n + n + 41))   -- true   [V]
  #eval isPrime (40*40 + 40 + 41)                                -- false  [V]
  ```
  `isPrime` is a short `Bool` function in the file. Code twin (`@readonly`): `clamp lo hi x` passes 1,000 random tests drawn with `lo ≤ hi`; the proof that `clamp lo hi x ≤ hi` fails, and `omega`'s message lists the constraints of the input nobody tested (`lo` greater than `x` and greater than `hi`) [V]. Adding `(h : lo ≤ hi)` makes it go through [V]. Both outputs are generated. Do not use `decide` on `isPrime 1681`: it hits the recursion limit on this pin [V].
- **Goals:** feel the difference between sampling and covering; read a real proof state within 15 minutes, with no install; know what "Lean accepted it" means and what it does not; set up a workbench.
- **Lessons:**
  - 00-01 *Forty tests and a counterexample* [E]: commit to "prime for every n?"; `#eval` at 40 shows 1681 = 41 × 41 (generated); tests sample, proofs cover (I1). Live link, no install. M2.
  - 00-02 *A failed proof names the input nobody tested* [E]: the clamp twin, read-only in Proof Theater; I40 translates `omega`'s constraint list line by line into plain words ("`lo` is greater than `x`, and `lo` is greater than `hi`") beside the generated message, so the learner reads it as an input nobody tested; add the hypothesis; green. "Read, do not write yet."
  - 00-03 *Your first proof, step by step* [E]: Proof Theater on a three-step proof of `p ∧ q → q ∧ p`, with a plain-English gloss beside each generated state ("you may assume p and q; you must show q and p"). The predictions are plain-English questions answerable from everyday intuition ("after this step, how many things are left to show?"), never questions about tactics. The spoken-reading card (I41, reading only) appears here and stays on every page. No typing. Live link with the version caveat.
  - 00-04 *Who checks the checker* [E]: "a small checker" and "the helpers it does not trust" (the parts that turn your text into a proof, automation and AI) (I2); statement versus proof, "you audit" versus "Lean audits" (I3); the sentence, both forms: the short form and a plain paraphrase of the long form in the trunk, the long form verbatim in the `:::deeper` fold that defines its words (`DECISIONS/0006`); a teaser link to 45-05. The technical names (the de Bruijn criterion, the elaborator, the kernel, axioms) appear only in a `:::deeper` fold; the trunk uses no word the learner has not met. M1 (preview), M8 (preview).
  - 00-05 *Your workbench and how this course works* [E]: Codespaces, the dev container or local elan; the disk and RAM facts; `./prove doctor`, `./prove path`, `./prove next`; the loop, paths, the lens switch, calibration, hints, the AI-use policy (§5.6), `./prove my-proofs init` and private repositories for your own work; what the dev container does not isolate. An **editor workbench card**, also on the reference page: Restart File, "imports are out of date", Infoview filters and pinning, hover and go-to-definition into library source, the doc-gen pages, and the inspection commands taught later (`#check` 01-02, `#print` 04-05, `#reduce` 07-01, `#synth` 02-05, `set_option pp.explicit` 11-06); a short "Other editors" note (Neovim, Emacs) without endorsements. Course map (I38, I39). M13 (preview).
- **Misconceptions:** M1 (preview), M2, M8 (preview), M13 (preview).
- **Figures:** I1, I2, I3, I38, I39, I40, I41b (the reading-only variant of I41, whose register row is chapter 01's), I169, I170.
- **Labs:** Proof Theater (plain-English prediction mode); live links. Chapter 00's commitments are never counted in calibration.
- **Exercises:** no gate. Warm-ups: run `./prove doctor`; with `#eval`, find the first failure of a second prime-generating polynomial. Core (00-02, 00-03): predict which of four everyday claims fails for some input (answerable from intuition), then step through the generated states.
- **AI segment:** `ai/1-forty-tests` · claim · flawed · `tests-not-proof` · revealed_by `eval`. A canned reply "proves" Euler's claim by checking 0..39 and calls it a proof.
- **Two-handed pair:** Euler's polynomial (math) and `clamp` (code).
- **Skills:** evidence, adversarial-inputs.

---

#### Part I — Lean as a language you can run

##### 01 · Values, types and functions (`chapters/01-values-types-functions`) — spine · essentials

- **Hook:** `#eval (5 : Nat) - 7` and `#eval (5 : Int) - 7` (generated: `0` and `-2` [V]). Commit first.
- **Goals:** evaluate expressions; read and write types; define functions; see how Lean infers types and implicit arguments; see that a test is a theorem about one input.
- **Lessons:**
  - 01-00 *Lean for people who write proofs, part 1* (core, `lane: math-fast`): `#eval`, `#check`, `def`, `fun`, numerals default to `Nat`, truncated subtraction, implicit arguments, `autoImplicit` off, `#guard`, `rfl`, `decide`. Replaces 01-01–01-05. Introduces `rfl`, `decide`.
  - 01-01 *Expressions and `#eval`* [E]: the editor loop; evaluation as rewriting, in the Evaluation Stepper (I5); the Unicode input card (I41, input) joins the reading card.
  - 01-02 *Every value has a type* [E]: `Nat`, `Int`, `Bool`, `String`; numerals default to `Nat` (M9 preview); truncated subtraction (I19, M51) and flooring division `7 / 2 = 3` (M67, first placement: ℕ division appears in 07-05 and 12-03 on every path); the old course's `next ≥ 0` dead branch as the code example; `#check`.
  - 01-03 *Functions and arrows* [E]: `def`, `fun`, application by juxtaposition, currying (I133); `α → β` read aloud; `f(x, y)` passes one pair, not two arguments (M86, with the generated error); `(· + 1)`.
  - 01-04 *Implicit arguments* [E]: `{α}` filled in by unification (I45), the three binder kinds `( )`, `{ }`, `[ ]` and who fills each (I153; `[ ]` is opened in 02-05), `@f`, `(α := Nat)`; the `autoImplicit` trap shown in a `@readonly` scratch file, using a misspelled name that is **not** applied as a function (that one is silent [V]; a misspelling applied as a function now gets an explicit hint [V]); the course sets `autoImplicit = false` (M10, M11).
  - 01-05 *A test is a theorem about one input* [E]: `#guard`, then `example : double 3 = 6 := rfl` and `by decide`; the trunk says "read `:` here as *has type*; chapter 03 explains why an equation is a type", and 03-01 calls back to it. `decide` is a declared black box with a named territory (closed computations over finite data; opened in 10-02), as 07-05 does for `omega`. Functions tested with `rfl` or `decide` here are structurally recursive (§7.5). What a test cannot say ("for every n"). Introduces `rfl`, `decide`. M2 (revisit), M4 (preview). **Milestone 1.**
  - 01-06 *Names and where they live* (core; on every core path): `namespace … end`, `open`, `open … in`, `protected`, `private` (and why graded files never use it), `section` with `variable` (`export` in a `:::deeper` fold); why every course file opens a namespace; how a dotted name is found (I147). The learner reads a short file that uses all of them and predicts which names resolve.
- **Misconceptions:** M2, M4 (preview), M9 (preview), M10, M11, M51, M67, M86.
- **Figures:** I1 (revisited in 01-05), I5, I19, I41, I45, I133, I147, I153.
- **Labs:** Evaluation Stepper.
- **Exercises:** no gate. Stretch: a faster `isPrime`, checked against the slow one with `#guard` over 0..1000. Review: a PR whose `refund` returns `Nat` where `Int` was meant.
- **AI segment:** none; this chapter is about the language.
- **Two-handed pairs:** `double`, `average` (code); `n²` and the triangular numbers `sumTo n`, both structurally recursive so `rfl` and `decide` test them (math). Gcd by subtraction appears only with `#guard`: a definition by well-founded recursion does not compute under `rfl` or `decide` [V], and 09-03 explains why.
- **Skills:** reading-goals, adversarial-inputs.

##### 02 · Data you define (`chapters/02-data-you-define`) — spine · essentials

- **Hook (salvage R1 #5):** `structure Session where loggedIn : Bool; expired : Bool; revoked : Bool`. How many values? How many make sense?
- **Goals:** structures and dot notation; inductive types as trees of constructors; pattern matching and structural recursion; illegal states made unrepresentable; how Lean finds `+`, `==` and printers (classes and instances); effects as values (`Option`, `Except`, `State`, `do`).
- **Lessons:**
  - 02-00 *Lean for people who write proofs, part 2* (core, `lane: math-fast`): `structure`, dot notation, `inductive`, `Option`, `List`, `Nat` as `zero`/`succ`, `match`, structural recursion. Replaces 02-01–02-04; ends with the placement check (§2.7).
  - 02-01 *Structures, and counting inhabitants* [E]: 2³ values; the zombie session (I43); structure instances, the anonymous constructor, field access and dot notation: `s.loggedIn` is `Session.loggedIn s`, found through the namespace of the head type (I147 revisited; M91). M57.
  - 02-02 *Inductive types are trees* [E]: enums, `Option`, `Nat` as `zero`/`succ`, `List`, binary trees (I21); `mutual` definitions in a `:::deeper` fold; M39 (preview).
  - 02-03 *Pattern matching and structural recursion* [E]: `length`, `append`, tree `size`; the call tree (I44); the real exhaustiveness error (generated); `∘` and `|>` to chain list functions.
  - 02-04 *Make illegal states unrepresentable* (core): `Session` as an inductive whose constructors carry their own data; keep the original revoke reason (salvaged Ex 2.1).
  - 02-05 *How Lean finds `+`, `==` and a printer: classes and instances* [E] (replaces the draft's "Types of types"): why `2 + 3` works for `Nat`, `Int` and your own type; `class` and `instance` as an interface and its implementation; numerals through `OfNat` (this is how numerals default to `Nat`, M9); `==` through `BEq`; `#eval` printing through `Repr`; `deriving Repr, BEq, DecidableEq, Hashable` (chapter 03 shows why `decide` needs `DecidableEq`); `#synth`; the instance-search tree in a core skin (I34, generated from `trace.Meta.synthInstance`, abridged); the generated "failed to synthesize" error read line by line. `:::from-code`: interfaces and traits, and where the analogy breaks (M55). `:::from-math`: "the field structure on ℝ is an instance". Universes move to a `:::deeper` fold (I18 preview) and to 41-01. M55 (first placement).
  - 02-06 *Effects as values: `Option`, `Except`, `State` and `do`* (core; on every non-Essentials path, inserted into `mastery-math` from `math-express` by closure): a computation that can fail returns an `Option` or an `Except`; chaining them by hand, then `Monad` as an interface (a class from 02-05) with `bind` and `pure`; `do`, `←`, `return`; `StateM` for a counter; one transformer, `StateT Nat (Except String)`; `Id.run`. Code lens: a total parser for a config line. Math lens: a gcd that records its trace in a `StateM`, and a search for a witness that can fail. Errors as values (I134) and the `bind` pipeline (I148). M90.
- **Misconceptions:** M9 (revisit), M39 (preview), M55, M57, M90, M91.
- **Figures:** I21, I34 (core skin), I43, I44, I134, I147 (revisited), I148; I18 only in 02-05's `:::deeper` fold; I21 and I44 also in 02-00.
- **Labs:** Evaluation Stepper (recursion on lists).
- **Exercises:** no gate. Stretch: an expression tree with `eval` (seeds the `stack-vm` capstone). Review: a `match` with a wildcard that swallows a case (salvage `checkAccessBuggy`).
- **AI segment:** `ai/1-boolean-soup` · review · flawed · `spec-incomplete` · revealed_by `eval`. An assistant "fixes" `Session` by adding a fourth `Bool`; counting inhabitants with `#eval` over all values shows the zombie states remain.
- **Two-handed pairs:** `Session` and a parse tree (code); Peano `MyNat` and the binary tree of a divide-and-conquer argument (math).
- **Skills:** abstraction, adversarial-inputs.

---

#### Part II — Statements are types

##### 03 · A statement is a type, a proof is a value (`chapters/03-statements-are-types`) — spine · essentials

- **Hook:** `theorem two_plus_two : 2 + 2 = 5 := sorry`. The file builds with one warning, and `#print axioms` lists `sorryAx` [V]. What did Lean accept?
- **Goals:** Prop versus Bool; proofs as values; `theorem` versus `def`; `sorry` and `#print axioms`; what counts as a proof, on paper and in Lean; the three languages (prose, logic, Lean).
- **Lessons:**
  - 03-01 *Prop is not Bool* [E]: the two-world picture (I42); `=` versus `==`; `decide` as the bridge, which needs a `Decidable` instance (02-05); a `Bool` function `isEven` beside a `Prop`-valued function `IsEven` defined by recursion (`IsEven 0 = True`, `IsEven 1 = False`, `IsEven (n+2) = IsEven n`), which uses only chapter 02 ideas; reading `h : P` aloud ("h is a proof of P"); the callback to 01-05's "read `:` as has type". M3, M4, M6.
  - 03-02 *A proof is a value* [E]: `rfl`, `trivial`, `⟨hp, hq⟩`, `fun h => h`; `#check` a proof. The trunk gives `→` and `∧` a short first-meeting definition (read aloud; "a proof of `p ∧ q` is a pair of proofs"; "a proof of `p → q` is a function from proofs of `p` to proofs of `q`"), with one figure. The Curry–Howard table (I9, programmer column first; salvage R1 #4, with the note that `∃` in `Prop` is not data) is shown as a map: the `→` and `∧` rows are active, the `∨`, `¬`, `↔`, `∀`, `∃` rows are greyed and labelled "chapter 05" or "chapter 06". Introduces `exact`, `trivial`. M5.
  - 03-03 *Holes and what they cost* [E]: `sorry`, `_`, `#print axioms`, `sorryAx` (I37, generated). Introduces `sorry`. M7.
  - 03-04 *What counts as a proof: three languages and the proof patterns* [E]: what a rigorous proof is, for a reader who has never written one: each step follows from the hypotheses, earlier steps or a named fact; prose, symbolic logic and Lean side by side; the proof-patterns map (I149): direct proof, cases, contradiction, contrapositive, induction and counterexample, each next to its Lean move and the chapter that teaches it (later rows greyed); a worked paper proof graded against the rubric the paper items use. The reading and input cards (I41) are reinforced, with `∣` ("divides", `\mid`) beside ASCII `|` (M88), and the `#check` cards of `Nat.dvd_refl` and `Nat.dvd_trans`. The `:::paper` habit starts; paper items in 03–06 are fill-in-the-blank before they become free-form. M84, M88. **Milestone 2.**
- **Misconceptions:** M3, M4, M5, M6, M7, M84, M88.
- **Figures:** I9, I37, I41 (revisited), I42, I149.
- **Labs:** Proof Theater; Spot the Plausible Proof (first use, one item).
- **Exercises:** **Gate 03:** a file with six claims: term proofs for four; the other two are false, and the learner shows it through their `Bool` form, proving `decide (claim) = false` by `decide` (03-01's bridge). Each closed claim comes as a prove-or-refute pair (`either`, §7.8): the claim and its Bool form, so the grader checks which claims the learner judged false; at least one paired claim is true, so the pairs do not give the answer away. Claims with variables have no Bool form and are supplied as true statements. `¬` is not used: it is defined in 05-03, and the README says that chapter 05 shows how to state "this is false" as a proposition. Hidden checks: axioms within the standard allow-list; statements locked. **Twin:** the same structure over list facts. Review: a PR whose "proof" is a `def` returning a `Bool`. Fade stage I begins.
- **AI segment:** `ai/1-hidden-sorry` · claim · flawed · `sorry-hidden` · revealed_by `axioms`. A fixture with `sorry` in a helper lemma, plus a message saying "fully proved"; `./prove axioms` reveals it.
- **Two-handed pair:** `isEven 4 = true` versus `IsEven 4`, both defined in the file (core Lean 4.36 has no `Even` [V]; Mathlib's arrives in 30) (code and math together).
- **Skills:** reading-goals, evidence.

##### 04 · The proof state (`chapters/04-the-proof-state`) — spine · essentials · home of Proof Theater

- **Hook:** `example (p q : Prop) (hp : p) (hq : q) : p ∧ q := by constructor; exact hq`. Which goal does `exact hq` try to close? (The type-mismatch error is generated.)
- **Goals:** read hypotheses, `⊢`, case tags and dagger names; tactics act on the first goal; backward and forward reasoning; tactics build terms; read errors in under a minute.
- **Lessons:**
  - 04-01 *Anatomy of a proof state* [E]: a real Infoview state, annotated (I8, generated); fixed objects, hypotheses, the goal, `x✝`, case tags.
  - 04-02 *The goal stack* [E]: the first goal only; focusing with `·`; counting goals after `constructor` (I7, generated). Introduces `constructor`, `·`. M25. (`all_goals` and `<;>` wait for 05-04, where goals run in parallel.)
  - 04-03 *Working backward: `intro` and `apply`* [E]: `apply` turns the goal into the lemma's premises; how many goals after `apply`? (I11). Introduces `intro`, `apply`, `assumption`. M21, M28.
  - 04-04 *Working forward: `have`, `show` and `suffices`* [E]: facts built from hypotheses down; `suffices` to state the last step first; the salvaged `splitPayout` explicit `have` steps as the code example; a bound on a common divisor (`d ∣ a`, `d ∣ b`, so `d ∣ a + b` and, when `a + b` is positive, `d ≤ a + b`, with `Nat.dvd_add` and `Nat.le_of_dvd`; the named fact is used twice) as the math example. The math thread of chapter 04 gives each lesson its own small fact about divisors (`Nat.le_of_dvd` at 04-01, `Nat.pos_of_dvd_of_pos` at 04-02, `Nat.dvd_antisymm` at 04-03); divisibility chains by `Nat.dvd_trans` are the subject of 03-04 and 04-06 only. Introduces `have`, `show`, `suffices`.
  - 04-05 *Tactics build terms* [E]: `#print` a short proof; term mode, tactic mode and mixed proofs (I4, I6 generated); the kernel re-checks the term. M8, M26, M27.
  - 04-06 *Reading errors* [E]: the anatomy of an error; the squiggle is where Lean noticed, the cause is often earlier (I30, generated); three errors whose cause is two lines up. M30, M31, M76 (the AI item).
- **Misconceptions:** M8, M21, M25, M26, M27, M28, M30, M31, M76.
- **Figures:** I4, I6, I7, I8, I11, I30.
- **Labs:** Proof Theater (full), Goal Tree (first use), Tactic Predictor (first use).
- **Exercises:** **Gate 04:** complete four skeleton proofs (GAPs; only tactics introduced so far), plus two "read the proof state" items (pick the tactic after which the goal became unprovable), plus one paper item. **Twin:** the same over a different predicate vocabulary. Review: a proof whose bullet structure closes the wrong goal.
- **AI segment:** `ai/1-explains-error` · summary · flawed · `overclaimed-evidence` · revealed_by `elab-error`. An assistant's summary of a Lean error that is half right; the learner compares it with the generated message.
- **Two-handed pair:** splitting a conjunction of two access checks (code); proving `a ∣ b + c` from `a ∣ b` and `a ∣ c` with `apply Nat.dvd_add`, which leaves two goals (math).
- **Skills:** reading-goals.

##### 05 · Connectives: state, prove, use (`chapters/05-connectives`) — spine · essentials · **REFERENCE CHAPTER**

- **Hook:** `example (p q : Prop) : p ∧ q → q ∧ p` (three lines) beside `example (p q : Prop) : p ∨ q → q ∨ p`. Why does the second need two cases?
- **Goals:** for every connective, how to state it, prove it (introduce) and use it (eliminate); vacuous truth; safe steps versus choices; when classical logic is needed.
- **Lessons:**
  - 05-01 *Implication and conjunction* [E]: the state/prove/use grid (I10); `→` is a statement, not "hence". Introduces `obtain`. M14.
  - 05-02 *Disjunction is an inductive with two constructors* [E]: `Or` as a tree (I21); every worked step labelled SAFE or CHOICE (I12). Introduces `cases`, `rcases`, `left`, `right`. M22.
  - 05-03 *False has no constructors; ¬P is P → False* [E]: `#print Not`; negation as an arrow into the empty box (I49); `absurd`. Introduces `exfalso`, `contradiction`. M24.
  - 05-04 *If and only if* [E]: `constructor` on `↔` gives the named goals `mp` and `mpr`; `.mp` and `.mpr`, `Iff.intro`; two arrows (I50). Targeting a named goal with `case mp =>` and `next =>`; when both directions have the same shape, `constructor <;> …` and `all_goals` (M25 revisited). (`rw` with an iff waits for 07.) Introduces `case`, `next`, `all_goals`, `<;>`.
  - 05-05 *Vacuous truth* [E]: `False → 1 = 2`; a truth table beside the proof (I48); a theorem with contradictory hypotheses builds silently (generated); first `:::built-but`. M20.
  - 05-06 *Contradiction, contrapositive and classical reasoning* [E]: proof by contradiction (`Classical.byContradiction`), proof by cases on a proposition (`by_cases`, `Classical.em`), and the contrapositive (`mt`, core [V]): three different moves that the proof-patterns map (I149) separates; which de Morgan law needs excluded middle (I51); the axiom list preview. (Mathlib's `by_contra` and `contrapose!` are introduced in 30-01 and 32-04.) Introduces `by_cases`. M23 (first half).
- **Misconceptions:** M14, M20, M22, M23, M24.
- **Figures:** I9 (revisited), I10, I12, I21, I48, I49, I50, I51, I149 (revisited).
- **Labs:** Truth Table / Proposition Builder (Tier B), Proof Theater with SAFE/CHOICE badges, Tactic Predictor.
- **Exercises:** **Gate 05:** the de Morgan family. Prove the constructive laws with `axioms = "constructive"` (no `Classical.choice`); prove the remaining law with standard axioms; one paper item explaining why that law needs classical reasoning. **Twin:** the same shapes over access-control predicates (salvage the Ch03 rule table). Review: an `apply hNotP` that leaves an unexpected goal.
- **AI segment:**
  - `ai/1-needless-classical` · review · **correct** · `correct` · revealed_by `axioms`. Uses `Classical.byContradiction` where `intro` suffices; the proof is valid; the learner reports the axiom footprint as evidence.
  - `ai/2-vacuous` · claim · flawed · `vacuous-hypotheses` · revealed_by `witness`. Proves a "safety" property from contradictory hypotheses.
- **Why this is the reference chapter:** at small scale it uses every mechanism the course has: Proof Theater with SAFE/CHOICE badges, Tactic Predictor, a Tier B lab with CI cross-checks, GAPs, the tactic policy, a gate with an axiom allow-list and a twin, a paper item, two AI items (one correct), a review, `:::paper`, `:::read-the-error`, `:::built-but`, `:::not-proved`, misconception callouts and concept figures.
- **Two-handed pairs:** permission rules as `∧`/`∨` (code); "x is positive or negative or zero" case splits (math).
- **Skills:** reading-goals, intent.

##### 06 · Quantifiers: ∀ is a function, ∃ is a sealed pair (`chapters/06-quantifiers`) — spine · essentials

- **Hook:** `theorem A : ∀ n : Nat, ∃ m, m > n` and `theorem B : ∃ m : Nat, ∀ n, m > n`. Same symbols, different order. Which can you prove?
- **Goals:** `∀` as a dependent function, `∃` as a dependent pair; bound and free variables; opening and building witnesses; quantifier order.
- **Lessons:**
  - 06-01 *∀ is a function* [E]: a machine that takes any `n` and returns a proof (I52); `intro n` names an arbitrary `n` you cannot choose (M89); application `h 3`; `A → B` is a `∀` with an unused variable; binder sugar `∀ n ≥ N,` and `∀ x ∈ xs,`, where `intro n hn` makes two hypotheses (generated state). Introduces `specialize`. M15, M89.
  - 06-02 *Bound and free names* (core): shadowing, `x✝` in a generated state (I53), renaming. M19.
  - 06-03 *∃ is a sealed box* [E]: `obtain ⟨x, hx⟩` (I13); which line may first mention `x`?; binder sugar `∃ x > 0,`. Introduces `rintro`. M16.
  - 06-04 *Building witnesses* [E]: `exists 4`, `⟨4, by decide⟩`, `refine ⟨4, ?_⟩` [V]; delaying a choice with a hole (I54). A `:::from-math` note says Mathlib's `use` arrives in 30-01. Introduces `exists`, `refine`. M17.
  - 06-05 *Order matters* [E]: `∀∃` versus `∃∀` with dependency arrows (I14); the Quantifier Game; pairing `∃` with `∧` and `∀` with `→`, and the trap `∃ x, P x → Q x`, which any `x` with `P x` false satisfies (the generated vacuous witness; M85). M18, M85. **Milestone 3.**
  - 06-06 *Negating quantified statements* [E]: `¬ ∀ x, P x` is `∃ x, ¬ P x` and `¬ ∃ x, P x` is `∀ x, ¬ P x` (`Classical.not_forall`, `not_exists`, both core [V]); which direction needs classical logic; pushing a negation through alternating quantifiers step by step (I150); the prove-or-refute workflow the gate uses: write the negation, then decide which side to prove.
- **Misconceptions:** M15, M16, M17, M18, M19, M85, M89.
- **Figures:** I9 (revisited), I13, I14, I52, I53, I54, I150.
- **Labs:** Quantifier Game (∀∃ mode), Proof Theater.
- **Exercises:** **Gate 06:** four statements with alternating quantifiers over `Nat` and `List`; prove or refute each (prove-or-refute slots, §7.8); paper item. **Twin:** the same over `Bool → Bool` functions. Stretch: "every list is empty or has a maximum", stated and proved.
- **AI segment:** `ai/1-swapped-quantifiers` · contract · flawed · `spec-mismatch` · revealed_by `statement-lock`. A spec says "there is a timeout that works for every request" where "for every request there is a timeout" was meant.
- **Two-handed pairs:** an index where the list holds `x` (code); an `n` with `n * n > 100` (math).
- **Skills:** intent, reading-goals.

##### 07 · Equality: computing versus proving (`chapters/07-equality`) — spine · essentials

- **Hook:** `example (n : Nat) : n + 0 = n := rfl` is accepted; `example (n : Nat) : 0 + n = n := rfl` is rejected with a type-mismatch error [V]. Is Lean inconsistent?
- **Goals:** definitional versus propositional equality; `rw` as find-and-replace with a proven equation; what `rw … at` leaves behind; the binder fence; `calc`; a first arithmetic closer.
- **Lessons:**
  - 07-01 *Why `n + 0` reduces and `0 + n` does not* [E]: `#print Nat.add`; `#reduce`; the Evaluation Stepper on both terms (I16, frames checked by `rfl` in CI). Introduces `unfold`, `change`. M32, M33.
  - 07-02 *`rw` is find-and-replace with a proven equation* [E]: matches highlighted, `←`, several rules, the closing `rfl` attempt (I15, generated). `rw` needs an equation or an iff: with `h : a ≤ b` Lean says "Invalid rewrite argument" [V] (M87). **Reading a lemma name**, the first library facts: `Nat.add_zero`, `Nat.zero_add`, `Nat.add_comm`, `Nat.succ_eq_add_one`; the core convention (`_comm`, `_assoc`, `_left`/`_right`, `succ`); guess a name and `#check` it. `▸` and `congrArg` as term-mode equality. Introduces `rw`, `symm`. M34, M87.
  - 07-03 *`rw … at`, and the dagger it leaves* (core): the old hypothesis survives as `v✝` when something depended on it (I55, generated). Introduces `rw … at`, `rwa`. M29.
  - 07-04 *The binder fence* (core): `rw` cannot reach a term that mentions a bound variable (the generated "did not find an occurrence" error) (I17); `funext`; `simp only` appears only in a `:::preview`. Introduces `funext`. M35.
  - 07-05 *Proofs by calculation, and a first arithmetic closer* [E]: `calc` chains with one reason per link, side by side with a paper calculation (I46); `omega` as a declared black box: it closes linear arithmetic over `Nat` and `Int` (addition, multiplication by constants, division and remainder by constants, truncated subtraction) and gives up on `x * y` (I47; the generated failure). Opened in 10-02. A `:::from-math` live-link block offers three Mathlib calculations with `ring` and `linarith` (optional, ungraded). The math Core (`07-05-ex2m`) ends with a `calc` chain of two `≤` links over `Int` (`a + c ≤ b + d` from `a ≤ b` and `c ≤ d`), the inequality shape 31-05 returns to with Mathlib. Introduces `calc`, `omega`. M46 (preview).
- **Misconceptions:** M29, M32, M33, M34, M35, M46 (preview), M87.
- **Figures:** I15, I16, I17, I46, I47, I55.
- **Labs:** Evaluation Stepper, Tactic Predictor (rewrite mode).
- **Exercises:** **Gate 07:** part A, rewrite chains with `rw` and `calc` only (`tactics_deny = ["omega"]`); part B, two calculations where `omega` is allowed; a "predict the goal after this `rw`" item graded against the generated state; paper item. **Twin:** list identities.
- **AI segment:** `ai/1-hallucinated-lemma` · repair · flawed · `hallucinated-lemma` · revealed_by `elab-error`. A proof cites `Nat.zero_add'`, which does not exist; the generated "unknown identifier" error teaches `#check`. `ai/2-real-lemmas` · repair · **correct** · revealed_by `axioms`: an assistant's three-link `calc` repair cites `List.append_nil`, `List.length_append` and `Nat.add_comm`; each `#check` card says what the message says, the axiom list is standard, and two kills hold. Added in the spine review, round 4, to break a run of nine flawed items (05-ai2 to 12-ai1).
- **Two-handed pairs:** simplifying a compiler expression (code); an algebraic identity over `Nat` (math).
- **Skills:** reading-goals, evidence.

**Checkpoint CP1** (`checkpoints/CP1-after-07`): chapters 00–07.

---

#### Part III — Induction, automation, honest statements, trust

##### 08 · Induction is recursion that returns a proof (`chapters/08-induction`) — spine · essentials

- **Hook:**
  ```lean
  def sumTo : Nat → Nat
    | 0 => 0
    | n + 1 => (n + 1) + sumTo n
  -- #guard checks 2 * sumTo n = n * (n + 1) for every n < 1000. Prove it for every n.
  ```
- **Goals:** induction as a recursive function that builds proofs; induction on ℕ, lists and trees; generalizing the induction hypothesis; strong and functional induction; inductive predicates as rules that build proofs.
- **Arithmetic plan (binding, verified at design time [V]):** every required 08 exercise closes with `rw`, the induction hypothesis and `omega` on a *linear* goal: `double n = 2 * n`, `length (xs ++ ys) = length xs + length ys`, `size (mirror t) = size t`, `revAcc xs acc = reverse xs ++ acc` (with `generalizing acc`), and parity (`∃ k, n = 2 * k ∨ n = 2 * k + 1`). The `sumTo` step is nonlinear: `omega` alone fails on it (it treats `(k+1) * (k+1+1)` as an opaque atom [V]). It is therefore **not** required content in 08: it is the chapter's Stretch, with every lemma name supplied and a `#check` card for each (`Nat.mul_add`, `Nat.add_mul`, `Nat.mul_comm`, `Nat.add_comm`), closed by a `calc` chain of single `rw` links [V]. 10-05 finishes it properly with `simp only […]; omega` [V], and 34-02 with `ring`. A `:::from-math` line says: "in Mathlib, `ring` does this in one step (31-03); core Lean has no `ring`, so here you see the steps."
- **Lessons:**
  - 08-01 *Dominoes and the recursion mirror* [E]: the induction hypothesis is the recursive call (I20); `double n = 2 * n`; `Nat.rec` once, in a `:::deeper` fold. Introduces `induction … with`. M33 (revisit), M38.
  - 08-02 *ℕ and List in the same lesson* [E]: `length_append` and `double`, both linear; the two step goals side by side (generated); every natural number is even or odd, by induction with `omega` closing each step (the math example). The `:::read-the-error` block reads an induction step whose hypothesis was not used (generated); omega's nonlinear failure moves to the Stretch. M39, M46.
  - 08-03 *Trees: one hypothesis per child* (core): `size (mirror t) = size t` (I56); a tree whose node holds a `List` of children (a nested inductive, the shape of an AST or a JSON value), its `size` by structural recursion through the list; proofs about it are a worked example in REASON, not a second Stretch (a recursive theorem, the course's thesis that induction is recursion, in its plainest form).
  - 08-04 *When the hypothesis is too weak* [E]: tail-recursive `revAcc` stuck, then `induction xs generalizing acc` (I22, both states generated); the same by hand with `revert` and `clear`; the "why generalize" explanation salvaged from the StackVM README. Introduces `induction … generalizing`, `revert`, `clear`. M40. **Milestone 4.**
  - 08-05 *Strong and functional induction* (core): `induction n using Nat.strongRecOn`, where every earlier domino is available (I151); `fun_induction` and `fun_cases` and how their cases mirror the function's branches (I57, generated). Introduces `induction … using`, `fun_induction`, `fun_cases`.
  - 08-06 *Inductive predicates: rules that build proofs* [E]: `inductive Ev : Nat → Prop` with the rules `Ev 0` and `Ev n → Ev (n + 2)`; a proof is a derivation tree built from the rules (I152); `cases h` on `h : Ev (n + 2)` asks which rule built it, and `induction h` is induction on the derivation (rule induction), both with generated states; then a first look at `Sorted` as rules, which 09-02 uses. Builds on 05-02, where `cases` on `p ∨ q` already analysed a proof. Introduces the two hypothesis forms of `cases` and `induction`. M94.
- **Misconceptions:** M33 (revisit), M38, M39, M40, M46, M94.
- **Figures:** I9 (revisited), I20, I21 (revisited), I22, I47 (in the Stretch), I56, I57, I151, I152; a generated Goal Tree of an induction.
- **Labs:** Proof Theater, Goal Tree.
- **Exercises:** **Gate 08:** a list lemma that needs generalizing plus a tree lemma (statements supplied; tactics introduced so far; `omega` allowed); paper item. **Twin:** a tail-recursive power function and a different tree function. Stretch (one, §7.10): `sumTo` and `sumOdd` with supplied lemma names (closed again in 10-05); the list-of-children tree's property is a worked example in 08-03. Mixed items start.
- **AI segment:** `ai/1-decide-not-induction` · claim · flawed · `tests-not-proof`, `statement-weakened` · revealed_by `statement-lock`. A "proof for all n" that checks `n < 100` with `decide` inside a lemma whose statement has a hidden bound.
- **Two-handed pairs:** `length (xs ++ ys)` (code); every natural number is even or odd (math). The sum of the first n odd numbers is the Stretch.
- **Skills:** reading-goals, intent.

##### 09 · Recursion, termination and specifications (`chapters/09-recursion-and-specs`) — spine · essentials (09-02, 09-03) · core

- **Hook:** a `collatz` definition. Lean refuses it and shows the goal `3 * n + 1 < n` (generated). Does this function terminate? (Nobody knows.)
- **Goals:** specification versus implementation; complete-enough specs; soundness versus completeness; structural and well-founded recursion; what `partial` and fuel cost; a verified function inside a running program.
- **Lessons:**
  - 09-01 *A short spec and a fast implementation* (core): slow and fast `fib`; Euclid's `gcd` against divisibility (I24). Introduces `split`.
  - 09-02 *Specifying a sort* [E]: `Sorted` as an inductive predicate, building on 08-06 (I61, revisiting I152); "sorted" alone is not enough (the always-`[]` sort satisfies it); permutation (`List.Perm`, written `~` after `open List`, because the notation is scoped [V]) is needed too; soundness versus completeness (I62). Core Lean has no `List.Sorted` [V]: course files define their own. M71.
  - 09-03 *Termination* [E]: structural recursion, `termination_by`, `decreasing_by`, measures (I23); Collatz as the honest limit; totality is not speed (Ackermann). A definition by well-founded recursion is irreducible: `rfl` and `decide` fail on it even for closed inputs (the generated failure on gcd by subtraction [V]), so it is tested with `#guard` and reasoned about with its equation lemmas; prefer structural recursion when a function must compute inside proofs. Introduces `termination_by`, `decreasing_by`, and `split` on every path (09-01 introduces it first on core paths), because every such equation in the chapter is an `if` (`DECISIONS/0006`). M41, M78, M93.
  - 09-04 *`partial`, fuel and `partial_fixpoint`* (core): you can run a `partial` function but not unfold it; a fuel function returns `Complete | OutOfFuel`, never a bare `none` (I63; salvages the old Ch04 idea and fixes its R1 D5 bug); for `Option`-valued or monadic definitions, `partial_fixpoint` [V] gives a definition you can still reason about, with the equation it provides shown in a generated demo. M42, M66.
  - 09-05 *Verifying `insert`* (core): prove that `insert x` preserves the inductive `Sorted`, using `split`, `cases`, `constructor` and `omega`; then insertion sort is sorted, by induction. The permutation half is shown in a `:::preview` and finished in 10-05. **Spike rule:** the reference solution must pass the 09 tactic policy before the lesson text is written (§12.9); if it cannot, the exercise moves to 10-05 and `DECISIONS.md` records it.
  - 09-06 *Run it: a verified function in a real program, in your own project* (core; optional on the math paths): `def main : IO Unit` with the `do` notation of 02-06, reading lines from standard input, `Array` and `String` basics; the learner creates a standalone Lake project (`lake new`, `lean-toolchain` matching the course pin, `lake build`, `lake exe sortlines`; I158) with `./prove my-proofs export` and checks it with `./prove doctor --project`; the proved core inside an unproved shell (I69); a proof about an `Except`-valued `do` function, the 02-06 config check over numbers (`checkRange_ok`, and the code Core item's `addChecked_ok`), so chapter 20 and Gate 20 meet `do` in a proof before (AUDIT-LOG/09, fixer round 4); `:::not-proved` says exactly what the theorem covers (the pure function) and what it does not (I/O, parsing, the compiler).
- **Misconceptions:** M41, M42, M66, M71, M78, M93; M1 (preview).
- **Figures:** I23, I24, I61, I62, I63, I69, I152 (revisited), I158.
- **Labs:** Proof Theater, Goal Tree.
- **Exercises:** **Gate 09:** (a) a supplied `maxList` with its spec in two halves, "the result is in the list" (soundness) and "every element is at most the result" (completeness), both proved; (b) a supplied `log2` accepted by Lean through `termination_by` with an explicit `decreasing_by` proof (§7.5). **Twin:** `minList` and a digit-count function. Stretch: `gcd` correct against `∣`.
- **AI segment:** `ai/1-partial-def` · claim · flawed · `partial-def` · revealed_by `elab-error`. An AI writes `partial def` and "proves" a property with a lemma that only restates the definition; the learner shows the theorem says nothing about the function.
- **Two-handed pairs:** sorting (code); `gcd` and `fib` (math).
- **Skills:** intent, abstraction, evidence.

##### 10 · Automation, honestly (`chapters/10-automation`) — spine · essentials (10-01, 10-02, 10-05) · core

- **Hook:** `example (x : Nat) : x - 1 + 1 = x := by omega` fails with "No usable constraints found…" [V]; with `(h : 0 < x)` it succeeds [V]. What changed? (The prose quotes the generated message; it does not claim `omega` printed a counterexample here.)
- **Goals:** `simp` as oriented rewriting; each decision procedure's territory and how it fails; `grind` and `try?`; automation versus understanding.
- **Lessons:**
  - 10-01 *`simp` is `rw` in a loop with a stopping rule* [E]: simp sets, `simp only`, `simp?`, `simp_all`, a loop that hits the recursion limit (generated) (I25). Introduces `simp`, `simp only`, `simp?`, `simp_all`. M44.
  - 10-02 *Deciders: `decide`, `Decidable`, `omega`* [E]: what each decides; `if p` needs `Decidable p` (generated error); what a `Decidable` instance carries, from the generated `#print Decidable` on this pin (instances and `deriving DecidableEq` revisit 02-05); `decide` refuses goals with free variables (the generated "Expected type must not contain free variables" message [V]); `omega` opened (I26). The math Core (`10-02-ex2m`) proves a `Nat` difference cast to `Int`, `((a - b : Nat) : Int) = a - b` from `b ≤ a`, with `omega`, and refutes it without the hypothesis at `a = 0`, `b = 1`: a graded cast before 31-02. M3 (revisit), M45, M46, M48.
  - 10-03 *`grind`* (core): congruence closure, e-matching and arithmetic in plain words (I66); `@[grind]` annotations (explaining the attributes the old course sprinkled unexplained); reading a `grind` failure. The salvaged `clampBackoffMs` pair (`fun_cases`, introduced in 08-05, versus `grind`) as the code example, run against the tactic policy before the lesson is written. Introduces `grind`.
  - 10-04 *`try?` and the suggestion workflow* (core): accept a suggestion, read it, shrink it (I67). Introduces `try?`, `try`, `first`.
  - 10-05 *When automation hides the idea* [E]: predict what `simp` leaves (I65, generated before/after); EXPLAIN IT after every automated close; finish 08's `sumTo` Stretch with `simp only […]; omega` (required content uses only tactics on the Essentials path: `grind` from 10-03 appears only in a `:::preview`). A core-path practice item (not on the Essentials path) finishes 09-05's permutation half. Introduces `simpa`. M47.
- **Misconceptions:** M3 (revisit), M44, M45, M46, M47, M48.
- **Figures:** I25, I26, I65, I66, I67.
- **Labs:** Tactic Predictor (territory mode), Proof Theater.
- **Exercises:** **Gate 10:** for eight goals, pick the tactic whose territory fits (the grader runs each choice; Tactic Predictor variants); three lemmas with `grind` and `simp_all` denied; one "predict `simp`'s residue" item graded against the generated state. **Twin:** a different goal set.
- **AI segment:** `ai/1-simp-everywhere` · repair · flawed · `deprecated-name` · revealed_by `elab-error`. A non-terminal `simp` that breaks when a lemma is removed; the fixture ships two versions of a small course library module. `ai/2-pinned-simp` · repair · **correct** · revealed_by `axioms`: an assistant replaces a teammate's non-terminal `simp [elapsedMs]` with the `simp only` call `simp?` prints for it; the evidence is the `simp?` comparison, a build with no unused-argument warning, the axiom list and two kills. Added in the same round. With 07-ai2 and 10-ai2 the spine has 4 correct AI items in 17 (24 %), and from 05 on no more than three flawed items run in a row.
- **Two-handed pairs:** `if x ∈ list` (code); "is 91 prime?" by `decide` (math).
- **Skills:** evidence, reading-goals.

##### 11 · Stuck: triage a failing proof (`chapters/11-stuck`) — spine · essentials (11-01, 11-02, 11-03) · core

- **Hook (salvage R1 #1, `@readonly`):** `theorem refund_ok … := by unfold refund; split <;> omega` with one case failing. Is the code wrong, the theorem wrong, or the proof?
- **Goals:** the four-way triage; fast counterexamples; finding the lemma you need; lemma extraction and top-down development; strengthening statements; shrinking a problem until it is small enough to read or to ask about.
- **Lessons:**
  - 11-01 *Four reasons a proof is stuck* [E]: (a) a bug in the code, (b) a false statement, (c) a hypothesis or invariant too weak, (d) true, needs a lemma (perhaps a more general one) (I58). The old course had three; (d) is the most common. M30 (revisit), M72.
  - 11-02 *Find the counterexample first* [E]: `#eval` over small inputs, `decide` on bounded instances, proving `¬ statement`.
  - 11-03 *Find the lemma: hover, `#check`, the naming convention, `exact?`, Loogle* [E]: the core part of the search ladder (I28): hover and go-to-definition; guess a name from the Init/Std convention (`List.length_append`) and `#check` it; `exact?`, `apply?`, `rw?` and `show_term`, and what their failure does and does not mean; Loogle by pattern; reading the doc-gen page for a namespace; one sentence on Mathlib's root `dvd_trans` as `Nat.dvd_trans` stated for every semigroup, a preview of 30-02. Introduces `exact?`, `apply?`, `rw?`, `show_term`. M47 (revisit), M49.
  - 11-04 *Extract a lemma: top-down with `sorry`* (core): `have`, then a named lemma; `sorry`-first top-down development; the `sorryAx` count falling as lemmas are proved.
  - 11-05 *Strengthen the statement* (core): proving more makes the induction go through; bridges to generalization (08) and inductive invariants (26). M40 (revisit).
  - 11-06 *Shrink the problem: long goals, fragile names and the minimal working example* (core; on every core path): `set_option pp.*`, `show`/`change` to restate, dagger names; raising `maxHeartbeats` is not a fix; then strip a failing proof down to a self-contained minimal working example that runs on live.lean-lang.org, the form in which to ask for help on the Lean Zulip (I155). Introduces `trace_state`, `rename_i`. M77. (Essentials learners get the same MWE recipe as the reference page's "how to ask for help" card (§10.1), linked from 11-03's PRACTICE, and a drill rep, §4.13.)
- **Misconceptions:** M30, M40, M47, M49, M72, M77.
- **Figures:** I28, I58, I155; generated before/after states for each triage class.
- **Labs:** Proof Theater, Tactic Predictor.
- **Exercises:** **Gate 11:** three stuck proofs, one each of kinds (a), (b), (d). Fix the code, the statement or the proof. Supplied statements are locked; where the statement is wrong, the gate gives the intended prose and grades the learner's new statement by mutation (decidable inputs, §5.1). **Twin:** a different domain (salvage the `% 0` and tracker cases; the salvaged `chargeWithReserve` guard trap), with a number-theoretic variant for the math lens.
- **AI segment:** `ai/1-maxheartbeats` · repair · flawed · `heartbeat-masking` · revealed_by `policy`. An agent "fixed" a timeout with `set_option maxHeartbeats 0` (and a raised `maxRecDepth`) around a `simp` that unfolds a recursive function thousands of times. On this pin a `simp` that really loops stops at the recursion limit, which `maxHeartbeats 0` does not lift (`chapters/11-stuck/demos/LoopLimits.lean`).
- **Two-handed pairs:** a refund cap (code); a divisibility lemma that needs a helper (math).
- **Skills:** reading-goals, evidence, adversarial-inputs.

##### 12 · Statements that say what you mean, and what Lean actually checked (`chapters/12-honest-statements`) — spine · essentials (12-01, 12-02, 12-03, 12-05, 12-06) · core

- **Hook:** two files that build clean:
  ```lean
  def Sorted (xs : List Nat) : Prop := xs.Pairwise (· ≤ ·)
  def mySort (_xs : List Nat) : List Nat := []
  theorem mySort_sorted (xs : List Nat) : Sorted (mySort xs) := by simp [mySort, Sorted]   -- [V]
  ```
  and `axiom cheat : 1 = 2` with `theorem one_eq_two : 1 = 2 := cheat` (no error, no warning; `#print axioms` lists `cheat`). Checked by the kernel. Is `mySort` verified? Which command should you have run?
- **Goals:** a proof is only as good as its statement; vacuity and witnesses; junk values; mutants and kills; the trust ladder, hands-on; auditing someone else's proof; choosing a branch.
- **Lessons:**
  - 12-01 *A proof is only as good as its statement* [E]: incomplete specs; the statement card (I3 revisited). M1, M71 (revisit).
  - 12-02 *Vacuity and witnesses* [E]: contradictory hypotheses build silently; write `example : ∃ x, H x`; the unused-hypothesis linter (generated warning). M20 (revisit).
  - 12-03 *Junk values* [E]: `7 / 0 = 0`, `0 - 1 = 0` (generated); why total functions plus guard hypotheses are a sound design; how an unguarded statement becomes true for the wrong reason (I19b). Two-handed: an average (code) and a field quotient (math, `:::from-math` live link). M51 (revisit), M52.
  - 12-04 *Mutants and kills* (core): a statement must reject wrong implementations; `./prove mutate`; when the statement cannot be decided, prove `holds_ref` and `kills_*` instead (§5.1) (I59; Mutation Arena).
  - 12-05 *The trust ladder* [E]: green build → `sorry` warnings → `#print axioms` (a custom axiom; `native_decide`'s per-use axiom in a `@readonly` demo [V]) → statement lock (`./prove check`) → kernel replay → `lake comparator` (I60, I37). Allow-lists, not deny-lists. The trunk keeps the ladder and one command per rung; comparator's internals and the sandbox (`./prove check --sandbox` runs only on a Linux host with unprivileged user namespaces, not inside the dev container or Codespaces; the sandboxed verdict otherwise comes from CI, §8.2) move to a `:::deeper` fold and to 41-05. M7 (revisit), M8.
  - 12-06 *Audit someone else's proof, then choose your branch* [E]: a checklist for any PR, human or AI: statement diff, axioms, witnesses, hypotheses used, mutants or kills, banned constructs (I64); three PR fixtures, each with a verdict and the command that is the evidence; then "Choose your branch" with both capstones shown and, per branch chapter, the subject knowledge it assumes and the first-time lesson that teaches it (I39; §2.7). 12-06 must not require 12-04 (the math-express path skips it): the checklist explains mutants and kills in two sentences. M76. **Milestone 5.**
- **Misconceptions:** M1, M7, M8, M20, M51, M52, M71, M76.
- **Figures:** I3, I19b, I37, I39, I59, I60, I64.
- **Labs:** Mutation Arena, Spot the Plausible Proof.
- **Exercises:** **Gate 12** has two parts. Part A, statement writing: given an implementation and a prose requirement, write the statement; it must be proved for the reference (by the learner), refuted on every hand mutant and every killable systematic mutant, and have satisfiable hypotheses (witness). Part B, audit: three unseen PR fixtures; for each, a verdict (`accept` / `reject`) and the evidence command, graded against a protected verdict file; then fix one. **Twin:** a different function and three other fixtures.
- **AI segment:**
  - `ai/1-weak-spec` · claim · flawed · `spec-incomplete` · revealed_by `mutation`. The `mySort` pattern with a confident message.
  - `ai/2-correct-spec` · claim · **correct** · `correct` · revealed_by `mutation`. The learner supplies the evidence (mutants killed, witness, axioms).
  - `ai/3-axiom-pr` · review · flawed · `axiom-smuggled` · revealed_by `axioms`.
- **Two-handed pairs:** a sort's spec (code); "f is injective on the evens" (math).
- **Skills:** intent, evidence, acceptance.

**Checkpoint CP2** (`checkpoints/CP2-after-12`). The Essentials track ends with the essentials capstone (§4.12).

---

### 4.5 The Software branch (chapters 20–26, core package)  [CURRICULUM]

Entry: CP2. `do`, `Option`, `Except` and `State` come from the spine (02-06), so the branch can start at once. Every chapter README lists its "Assumed knowledge"; where that knowledge is not taught in the spine, a first-time lesson teaches it from zero (23-00, 26-00), on the path for the Math lens. Lean files import nothing beyond `Init`/`Std` (plus `Std.Tactic.BVDecide` in 23 and `Std.WP` in the experimental lesson 22-05).

##### 20 · Programs that do things (`chapters/20-programs-that-do-things`) — software · core

- **Hook:**
  ```lean
  def sumArr (a : Array Nat) : Nat := Id.run do
    let mut s := 0
    for x in a do s := s + x
    return s
  -- `mut` looks like mutation. What does a proof see?
  ```
- **Goals:** `do`, `mut` and `for` as pure functions; `==` versus `=` in proofs; arrays, hash maps and the cost model; executables with a functional core and an imperative shell; proving loops by equivalence.
- **Lessons:**
  - 20-01 *`mut` and `for` are notation*: building on 02-06, `Id.run`, `let mut` and `for` desugar into pure rebinding and folds (I70, I148 revisited); errors as values inside loops (`Except` with early return). M58, M90 (revisit).
  - 20-02 *`==` versus `=` in proofs: `BEq`, `LawfulBEq`, `DecidableEq`*: `==` comes from a `BEq` instance, a function someone wrote or derived; theorems about `List.contains` and `List.elem` need `LawfulBEq`, which `DecidableEq` provides; the proof failure each missing instance causes, as generated errors (I156). M4 (revisit), M92.
  - 20-03 *Arrays, hash maps and the cost model*: `Array` versus `List`; `Array.set` updates in place only when the array is not shared (I71; corrects the old Cp3 claim); `Std.HashMap` with your own key type (`deriving BEq, Hashable`); tail recursion, `@[specialize]` and compiled versus interpreted `#eval`, as a short note; a Std lemma hunt (`Array.size_push`) with the 11-03 ladder. M64.
  - 20-04 *IO and executables*: a Lake `exe`, `main`, a functional core with an imperative shell (I69 revisited); what you can and cannot prove about `IO`. M2 (revisit).
  - 20-05 *Proving loops by equivalence*: relate a `for` loop to `foldl`, then prove by induction on the array's list; `fun_induction` (I72).
- **Misconceptions:** M2 (revisit), M4 (revisit), M58, M64, M90 (revisit), M92.
- **Figures:** I69, I70, I71, I72, I148 (revisited), I156.
- **Exercises:** **Gate 20:** the pure core of a CLI config validator: parse-then-print round trip on valid input (statements supplied). **Twin:** a log-line parser. Salvaged Cp2 idempotency law (`applyEntry (applyEntry s e) e = applyEntry s e`) as the Stretch.
- **AI segment:** `ai/1-io-in-proof` · claim · flawed · `spec-mismatch` · revealed_by `human` (allowed from 06). An "IO-verified" claim whose theorem is about a pure helper the program never calls.
- **Skills:** abstraction, evidence, search.

##### 21 · Invariants in types (`chapters/21-invariants-in-types`) — software · core

- **Hook:** `def third (xs : Array Nat) : Nat := xs[2]` fails with "failed to prove index is valid" and a goal `2 < xs.size` (generated). Where would that proof come from?
- **Goals:** bounds as propositions; subtypes and `Fin` carrying invariants; proofs in structure fields; smart constructors; intrinsic versus extrinsic invariants.
- **Lessons:**
  - 21-01 *Bounds are propositions*: `xs[i]` needs `i < xs.size`; `xs[i]?`, `xs[i]!`; `if h : i < xs.size then xs[i] else …` (I73); beside it, a case split on a computed value that keeps its equation: `cases h : e`, `rcases h : e`, `match h : e` (ruling 0007 #5). Introduces `cases h : e`, `rcases h : e`. M48 (revisit).
  - 21-02 *Subtypes*: `{x : Nat // x > 0}`, `.val`, `.property`; smart constructors (I33 software skin). Introduces `ext`, `subst`.
  - 21-03 *`Fin` and indices*: `Fin n` is a `Nat` plus a proof, not a machine word (I75; corrects R1 D7); `advanceCursor` (salvage); bridging `↑i` with `push_cast`/`norm_cast`/`exact_mod_cast` for arithmetic, and `Fin.ext`/`Fin.val_inj` for equalities of `Fin` values (in core, `exact_mod_cast` does not turn `↑a = ↑b` into `a = b` for `Fin` [V]); a note on `Coe`, `CoeFun` and `CoeSort`, the mechanism behind `↑`. Introduces `push_cast`, `norm_cast`, `exact_mod_cast`. M59.
  - 21-04 *Structures that carry invariants*: `NonEmptyList`; a traffic split in basis points that sums to `10000` (salvage Ch09/Cp1); smart constructors returning `Option` (I74); proofs are erased at run time.
  - 21-05 *Inside or beside the type*: intrinsic versus extrinsic invariants; when each hurts (obligations everywhere, `rw … at` with dependents) (I76). M29 (revisit), M43 (preview). **Milestone 6 (software).**
- **Misconceptions:** M29, M43 (preview), M48, M59.
- **Figures:** I33, I73, I74, I75, I76.
- **Exercises:** **Gate 21:** a bounded queue whose capacity is in the type; hidden checks prove properties of the learner's definitions and run `#guard` evaluations. **Twin:** a percentage type.
- **AI segment:** `ai/1-get-bang` · review · **correct** · revealed_by `axioms` (the agent replaced `get!` with a `Fin` index and the obligations are discharged; the learner records the evidence). `ai/2-bang-is-safe` · claim · flawed · `overclaimed-evidence` · revealed_by `eval` ("safe: it compiles"; a `#guard` shows the default value on an out-of-bounds index).
- **Skills:** abstraction, adversarial-inputs.

##### 22 · Loops, contracts and Hoare triples (`chapters/22-hoare-triples`) — software · core (22-05 experimental, on no path)

- **Hook:** the old course proved only "if `bsearch` finds something, it is correct". `bsearch` returns `none`. Does that mean the key is absent?
- **Goals:** program meaning from first principles on an embedded language; Hoare triples and weakest preconditions; loop invariants; soundness and completeness; the shipped experimental tools, firewalled.
- **Lessons:**
  - 22-01 *A tiny language and what its programs mean*: a small imperative language `Cmd` embedded in Lean as a syntax tree, and its evaluator, a Lean function from a command and a state to a state (the evaluation, drawn step by step, in I77's first frames). For a reader who has never seen program semantics, this lesson is the whole idea: a program is data, and its meaning is a function. M75 (preview).
  - 22-02 *Hoare triples and weakest preconditions*: a triple as a contract (I35); `wp` computed by a Lean function and flowing backward through a program (I77); a triple with an unsatisfiable precondition says nothing; a weak postcondition passes. M60, M75.
  - 22-03 *Loop invariants*: the invariant is not the loop condition; it holds before and after each pass and at exit (I78); linear search in `Cmd`. M61.
  - 22-04 *Sound and complete*: binary search proved in both directions (I79; fixes R1 D8 `bsearch_sound`; salvaged `bsearch` with `termination_by` and the `fun_induction` worked proof). M71 (revisit).
  - 22-05 *Lean's shipped tools* (experimental, `track: mastery`): `vcgen` (experimental; `import Std.WP`; the option `experimental.vcgen` only silences its warning [V]) works on `Std.WP` triples, so the lesson states its triples in `Std.WP` form [V]; `mvcgen` (`import Std.Tactic.Do`) proves the same `for` loop on `Std.Do` triples with a deprecation warning [V], so it appears only in a "legacy you will meet" box inside a demo that pins the warning. A `:::deeper` section covers contracts on definitions (`requires`/`ensures`): they apply to `Id`-valued definitions, where a correct `ensures` proves and a wrong one is rejected with its unproved conditions listed [V], and a weak `ensures` passes; on a pure `Nat → Nat` definition they fail to elaborate [V]. Version firewall banner (I80) generated from facts. Never names `vcN` case tags. **Spike rule:** no prose until one complete `vcgen` loop proof on a `Std.WP` triple and the contract demo are committed demos on the pin. M60 (revisit), M75 (revisit), M80.
- **Misconceptions:** M60, M61, M71 (revisit), M75, M80.
- **Figures:** I35, I77, I78, I79, I80.
- **Exercises:** **Gate 22** (stable path only): integer square root or array maximum in `Cmd`, with invariant and triple. **Twin:** linear search, completeness included. Stretch (ungraded, firewalled): the same function with `vcgen`.
- **AI segment:** `ai/1-false-precondition` · contract · flawed · `vacuous-hypotheses` · revealed_by `witness`. A contract `requires n < 0` on a `Nat` argument; every postcondition "verifies".
- **Skills:** intent, evidence, acceptance.

##### 23 · Bits, overflow and `bv_decide` (`chapters/23-bits`) — software · core

- **Hook (salvage R1 #9):** `def canAfford (bal cost fee : UInt64) : Bool := cost + fee ≤ bal`. With `bal = 100`, `cost = 2^64 - 1`, `fee = 2`, what does it return? Why? (Generated.)
- **Goals:** fixed width as arithmetic modulo 2ⁿ; how `UInt64`, `BitVec` and `Nat` relate; finding overflow; `bv_decide` and its trust story; what each decider trusts.
- **Assumed knowledge:** binary numbers, bytes and what a SAT solver does; taught from zero in 23-00 for the Math lens.
- **Lessons:**
  - 23-00 *Bits, bytes and SAT from zero* (`lane: first-time`): binary notation, a byte as eight bits, wrap-around on a fixed number of bits, little- and big-endian order (I162); what a SAT problem is and what a certificate that a formula has no solution proves; no proofs; `#eval` and small definitions checked by `#guard`.
  - 23-01 *Fixed width*: `UInt64`, `BitVec`; the `UInt8` clock beside the `Nat` line (I81); `toNat` lemmas. M59 (revisit).
  - 23-02 *Find the overflow*: `#eval` counterexamples; `decide` at small widths; `bv_decide` refuting the midpoint claim with a concrete counterexample (I82, generated [V]). Introduces `bv_decide`.
  - 23-03 *How `bv_decide` is trusted*: bit-blasting to SAT; the SAT solver is not trusted, Lean checks its LRAT certificate (I36); the axiom list on this pin is generated in a demo: the standard axioms plus a per-proof native axiom (`…._native.bv_decide.ax_…`), because the LRAT checker runs as compiled code [V]; the list differs between versions (version-scoped fact). Corrects R1 D7. M62.
  - 23-04 *Safe midpoint, safe compare*: `lo + (hi - lo) / 2`; `safeCanAfford` (salvage); one bit trick verified (I135).
  - 23-05 *What each decider trusts*: `decide`, `decide +kernel`, `native_decide` (an extra per-use axiom [V], shown in a `@readonly` demo whose `check.toml` declares `expect = "axioms …"`), and `bv_decide`, compared by footprint (I83, generated). Introduces `decide +kernel`. M45 (revisit).
- **Misconceptions:** M45, M59, M62.
- **Figures:** I26 (revisited), I36, I81, I82, I83, I135, I162.
- **Exercises:** **Gate 23:** fix and prove an overflow-safe fee check at 64 bits (`axioms = "standard"`; `native_decide` banned). **Twin:** a saturating counter.
- **AI segment:** `ai/1-native-decide` · claim · flawed · `native-decide-trust` · revealed_by `axioms`. The proof is correct, but the claim "uses only standard axioms" is false.
- **Skills:** adversarial-inputs, evidence.

**Checkpoint CP3-S** (`checkpoints/CP3S-after-23`): chapters 20–23, mixed with the spine.

##### 24 · Parsers, encoders and round trips (`chapters/24-round-trips`) — software · core

- **Hook (salvage R1 #2):** `theorem roundtrip (p : Packet) : decode (encode p) = some p` is proved. Can a different byte string still decode to `p`?
- **Goals:** the stream form of round trip; codec lemmas by induction; injectivity; canonicity (decoder completeness) as a proved theorem; what the proof does not model.
- **Lessons:**
  - 24-01 *Round trip, the weak form*: `decode ∘ encode = some`; what it still allows (I136). M63.
  - 24-02 *The stream form*: `decode (encode p ++ rest) = some (p, rest)`; `takeExact` (salvage Ch15) (I84); why it composes.
  - 24-03 *Proving codec lemmas*: induction on payloads and counts; length prefixes; generalizing what the step changes (the input and the chunk, not the `rest`). Introduces `injection`.
  - 24-04 *Injectivity and canonicity*: injectivity as a corollary; canonicity `decode bs = some (p, rest) → bs = encode p ++ rest`, the theorem the old course lacked (I85). M63 (revisit).
  - 24-05 *What the proof does not model*: a byte-level decoder outside Lean versus the proved model (I86); the old Heartbleed and "zero smuggling" claims removed. `:::built-but`.
- **Misconceptions:** M63, M79 (preview).
- **Figures:** I84, I85, I86, I136.
- **Exercises:** **Gate 24:** a TLV codec; the learner writes the canonicity statement, graded by mutation against decoders that accept junk (decidable over a finite hidden set of byte strings). **Twin:** a LEB128 varint codec.
- **AI segment:** `ai/1-roundtrip-only` · review · flawed · `spec-incomplete` · revealed_by `mutation`. Round trip only; a decoder that accepts non-canonical input passes it.
- **Assumed knowledge:** none beyond the spine; TLV and LEB128 are defined in 24-01's and 24-04's trunk.
- **Skills:** acceptance, adversarial-inputs, search (Std `List` lemma hunts for `take`/`drop`/`append`).

##### 25 · Refinement: fast code, simple model (`chapters/25-refinement`) — software · core

- **Hook:** an `Array` ring buffer and a `List` queue agree on ten thousand random operation sequences. One proof replaces all of those tests, and the next ten thousand.
- **Goals:** refinement as a commuting square through an abstraction function; stuttering steps; the trust gap of fast implementations; Lean as a test oracle for code in another language.
- **Lessons:**
  - 25-01 *Abstraction functions and the commuting square*: `abs (implOp s) = specOp (abs s)` (I87, with a stuttering edge; salvage the Ch12 diagram). M73.
  - 25-02 *Ring buffer refines `List`*: `wrapAdd` and modular indices (salvage Cp3; the "zero-allocation" claim removed) (I88).
  - 25-03 *Stuttering steps*: compaction changes the implementation, not the model; the `replayLog_compactLog` key lemma (salvage Ch12).
  - 25-04 *Fast code, slow spec*: `@[implemented_by]` and `@[csimp]`, and the trust gap each opens (I89). M79.
  - 25-05 *Lean as an oracle*: a compiled Lean model reads a hand-written line protocol on standard input (one operation per line, space-separated tokens, parsed by a small total parser in the chapter's own code; no `Lean.Json`, which is not available without `import Lean` [V] and would enlarge the executable); a fixture implementation (optional Python, standard library only) is checked against it by a driver the engine runs, with shrinking; the model gap; Cedar's verification-guided development worded per §12.8; the Lean-only fallback where the "implementation" is an imperative Lean program (I90). M74.
- **Misconceptions:** M73, M74, M79.
- **Figures:** I86 (revisited), I87, I88, I89, I90.
- **Exercises:** **Gate 25:** a memo table in front of a pure function; the learner writes the abstraction function and the refinement statements (stage IV; mutation on decidable inputs plus proof). **Twin:** a set implemented as a sorted list.
- **AI segment:** `ai/1-implemented-by-swap` · review · flawed · `implemented-by-swap` · revealed_by `human`. The proof is about the model; `implemented_by` points at an unrelated fast function. `ai/2-oracle-overclaim` · claim · flawed · `tests-not-proof` · revealed_by `human` ("a million differential cases passed, so the service is verified").
- **Skills:** abstraction, evidence.

##### 26 · State machines and inductive invariants (`chapters/26-state-machines`) — software · core

- **Hook:** your lease protocol must have at most one leader. Ten thousand random runs never showed two. Your induction proof still fails, in a state no run ever reached.
- **Goals:** systems as state plus a step relation; `Reachable` as an inductive predicate; a model checker that cannot confuse "safe" with "out of fuel"; counterexamples to induction; safety over real data; a spec-first workflow with an agent.
- **Assumed knowledge:** nodes, messages, crashes, leases and fencing tokens; taught from zero in 26-00 for the Math lens.
- **Lessons:**
  - 26-00 *Distributed systems words from zero* (`lane: first-time`): nodes and messages, a crash, a timeout, why two nodes can both believe they lead, a lease, and a fencing token, on a message timeline (I93, first frames); no Lean.
  - 26-01 *Transition systems*: a state structure, `inductive Step`, `inductive Reachable`, traces (I91).
  - 26-02 *Your own model checker*: BFS over a finite model returning `Complete | Violation trace | OutOfFuel` (I63b, the state-graph version of 09-04's I63); prove that a reported `Violation` is real; `:::not-proved` on what `Complete` would need. M66.
  - 26-03 *Inductive invariants and counterexamples to induction*: an invariant that holds on every reachable state but is not inductive; the CTI drawn inside the invariant but outside the reachable set (I92); strengthening (salvaged authority-token invariant, with the correct term "counterexample to induction"). M65.
  - 26-04 *Safety on real data*: fencing tokens and leases (salvage FencingKV's in-flight token bounds) (I93); state safety over data ("the stored epoch never decreases"), never over a flag only the bug sets (fixes R1 D5).
  - 26-05 *Spec-first with an agent*: `CONTRACT.lean` with locked statements, witnesses, mutants and banned constructs; three canned agent outputs; `./prove ai-check --against CONTRACT.lean`; "an agent that edits a check has failed" (I94). An optional, ungraded "bring your own assistant" exercise (§4.11): the learner runs any agent against a supplied `CONTRACT.lean` and judges the result with `./prove ai-check`. A closing `:::deeper` maps what TLC enumerates against what Lean proves, linking the sibling course "Every Possible Future: Hands-On Mastery of TLA+". **Milestone 7 (software).**
- **Misconceptions:** M65, M66.
- **Figures:** I63b, I91, I92, I93, I94.
- **Exercises:** **Gate 26:** a supplied two-phase protocol: find the inductive strengthening and prove safety; refute a mutant protocol with a checker `Violation` confirmed by `decide`. **Twin:** token-ring mutual exclusion.
- **AI segment:** `ai/1-ghost-flag` · contract · flawed · `spec-tautology` · revealed_by `human` (R1 D5 as a fixture). `ai/2-fuel-blind` · claim · flawed · `fuel-blind` · revealed_by `eval`. `ai/3-agent-handoff-ok` · contract · **correct** · revealed_by `mutation`.
- **Skills:** abstraction, intent, acceptance.

---

### 4.6 The Mathematics branch (chapters 30–36, math package)  [CURRICULUM]

Entry: CP2, or CP1 plus the math-express list (§4.2). All files live under `math/` and import `Mathlib` (or narrower Mathlib modules). Every chapter README lists its "Assumed knowledge" (for example: 32 assumes injective and surjective functions, defined in its trunk; 34 assumes school counting; 35 assumes ε–N and ε–δ reasoning; 36 assumes groups). Where the spine does not teach it, a first-time lesson does, from zero (35-00, 36-00), on the path for the Code lens. Gate and capstone statements over ℝ, sets or algebra are graded by kills and witnesses, never by mutation (§5.1). Items that forbid a library result do it **by absence** (§7.8): a narrow import allow-list under which the forbidden names do not exist.

##### 30 · Meeting Mathlib (`math/chapters/30-meeting-mathlib`) — math · core

- **Hook:** `example (a b : ℝ) : 2 * a * b ≤ a ^ 2 + b ^ 2 := by sorry`. Mathlib has a lemma close to this. How do you find its name?
- **Goals:** set up the math package and your own Mathlib project; read Mathlib's conventions (`ℕ`, `Type*`, `variable`); know which tactics are Mathlib's; guess names from the convention; climb the search ladder; instance search at Mathlib scale; spot hidden differences.
- **Lessons:**
  - 30-01 *Setting up the math package, and what changes*: `cd math && lake exe cache get`; disk, RAM and time (generated); `allowNonModules`; your own Mathlib project (`lake new … math`, `require mathlib`, matching `lean-toolchain` to the Mathlib tag, `lake exe cache get` after every `lake update`, and the update hazards; I158 revisited; `./prove doctor --project`); `ℕ` is notation for `Nat` (generated `#check`), and reading Mathlib's `variable {G : Type*} [Group G]`, `Type*` and `Sort*`; Mathlib's tactics are not core Lean: `use` (and the generated fact that `use 4` on `∃ n : ℕ, 3 < n` leaves `⊢ 3 < 4` [V]), `by_contra`, `push Not` (`push_neg` is deprecated on this pin [V], a version smell) (I68). Introduces `use`, `by_contra`, `push Not`. M13, M82, M83, M95.
  - 30-02 *Names you can guess*: the naming-convention decoder (I27), extending the core convention of 07-02 and 11-03 to Mathlib: `_of_`, `_iff`, `left`/`right`, `mul_comm`, `pos`/`nonneg`. M50.
  - 30-03 *The search ladder at Mathlib scale*: the 11-03 ladder (hover, `#check`, `exact?`/`apply?`/`rw?`, Loogle) on Mathlib; `exact? using h`; Loogle by constant name and by name fragment; a rung for reading beside a name you have: go to definition and the neighbouring API (a `≤` lemma beside its `<` sibling), and the Mathlib documentation site, its name search and how to read a page (moved forward from 46-01); natural-language search; `hint`; asking on Zulip with a minimal working example (11-06's recipe, or its reference card on math-express) (I28); Name Forge. Stretch: find a sibling lemma by browsing. Introduces `hint`. M49 (revisit).
  - 30-04 *How Lean knows ℝ is a field*: 02-05's classes and instances at Mathlib scale; the synthesis tree (I34, generated from `trace.Meta.synthInstance`, abridged; I95). M10 (revisit), M55 (revisit).
  - 30-05 *Hidden differences*: the lemma looks identical but will not apply: casts, implicit types, `≥` versus `≤`, instances, `Set` versus `Finset`; `pp.all`, hover (I96); `simpa using` beside `simp?` (math-express and mastery-math, which skip 10-05; the math path has it from 10-05). Introduces `simpa` (math-express). M37, M56 (preview).
- **Misconceptions:** M10, M13, M37, M49, M50, M55 (revisit), M56 (preview), M82, M83, M95.
- **Figures:** I27, I28, I34, I68, I95, I96, I158 (revisited).
- **Labs:** Name Forge, Proof Theater, Tactic Predictor.
- **Exercises:** **Gate 30:** eight goals, each closed by one found Mathlib lemma; the final script may use only `exact <name> …` or `rw [<name>]` (search tactics are fine while working, not in the answer; enforced by the tactic policy); EXPLAIN IT asks how each was found. **Twin:** eight others.
- **AI segment:** `ai/1-old-mathlib-name` · repair · flawed · `deprecated-name`, `hallucinated-lemma` · revealed_by `elab-error`. `ai/2-deprecation-ok` · repair · **correct** (with a deprecation warning the learner updates and explains).
- **Skills:** search, reading-goals.

##### 31 · Numbers and the casts between them (`math/chapters/31-numbers-and-casts`) — math · core

- **Hook:** `example : ((2 - 3 : ℕ) : ℤ) ≠ (2 : ℤ) - 3 := by decide` [V]. Where did the cast go, and why does it matter?
- **Goals:** ℕ, ℤ, ℚ, ℝ in one notation; casts as functions; the algebra toolbox with each tactic's territory; junk values in fields; inequalities.
- **Lessons:**
  - 31-01 *Four number systems, one notation*: numerals, `(2 : ℝ)`, `set_option pp.numericTypes true` [V] (I97, I19 revisited); `#eval (1 / 3 : ℝ)` fails (generated): real numbers are not computable, which links to the `Float` versus ℝ line in `:::not-proved`. M9, M51 (revisit).
  - 31-02 *Casts are functions*: `↑`, the cast ladder (I29); `push_cast`, `norm_cast`, `exact_mod_cast`, `zify`. Introduces `push_cast`, `norm_cast`, `exact_mod_cast`, `zify` (math paths). M37 (revisit), M53.
  - 31-03 *The algebra toolbox, part 1*: `ring`, `linarith`, `norm_num`, `positivity`, each with its territory (I26 extended, I98); a read-only preview of `grind` beside the map (math-express skips 10-03, and this lesson is at the four-tactic cap, so `grind` stays off the math-express policy and CP3-M; DECISIONS/open-30-grind-on-math-express.md). Introduces `ring`, `linarith`, `norm_num`, `positivity`. M46 (revisit).
  - 31-04 *Junk values in fields*: `x / 0 = 0`, why Mathlib chose it, guard hypotheses (I19b revisited); `field_simp`, `nlinarith`, `qify`; `lift` to move a nonnegative integer into ℕ. Introduces `field_simp`, `nlinarith`, `qify`, `lift`. M52. **Milestone 6 (math).**
  - 31-05 *Inequalities and targeted algebra*: `gcongr`, `calc` with `≤`; AM–GM for two variables (I99); `linear_combination` for an identity that follows from hypotheses; `ring_nf` to see a normal form; `nth_rw` to rewrite one occurrence. Introduces `gcongr`, `linear_combination`, `ring_nf`, `nth_rw`.
- **Misconceptions:** M9, M37, M46, M51, M52, M53.
- **Figures:** I19, I19b, I26, I29, I97, I98, I99.
- **Exercises:** **Gate 31:** four cast-heavy identities and inequalities, plus a statement repair: a given theorem is vacuous because of ℕ subtraction; repair it (graded by kills and a witness). **Twin:** the same over ℚ.
- **AI segment:** `ai/1-cast-placement` · contract · flawed · `wrong-type` · revealed_by `kills`. An "equivalent" restatement that moves a cast and becomes false at 0.
- **Skills:** adversarial-inputs, search.

##### 32 · Sets, functions and classical logic (`math/chapters/32-sets-and-functions`) — math · core

- **Hook:** `#check @Function.cantor_surjective` prints `∀ {α : Type u_1} (f : α → Set α), ¬Function.Surjective f` [V]. Read it. What is a `Set α` in Lean?
- **Goals:** sets as predicates; extensionality and element chasing; images, preimages, injective and surjective functions; choice and `noncomputable`; `Finset` versus `Set`; relations and a first quotient.
- **Lessons:**
  - 32-01 *A set is a predicate*: `Set α` wraps a predicate `α → Prop` (a one-field structure on this pin); set-builder notation; `ext x` (I33). Introduces `ext` (math paths). M54.
  - 32-02 *Set algebra by element chasing*: `∩ ∪ \ ᶜ ⊆`; `⊆` by `intro x hx`; the link to truth tables (Truth Table lab, sets skin) (I100); `tauto` and `aesop` as deterministic baselines, with what each did. Introduces `aesop`, `tauto`.
  - 32-03 *Functions*: image, preimage, injective, surjective, composition, each defined in the trunk (I101); prove Cantor's theorem yourself (I102); `convert` and `congr!` when a lemma matches the goal up to a difference you then prove. Introduces `convert`, `congr!`.
  - 32-04 *Choice and `noncomputable`*: the inverse of a surjection (I137); `choose`; `Classical.choice` in `#print axioms`; `contrapose!` and `push Not` in full; why choice rarely matters in mathematics and matters in programs. Introduces `choose`, `contrapose!`. M23 (second half).
  - 32-05 *`Finset` versus `Set`, relations and quotients*: equivalence relations, `Setoid`, integers mod n as a quotient taste (I103). M56.
- **Misconceptions:** M19 (revisit), M23, M54, M56.
- **Figures:** I33, I100, I101, I102, I103, I137.
- **Labs:** Truth Table (sets skin), Proof Theater.
- **Exercises:** **Gate 32:** five set and function statements (composition of injections, image of a union, preimage of an intersection, a Cantor variant, left inverse implies injective) plus a relation defined from prose (graded by kills and a witness). **Twin:** the same with relations.
- **AI segment:** `ai/1-set-type-confusion` · contract · flawed · `spec-mismatch` · revealed_by `kills`. A statement about a subtype where the set was meant; provable, but about the wrong object. `ai/2-bijection-half` · claim · flawed · `spec-incomplete` · revealed_by `statement-lock` (proves only injectivity).
- **Skills:** intent, reading-goals.

##### 33 · Number theory (`math/chapters/33-number-theory`) — math · core

- **Hook:** `2·3·5·7·11·13 + 1 = 30031 = 59 · 509` (generated). "Multiply the primes and add one" does not give a prime. Euclid never claimed it did. Does your formal statement claim it?
- **Goals:** divisibility as an existential; gcd and Bézout; primes; Euclid's theorem in your own words; modular arithmetic; Fermat's little theorem as a tool.
- **Lessons:**
  - 33-01 *Divisibility is an existential*: `Dvd` unfolds to `∃` (I138); `omega` with constant divisors; `decide` and `norm_num` on concrete numbers; ℕ division floors (M67 revisited from 01-02); `plausible` to look for a counterexample before proving. Introduces `split` (math-express), `plausible`. M67 (revisit).
  - 33-02 *gcd and Bézout*: Euclid's algorithm as a Lean function (code lens) with its trace (I104, generated from `#eval`). Lean cannot find its decreasing measure on its own ("Could not find a decreasing measure … use `termination_by`" [V]), so the definition is supplied outside the learner's regions with its `termination_by` and an explicit `decreasing_by`; the lesson explains both in three sentences and introduces them as constructs on math-express (09-03 introduces them on the other paths). `Nat.gcd_eq_gcd_ab` [V]; coprimality; `set` to name a subterm. Introduces `set`.
  - 33-03 *Euclid's theorem in your own words*: `Nat.minFac_prime` [V]; the construction and its smallest prime factor (I139); prove infinitude yourself under a narrow import allow-list in which Mathlib's own infinitude results do not exist.
  - 33-04 *Modular arithmetic*: `ZMod n`, `decide` in `ZMod`, squares mod 4, last-digit puzzles (I105). Introduces `interval_cases`.
  - 33-05 *Fermat's little theorem and a toy RSA*: `ZMod.pow_card_sub_one_eq_one` [V]; RSA correctness as a two-handed bridge to software.
- **Misconceptions:** M1 (revisit, the hook), M45 (revisit), M67 (revisit).
- **Figures:** I104, I105, I138, I139.
- **Exercises:** **Gate 33:** infinitely many primes by your own argument, graded **by absence**: the item's imports are exactly `Mathlib.Data.Nat.Prime.Basic` and `Mathlib.Data.Nat.Factorial.Basic`, under which `Nat.minFac_prime` and `Nat.factorial_pos` exist while `Nat.exists_infinite_primes` and `Nat.infinite_setOfPred_prime` do not [V]; the grader asserts that every name in `forbid_constants` is absent from that environment (a name glob would leak: `Nat.infinite_setOf_prime` is now a deprecated alias of `Nat.infinite_setOfPred_prime` [V]); squares mod 4; a gcd property. **Twin:** for every n there is a prime p with n < p ≤ n! + 1.
- **AI segment:** `ai/1-forbidden-shortcut` · review · flawed · `forbidden-lemma` · revealed_by `policy` (the constant walk, not the axiom list). `ai/2-checked-to-1000` · claim · flawed · `overclaimed-evidence` · revealed_by `statement-lock` (proves `∀ n ≤ 1000, …` by `decide` and claims the general statement).
- **Skills:** search, intent.

**Checkpoint CP3-M** (`math/checkpoints/CP3M-after-33`): chapters 30–33, mixed with the spine.

##### 34 · Combinatorics and finite sums (`math/chapters/34-combinatorics`) — math · core

- **Hook:** `#check @Finset.exists_ne_map_eq_of_card_lt_of_maps_to` [V]. This is the pigeonhole principle. Where are the pigeons?
- **Goals:** `Finset` and `card`; big operators; pigeonhole; double counting; binomial coefficients; deciding small finite cases.
- **Lessons:**
  - 34-01 *Finite sets and their sizes*: `Finset` versus `Set` (I140); `card`; `Finset.card_powerset` [V].
  - 34-02 *Big operators*: `∑`, `∏`, `Finset.sum_range_succ` [V], reindexing, telescoping (I106); the spine's `sumTo` again, now finished with `ring`. M38 (revisit).
  - 34-03 *Pigeonhole*: reading and applying the lemma; injective maps and `Finset.card_le_card_of_injOn` [V] (I107); `wlog` for a symmetric case split. Introduces `wlog`.
  - 34-04 *Double counting*: the handshake lemma, `SimpleGraph.sum_degrees_eq_twice_card_edges` [V] (I108).
  - 34-05 *Binomial coefficients*: Pascal's rule, `∑ (n choose k) = 2ⁿ`, `fin_cases` and `decide` for small cases (I109, generated values). Introduces `fin_cases`.
- **Misconceptions:** M37 (revisit: `Finset` versus `Set`), M38 (revisit), M45 (revisit), M56 (revisit).
- **Figures:** I106, I107, I108, I109, I140.
- **Exercises:** **Gate 34:** the sum of the first n odd numbers via `Finset`; `∑ (n choose k) = 2ⁿ` (Pascal allowed); among n + 1 integers two share a residue mod n; the number of odd-degree vertices is even, in two halves: the handshake identity by double counting, on edges given as a finite set with two ends each, then the parity half on a `SimpleGraph` with its degree sum as a hypothesis (ruling 0007 #4; `forbid_constants`: `SimpleGraph.even_card_odd_degree_vertices` [V]). **Twin:** four parallel statements.
- **AI segment:** `ai/1-off-by-one-range` · contract · flawed · `spec-mismatch` · revealed_by `kills` (`range n` is `{0, …, n − 1}`). `ai/2-pigeonhole-ok` · review · **correct**.
- **Skills:** search, adversarial-inputs.

##### 35 · Limits and continuity (`math/chapters/35-limits`) — math · core

- **Hook:**
  ```lean
  def TendsTo  (a : ℕ → ℝ) (L : ℝ) := ∀ ε > 0, ∃ N, ∀ n ≥ N, |a n - L| < ε
  def TendsTo' (a : ℕ → ℝ) (L : ℝ) := ∃ N, ∀ ε > 0, ∀ n ≥ N, |a n - L| < ε
  -- Does 1 / (n + 1) tend to 0 under each definition?
  ```
- **Goals:** work with your own ε–N definition; prove limit laws by hand; uniqueness and boundedness; bridge to `Filter.Tendsto`; continuity; use big theorems by discharging their hypotheses.
- **Assumed knowledge:** the paper meaning of a limit, of continuity and of a supremum; taught from zero in 35-00 for the Code lens.
- **Lessons:**
  - 35-00 *Limits on paper, from zero* (`lane: first-time`): a sequence as a function from ℕ; "gets within ε and stays there" drawn as a band (I110, first frames); why the order "for every ε there is an N" matters, with a sequence that fails; ε–δ continuity as a window inside a band (I154); an upper bound and the least upper bound. Paper only, with fill-in-the-blank proofs; no Lean beyond reading.
  - 35-01 *Your own definition of a limit*: `TendsTo (fun n => 1 / ((n:ℝ) + 1)) 0` with `exists_nat_gt` [V]; the ε-band (I110); quantifier order again (I14). M16 (revisit), M18 (revisit).
  - 35-02 *Limit laws by hand*: the ε/2 argument for sums (I141), "take `N = max N₁ N₂`", the squeeze.
  - 35-03 *Uniqueness and boundedness*: a sequence has at most one limit (I142); a convergent sequence is bounded.
  - 35-04 *Mathlib's limits*: `Filter.Tendsto`, `atTop`, `nhds`; "eventually" as a filter (I111); `filter_upwards` to combine "eventually" facts; prove your definition equivalent via `Metric.tendsto_atTop` [V]; limits by composition with the library's laws (`tendsto_const_nhds`, `Filter.Tendsto.add`, `Filter.Tendsto.div`) and its squeeze (`tendsto_of_tendsto_of_tendsto_of_le_of_le`). Introduces `filter_upwards`. M56 (revisit).
  - 35-05 *Continuity and big theorems as tools*: ε–δ (I154), uniform continuity (I14 revisited); `intermediate_value_Icc` and `tendsto_atTop_ciSup` [V]: read the hypotheses (`ContinuousOn`, `BddAbove`) and discharge them, the continuity slot by hand and with `fun_prop`; upper bounds and the least upper bound, with the `IsLUB` and `isLUB_ciSup` cards. Introduces `fun_prop`.
- **Misconceptions:** M9 and M53 (revisit: ℕ to ℝ in sequences), M16, M18, M56.
- **Figures:** I14, I110, I111, I141, I142, I154.
- **Labs:** Quantifier Game (ε–N mode: rational fixtures, each fixture's claim proved in CI).
- **Exercises:** **Gate 35:** with your own definition: a constant sequence, `3 / (n + 1) → 0`, the sum law, and the bridge to `Tendsto` (the bridge's statement is locked; the learner's definition is in `learner_defs` with `holds_ref`, `kills_*` and a witness). **Twin:** the product law and limits of functions at infinity.
- **AI segment:** `ai/1-n-depends-on-n` · claim · flawed · `statement-weakened` · revealed_by `statement-lock` (an ε–N proof whose `N` depends on `n`, accepted because the statement's binders were reordered). `ai/2-exists-before-forall` · contract · flawed · `spec-mismatch` · revealed_by `kills` (`∃ N` before `∀ ε` "proves" convergence only for eventually constant sequences).
- **Skills:** intent, reading-goals.

##### 36 · Algebraic structures and formalizing a result (`math/chapters/36-structures-and-blueprints`) — math · core

- **Hook:** define a group yourself in six lines and prove the identity is unique. Then compare with Mathlib's `Group`. Why does Mathlib's definition look so different, and what does `instance` buy?
- **Goals:** structures with proof fields; classes and instances; Mathlib's hierarchy; homomorphisms and subgroups; turning a paper proof into a blueprint and developing it top-down.
- **Assumed knowledge:** groups, subgroups, homomorphisms and cosets on paper; taught from zero in 36-00 for the Code lens.
- **Lessons:**
  - 36-00 *Groups on paper, from zero* (`lane: first-time`): symmetries of a square as the motivating example; the group axioms; a Cayley table (I163); subgroups, homomorphisms and cosets with small examples; Lagrange's theorem stated and illustrated. Paper only.
  - 36-01 *Structures with axioms*: `class`, fields as axioms (I143); uniqueness of identity and inverses; cancellation; `inv_inv` from your axioms.
  - 36-02 *Instances and Mathlib's hierarchy*: make your own type an instance; `extends`; `Monoid` → `Group` → `CommGroup` (I95 revisited, generated); `group` and `noncomm_ring`. Introduces `group`, `noncomm_ring`. M55 (revisit), M68.
  - 36-03 *Maps that respect structure*: `MonoidHom`, kernels (I144), injective iff trivial kernel; `abel` for commutative-group bookkeeping. Introduces `abel`.
  - 36-04 *Subgroups and Lagrange as a tool*: `Subgroup.card_subgroup_dvd_card` [V]; cosets partition a group (I112); Fermat's little theorem a second way (links 33-05).
  - 36-05 *Formalizing a paper result*: read the proof, draw the blueprint (a declaration graph from `./prove deps`, I113, Blueprint Viewer); statements first, then `sorry`-driven development, watching the `sorryAx` count fall (generated); spec-first with an agent, math version: hand the blueprint to an agent, and your kills and witnesses check what comes back (I94 revisited), plus an optional, ungraded "bring your own assistant" run (§4.11). **Milestone 7 (math).**
- **Misconceptions:** M10 (revisit), M12 (revisit), M55, M68.
- **Figures:** I34 (revisited), I94, I95, I112, I113, I143, I144, I163.
- **Labs:** Blueprint Viewer, Goal Tree.
- **Exercises:** **Gate 36** (stage IV): "an associative operation with a left identity and left inverses is a group": prove the right-hand laws; then, from a prose definition of a monoid homomorphism and three properties, write every statement (kills and witnesses) and prove it. **Twin:** the monoid version and a ring homomorphism.
- **AI segment:** `ai/1-blueprint-gap` · contract · flawed · `statement-weakened` · revealed_by `statement-lock` (a blueprint node filled by adding a hypothesis the use site cannot meet). `ai/2-axiom-for-a-law` · review · flawed · `axiom-smuggled` · revealed_by `axioms`.
- **Skills:** abstraction, search, acceptance.

---

### 4.7 Mastery (chapters 40–46; 40–45 core package with math-lens extras in `math/chapters/4x-…`; 46 math package)  [CURRICULUM]

Entry: a branch capstone is recommended but not required. The concept closure rule holds (§4.1): bridge lessons 40-00 (math paths) and 41-00 (software paths) teach from zero what the other branch taught; `do` and monads come from the spine (02-06), inserted by closure into `mastery-math` when the learner came through math-express.

##### 40 · Dependent types in practice (`chapters/40-dependent-types`) — mastery

- **Hook:** `rw [h]` fails with "motive is not type correct". The equation is true. What is Lean protecting you from? (Lean 4.36 prints the motive and an explanation; generated.)
- **Lessons:**
  - 40-00 *Values that carry proofs: subtypes and `Fin` from zero* (`lane: bridge`, `for_paths: [mastery-math]`): `{x : Nat // x > 0}`, `.val`, `.property`; `Fin n` as a `Nat` with a bound proof (I33, I75 revisited); intrinsic versus extrinsic invariants in one example (I76), so that 40-02 and 40-05 assume nothing from the software branch.
  - 40-01 *Indexed families*: vectors with their length in the type; `append` lengths (I114); building on the indexed inductive predicates of 08-06, now with data.
  - 40-02 *Dependent pattern matching*: matching `n` while `v : Fin n` travels with it (I32). Introduces `cases h : e` and `rcases h : e` on the math paths (the software path has them from 21-01, ruling 0007 #5), `nofun`. M43.
  - 40-03 *Motives*: what the error says; `generalize`, `subst`, `cases h :`, `simp`/`conv` as alternatives (I31, generated). Introduces `generalize`, `conv`. M29 (final), M36.
  - 40-04 *`cast` and equality of types*: why to avoid it; a short look at `HEq` (I115).
  - 40-05 *Choosing a design*: intrinsic versus extrinsic, revisited with experience (from 21-05 on software paths, from 40-00 on math paths).
- **Misconceptions:** M29, M36, M43. **Figures:** I31, I32, I33 (revisited), I75 (revisited), I76 (revisited), I114, I115.
- **Exercises:** **Gate 40:** an intrinsically typed expression evaluator with a supplied interface. **Twin:** a length-indexed vector `zip` and `transpose`.
- **AI segment:** `ai/1-cast-soup` · review · **correct** (correct but unmaintainable; the learner writes the review).
- **Skills:** abstraction.

##### 41 · Under the hood: universes, axioms, the kernel and trust (`chapters/41-under-the-hood`) — mastery

- **Hook:** `#print axioms Classical.em` lists `propext`, `Classical.choice` and `Quot.sound` (generated). Excluded middle needs choice. Why?
- **Lessons:**
  - 41-00 *Equivalence relations and quotients from zero* (`lane: bridge`, `for_paths: [mastery-software]`): a relation, reflexive, symmetric and transitive; equivalence classes partition a set (I103 revisited); integers mod n as classes; `Setoid` and `Quotient` in core Lean, with `Quotient.mk`, `Quotient.lift` and `Quotient.sound`; what "well defined" means for a function on classes. Gate 41 assumes this lesson or 32-05.
  - 41-01 *Universes*: `Sort`, `Prop`, `Type u`, universe polymorphism (I18, full). M12.
  - 41-02 *What `inductive` generates*: recursors, `casesOn`; structural recursion compiles to recursors (I116).
  - 41-03 *The three axioms*: `propext`; `Quot.sound` (quotients, and `funext` derived from them) (I117); `Classical.choice`; Diaconescu's argument (I37 revisited). On this pin a well-founded definition's `#print axioms` shows `[propext, Quot.sound]` (generated, version-scoped); claims about other releases are links to release notes, never prose facts, unless the rc-canary job has generated them. M7 (final), M23 (final).
  - 41-04 *Proof irrelevance, `Decidable`, transparency, computability*: proof irrelevance (I118); what `#print Decidable` shows on this pin (generated); `noncomputable`; **definitional transparency**: reducible, default and irreducible definitions, instance reducibility, `@[reducible]`, `@[irreducible]`, `with_reducible`, and which of `rfl`, `exact`, `rw`, `simp` and `decide` may unfold what (I157); one generated demo, chosen by probing on the pin, where `rfl` or `exact` succeeds by unfolding a definition while `rw` or `simp`, which match only up to reducible unfolding, do not; why well-founded definitions are irreducible (09-03 revisited).
  - 41-05 *The trust ladder in full*: kernel replay, `lake check`, `lake comparator` and what its sandbox blocks (compile-time I/O), external kernels; the compile-time I/O threat shown as a `text` fence (never compiled), with the sandbox's verdict quoted only if CI generated it in the bwrap sandbox (spike rule); the sandbox needs a Linux host with unprivileged user namespaces, so it does not run inside a default Docker dev container or Codespaces [V], and the course never uses comparator's no-sandbox flag; what "checked by the kernel" does and does not claim (I2, I60 revisited). M8 (final), M79 (final).
- **Misconceptions:** M7, M8, M12, M23, M79, M93 (revisit). **Figures:** I2, I18, I37, I60, I103 (revisited in 41-00), I116, I117, I118, I157.
- **Exercises:** **Gate 41:** integers as a quotient of ℕ × ℕ, addition proved well defined; plus an audit item: for a supplied project, list each theorem's trust footprint (graded against `./prove axioms`). **Twin:** rationals as a quotient, or a different audit.
- **AI segment:** `ai/1-skip-kernel` · review · flawed · `axiom-smuggled` · revealed_by `policy` (a fixture using `debug.skipKernelTC`, inert in the repository: it is a `.lean.txt` file that is never elaborated outside the grader's selftest; `./prove ai-check` refuses it before it runs, a declaration added with the kernel check off has an empty axiom list, and the learner explains why only kernel replay catches it; open-41-ai1-revealed-by, owner to confirm). `:::built-but`.
- **Skills:** evidence.

##### 42 · Proof engineering at scale (`chapters/42-proof-engineering`) — mastery

- **Hook:** your proof passes on the pinned Lean. With one simp lemma removed from a library, line 212 fails. Which of your lines was fragile, and how do you make it robust?
- **Lessons:**
  - 42-01 *Stable and fast proofs*: terminal versus non-terminal `simp`; `simp only` from `simp?`; no positional hypothesis names; `maxHeartbeats 0` banned (I119). Then speed: profile a slow proof (`set_option profiler true`, `trace.profiler`; on the math lens Mathlib's `#count_heartbeats in`), find the slow `simp` or instance search (`synthInstance.maxHeartbeats`), fix it with `simp only`, a local instance or a sealed definition, and measure in heartbeats recorded as generated, version-scoped facts (never seconds, never a COMMIT answer) (I164); the cost of `decide` on large closed goals. Introduces `repeat`, `iterate`. M44 (final), M69, M77 (final).
  - 42-02 *Designing a lemma API*: simp normal forms (I145); deliberate `@[simp]` and `@[grind]`; characterizing lemmas, then sealing definitions with `@[irreducible]` (math lens: `irreducible_def`), using 41-04's transparency levels (I157 revisited).
  - 42-03 *Projects*: your own project from 09-06 and 30-01, grown up: `lakefile.toml`, `lake test`, `lake lint`, the module system (`module`, `public import`, `import all`; current on the pin, no experimental option, open-42-integrator-requests §4), import graphs (I120, a hand-drawn S figure until a generated import view exists), Reservoir packages and `require`.
  - 42-04 *Upgrades*: deprecation warnings as a migration guide; the release-candidate CI job; pinning and `lake update` (I121). M13 (final), M69, M83 (revisit).
  - 42-05 *Working at community scale*: blueprints (PFR and the Equational Theories Project, worded per §12.8; I113 revisited); how Lean core, Std and Reservoir packages take contributions; the minimal working example on Zulip (11-06 revisited); CI with `lake check`. Mathlib's own review process is 46-02 on the math lens.
- **Misconceptions:** M13, M44, M69, M77, M83. **Figures:** I113, I119, I120, I121, I145, I157 (revisited), I164.
- **Exercises:** **Gate 42:** refactor a brittle proof file so it passes against **two** versions of a course library module (one with a simp lemma removed, one with a lemma renamed and deprecated); the engine runs the learner file against both (`libs` key). **Twin:** a different library change. **Stretch** (`42-04-ex3`, core): a library change that is not a drop-in replacement. Math-lens extra (optional, `42-04-ex4m`, math package): bump a small Mathlib-using file across a simulated rename. Spike rule: the two-library build is probed in Phase 0; fallback is two scratch copies under `.prove-out/`.
- **AI segment:** `ai/1-upgrade-agent` · review · flawed · `statement-weakened` · revealed_by `statement-lock` (a version-bump PR that "fixes" errors by weakening two statements).
- **Skills:** evidence, abstraction.

**Checkpoint CP4** (`checkpoints/CP4-after-42`): timed, 2 hours, mixed, unseen domains; software and math variants of the `spec/` item.

##### 43 · Metaprogramming I: syntax and macros (`chapters/43-macros`) — mastery

- **Hook:**
  ```lean
  macro "trust_me" : tactic => `(tactic| sorry)
  theorem t : 1 = 2 := by trust_me
  #print axioms t      -- lists sorryAx (generated)
  ```
  What is a macro, and what can it hide?
- **Lessons:**
  - 43-01 *How Lean reads a file*: parser, syntax trees, macro expansion, elaboration, kernel (I122, I4 revisited). M70.
  - 43-02 *`notation` and `infix`*: readable mathematics and precedence (I123). M81.
  - 43-03 *`macro` and `macro_rules`*: tactic macros; hygiene (I124). Introduces learner-defined tactics.
  - 43-04 *Syntax categories*: a small DSL, `[prop| p ∧ q]`, which prepares for the `reflect` capstone (I125); its `Formula` names the constructors `var`, `tt`, `ff`, where 44-04 and the capstone write `atom`, `tru`, `fls` (the capstone's `tactic/README.md` names the renaming; open-capstone-reflect-requests §10).
  - 43-05 *What macros can hide*: auditing `sorry`, `native_decide` and `macro_rules` overrides; why the grader compares statements in a separate environment (the R5 instance hijack); notation changes what a statement means. M81 (final).
- **Misconceptions:** M70, M81. **Figures:** I4, I122, I123, I124, I125.
- **Exercises:** **Gate 43** (`meta = "same-file"`, §7.8): a notation and two tactic macros, tested by a hidden suite that uses them on unseen goals. The hidden suite is appended to a copy of the learner's file, where macros and notations declared earlier in the file are usable [V]; the locked statements are still compared from constants read without the learner's extensions (§8.5). **Twin:** a different DSL.
- **AI segment:** `ai/1-macro-override` · review · flawed · `spec-gaming` · revealed_by `statement-lock` (an agent adds a `macro_rules` that rewrites the locked statement's notation).
- **Skills:** evidence, abstraction.

##### 44 · Metaprogramming II: writing tactics (`chapters/44-writing-tactics`) — mastery

- **Hook:** `decide` proves `(p && q) = (q && p)` for every `p q : Bool`. It cannot prove `p ∧ q → q ∧ p` for `p q : Prop`. Write a tactic that can.
- **Lessons:**
  - 44-01 *The monad stack*: building on 02-06 (`requires: [02-06]`), `CoreM`, `MetaM`, `TermElabM`, `TacticM` as monads like `StateT` over `IO` (I126); `Expr`; running `MetaM` with `#eval`. `import Lean` is in the import allow-list of every 43–44 item that needs it.
  - 44-02 *Inspecting and building terms*: `whnf`, `inferType`, `isDefEq`, `mkAppM`, syntax quotations; a first term elaborator with `elab` (its term form: the only way learner `MetaM` code runs while a graded file is checked; open-44-requests §7) (I127, generated; I4402, I4407).
  - 44-03 *A first tactic*: `elab` in its tactic form, `elab_rules`; `getMainGoal`, assigning metavariables, `replaceMainGoal`; error messages that help (I128, I4403).
  - 44-04 *Proof by reflection*: reify the goal into data, decide it with a `Bool` function, finish with a soundness theorem (I129, I4404, I4408; salvage the Ch03 reflection idea).
  - 44-05 *Extending automation safely*: simprocs, `grind` attributes and patterns; testing tactics with `#guard_msgs`, including their axioms (I4405, I4406). M8 (final).
- **Misconceptions:** M8. **Figures:** I126, I127, I128, I129, and the chapter's own I4402 to I4408 (the block I4400 to I4409 is reserved for chapter 44, open-44-requests §8).
- **Exercises:** **Gate 44** (`meta = "same-file"`): a tactic that closes a family of goals (for example, normalizing sums of `Nat` constants), graded by a hidden suite appended to a copy of the learner's file (an `elab` declared earlier in a file runs later in it) that applies it to unseen goals and checks each resulting proof's axioms. **Twin:** a different goal family.
- **AI segment:** `ai/1-tactic-that-lies` · review · flawed · `sorry-hidden` · revealed_by `axioms` (the tactic calls `sorry` on failure; its `#guard_msgs` tests never checked axioms).
- **Skills:** evidence, abstraction.

##### 45 · Proofs in an AI world (`chapters/45-proofs-in-an-ai-world`) — mastery

- **Hook:** an agent reports "All 14 theorems proved. 0 sorries. Build green." Name three ways that report can be true and the work still be wrong.
- **Lessons:**
  - 45-01 *How AI provers work*: search plus Lean as the verifier; agents over the language server and MCP-style tool interfaces; what benchmarks measure (sample budgets, self-reported numbers; §12.8) (I130); a dated, vendor-neutral survey of tool categories "as of {{date build}}", with Lean-native, local, deterministic tools (core `grind`, `try?`, `exact?`; Mathlib `aesop`, `hint`) as the baseline any assistant must beat.
  - 45-02 *The specification problem*: AI proves the statement you wrote; spec gaming; challenge files in comparator format (I131). M1 (final).
  - 45-03 *Auditing an AI proof*: the full taxonomy (§4.11); `./prove ai-check`; Spot the Plausible Proof (I132). M76 (final).
  - 45-04 *Proving with an assistant*: you own statements, it owns proofs; skeleton-first decomposition (state the lemmas, leave `sorry` bodies an agent can fill, I159); feeding it the goal state and the exact error, never a paraphrase; limiting its edits to GAP regions and checking that with the overlay rule; reading the diff before running anything; an `AGENTS.md` for your repository; untrusted code runs at elaboration time; containers are not sandboxes (I94 revisited). An optional, ungraded "bring your own assistant" exercise: the learner runs any assistant on a supplied `CONTRACT.lean` and judges the result with `./prove ai-check` (§4.11); no API key is ever needed by the course.
  - 45-05 *What large AI-assisted formalizations show*: the 2026 Fermat's Last Theorem formalization, the Equational Theories Project, Tau Ceti, worded exactly per §12.8, with what each project's check covered (I146); what this means for mathematicians and engineers.
- **Misconceptions:** M1, M13 (revisit), M76. **Figures:** I94, I130, I131, I132, I146, I159.
- **Exercises:** **Gate 45:** an audit of six AI-produced proof packages, two of them correct; for each, a verdict, a taxonomy tag and the evidence (axioms, statement diff, a surviving mutant, a failed kill or witness), graded against tool-revealed facts. **Twin:** six others.
- **AI segment:** the whole chapter. Every fixture is `curated` and inert; no API key or network is ever needed. `:::built-but` and `:::not-proved scope=system` required.
- **Skills:** evidence, acceptance.

##### 46 · Mathlib in depth (`math/chapters/46-mathlib-in-depth`) — mastery · math lens · math package

- **Hook:** you need a fact about linear maps, and you have never opened Mathlib's linear algebra. Where do you start, and how do you know when you have found the right level of generality?
- **Goals:** enter an unfamiliar Mathlib area on your own; contribute to Mathlib to its standards. The course does not try to cover every area of mathematics; it teaches the skill that transfers, and the generated "Coverage and where next" page (§10.1) maps the areas it does not cover to primary resources.
- **Lessons:**
  - 46-01 *Entering an unfamiliar Mathlib area*: the folder layout, and the doc-gen pages read area by area (reading one page and its name search moved forward to 30-03); finding the hierarchy (which structure carries the operations), the API lemmas and the bridge lemmas; worked through on linear algebra: the kernel of a linear map, and rank–nullity used as a tool, never re-proved (I160).
  - 46-02 *Your first Mathlib PR*: the fork-and-branch workflow; naming and style; docstrings and module docs; Mathlib's linters (`#lint`; the runner command is confirmed on the pin); import minimization; deprecation aliases for a renamed lemma; the review queue and how reviewers read a PR (I161); a simulated review on a small fixture contribution. Never cut on the `mastery-math` path (§16.3).
- **Misconceptions:** M56 (revisit), M69 (revisit). **Figures:** I160, I161.
- **Exercises:** **Gate 46:** bring a supplied small contribution to Mathlib's standard: the linters run clean inside the math package, names follow the convention, docstrings exist, a renamed lemma keeps a deprecation alias; locked statements unchanged. **Twin:** a different fixture.
- **AI segment:** `ai/1-pr-autofix` · review · flawed · `deprecated-name` · revealed_by `linter` (an assistant "fixes" linter warnings by renaming a public lemma with no deprecation alias).
- **Skills:** search, abstraction, acceptance.

---

### 4.8 Checkpoints  [CURRICULUM]

Each checkpoint is interleaved and unlabelled. Folder `checkpoints/CPn-after-NN/` (math: `math/checkpoints/CP3M-after-33/`), containing:

- `README.md`: rules (no AI, no hint files, commit before you check, do not edit checks), the time estimate (generated), the lessons it covers, the pass criteria.
- `classify/QUESTIONS.md`: 10 items; answers in `solutions/…/classify/ANSWERS.md`.
- `states/`: 2 proof-state reading tasks built from generated step lists ("at which step did the goal become unprovable, and why?"). Any table in them is checked against `generated/states/` by a CI lint.
- `review/`: one review in the chapter format (§7.11).
- `spec/` and `spec/twin/`: one blank-page item graded like a gate (§7.10).
- `transfer/PROBES.md`: 2 earlier COMMIT prompts with a new surface; done first, not recorded.
- `paper/`: one proof written in prose, self-graded against a rubric (Massot's transfer finding). CP1's paper item asks for one proof in each direction (from paper to a reader, and from a Lean proof to paper) and two sentences comparing them, because M84's truth is "practise both directions".

| ID | After | Who | Classify (examples) | States task | Spec task |
|---|---|---|---|---|---|
| CP1 | 07 | everyone | Prop, Bool or Type? First move for this goal shape? ∀∃ or ∃∀? Definitional or needs a proof? Which goal does this tactic hit? | the step where a general hypothesis was fixed at one value before the proof had used it at every value it needed (`intro` cannot lose generality before `induction`; CP2 has that case) | prove-or-refute four quantified statements; one written from prose with a witness (a `learner_defs` definition graded as a kills item, §5.1 kind 5, with a hidden witness that applies one of its theorems) |
| CP2 | 12 | everyone (core paths) | Which triage class? Is this hypothesis set satisfiable? Does this statement kill this mutant? Which decider's territory? Which rung of the trust ladder catches this? | the step where `induction` without `generalizing` lost the needed hypothesis | define a function and state two properties from prose (mutation + witness); audit one PR fixture |
| CP3-S | 23 | software | Terminates? Decidable spec? What does `bv_decide` trust? Wrap or truncate? Is this precondition vacuous? | the loop-invariant step that fails at exit | spec for a list function, graded by decidable mutation; an overflow fix |
| CP3-M | 33 | math | Which Mathlib name? Which number system? Is this statement vacuous through a junk value? Which tactic: `ring`, `linarith` or `positivity`? | where a cast appeared and why `linarith` failed | an ε–N or divisibility statement from prose, proved for a reference and killing two mutants (kills + witness) |
| CP4 | 42 | mastery | Which axioms will this use? Intrinsic or extrinsic? Stable under a library change? Which taxonomy tag? | read an AI proof's states and find the gamed hypothesis | timed 2 h, unseen domain, software or math variant; write a contract, audit three fixtures |

CP4 starts with `./prove check --checkpoint 4 --start`, which records the start time locally (informational only).

### 4.12 Capstones  [CURRICULUM]

Each capstone folder holds `README.md`, `BRIEF.md`, `RUBRIC.md` (scored against the seven skills, §4.14, capped so a vacuous result cannot score), `templates/` (`STATEMENTS.md`: English, the Lean statement, and the mutant or kill that rules out the trivial reading; `CONTRACT.lean`; `DECISIONS.md` naming every modelling choice and what is **not** proved; `MEMO.md`), and, for graded options, the required interface and `impl/` fixtures.

**AI handoff step (every graded capstone).** After the learner's statements pass mutation or kills and witnesses, the learner hands `CONTRACT.lean` to a coding agent. The repository ships the agent's canned output under `impl/agent-handoff/` (untrusted, bannered, inert). The learner validates it with `./prove ai-check --against CONTRACT.lean`, and records in `MEMO.md` what the contract caught, what it could not catch, and what they would tighten. **Essentials exception:** a canned reply can answer only a contract that exists when the course is built (§4.11), and `ai-check --against` lands before 26-05, so the Essentials capstone's hand-off audits a course-written contract (`audit/contract/CONTRACT.lean`) and its canned reply; the learner still writes their own `CONTRACT.lean` from `templates/` and discusses it in `MEMO.md`. **Branch capstones** (ruling 0007 #1): a canned reply can answer only a contract that exists when the course is built, so in every capstone the reply answers a course-written contract. In a branch capstone that contract is a first draft: the learner tightens it into their own `CONTRACT.lean` and judges the reply with `./prove ai-check --against` both, and the graded verdict rests on the run against their own.

| Capstone | Path | What the learner builds | Graded by |
|---|---|---|---|
| `essentials/` | Essentials | Choice: (a) verified insertion sort, sorted (the course's inductive `Sorted`) and a permutation (`List.Perm`); or (b) three sum identities and a divisibility lemma in core Lean. A full worked example of the other option is included. Both options and the worked example use only Essentials-path tactics and constructs (`by_cases h : x ≤ y`, now in 05-06 on Essentials, then `simp [insert, h]` from 10-01, which closes both branches of an `insert` step [V]; never `split`, which option (a)'s `check.toml` denies so that the `insert` step practises the `by_cases` pattern, although 09-03 introduces `split` on every path); the draft's `introduces: [split, by_cases]` patch is withdrawn. **Required final part for both:** audit one AI proof package (verdict, taxonomy tag, evidence command: `./prove axioms`, statement diff, witness). | `./prove check --capstone essentials` (locked statements, axioms, witnesses, the audit verdict file); self-check rubric for the memo |
| `stack-vm/` | Software (flagship, salvaged) | An expression language with `eval`; constant folding proved semantics-preserving; a compiler to a stack machine proved correct by `induction e generalizing rest stk`; the production array machine proved to refine the list machine (the learner's abstraction function, the per-instruction and program squares of 25-01/25-02, a kill by a machine with an old bug); an executable and a differential test of the next release against `eval`. Stretch: `let` bindings. | interface plus statement lock for the main theorems; mutation on the learner's own optimizer statements; comparator in CI on the reference |
| `policy-engine/` | Software (alternative, salvaged CedarLite) | A small authorization language: default deny, forbid overrides permit, order independence, optimizer equivalence; a session gateway in front of the engine as a transition system, with a counterexample to induction, the learner's inductive invariant and "a revoked session is always denied" on every reachable state (26-01, 26-03). README describes Cedar per §12.8. | same |
| `math/capstones/blueprint/` | Math | Formalize a known result from a menu: (a) infinitely many primes ≡ 3 mod 4; (b) a bounded monotone sequence converges, from the learner's own `TendsTo` via `sSup`, then the bridge to `Filter.Tendsto`; (c) Erdős–Szekeres; (d) AM–GM for n terms. The learner writes the blueprint (generated dependency graph), then the statements, then the proofs; in option (a) `BRIEF.md` fixes nodes 3 and 5 (the two the main theorem cites) and the learner writes nodes 1, 2 and 4 (ruling 0007 #2); in option (b) it fixes nodes 1, 2 and 4 (the nodes the two forms of the result cite). Release 2 ships options (a) and (b); (c) and (d) are cut to Release 3 (ruling 0008). | statements reviewed against `BRIEF.md` with kills and witnesses; forbidden results excluded **by absence** (§7.8): each option has a narrow import allow-list under which the forbidden names do not exist, and CI asserts their absence (for (a): Dirichlet's `Nat.forall_exists_prime_gt_and_eq_mod` [V] and relatives; for (b): `tendsto_atTop_ciSup` [V] and the `Monotone.tendsto_atTop*` family; for (c): the result exists only in Mathlib's `Archive` [V], which no import allow-list contains). An option for which no import set achieves absence is redesigned; a name walk alone is never enough. Comparator in CI on the reference |
| `reflect/` | Mastery (metaprogramming, option 1) | A proof-by-reflection tautology tactic `taut`: a `Formula` inductive, `eval`, a truth-table decider, the soundness theorem, an `elab` that reifies a `Prop` goal over atoms. Handles `↔` and `¬`; reports a falsifying assignment on failure. The refusal's row comes from a row-finder whose first-draft contract a coding agent answered: the learner writes the statement the row-finder must meet (mutation), tightens the contract and judges the reply (`ai-check --against`). | `meta = "same-file"` (§7.8): hidden goal suite appended to a copy of the learner's file (closes all tautologies, fails cleanly with a readable message on non-tautologies), each closed goal's axioms checked (no `native_decide`), a heartbeat budget (never seconds); parts `decider` and `handoff` with gate rules, kills and witnesses, mutation on the learner's `RowOk`, and the hand-off verdict |
| `audit-tool/` | Mastery (metaprogramming, option 2) | An `#audit` command: for each theorem in a file, its statement, its axiom closure against an allow-list, unused hypotheses, a vacuity probe with a heartbeat limit, and an `@[audited]` attribute. Split into `Audit/Attr.lean` (the attribute, registered with `initialize`) and `Audit/Command.lean`, because an attribute registered with `initialize` is usable only from a module that imports it. | `meta = "module"` (§7.8, the one weaker grading mode, stated in the README): `Audit/Attr.lean` is compiled as a real module and the hidden fixture files run in a separate worker that imports it with initializers enabled, so learner code runs during grading; known verdicts; the tool's output compared against `./prove axioms` and the linter |
| `your-theorem/` | any | The own-work thread: a property of your code or a result from your coursework or research, with the YOUR THEOREM milestones (§5.4), a blueprint and `DECISIONS.md`. | rubric only |

Solutions are in `solutions/capstones/…` and `math/solutions/capstones/…` (§6).

### 4.13 Drills  [CURRICULUM]

- `drills/reps/` (about 15 ten-minute reps, each one `./prove check`): `intro`/`exact`/`apply`; `rcases` patterns; `obtain`/`exists`/`refine`; `calc` chains; `rw` with `←` and `at`; `induction … generalizing`; `simp only […]` from `simp?`; `omega`/`decide` triage; `termination_by`; `cases`/`induction` on an inductive-predicate hypothesis; find the Std lemma (name guess, `#check`, `exact?`); shrink a failing proof to a minimal working example; `Finset.sum` manipulation (math); casts (math); the ε–N template (math); `bv_decide` (software); `cases h :` on dependent data; a macro.
- `drills/mastery/D1` and `D2`, each with `software/` and `math/` variants and twins: 2 hours, blank page, unseen domain, graded like gates.
- `drills/CARDS.md`: generated for terminal users.
