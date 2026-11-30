# R4: Audience and first-principles pedagogy for "Prove It" (reimagined)

Status: research input for the redesign. Not binding until merged into AUTHORING.md.
Scope: four personas, a misconception catalog (M1–M56), a concept dependency graph (K0–K36),
an illustration plan (I1–I38), and a mixed-audience strategy. Section 7 is an adversarial review
of this document's own positions.

Every Lean behavior quoted below as "verified" was run on this machine with Lean 4.36.0
(probe files in `scratchpad/r4/`). Error texts are reproduced verbatim where they matter,
because the course should teach learners to read the real messages, not paraphrases.

---

## 0. Evidence base (what the research says, compressed)

| Source | Finding that changes our design |
|---|---|
| Massot, *Teaching Mathematics Using Lean and Controlled Natural Language*, ITP 2024 (LIPIcs 309, 27) | After two years of plain Lean syntax, students liked it but **transfer to paper proofs was disappointing**. Pedagogical goals: (1) a clear view of the proof state (what is proved, assumed, fixed); (2) an automatic reflex from the goal's shape to the next step; (3) a strict separation between **stating, proving, and using** each connective; (4) bound vs free variables; (5) classifying steps as **safe/reversible** vs **risky/creative**; (6) indirect strategies (lemmas, contradiction). Names two frequent errors: treating "there exists δ" as if δ were already fixed, and using `⇒` to mean "hence". Also: numerals such as `0 < 1` silently elaborate in ℕ, and students cannot see this without a discussion of the ℕ→ℝ "inclusion". |
| Macbeth, *The Mechanics of Proof* (Fordham Math 2001) | Every statement is proved **first in prose, then in Lean**. Starts with proofs by calculation (familiar algebra), introduces connectives with numbers, then induction, number theory, sets. Says off-the-shelf Lean is not enough for early undergraduates; needs tactics at the granularity of the course. |
| Buzzard, Natural Number Game (NNG4) and FAQ | Start from `rw` and induction on a self-built ℕ; build only what you need. Later versions had to **emphasize that tactics act only on the first goal**. Display tweaks (show `0` not `zero`) matter. The game does not cover structures or typeclasses, so finishing it leaves a gap. |
| Avigad, Lewis, van Doorn (Logic and Proof, 2014–18) | Present natural-language proof, symbolic logic/natural deduction, and Lean as **three distinct languages**, the latter two in service of the first. |
| Avigad and Heule, CMU 15-217 (Lean 4) | Programmers loved the functional-programming side: define an inductive type, write `eval`, see results instantly. "Theory is most meaningful when it connects to applications." |
| Bottoni, Cattaneo, Saçıkara, arXiv 2501.03352 (Zurich) | Students were **overloaded** (learn math and Lean at once), stuck on **finding theorem names**, **relied on automation without understanding**, and struggled with logic notation. They paired every tactic proof with a term proof and its natural-deduction rule. Proposed a hybrid: paper plus Lean with `sorry` for the parts not yet formal. |
| Iannone and Thoma, IJMEST 2023 | Student difficulties are **syntactic** and **strategic**, the same split seen in programming education. Thoma and Iannone 2022 report a plausible link between Lean use and two skills: accurate use of formalism, and **hierarchical decomposition into goals and subgoals**. |
| Tran Minh, Gonnord, Narboux, *Proof Assistants for Teaching: a Survey* (arXiv 2505.13472) | Four recurring difficulties: teaching a new language first; step granularity too fine; transfer to paper; **error messages are generally not usable by students, so feedback becomes binary**. Hint systems that name the goal's main connective and its introduction rule help. |
| Cha, Lean mentorship program (Zulip, Lean for teaching) | 16 programmer mentees, 9 quit, 7 of them before any chapter 2 quiz. None had read formal logic. Replies: programmers lack logic, need **visible practical payoff early**, are used to imperative code; suggest calculational proofs, **lists before natural numbers**, familiar tooling. |
| ntietz, Recurse Center blog (2022) | Engineers found *Theorem Proving in Lean 4* choppy, sparse in exercises, with "a sudden cliff of complexity" in chapter 1, aimed at mathematicians; switched to Software Foundations. Lean 3 vs Lean 4 material on the web confused them. |
| Zulip "How long to learn Lean?" | Writing proofs is the hard part even for programmers. Self-study without structure is hard. Open-ended projects overwhelm ("footguns"). Structures and typeclasses are missing from introductory material. Lean 3 syntax and `autoImplicit` differences cause errors when copying code. |
| Zulip "What is a motive?" (Carneiro, Buzzard) | `rw` builds `Eq.rec` with a motive `C` where `C b` is the goal; fails when a subterm's type depends on the rewritten term. Fixes: `revert`/`generalize`, `simp`, `conv`. Lean 4.36 now prints this explanation itself (verified, see Appendix A). |
| Zulip, Decidable threads (Topaz, Miller, Wieser) | `if p then` on a `Prop` fails without a `Decidable` instance; learners do not know Prop is not Bool. Fixes: `deriving DecidableEq`, `if h : …`, `open Classical` (noncomputable). |
| Xena FAQ and Zulip, junk values | `x / 0 = 0` in Lean. Mathematicians never notice in practice because theorems carry `≠ 0` hypotheses; but **unguarded statements can be vacuous or trivially true**. One should never rely on a junk value's specific value. |

Three cross-cutting conclusions:

1. **The proof state is the curriculum.** Every source that worked put the goal display at the
   center. Our illustrations should make the proof state legible before any tactic is taught.
2. **Transfer is not automatic.** Both directions fail: Lean skill does not transfer to paper
   for math students (Massot), and logic does not transfer to Lean for programmers (Cha). Each
   lesson must make the learner translate between Lean and prose (EXPLAIN IT already does this).
3. **Error messages are the main feedback channel and are opaque.** Reading errors must be an
   explicit, repeated, assessed skill, starting in the first hour.

---

## 1. Personas

Code tags used below: **SE** software engineer, **MA** working/research mathematician,
**ST** student (undergraduate or advanced high school), **CU** curious self-learner.
Overlap is normal: a CS undergraduate is ST and SE; a physics PhD is close to MA.

### 1.1 SE: software engineer

- **Knows:** at least one mainstream language (Python, TypeScript, Java, Go, Rust, C#). Types as
  annotations; generics; maybe `Option`/`Result`; unit tests, property tests; git; editors.
  Often weak or rusty on formal logic, quantifiers, and induction. May know Haskell/OCaml/Rust
  (a big help) or nothing functional.
- **Wants:** to make code "provably correct"; to understand what AI-written code guarantees; to
  verify an algorithm, protocol or data structure; career signal. Wants payoff within the first
  session, or leaves (Cha: 7 of 16 quit before chapter 2).
- **Alien:** values without mutation; recursion instead of loops; that a *type* can be a
  *statement*; `Prop` as a type you cannot run; that `=` is not `==`; implicit arguments filled
  by unification ("where did that argument come from?"); unicode syntax (`∀ ∃ → ⟨⟩`); that the
  tool works backwards from a goal; that compile success means "proved", not "runs".
- **Stumbling blocks, ranked:** (1) no logic vocabulary (what does it mean to *prove* ∀?);
  (2) Prop vs Bool and decidability; (3) induction hypothesis feels circular; (4) termination
  errors on recursion they believe is obviously fine; (5) `rw`/`simp` behavior seems arbitrary;
  (6) error messages; (7) definitional vs propositional equality (`rfl` works on `n + 0` but not
  `0 + n`); (8) typeclasses mistaken for OOP classes.
- **Bored by:** set-theory warmups, analysis examples (ε–δ), long derivations about ℕ before any
  "real" program appears.
- **We must:** start from a program they can run (`#eval`), show a test passing and a proof
  covering all inputs; teach logic as a type system ("a proof of `A → B` is a function");
  put lists and trees before (or alongside) ℕ; give a software capstone.

### 1.2 MA: working or research mathematician

- **Knows:** proofs deeply; naive set theory; algebra, analysis, maybe category theory. Often no
  programming beyond scripts or LaTeX. Thinks in sets, not types.
- **Wants:** to check a proof; to formalize a result in their area; to judge whether Mathlib
  and AI provers matter for their work; to supervise students who use Lean.
- **Alien:** everything has a type, and a set is *not* a type; total functions with junk values
  (`x / 0 = 0`, `5 - 7 = 0` in ℕ); coercions (`↑n`) appearing in goals; that "obvious" steps
  need a named lemma or a tactic; numerals whose type is chosen silently; that the order of
  arguments and implicitness matter; universe levels; that `theorem` and `def` are the same
  construct; that the proof must be totally explicit about the ambient structure (instances).
- **Stumbling blocks, ranked:** (1) finding lemma names in Mathlib; (2) coercions and casts;
  (3) "it is true but `rw` refuses" (hidden casts, implicit types, instance mismatch, binders);
  (4) definitions in Mathlib are more general than the textbook's (filters, `Finset` vs `Set`);
  (5) granularity: hand-waving is not allowed, but too much automation hides the math;
  (6) dependent types (`Fin n`, motive errors); (7) error messages.
- **Bored by:** programming exercises with no math, explanations of what a proof is, any
  condescension about logic.
- **We must:** treat them as experts in proof and beginners in type theory; give a fast lane
  through Part I; explain *why* junk values are a sound design (theorems carry hypotheses);
  teach Mathlib search as a first-class skill; give a math capstone in a real area.

### 1.3 ST: student (undergraduate, advanced high school)

- **Knows:** school algebra; possibly some proofs (geometry, induction in a discrete math
  course), possibly some Python. Proof-writing is new or fragile.
- **Wants:** to get better at proofs; a fun, game-like challenge (NNG effect); course credit;
  to understand what "rigorous" means; olympiad-style problems.
- **Alien:** both programming and proof conventions; quantifier order (`∀ε ∃δ`); what counts
  as a justified step; symbols.
- **Stumbling blocks, ranked:** (1) quantifiers and their order; (2) using vs stating an
  existential (Massot); (3) `→` read as "hence"; (4) induction as circular; (5) where to start a
  proof (no strategy: goal-shape reflex missing); (6) vacuous truth; (7) error messages;
  (8) relying on automation without understanding (Zurich).
- **Bored by:** long prose before any interaction; installation; jargon.
- **We must:** give a browser-first start; small wins every 5 minutes; the goal-shape reflex
  table (Section 4.3); paper/Lean pairs (Macbeth); an explicit "safe step vs creative step"
  label (Massot); gates that test transfer to prose.

### 1.4 CU: curious self-learner

- **Knows:** anything from little to a lot. Read about Lean in the news (AI provers, FLT,
  Terence Tao). May have no programming and no proof background beyond school.
- **Wants:** to understand what all the fuss is about; intellectual satisfaction; to be able to
  read a Lean proof; maybe to use AI provers well.
- **Alien:** everything at once; the community's jargon; the Lean 3 vs Lean 4 split in old web
  material; AI-generated code that compiles in someone else's version.
- **Stumbling blocks, ranked:** (1) setup friction; (2) no structure, so they wander
  (Zulip: self-study without structure is hard); (3) a complexity cliff; (4) no feedback when
  stuck; (5) old or hallucinated syntax from the web or AI; (6) everything in 1.1–1.3.
- **Bored by:** nothing early; they leave from **confusion**, not boredom.
- **We must:** zero-install first chapter in the browser; a visible map with time estimates
  generated from lesson metadata; a hint ladder per exercise; a short "Essentials" track with a
  real ending; an honest page on what Lean, Mathlib and AI provers can and cannot do.

### 1.5 What all four share

- They all fail on the same few ideas: the **proof state**, **quantifiers as objects**,
  **equality** (defeq vs proved), **induction**, and **reading errors**. These are the trunk.
- They differ in **examples that motivate** (programs vs math) and **what they already know**
  (types vs proofs). That is what sidebars and branches handle (Section 5).

---

## 2. Provisional curriculum skeleton (for anchoring only)

The misconception table and illustration plan point at lessons. Because the chapter plan is
another agent's job, every anchor is given twice: a **concept node** `Kn` from the dependency
graph (stable) and a **provisional lesson** `NN-LL` from the skeleton below (renumber freely).

| Part | Ch | Working title | Concept nodes |
|---|---|---|---|
| 0 Why | 00 | Why prove? Tests sample, proofs cover. The small trusted kernel. | K0 |
| I Lean as a language | 01 | Values, types, `#eval`, `#check`, functions | K1, K2, K3 |
| | 02 | Data you define: structures, inductive types, pattern matching, recursion | K4, K5, K6 |
| II Propositions as types | 03 | A proposition is a type; a proof is a value (`rfl`, `theorem`, `sorry`) | K7, K8, K9 |
| | 04 | The proof state and tactic mode (`intro`, `exact`, `apply`, goals) | K10, K11 |
| | 05 | Connectives: ∧ ∨ → ¬ ↔ False (state / prove / use) | K12, K13 |
| | 06 | Quantifiers: ∀ is a function, ∃ is a pair | K14, K15 |
| | 07 | Equality and rewriting; definitional vs proved | K16, K17, K18 |
| III Induction and programs | 08 | Induction on ℕ, lists and trees; the recursion mirror | K19, K20 |
| | 09 | Specifying and proving programs; termination | K21, K22 |
| | 10 | Automation, honestly: `simp`, `omega`, `decide`, `grind`, `try?` | K23, K24, K25 |
| Branch M (math) | 11 | Meeting Mathlib: search, naming, typeclasses | K26, K27 |
| | 12 | Numbers: ℕ ℤ ℚ ℝ, casts, junk values | K28, K29 |
| | 13 | Sets, functions, classical logic, contradiction | K30, K31 |
| | 14 | Real analysis taster: ε–δ, inequalities (`linarith`, `gcongr`, `positivity`) | K32 |
| Branch S (software) | 15 | Verified functions: invariants, Hoare triples (`Std.Do`, `mvcgen`) | K33 |
| | 16 | Bits and machines: `bv_decide`; verified algorithms and data structures | K34 |
| Mastery (shared) | 17 | Dependent types in practice: `Fin`, subtypes, motives, dependent matching | K35 |
| | 18 | Universes, axioms, the kernel; proof engineering at scale | K36, K0' |
| | 19 | Proofs in an AI world: trust the kernel, audit the statement | K37 |

Both branches require Part III. Mastery requires one branch and recommends both.

---

## 3. Misconception catalog

Columns: **ID**; **the belief** (as the learner holds it); **what is true**; **one-line fix**
(the teaching move); **confront at** (concept node / provisional lesson; a second entry means
revisit); **who** (personas most affected). "Verified" marks behavior checked in Lean 4.36.0.

Placement rule (proposed for AUTHORING.md): every misconception is confronted *after* the learner
commits to the wrong prediction (a COMMIT distractor tagged with the M-ID), never just stated.

### 3.A Foundations: types, propositions, proofs

| ID | The belief | What is true | One-line fix | Confront at | Who |
|---|---|---|---|---|---|
| M1 | "If Lean accepts my file, my program/theorem is correct." | Lean checks that the proof proves *the statement written*. A wrong, weak or vacuous statement proves nothing useful. | Show a verified "sort" that returns `[]` and satisfies a weak spec. | K0 / 00-03; K37 / 19-02 | SE, CU |
| M2 | "A test suite that passes is almost a proof." | Tests check sample inputs; a proof covers every input of the type. | `#eval` 1,000 cases pass, then a counterexample at an input nobody tested; then a proof. | K0 / 00-01 | SE |
| M3 | "A proposition is a boolean." | `Prop` is a type of statements; a proof is evidence, not a computed `true`. `Bool` computes. `decide` bridges them only when a `Decidable` instance exists. | Side-by-side `Bool`/`Prop` table; `#eval (3 < 5 : Bool)` vs `example : 3 < 5 := by decide`. | K7 / 03-01; K25 / 10-04 | SE, CU |
| M4 | "`=` in Lean is `==`." | `a = b` is a `Prop`; `a == b` is a `Bool` from `BEq`. `DecidableEq` connects them. | Two columns in the Bool/Prop table; type each with `#check`. | K7 / 03-01 | SE |
| M5 | "`theorem` is a different language from `def`." | Both bind a name to a term of a type; `theorem` says "the type is a Prop and I will never look inside the proof". | Write the same proof with `def` and with `theorem`; `#check` both. | K8 / 03-02 | SE, MA |
| M6 | "`:` means two different things (has type / is a proof of)." | It always means "has type". When the type is a Prop, "has type" reads "is a proof of". | Spoken-reading rule: `h : P` is read "h is a proof of P". | K7 / 03-01 | MA, ST |
| M7 | "`sorry` is a harmless placeholder." | It is an axiom that proves anything; `#print axioms` reports `sorryAx` (verified). | Prove `2 + 2 = 5` with `sorry`, then show `#print axioms`. | K9 / 03-04 | All |
| M8 | "Tactics are trusted; the tactic engine decides if a proof is right." | Tactics only build a term. The kernel re-checks the finished term. A buggy tactic can fail, not prove false things. | Pipeline diagram I4; `#print` the term a tactic built. | K0 / 00-04; K36 / 18-02 | SE, MA |
| M9 | "Every value has one obvious type (numerals are untyped)." | Elaboration picks a type, defaulting numerals to `Nat`. `h : 0 < 1` is about ℕ and does not prove `(0:ℤ) < 1` (verified: "Type mismatch ... `(0 : Nat) < 1` but is expected to have type `(0 : Int) < 1`"). | Commit: "Does `h` close the ℤ goal?" then show `pp.numeralTypes`. | K3 / 01-03; K28 / 12-01 | MA, ST |
| M10 | "Implicit arguments are optional defaults." | `{α}` is filled by unification from other arguments or the expected type; when unification has nothing to go on you get an error, not a default. | `#check @id`, `foo (α := Nat)`, then a failure where nothing determines α. | K3 / 01-04; K27 / 11-03 | SE, MA |
| M11 | "A misspelled variable in my statement will be caught." | With core Lean's default `autoImplicit`, an unknown lowercase name silently becomes a new implicit variable (verified: `n + 0 = m + 0` became `∀ {m : Nat} (n : Nat), ...`). | Course project sets `autoImplicit = false`; one lesson shows the trap in a scratch file. | K3 / 01-04 | All |
| M12 | "`Type : Type`." | `Type : Type 1 : Type 2 ...`; `Prop : Type`. Putting `Type` where a `Type` is expected fails (verified: "argument `Type` has type `Type 1` of sort `Type 2` but is expected to have type `Type`"). | Universe tower picture I18, shown once early, explained in mastery. | K4 / 02-01 (preview); K36 / 18-01 | MA, CU |
| M13 | "Old Lean or web/AI snippets will work." | Lean 3 (`begin ... end`, `nat.succ`), old Mathlib names, and Lean 4 snippets from other versions often fail. | "Version smell" checklist; a PRACTICE item that ports a Lean 3 snippet. | K1 / 01-01; K37 / 19-01 | CU, SE |

### 3.B Logic: connectives, quantifiers, strategy

| ID | The belief | What is true | One-line fix | Confront at | Who |
|---|---|---|---|---|---|
| M14 | "`A → B` means 'A, hence B'." (Massot) | `A → B` is a *statement*: a function turning proofs of A into proofs of B. Writing it does not assert A. | Read `→` aloud as "implies" in statements; write "hence" only in prose steps. | K12 / 05-01 | ST, MA |
| M15 | "∀ and → are unrelated." | `A → B` is a ∀ whose bound variable is unused; both are function types. | Show `∀ (h : A), B` and `A → B` `#check` to the same thing. | K14 / 06-01 | SE, ST |
| M16 | "Having `h : ∃ x, P x`, I can use `x`." | You must *open* the box: `obtain ⟨x, hx⟩ := h`. Stating existence is not fixing a witness (Massot). | Diagram I13 (sealed box); commit block on which line first may mention `x`. | K15 / 06-03 | ST, MA |
| M17 | "To prove ∃, I must find the witness at the start." | You may delay with metavariables (`refine ⟨?_, ?_⟩`, `use`), but a witness is ultimately required. | Show `use 3` and show `refine ⟨?w, ?h⟩` with the hole picture. | K15 / 06-04 | ST |
| M18 | "Quantifier order does not matter much." | `∀ε ∃δ` and `∃δ ∀ε` are different theorems; the witness may depend only on variables introduced before it. | Dependency-arrow diagram I14; a COMMIT with the swapped version. | K14 / 06-05; K32 / 14-01 | ST, SE |
| M19 | "Bound and free variables with the same name are the same thing." | A bound `x` inside a hypothesis is unrelated to a fixed `x` in context; Lean shows shadowed names as `x✝`. | Proof-state picture with `x✝` highlighted; rename exercise. | K14 / 06-02 | ST, MA |
| M20 | "Statements about the empty set or a false hypothesis are tricky edge cases Lean gets wrong." | Vacuous truth is correct logic: from `False` anything follows; `∀ x ∈ ∅, P x` is true. | Prove `False → 1 = 2` in one line; discuss what a vacuous spec means for software. | K13 / 05-05; K37 / 19-02 | All |
| M21 | "A proof is found forward, from hypotheses to goal." | Most tactic proofs work backward from the goal; `apply` turns a goal into the lemma's premises. Both directions are legal. | Two-panel diagram I11 (forward `have` vs backward `apply`). | K11 / 04-03 | ST, SE |
| M22 | "Every step needs creativity." | Many steps are safe and reversible (intro, opening ∃ hypotheses, splitting ∧ goals). Few are creative (choosing a witness, specializing ∀, picking a lemma). (Massot) | Label every step in worked examples as SAFE or CHOICE (I12). | K12 / 05-02 | ST, CU |
| M23 | "Proof by contradiction is not allowed in Lean (it is constructive)." / "Classical logic is free in programs." | Lean has `Classical.em` and `by_contra`. Definitions that use classical choice become `noncomputable`. | Prove a lemma with `by_contra`; show `noncomputable` on a `Classical.choose` definition. | K31 / 13-03 | MA, SE |
| M24 | "¬P is a basic thing, separate from →." | `¬P` is defined as `P → False`; `intro h` works on a negation goal. | `#print Not`; I10 row for ¬. | K13 / 05-04 | All |

### 3.C Tactic mode and the proof state

| ID | The belief | What is true | One-line fix | Confront at | Who |
|---|---|---|---|---|---|
| M25 | "A tactic acts on all open goals." | It acts on the main (first) goal only; use `·` to focus and `all_goals` deliberately. (Buzzard, NNG v3) | Goal-stack picture I7 with a cursor on the first goal. | K10 / 04-02 | All |
| M26 | "The script is the proof." | The script is a program that builds a proof term; the term is what the kernel checks. | Show `#print` of a short tactic proof; diagram I6. | K11 / 04-05 | SE, MA |
| M27 | "Term mode and tactic mode are different logics." | `by` is a term that runs tactics to produce a term; both modes can nest. | Same theorem three ways: term, tactic, mixed (`exact ⟨_, by simp⟩`). | K11 / 04-05 | All |
| M28 | "`exact` and `apply` are interchangeable." | `exact e` must close the goal now; `apply f` matches f's conclusion and leaves its premises as new goals. | Commit: "How many goals after `apply`?" | K11 / 04-03 | ST, SE |
| M29 | "`rw [h] at v` edits v in place." | It produces a new hypothesis; if other things depended on the old one, the old one stays as `v✝` and the new one does not match the goal (verified: "has type `↑v < 3` but is expected to have type `↑v✝ < n`"). | Proof-state before/after picture with the dagger name. | K17 / 07-03; K35 / 17-02 | All |
| M30 | "The red squiggle marks the mistake." | It marks where Lean noticed the problem; the cause is often earlier (a wrong statement, an earlier tactic, a missing hypothesis). | Error-reading drill: three errors whose cause is two lines up. | K10 / 04-06 (then every chapter) | All |
| M31 | "Error messages are noise; I should guess and retry." | Lean errors have a fixed anatomy: what failed, expected vs actual, the goal. Most can be read in under a minute. | "Anatomy of an error" diagram I30; a READ-THE-ERROR item in every PRACTICE block. | K10 / 04-06 | All |

### 3.D Equality and rewriting

| ID | The belief | What is true | One-line fix | Confront at | Who |
|---|---|---|---|---|---|
| M32 | "If two things are equal, `rfl` proves it." | `rfl` works only when both sides compute to the same thing (definitional equality). Other equalities need a proof. | Commit on `n + 0 = n` vs `0 + n = n` by `rfl`. | K16 / 07-01 | All |
| M33 | "Lean is inconsistent: it knows `n + 0 = n` but not `0 + n = n`." | `Nat.add` recurses on its second argument, so `n + 0` reduces and `0 + n` does not (verified: `rfl` succeeds on the first, fails on the second with "is not definitionally equal"). | Evaluation-trace picture I16 of both terms unfolding. | K16 / 07-01; K19 / 08-01 | SE, MA |
| M34 | "`rw` understands meaning." | `rw [h]` finds syntactic instances of h's left side (up to instances) and replaces them all, left to right. `←` reverses. `rw` then tries `rfl`. | Find-and-replace picture I15, with highlighted matches. | K17 / 07-02 | All |
| M35 | "`rw` can rewrite under `fun x =>` and `∀ x,`." | `rw` cannot rewrite terms containing a bound variable (verified: "Did not find an occurrence of the pattern `?n + 0` in the target expression `(fun x => f (x + 0)) = fun x => f x`"). Use `simp only`, `funext`, or `conv`. | Binder-fence picture I17. | K17 / 07-04 | All |
| M36 | "'motive is not type correct' means Lean is broken." | Something else in the goal has a type that mentions the term being rewritten, so replacing it would break that type. Lean 4.36 prints the motive and an explanation (verified, Appendix A). | Motive picture I31 (the term with a "hole" and a dependent proof hanging off it). | K35 / 17-03 | MA, SE |
| M37 | "A lemma that looks identical to my goal will apply." | Hidden differences: casts `↑`, implicit types, different instances, `≥` vs `≤`, `Set` vs `Finset`. | Show `set_option pp.all true` / hover; drill "spot the hidden difference". | K27 / 11-04; K29 / 12-03 | MA |

### 3.E Induction, recursion, termination

| ID | The belief | What is true | One-line fix | Confront at | Who |
|---|---|---|---|---|---|
| M38 | "Induction assumes what you want to prove." | The hypothesis is for `n`; the goal is for `n+1`. It is a recursive function that builds the proof for every n. | Dominoes + recursion mirror I20; the proof term `Nat.rec` shown once. | K19 / 08-01 | ST, SE |
| M39 | "Induction is about natural numbers." | It works on any inductive type: lists, trees, expressions. The shape of the induction is the shape of the type. | Tree-shaped induction picture I21; induction on `List` before or with ℕ. | K19 / 08-02 | SE, MA |
| M40 | "If the induction step is stuck, the theorem is false or needs a trick." | Often the induction hypothesis is too weak because a variable was fixed too early; `induction xs generalizing acc`. | Before/after diagram I22 of a weak vs generalized IH. | K20 / 08-04 | All |
| M41 | "Recursion that obviously ends will be accepted." | Lean needs structural recursion or a decreasing measure; otherwise it reports "fail to show termination" (verified, with the unprovable goal `a✝ + 1 < a✝`). | Call-tree picture I23 with a measure decreasing on each edge. | K22 / 09-03 | SE |
| M42 | "`partial def` is fine; I can still prove things about it." | `partial` functions are opaque to proofs: you can run them but not unfold them. | Try to prove a fact about a `partial def`; show the dead end. | K22 / 09-04 | SE |
| M43 | "Pattern matching on `n` refines everything that mentions `n`." | Other variables whose types mention `n` (like `v : Fin n`) need to be matched together or generalized. | Dependent-match picture I32. | K35 / 17-04 | SE, MA |

### 3.F Automation and decidability

| ID | The belief | What is true | One-line fix | Confront at | Who |
|---|---|---|---|---|---|
| M44 | "`simp` is magic and always safe." | `simp` rewrites with a set of oriented lemmas until nothing applies. It can loop (verified: `simp [h]` with `h : a = b + a` hits "maximum recursion depth"). A non-terminal `simp` breaks when the library changes. | Rewriting-system picture I25; rule: `simp only [...]` or `simp?` in the middle of a proof. | K23 / 10-01 | All |
| M45 | "`decide` can prove any true statement about finite things." | It needs a `Decidable` instance and no free variables (verified: "Expected type must not contain free variables"). It also reports false claims ("proved that the proposition `2 + 2 = 5` is false"). | Decision-procedure map I26. | K25 / 10-04 | SE, CU |
| M46 | "`omega` knows arithmetic." | It decides linear arithmetic over ℕ and ℤ (with constant multiplication, division and mod). It does not know your definitions, multiplication of variables, or ℝ. | Same map I26: each tactic's territory. | K24 / 10-03 | All |
| M47 | "If automation closed the goal, I understood it." (Zurich) | Automation hides the reasoning. Mastery requires knowing *why* a step holds. | EXPLAIN IT after every automated close; early chapters disable hammers (`grind`, `exact?`) in gates. | K23 / 10-06 | ST, CU |
| M48 | "`if p then ...` works for any proposition." | `if` needs `Decidable p` (verified: "failed to synthesize instance of type class `Decidable p`"). | Bool/Prop table row; `if h : x = y` pattern. | K25 / 10-04 | SE |
| M49 | "`exact?` failing means no such lemma exists." | `exact?` searches for a single lemma that closes the goal as stated; the right lemma may need a rearranged goal or extra steps. Also try `apply?`, `rw?`, Loogle, LeanSearch. | Search ladder I28. | K26 / 11-02 | MA |

### 3.G Mathlib, numbers, sets

| ID | The belief | What is true | One-line fix | Confront at | Who |
|---|---|---|---|---|---|
| M50 | "Finding lemma names means memorizing Mathlib." | Names follow a convention (`mul_comm`, `add_le_add_left`, `Nat.succ_le_iff`); search tools find the rest. | Naming-convention decoder I27; search drill. | K26 / 11-01 | MA, ST |
| M51 | "ℕ subtraction is ordinary subtraction." | It is truncated: `5 - 7 = 0` (verified). `n - 1 + 1 = n` is false at `n = 0` (omega fails without `h : n > 0`, verified). | Commit on `5 - 7`; number-line picture I19. | K2 / 01-02 (preview); K28 / 12-02 | All |
| M52 | "Division by zero is an error in Lean." | It is total: `7 / 0 = 0` in ℕ and ℤ (verified), and `x / 0 = 0` in fields in Mathlib. Theorems carry `≠ 0` hypotheses; never rely on the junk value. | "Junk value" picture I19b; audit a statement that is vacuous because of it. | K28 / 12-04 | MA, ST |
| M53 | "The `↑` arrow is decoration." | It is a function (a cast). `↑(a + b)` and `↑a + ↑b` are different terms; `push_cast`/`norm_cast` move casts. | Cast-ladder picture I29. | K29 / 12-03 | MA |
| M54 | "A set is a type." / "a subset is a smaller type." | `Set α` is `α → Prop`; a set can be coerced to a subtype; membership is a Prop. | Diagram I33 (type as universe, set as predicate). | K30 / 13-01 | MA |
| M55 | "Typeclasses are OOP classes." | A class is a structure; instances are found by search at elaboration time, not by inheritance or runtime dispatch. "failed to synthesize" means the search found nothing. | Instance-search tree I34. | K27 / 11-03 | SE |
| M56 | "Mathlib definitions are the textbook definitions." | They are often more general (filters for limits, `Finset` vs `Set`, ordered fields); API lemmas bridge back to the textbook form. | Side-by-side textbook vs Mathlib definition of a limit. | K32 / 14-02 | MA |

**Coverage check (adversarial):** every stumbling block in the task brief maps to at least one row:
type vs Prop (M3, M6), implicit args (M10, M11), universe errors (M12), coercions (M9, M53),
Nat subtraction (M51), defeq vs propositional (M32, M33), rw under binders (M35), simp loops
(M44), decidability (M45, M48), motive errors (M36), term vs tactic (M26, M27), reading errors
(M30, M31), lemma names (M49, M50), dependent pattern matching (M43), termination (M41, M42).

---

## 4. First-principles concept dependency graph

### 4.1 Nodes

| Node | Concept | Hard prerequisites |
|---|---|---|
| K0 | What a proof checker does: statement, proof, kernel; tests vs proofs | none |
| K1 | Expressions and evaluation (`#eval`); the editor loop | none |
| K2 | Basic types (`Nat`, `Bool`, `String`); truncated `Nat` subtraction (preview) | K1 |
| K3 | Functions, application, `#check`, type inference, implicit arguments | K2 |
| K4 | Structures; types of types (preview of universes) | K3 |
| K5 | Inductive types as trees of constructors (`Nat`, `List`, `Tree`, `Option`) | K4 |
| K6 | Pattern matching and structural recursion | K5 |
| K7 | Propositions as types; `Prop` vs `Bool`; `=` vs `==` | K3 |
| K8 | Proofs as values; `theorem`; `rfl` on closed computations | K7, K1 |
| K9 | Holes: `sorry`, `_`, `#print axioms` | K8 |
| K10 | The proof state: context, goal, goal stack; reading errors | K8 |
| K11 | Tactic mode as term construction: `intro`, `exact`, `apply`, `have` | K10, K3 |
| K12 | Implication and conjunction (state / prove / use) | K11 |
| K13 | Disjunction, False, negation, iff; vacuous truth | K12, K5 (Or is inductive) |
| K14 | Universal quantifier as dependent function; bound vs free | K12 |
| K15 | Existential as dependent pair; opening and building witnesses | K14, K13 |
| K16 | Definitional equality: reduction, `rfl`, `decide` on closed terms | K8, K6 |
| K17 | Propositional equality and rewriting (`rw`, `←`, `calc`, `at`) | K16, K11 |
| K18 | `calc` chains and proofs by calculation | K17 |
| K19 | Induction as a recursive proof; on ℕ, List, Tree | K6, K14, K17 |
| K20 | Strengthening and generalizing the induction hypothesis | K19 |
| K21 | Specifications of programs: pre/postconditions, correctness theorems | K19, K15 |
| K22 | Termination: structural, `termination_by`, `decreasing_by`, `partial` | K6, K21 |
| K23 | `simp`: oriented rewriting, simp sets, `simp only`, `simp?` | K17 |
| K24 | Arithmetic deciders: `omega`, `norm_num`, `linarith` (Mathlib) | K17, K2 |
| K25 | Decidability and `decide`; `Decidable` instances; `grind`, `try?` | K7, K23 |
| K26 | Mathlib search and naming; `exact?`, `apply?`, Loogle, LeanSearch | K23, K11 |
| K27 | Typeclasses and instance search; algebraic hierarchy | K4, K3 |
| K28 | Number systems ℕ ℤ ℚ ℝ; junk values | K24, K27 |
| K29 | Coercions and casts (`↑`, `push_cast`, `norm_cast`) | K28 |
| K30 | Sets as predicates; functions and images; `Finset` | K15, K27 |
| K31 | Classical logic: excluded middle, contradiction, `noncomputable` | K13, K25 |
| K32 | Analysis taster: ε–δ, inequality tactics | K15, K29, K31 |
| K33 | Program logics: invariants, Hoare triples, `Std.Do`, `mvcgen` | K21, K22, K23 |
| K34 | Bit-vectors and `bv_decide`; verified algorithms | K25, K21 |
| K35 | Dependent types in practice: `Fin`, subtypes, motives, dependent match | K19, K17, K15 |
| K36 | Universes, axioms (`propext`, `Quot.sound`, `Classical.choice`), the kernel | K27, K31, K35 |
| K37 | Trust: statement auditing, vacuity, AI-written proofs | K21, K9, K20 |

### 4.2 Graph (Mermaid; the site would render a generated SVG version, I38)

```mermaid
graph TD
  K0 --> K1 --> K2 --> K3 --> K4 --> K5 --> K6
  K3 --> K7 --> K8 --> K9
  K8 --> K10 --> K11
  K3 --> K11
  K11 --> K12 --> K13
  K5 --> K13
  K12 --> K14 --> K15
  K13 --> K15
  K8 --> K16
  K6 --> K16
  K16 --> K17
  K11 --> K17 --> K18
  K6 --> K19
  K14 --> K19
  K17 --> K19 --> K20
  K19 --> K21
  K15 --> K21
  K21 --> K22
  K6 --> K22
  K17 --> K23
  K17 --> K24
  K23 --> K25
  K7 --> K25
  K23 --> K26
  K4 --> K27
  K24 --> K28
  K27 --> K28 --> K29
  K15 --> K30
  K27 --> K30
  K13 --> K31
  K25 --> K31
  K15 --> K32
  K29 --> K32
  K31 --> K32
  K21 --> K33
  K22 --> K33
  K23 --> K33
  K25 --> K34
  K21 --> K34
  K19 --> K35
  K17 --> K35
  K15 --> K35
  K27 --> K36
  K31 --> K36
  K35 --> K36
  K21 --> K37
  K9 --> K37
  K20 --> K37
```

### 4.3 Ordering decisions the graph forces (and two it does not)

1. **Proof state (K10) before any connective.** Every connective lesson is "what this symbol
   does to the proof state". Massot's goal 1.
2. **Inductive types (K5) before induction (K19), and before Or/False (K13).** If learners have
   seen `inductive List` as a tree of constructors, then `Or` with two constructors and `False`
   with zero constructors is a small step, and induction is "recursion that returns a proof".
3. **Definitional equality (K16) before rewriting (K17).** Otherwise `rfl` working on `n + 0`
   but not `0 + n` (M33) looks arbitrary.
4. **`rw` before `simp` (K17 → K23).** `simp` is "many `rw`s in a loop with a stopping rule";
   teaching it first creates M44.
5. **Decidability (K25) after `Prop` vs `Bool` (K7) and after `simp`.** It is the bridge.
6. **Typeclasses (K27) before numbers (K28).** The cast and junk-value stories need instances.
7. **Not forced:** whether ℕ or `List` comes first in K19. Recommendation: introduce induction on
   a self-defined ℕ (smallest tree, NNG-proven) and immediately mirror it on `List` in the same
   lesson, so programmers see their data type in the first induction (Cha replies).
8. **Not forced:** term-mode proofs before tactics. Recommendation: K8 shows 2–3 tiny term proofs
   (`rfl`, `⟨hp, hq⟩`, `fun h => h`) so "a proof is a value" is concrete, then tactics from K11,
   always with a "the term behind this" fold (Zurich pairing, M26/M27).

---

## 5. Illustration plan (I1–I38)

### 5.1 Rules for every diagram (proposed binding rules)

- **Generated, never hand-drawn, when Lean is the subject.** Any picture of a proof state,
  term, goal list or error must come from Lean output captured at build time (the owner's
  complaint about hand-written fake Infoview states). Candidate mechanisms for the engine
  agent: a small Lean frontend that walks the InfoTree and dumps goals per tactic step, or
  SubVerso (used by Verso for the Lean reference) if it supports v4.36.0 (not verified here).
  The renderer turns that JSON into SVG. The build fails if the source `.lean` changes and the
  picture is stale.
- **Inline SVG, theme tokens, readable at 360 px.** Text in SVG uses the page font; no
  information carried by color alone (pair color with shape or label).
- **Every diagram has a one-sentence caption that says what to look at** (as the TLA course's
  "What you're looking at").
- **Alt text that states the claim**, not the picture ("Each tactic changes only the first goal").
- **Animated or stepped diagrams are a sequence of static frames** with Previous/Next controls,
  so they work without JS (all frames stacked) and print well.
- **Adversarial check per diagram:** list the wrong conclusion a reader could draw from it and
  add a counter-line to the caption (see the "risk" column).

### 5.2 The plan

Form: S static SVG; F stepped frames; L interactive lab (browser); G generated from Lean.

| ID | Title | What it shows | Form | Where | Risk / counter-line |
|---|---|---|---|---|---|
| I1 | Tests sample, proofs cover | Input space as a grid; tests are dots; a proof shades the whole grid; the bug sits in an unshaded cell. | S | K0 / 00-01 | "Covers" means covers the statement as written (link M1). |
| I2 | The de Bruijn criterion | Big untrusted box (elaborator, tactics, automation, AI) feeding a small trusted kernel; only kernel arrow leads to "accepted". Size ratio labelled qualitatively. | S | K0 / 00-04; K36 / 18-02 | Do not print line counts unless generated. Kernel bugs are possible but rare; axioms are trusted too. |
| I3 | Statement vs proof | Two-part card: the statement (human must read it) and the proof (machine checks it). Arrow "you audit" vs "Lean audits". | S | K0 / 00-03; K37 / 19-02 | Shows the trust split that M1 and M20 depend on. |
| I4 | The pipeline | Source text → parser → elaborator (fills implicits, inserts casts, runs tactics) → term → kernel → environment. Where each kind of error comes from. | S | K11 / 04-05; K36 / 18-02 | Errors are labelled by stage, so learners know which stage complained. |
| I5 | Evaluation as rewriting | `double (1 + 2)` reducing step by step to `6`. | F, G | K1 / 01-02 | Sets up K16. |
| I6 | Script builds a term | Left: tactic script line by line. Right: the term growing, with `?goal` holes filling in. | F, G | K11 / 04-05 | Real `#print` output, abridged with marked ellipses. |
| I7 | The goal stack | Proof state drawn as a stack of cards (each card = context + goal), cursor on the top card; `constructor` pushes two cards; `·` focuses. | F, G | K10 / 04-02 | Counters M25. For programmers: "like a call stack of obligations". |
| I8 | Anatomy of a proof state | Annotated real Infoview: fixed objects, hypotheses, the turnstile `⊢`, the goal; dagger names; numbered goals. | S, G | K10 / 04-01 | The reference picture for every later proof state. |
| I9 | Curry–Howard table | Rows: proposition / type, proof / value, `A → B` / function, `A ∧ B` / pair, `A ∨ B` / tagged union, `False` / empty type, `∀x, P x` / dependent function, `∃x, P x` / dependent pair, induction / recursion. Columns: math reading, Lean, programmer analogue. | S | K7 / 03-01; revisit 05, 06, 08 | Analogy, not identity for ∃ in Prop (cannot extract the witness computationally); say so. |
| I10 | State / prove / use grid | For each connective: how to state it, the tactic to prove it (introduction), the tactic to use it (elimination). Row for ¬ as `→ False`. | S | K12 / 05-01; reference card | Directly implements Massot's goal 3. |
| I11 | Forward vs backward | Two panels: forward (`have` builds facts from hypotheses down) vs backward (`apply` turns the goal into premises up). Meet in the middle. | S | K11 / 04-03 | Counters M21. |
| I12 | Safe steps and choices | A worked proof with every step tagged SAFE (reversible) or CHOICE (may lead to an unprovable goal). Dead-end branch shown greyed. | S, G | K12 / 05-02; revisit 14 | Counters M22. |
| I13 | ∃ as a sealed box | A box labelled `∃ x, P x` containing a pair ⟨witness, proof⟩; `obtain` opens it; `use` packs it. | F | K15 / 06-03 | Counters M16. Caption: in `Prop` you may open it only inside a proof. |
| I14 | Quantifier dependency arrows | `∀ε, ∃δ, ...` drawn with an arrow from ε to δ ("δ may depend on ε") vs `∃δ, ∀ε` with no arrow. | S | K14 / 06-05; K32 / 14-01 | Counters M18. Same picture reused for uniform continuity. |
| I15 | Rewriting as find-and-replace | Goal term with all matches of `a + 0` highlighted; after `rw`, replaced; then automatic `rfl`. `←` shown as reversed arrow. | F, G | K17 / 07-02 | Counters M34. Note: matches up to instances, not up to meaning. |
| I16 | Why `n + 0` but not `0 + n` | Two reduction traces of `Nat.add`: the second-argument match fires for `n + 0`; for `0 + n` the match is stuck on the variable `n`. | F, G | K16 / 07-01 | Counters M33. Uses the real definition from `#print Nat.add`. |
| I17 | The binder fence | A `fun x =>` drawn as a fence; `rw` cannot reach terms mentioning `x` inside; `simp only`/`funext` open a gate. | S | K17 / 07-04 | Counters M35. |
| I18 | The universe tower | `Prop`, `Type`, `Type 1`, ... each sitting in the next; examples on each floor (`2 + 2 = 4 : Prop`, `Nat : Type`, `Type : Type 1`). | S | K4 / 02-01 (preview); K36 / 18-01 | Counters M12. Caption: most learners never need more than the bottom two floors. |
| I19 | Truncated subtraction | ℕ number line: `5 - 7` lands on 0 (clamped); ℤ line beside it lands on −2. | S | K2 / 01-02; K28 / 12-02 | Counters M51. |
| I19b | Junk values and guards | A function plot with the forbidden point filled by 0, and a theorem card with its `≠ 0` hypothesis acting as a gate. | S | K28 / 12-04 | Counters M52. |
| I20 | Induction: dominoes and recursion mirror | Left: dominoes (base, step). Right: a recursive function `proof : ∀ n, P n` with `proof 0 = base`, `proof (n+1) = step n (proof n)`, and the call chain for `proof 3`. | F | K19 / 08-01 | Counters M38. The mirror is the key; dominoes alone suggest a physical process, not a function. |
| I21 | Inductive types as trees | `List` `[1,2,3]` as a cons tree; a binary tree; `Nat` 3 as `succ (succ (succ zero))`; `Or` as two constructors; `False` as zero constructors. | S | K5 / 02-02; K13 / 05-03 | Counters M39 when reused for tree induction (one IH per child). |
| I22 | Weak vs generalized IH | Two side-by-side proof states in the stuck step: IH about a fixed `acc` vs IH `∀ acc`. | S, G | K20 / 08-04 | Counters M40. |
| I23 | Termination as a decreasing measure | Call tree of a recursive function; each edge labelled with the measure (e.g. list length) going down; a non-terminating example with a measure going up. | S | K22 / 09-03 | Counters M41. |
| I24 | Spec and implementation | Two boxes: a short, obviously-right spec and a fast implementation; the theorem is the bridge `impl x = spec x`. | S | K21 / 09-01 | Sets up the software branch. |
| I25 | `simp` as a rewriting system | A graph of terms with directed lemma edges flowing to a normal form; a cycle (`a = b + a`) shown as a loop that never stops. | S | K23 / 10-01 | Counters M44. |
| I26 | Map of decision procedures | Territory map: `decide` (closed decidable props), `omega` (linear ℕ/ℤ), `norm_num` (numerals), `linarith` (linear ordered fields), `bv_decide` (bit-vectors), `grind` (congruence + arithmetic + ...), `simp` (rewriting). Overlaps shown honestly. | S | K24–K25 / 10-03; reference card | Do not imply completeness boundaries are exact; caption says "typical territory". |
| I27 | Decoding a Mathlib name | `Nat.succ_le_iff` split into namespace / subject / relation / shape; `add_le_add_left` read as a sentence. | S | K26 / 11-01 | Counters M50. |
| I28 | The search ladder | Steps: hover and `#check`; guess the name from the convention; `exact?` / `apply?` / `rw?`; Loogle by pattern; LeanSearch by words; ask Zulip. | S | K26 / 11-02 | Counters M49. |
| I29 | The cast ladder | ℕ → ℤ → ℚ → ℝ as stairs; `↑` as moving up a stair; `push_cast` pushes arrows to the leaves, `norm_cast` lifts them out. | F | K29 / 12-03 | Counters M53, M9. |
| I30 | Anatomy of an error | A real error annotated: tactic that failed, "expected" vs "has type", the goal printed below, where to look first. | S, G | K10 / 04-06; reused per chapter | Counters M30, M31. |
| I31 | The motive | The goal drawn as a term with a hole where `a` sits; a dependent proof hanging from the hole by a string labelled with `a`; replacing `a` by `b` snaps the string. | F, G | K35 / 17-03 | Counters M36. Uses Lean 4.36's own motive text. |
| I32 | Dependent pattern matching | Matching `n` splits into cases `0` and `k+1`; `v : Fin n` must travel with it, or it stays stuck at `Fin n`. | F | K35 / 17-04 | Counters M43. |
| I33 | Types, sets, subtypes | A type as the whole universe region; a `Set α` as a predicate shading part of it; a subtype as that region cut out and made its own type. | S | K30 / 13-01 | Counters M54. |
| I34 | Instance search tree | `Add ℝ` resolved through the hierarchy (`Field → ... → Add`); a failed search ending at a missing node = "failed to synthesize". | S, G | K27 / 11-03 | Counters M55. Generated from `trace.Meta.synthInstance`, abridged. |
| I35 | Hoare triple as a contract | `{P} prog {Q}` drawn as a box with input gate and output gate; loop invariant as a circle that holds every time around. | F | K33 / 15-01 | Bridge to TLA+ course readers (invariants). |
| I36 | Bit-blasting | A 4-bit addition expanded to a circuit of AND/XOR gates, then to a SAT problem; `bv_decide` returns UNSAT = theorem, with an LRAT certificate checked by Lean. | S | K34 / 16-01 | Make clear the certificate is re-checked, linking to I2. |
| I37 | The axioms you depend on | `#print axioms` output for three theorems: none, `propext`, `Classical.choice`, `sorryAx`; a traffic-light legend. | S, G | K9 / 03-04; K36 / 18-03 | Counters M7, M23. |
| I38 | The course map | The dependency graph from 4.2 as an interactive SVG with tracks and branches overlaid; nodes link to lessons. | L, generated from front matter | Course home and every chapter page | Must be generated from lesson metadata, never hand-drawn. |

Count: 39 (I1–I38 plus I19b). Essentials-track subset (if budget is tight): I2, I7, I8, I9,
I10, I13, I15, I16, I20, I21, I25, I26, I30.

### 5.3 Labs that are better than diagrams

Some ideas click only when manipulated. Proposed browser labs (each also runnable locally):

- **Goal-stack lab** (K10): apply tactics from a palette to a toy goal; watch I7 update.
- **Rewrite lab** (K17): click a subterm, pick an equation, see the match or the binder failure.
- **Reduction stepper** (K16): step `Nat.add` on `n + 0` and `0 + n` (I16 live).
- **Quantifier game** (K14/K15): two-player "∀ picks, ∃ answers" game for `∀ε ∃δ` statements.
- **Induction builder** (K19): build `proof 3` by clicking base and step.

Implementation note for the platform agent: live.lean-lang.org runs real Lean in the browser;
the course's own labs may be lighter simulations, but each must state clearly when it is a
simulation and link to the real-Lean version.

---

## 6. Serving mixed audiences in one lesson

### 6.1 Principle: one trunk, two lenses, optional depth

The core text of every lesson is written for a reader who knows *either* some programming *or*
some proofs. It never assumes both. Lenses add translation, never new required content.

### 6.2 Block types (proposed for AUTHORING.md)

| Block | Purpose | Rules |
|---|---|---|
| `:::from-code` | Translate the idea for programmers ("an implicit argument is like a generic type parameter the compiler infers"). | At most one per section. Never introduces a concept used later. 2–6 sentences. |
| `:::from-math` | Translate for mathematicians ("`Set α` is `α → Prop`; think characteristic function"). | Same rules. |
| `:::first-time` | For readers with neither background at that point (e.g. "what is a function", "what does 'for all' mean in a proof"). | Same rules; written for ST/CU. |
| `:::deeper` | Optional depth fold: the kernel term, the history, the type-theory detail. | Collapsed by default. Later lessons may *mention* but never *require* it. |
| `:::paper` | The same proof in prose, as you would write it on paper (Macbeth, Massot). | Required in every lesson that proves a theorem. Feeds EXPLAIN IT. |
| `:::read-the-error` | A real error from this lesson, annotated (I30 style). | At least one per lesson from 04 on. |
| `:::misconception` | Callout tied to an M-ID, placed after the COMMIT reveal. | Binding placement per Section 3. |

The lint enforces: no `:::from-*` block is linked as a prerequisite; each lesson with a
`:::from-code` also has a `:::from-math` (or a recorded waiver), so neither audience feels
like a guest.

### 6.3 Two-handed examples

For each key concept, the REASON section shows **one programming example and one math example
of the same shape**, in that order or the reverse, alternating by lesson so neither is always
second. Examples:

| Concept | Code example | Math example |
|---|---|---|
| Induction | `length (xs ++ ys) = length xs + length ys` | `∑ i ∈ Finset.range (n+1), i = n * (n+1) / 2` |
| ∃ | "there is an index where the list holds `x`" | "there is an `n` with `n² > 100`" |
| ∀ε ∃δ | "for every timeout there is a retry count" (or array bounds) | continuity |
| rewriting | simplifying a compiler expression | algebraic identity |
| decidability | `if x ∈ list` | "is 91 prime?" by `decide` |
| invariants | loop invariant of binary search | monovariant in an olympiad problem |

### 6.4 Lenses and branches at course level

- A **lens switch** at the top of the site (Code / Math / Both). It changes which lens blocks
  are open by default and the order of two-handed examples. It never hides trunk content and
  is stored per viewer in browser storage (convenience only).
- **Express lanes.** Each lesson's COMMIT doubles as a placement check: if the learner answers
  correctly at 90 % confidence, the page offers "You may skim REASON" and opens the summary
  fold. MA readers can pass Part II in a few hours this way; SE readers can pass Part I.
- **Branches after Part III:** Math branch (Mathlib, numbers, sets, analysis) and Software
  branch (program logics, bits, algorithms). Each has its own capstone. Mastery reunites them
  (dependent types, universes, trust, AI).
- **Shared glossary with three columns** (math term, programming term, Lean term), e.g.
  "hypothesis / argument / `h : P` in the context".

### 6.5 Keeping experts engaged without losing beginners

- Put the hard, surprising question first (COMMIT), not the easy explanation. Experts are
  engaged by being wrong about Lean, not by re-reading what a proof is.
- Use `:::deeper` folds for the type theory that mathematicians and PL people will enjoy.
- Stretch problems carry the expert content (e.g. prove `List.reverse_reverse` without
  library lemmas; formalize a lemma from your own field).
- Never use "for beginners" or "advanced readers may skip": use neutral labels ("first time",
  "deeper").

### 6.6 Keeping beginners afloat without boring experts

- A **hint ladder** on every exercise: (1) restate the goal in words; (2) name the goal's main
  connective and its proving tactic (I10); (3) the first line; (4) the full solution. Survey
  evidence: naming the main connective is the most useful hint.
- **Reflex table** (I10) is always one click away in the sticky strip.
- Error-reading is assessed, so beginners practice it before they need it.
- Time budgets are generated from lesson metadata; a lesson that exceeds its budget in
  learner testing is split.

### 6.7 Voice reminders specific to mixed audiences

- Spoken reading for every symbol at first use (`∀` "for all", `⊢` "goal", `↑` "cast").
- Unicode input taught with the reading (`\forall`, `\to`, `\<>`).
- Never "obviously", "simply", "trivially", "just"; never "as every programmer knows" or
  "as every mathematician knows".
- Plain English, short sentences, no idioms that do not translate.

---

## 7. Adversarial review of this document

Each position above was attacked. The attack, and the resolution kept in the document:

1. **"Two lenses doubles the writing and the maintenance."** True. Mitigation: lens blocks are
   short (2–6 sentences), optional, and linted for presence only. Cost estimate: about 10 % of
   prose. The alternative (separate courses per audience) contradicts "one-stop place".
2. **"Curry–Howard first alienates mathematicians, who want to prove, not to learn type
   theory."** Partly true. Resolution: Curry–Howard appears as a concrete experience in K8
   ("this proof is a value; `#check` it") and as a table (I9), not as a lecture. Mathematicians
   get `:::from-math` framing ("a proof of `A → B` is a method turning proofs of A into proofs
   of B"; this is the BHK reading they may know).
3. **"Programming first (Part I) bores mathematicians and scares students."** Risk accepted
   but bounded: Part I is short (two chapters), uses math-flavored examples alongside code, and
   has an express lane. Without K5–K6, induction and Or/False are harder for everyone.
4. **"Zero-Mathlib in the trunk means mathematicians wait too long for real math."** The old
   course was zero-Mathlib throughout, which the owner judged insufficient. Resolution: trunk
   uses core Lean (fast, stable, fewer hidden casts), Mathlib arrives in chapter 11 for the math
   branch and is allowed in stretch items earlier. Open question for the curriculum agent:
   whether `linarith`/`norm_num` should arrive in Part III via Mathlib for everyone.
5. **"Tactic-first teaching produces students who cannot write paper proofs."** (Massot's own
   finding.) Resolution: mandatory `:::paper` block and EXPLAIN IT prose in every lesson;
   gates include a "write it on paper" item graded against a rubric. We do not adopt Verbose
   Lean's controlled language (English-only adaptation cost, non-standard syntax for SE), but we
   adopt its pedagogical goals.
6. **"Automation (`grind`, `exact?`, AI) will make the exercises trivial."** True for many
   exercises. Resolution: early gates restrict tactics (a lint can check the solution file's
   tactic set); later chapters teach automation honestly and grade understanding through
   EXPLAIN IT and "predict what `simp` will leave" COMMITs.
7. **"Generated proof-state pictures are expensive to build."** True. But hand-written states
   were the owner's main complaint and go stale with each Lean release. Budget it as a core
   engine feature; fall back to `trace_state` output parsed from `lean` runs if InfoTree
   extraction is too costly.
8. **"The misconception list is too long to confront 56 items with COMMIT blocks."** About
   half are confronted with a COMMIT; the rest with a `:::misconception` callout or a
   `:::read-the-error` block. The binding table should mark which kind each one gets.
9. **"Persona claims are thin for working mathematicians."** Evidence is mostly from teaching
   undergraduates; MA claims rely on Zulip and Xena material and on the junk-value and casts
   discussions. Recommend a short pilot with two or three mathematicians before Part III is
   frozen.
10. **"Lists before naturals (Cha replies) conflicts with NNG's proven ℕ-first path."**
    Resolved by teaching both in the same induction lesson (Section 4.3, item 7).
11. **"Some verified behaviors will change in future Lean versions."** The course pins
    v4.36.0; Appendix A's texts must live in tests (`#guard_msgs`) so a toolchain bump that
    changes a message fails the build instead of silently making the prose wrong.

---

## Appendix A: verified Lean 4.36.0 behaviors used above

All from `scratchpad/r4/{T,U,V,W}.lean`, run with `lean` 4.36.0.

- `#eval (5 : Nat) - 7` → `0`; `#eval (7 : Nat) / 0` → `0`; `#eval (7 : Int) / 0` → `0`.
- `example (n : Nat) : n + 0 = n := by rfl` succeeds; `0 + n = n` by `rfl` fails:
  "Tactic `rfl` failed: The left-hand side `0 + n` is not definitionally equal to the
  right-hand side `n`".
- `rw [Nat.add_zero]` on `(fun x => f (x + 0)) = fun x => f x`: "Tactic `rewrite` failed: Did not
  find an occurrence of the pattern `?n + 0` in the target expression". `simp only [h]` under the
  binder succeeds.
- Motive error: "Tactic `rewrite` failed: motive is not type correct: `fun _a => get3 _a h = get3
  ys ⋯`", followed by Lean's own "Explanation:" paragraph and "Possible solutions: use rewrite's
  'occs' configuration option ..., or use 'simp' or 'conv' mode".
- `rw [h] at v` with dependents leaves `v✝`; then "Type mismatch ... has type `↑v < 3` but is
  expected to have type `↑v✝ < n`".
- `simp [h]` with `h : a = b + a`: "maximum recursion depth has been reached".
- `def f (p : Prop) : Nat := if p then 1 else 0`: "failed to synthesize instance of type class
  `Decidable p`".
- `example : 2 + 2 = 5 := by decide`: "Tactic `decide` proved that the proposition `2 + 2 = 5` is
  false". `example (P : Prop) : P ∨ ¬P := by decide`: "Expected type must not contain free
  variables".
- `omega` on `n - 1 + 1 = n` without `h : n > 0` fails; with it, succeeds.
- `def bad : Nat → Nat | n => bad (n + 1)`: "fail to show termination for bad", with goal
  `a✝ + 1 < a✝` and suggestions `termination_by` / `decreasing_by`.
- `Box Type` where `Box (α : Type)`: "argument `Type` has type `Type 1` of sort `Type 2` but is
  expected to have type `Type` of sort `Type 1`".
- `#check Type` → `Type : Type 1`; `#check Prop` → `Prop : Type`; `#check @id` →
  `{α : Sort u_1} → α → α`.
- Default `autoImplicit`: `theorem typo (n : Nat) : n + 0 = m + 0` is accepted (with `sorry`) as
  `∀ {m : Nat} (n : Nat), n + 0 = m + 0`. The current prove-it `lakefile.toml` already sets
  `autoImplicit = false`.
- `h : 0 < 1` used for `(0 : Int) < 1`: "Type mismatch ... `(0 : Nat) < 1` but is expected to
  have type `(0 : Int) < 1`".
- `#print axioms` on a `sorry` theorem: "depends on axioms: [sorryAx]".
- `apply congrArg` on `a + c = b + c`: "could not unify the conclusion of `@congrArg` `?f ?a₁ = ?f
  ?a₂` with the goal" (useful for an "apply needs a syntactic match" item).

## Appendix B: sources

- Massot, P. *Teaching Mathematics Using Lean and Controlled Natural Language*. ITP 2024, LIPIcs
  309, 27:1–27:19. https://drops.dagstuhl.de/storage/00lipics/lipics-vol309-itp2024/LIPIcs.ITP.2024.27/LIPIcs.ITP.2024.27.pdf
- Verbose Lean: https://github.com/PatrickMassot/verbose-lean4
- Macbeth, H. *The Mechanics of Proof*. https://hrmacbeth.github.io/math2001
- Buzzard, K. Natural Number Game FAQ: https://www.ma.imperial.ac.uk/~buzzard/xena/natural_number_game/FAQ.html ; *Formalising Mathematics* 2024: https://www.ma.imperial.ac.uk/~buzzard/xena/formalising-mathematics-2024/
- Tran Minh, Gonnord, Narboux. *Proof Assistants for Teaching: a Survey*. arXiv:2505.13472
- Bottoni, Cattaneo, Saçıkara. *Teaching "Foundations of Mathematics" with the Lean Theorem Prover*. arXiv:2501.03352
- Iannone, Thoma. *Interactive theorem provers for university mathematics: an exploratory study of students' perceptions*. IJMEST 2023. https://eprints.soton.ac.uk/477365/
- Avigad, J. *Teaching Logic and Mechanized Reasoning with Lean 4* (talk). https://www.andrew.cmu.edu/user/avigad/Talks/fmtea.pdf
- Baanen, Bentkamp, Blanchette, Hölzl, Limperg. *The Hitchhiker's Guide to Logical Verification*. https://lean-forward.github.io/hitchhikers-guide/2024
- Zulip archive threads: "result of my lean mentorship program: 3 out of 16"; "How long to learn Lean?"; "What is a motive?"; "Failed to synthesize instance Decidable"; "junk values"; "Teaching Lean to undergrads". https://leanprover-community.github.io/archive/
- Tietz, N. *My first impressions from a few weeks with Lean and Coq*. https://ntietz.com/blog/first-impressions-of-lean-and-coq/
- Lean community teaching resources: https://leanprover-community.github.io/teaching/resources.html
