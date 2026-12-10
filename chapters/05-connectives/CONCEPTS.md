<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 05 · Connectives: state, prove, use

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the step-by-step proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

Chapter 03 gave the rule this chapter runs on: a statement is a type, and a proof is a value of that type. So for every connective there are three questions. How do you **state** it? How do you **prove** it, when it is the goal? How do you **use** it, when a hypothesis has it? The answers to "prove" and "use" are always different moves. Figure I168 in 05-01 previews the grid with its first two blocks filled, and figure I10 in 05-06 draws it complete; here it is as a table.

![Figure I10: the state, prove, use grid. One row per connective; the prove column and the use column hold different moves.](figures/I10-state-prove-use-grid.svg)

| State it (read, type) | Prove it in the goal | Use `h` in a hypothesis |
|---|---|---|
| `A → B` ("implies", `\to`) | `intro hA`, then prove `B` | `h hA` (give it a proof of `A`), or `apply h` (the goal `B` becomes `A`; CHOICE) |
| `A ∧ B` ("and", `\and`) | `constructor`, or `⟨hA, hB⟩` | `h.1`, `h.2`, or `obtain ⟨hA, hB⟩ := h` |
| `A ∨ B` ("or", `\or`) | `left` or `right` (CHOICE), or `Or.inl hA`, `Or.inr hB`; `constructor` here is `left` (CHOICE, Lean warns) | `rcases h with hA \| hB`: one goal per side |
| `False` | no move: it has no constructor | `exact False.elim h` or `exact nomatch h`: any goal |
| `¬A` ("not", `\not`) | `intro hA`, then prove `False` | `h hA` is a proof of `False`; `absurd hA h` |
| `A ↔ B` ("if and only if", `\iff`) | `constructor`: goals `mp` and `mpr` | `h.mp`, `h.mpr` |

The badges label kinds of move. A kind of move is a tactic together with the named lemma it uses, if any, and the class of goals it is used on; a hypothesis given as an argument stands for any hypothesis, so `apply h` with a hypothesis is one kind and `apply Classical.byContradiction` another. A kind is **SAFE** if, in every state where it applies, the goals it leaves are provable whenever the goal it started from was. `exact` and `assumption` on a goal that shares no `?` hole with another open goal are SAFE (04-03): they close that goal or fail. `constructor` is SAFE on a conjunction and a CHOICE on a disjunction (05-02). Otherwise it is a **CHOICE**: in some state it loses a provable goal. A CHOICE badge stays on even when this particular choice was right; the lessons then call it harmless here. Proof theory calls the SAFE moves invertible rules; Patrick Massot calls them "safe reversible steps", against "risky irreversible steps" (ITP 2024). The table marks the choices. Two more live outside it: `exfalso` (05-03) and picking which rule to `apply`. `apply Classical.byContradiction` is SAFE: its new goal `¬p → False` is provable whenever `p` is (05-06).

## 05-01 · Implication and conjunction

**The idea.** `A → B`, read "A implies B", is one statement about A and B together: give me a proof of `A`, and I give you a proof of `B`. A proof of it is a **function** from proofs of `A` to proofs of `B`. It asserts neither `A` nor `B`. To prove it, `intro hA` assumes `A` under the name `hA` and leaves `B` as the goal. To use `h : A → B`, call it on a proof, `h hA`, or work backwards with `apply h`, which replaces the goal `B` by `A`. `apply` is a CHOICE: with a rule whose condition nothing proves, a provable goal becomes unprovable.

`A ∧ B`, read "A and B", is a **structure**: a record with two fields, `left` and `right`, and one constructor, `And.intro`, which needs both halves. Lean says so itself (`demos/PrintConnectives.lean`):

```lean
/--
info: structure And (a b : Prop) : Prop
number of parameters: 2
fields:
  And.left : a
  And.right : b
constructor:
  And.intro {a b : Prop} (left : a) (right : b) : a ∧ b
-/
#guard_msgs in
#print And
```

Since the only constructor takes both halves, no proof of `A ∧ B` can be built from `A` alone. Taking a pair apart with `h.1`, `h.2` or `obtain` is SAFE: the halves say exactly what the pair said.

`→` associates to the right, so `p → q → r` is `p → (q → r)`, and it says the same as `p ∧ q → r`: two conditions one at a time (curried), or one paired condition. `∧` and `∨` also associate to the right. In the math examples, `a ∣ b` on `Nat` is defined as "there is a `c` with `b = a * c`" (`#print Nat.instDvd` in `demos/PrintConnectives.lean`), so every number divides 0 and 0 divides only 0.

**For programmers.** `A ∧ B` is a pair type, and `obtain ⟨hA, hB⟩ := h` is destructuring. The angle brackets `⟨ ⟩` are not parentheses: `(hp, hq)` builds a pair of data, and Lean refuses it with a message that mentions "of sort `Prop`" where it expected "of sort `Type`"; in an `obtain` pattern, parentheses do not even parse (`demos/ParensNotBrackets.lean`). Moving between `p ∧ q → r` and `p → q → r` is currying. Nobody runs these functions; Lean only checks their types.

**For mathematicians.** These are Gentzen's natural-deduction rules. `intro` is →-introduction, applying `h` is modus ponens, `⟨hA, hB⟩` is ∧-introduction, and `h.1`, `h.2` are the two ∧-eliminations. Each step you would leave silent on paper needs a named move here.

**Worked example** (`examples/EditCheck.lean`, the edit check): a rule with one paired condition gives the same rule as two arrows.

```lean
theorem edit_curried (signedIn editor canEdit : Prop)
    (rule : signedIn ∧ editor → canEdit) :
    signedIn → editor → canEdit := by
  intro hSigned hEditor -- @at e1 -- @safe
  exact rule ⟨hSigned, hEditor⟩ -- @at e2 -- @safe
```

**The real mistakes.**

- Reading `→` as "hence" (misconception M14). `demos/ArrowIsNotHence.lean` offers the rule itself where its conclusion is wanted (`generated/out/05-connectives/demos/ArrowIsNotHence.txt`):

```text
error: Type mismatch
  rule
has type
  signedIn ∧ editor → canEdit
but is expected to have type
  canEdit
```

  The statement is at fault, not the tactic: with nobody signed in and nobody allowed to edit, the rule holds and `canEdit` is false, so no proof exists.
- Applying a rule whose condition you cannot prove. In `demos/ApplyWrongRule.lean`, the line `apply ownerRule` turns the provable goal `canEdit` into `owner`. Lean reports nothing at that line; the proof is stuck from there on.
- Thinking one half proves a pair. After `constructor` on `q ∧ p` both halves are open goals (`examples/AndSwap.lean`, the line `constructor`).

**Read more.** "Propositions and Proofs" and "Tactics" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/); "Logical Connectives" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Basic-Propositions/Logical-Connectives/); Gerhard Gentzen, "Untersuchungen über das logische Schließen I", Mathematische Zeitschrift 39, 1935 ([doi:10.1007/BF01201353](https://doi.org/10.1007/BF01201353)).

## 05-02 · Disjunction is an inductive with two constructors

**The idea.** `Or` is an inductive type with two constructors:

```lean
/--
info: inductive Or : Prop → Prop → Prop
number of parameters: 2
constructors:
Or.inl : ∀ {a b : Prop}, a → a ∨ b
Or.inr : ∀ {a b : Prop}, b → a ∨ b
-/
#guard_msgs in
#print Or
```

`Or.inl` (read "or, in left") turns a proof of `a` into a proof of `a ∨ b`; `Or.inr` does the same from `b`. So a proof of `p ∨ q` is built by one of two constructors, from one proof of one side. It never holds both; that would be `p ∧ q`. Everything else follows from that, and the contrast with "and" is the whole lesson:

| | `p ∧ q` | `p ∨ q` |
|---|---|---|
| Constructors | `And.intro`, needs both halves | `Or.inl` from `p`, or `Or.inr` from `q` |
| Prove it | give both halves: SAFE | choose a side with `left` or `right`: CHOICE |
| Use `h` | take both halves out: one goal | `rcases h with hp \| hq`: one goal per side |

Inside a proof you may reason as if each proof of `p ∨ q` carried a tag, `inl` or `inr`; you cannot read the tag out as data (proof irrelevance, chapter 41). Using an "or" gives one goal per constructor because you cannot know which constructor built `h`, so the proof must work in both cases. The split is SAFE: in the `inl` case `Or.inl hp` rebuilds `h`, so nothing is lost (figure I165). Proving an "or" means committing to a side, and the wrong side can leave a goal nothing proves. In `or_swap`, choosing `left` in the case with `hp : p` leaves the goal `q`; with `p` true and `q` false, no proof exists. Figure I12 draws SAFE moves, a CHOICE fork and the dead end of a wrong choice as a dashed card.

![Figure I12: SAFE moves keep a provable goal provable; a CHOICE forks, and the dashed branch is a dead end.](figures/I12-safe-and-choice-steps.svg)

**For programmers.** `p ∨ q` is a sum type (a tagged union), and `rcases` is an exhaustive match. Unlike an enum value, a proof's tag cannot be read at run time; you can match on it only inside a proof.

**For mathematicians.** `rcases` is proof by cases, ∨-elimination. On paper you may know `p ∨ q` without knowing which side holds; the case split still works, because it covers both. A constructive proof of `p ∨ q` with no hypotheses can be evaluated to one of its sides (the disjunction property); with hypotheses it cannot in general, which is why the "tag" picture above is a way of reasoning, not data.

**More from the lesson.**

- *Three tactics for taking things apart.* `rcases h with …` and `obtain … := h` (05-01) are one tactic with the words in a different order: both read a pattern, `⟨hp, hq⟩` for a pair and `hp | hq` for an "or". `cases` names each constructor instead (`| inl hp => …`). The course uses `rcases` for an "or" and `obtain` for a pair; you will meet all three in other people's proofs.
- *The tag is not data.* Inside a proof you may reason as if each proof of `p ∨ q` carried a tag, `inl` or `inr`: a case split licenses exactly that. You cannot read the tag out, because Lean treats any two proofs of the same proposition as equal (proof irrelevance, chapter 41).
- *The term behind the tactic.* The term for `or_swap_cases` is `fun h => match h with | Or.inl hp => Or.inr hp | Or.inr hq => Or.inl hq`: a `match` on a proof of an "or" needs one arm per constructor, the rule `rcases` and `cases` follow. The library also packages the rule as `Or.elim`: given `p ∨ q`, a function from `p` to `r` and one from `q` to `r`, it returns `r`. The course does not introduce `Or.elim`, so the exercises refuse it; use `rcases`.
- *Why the pair pattern names a hidden hypothesis.* In `demos/AndPatternOnOr.lean`, `obtain ⟨hp, hq⟩ := h` on `h : p ∨ q` reads the pattern against the first constructor of `Or`, whose only field is a proof of `p`, and then tries to take that proof apart as a pair. `h✝` is the name Lean made up for it (the mark `✝` means you cannot refer to it); a proof of a bare `p` has no parts, so the split fails.

**Worked example** (`examples/EditRule.lean`, the edit rule): two routes to one conclusion. No step is a choice, because the goal has no "or" in it.

```lean
theorem edit_of_role (owner editor canEdit : Prop) (ownerRule : owner → canEdit)
    (editorRule : editor → canEdit) (h : owner ∨ editor) : canEdit := by
  rcases h with hOwner | hEditor -- @at e1 -- @safe
  · exact ownerRule hOwner -- @at e2 -- @safe
  · exact editorRule hEditor -- @at e3 -- @safe
```

**The real mistakes.**

- Building an "or" with angle brackets, as if it were a pair. Lean's message for `demos/OrLikeAnd.lean` (`generated/out/`) starts: ``Invalid `⟨...⟩` notation: The expected type `q ∨ p` has more than one constructor``.
- Splitting an "or" with a pair pattern, `obtain ⟨hp, hq⟩ := h`. Lean's message for `demos/AndPatternOnOr.lean` is ``Tactic `rcases` failed: `h✝ : p` is not an inductive datatype``. The pattern for an "or" has a bar: `hp | hq`.
- Letting `constructor` choose. On `p ∨ q` it takes `Or.inl`, the first constructor that fits, and Lean warns: ``Tactic `constructor` applied constructor `Or.inl`, but `Or.inr` also matches the goal``. `demos/ConstructorOnOr.lean` pins the warning and the type mismatch one line later. Write `left` or `right` instead; the hint's `constructor!` makes the same choice without the warning.
- Choosing the wrong side. `left` succeeds, and the error appears one line later, at the `exact` that cannot fill the chosen side (`generated/out/05-connectives/demos/WrongSide.txt`):

```text
error: Type mismatch
  hp
has type
  p
but is expected to have type
  q
```

  The cause is the `left` above the line Lean marks.

**Read more.** "Propositions and Proofs" and "Inductive Types" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Inductive-Types/); `Or` in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Basic-Propositions/Logical-Connectives/); Gentzen (1935), as in 05-01; Patrick Massot, "Teaching Mathematics Using Lean and Controlled Natural Language", ITP 2024, LIPIcs 309, §2 ([doi:10.4230/LIPIcs.ITP.2024.27](https://doi.org/10.4230/LIPIcs.ITP.2024.27)), for the safe and creative steps.

## 05-03 · False has no constructors; ¬P is P → False

**The idea.** Two printouts carry the whole lesson (`demos/PrintConnectives.lean`):

```lean
/--
info: inductive False : Prop
number of parameters: 0
constructors:
-/
#guard_msgs in
#print False

/--
info: @[implicit_reducible] def Not : Prop → Prop :=
fun a => a → False
-/
#guard_msgs in
#print Not
```

`False` has no constructors. With no constructor, nothing can build a proof of it. And a case split on a proof `h : False` produces one case per constructor, which is zero cases, so every goal follows. That split is the term `nomatch h` (in a tactic proof, `exact nomatch h`), and the library calls it `False.elim`. Second, `¬p`, read "not p", is not a primitive: it is defined as `p → False`, an arrow into the proposition with no proofs (figure I49).

![Figure I49: ¬P as an arrow from P into False, the box with no proofs.](figures/I49-not-as-arrow-into-empty-type.svg)

The moves come from the grid. To **prove** `¬p`: `intro hp`, then reach `False`. To **use** `hnp : ¬p`: apply it to a proof of `p`; `hnp hp` is a proof of `False`, and `absurd hp hnp` turns the clash into any goal. `x ≠ 0` is `Ne x 0`, defined as `¬(x = 0)` (`#print Ne`), so it unfolds to `x = 0 → False` and is used the same way.

Two tactics. `exfalso` replaces any goal by `False`. It is a CHOICE: harmless only when the hypotheses already clash. `contradiction` closes a goal when the clash already sits in the context, such as a hypothesis `False`, or `P` beside `¬P`. It does not apply rules to find one. `trivial` (03-02) tries a short list of closing moves, the last one listed in Lean's source first, and keeps the first that succeeds; `contradiction` is among them, so it closes the same goals (`demos/TrivialTries.lean`). On `1 = 1` with `h : 1 = 1` in context, the proof it builds uses `decide`, not `h` (`demos/TrivialOrder.lean`). When every move fails, it reports the error of the last one it tried, `assumption`. The clash exercises turn it off because it hides which move closes the goal.

**For programmers.** `False` is the empty type, like `Never` in TypeScript, `typing.Never` in Python, or an enum with no cases (Go has no empty type). A function that takes a `False` can never be called, so it may claim to return anything; `nomatch` is a match with no arms.

**For mathematicians.** This is intuitionistic negation, ¬P := P → ⊥, and ex falso is the elimination rule for ⊥. Proving `¬P` by assuming `P` and reaching ⊥ is the definition at work. It is not proof by contradiction, and it needs no excluded middle (05-06).

**More from the lesson: where `False.elim` comes from.** Every inductive type comes with a *recursor*: the case-analysis and induction principle its definition gives you, one case per constructor. For `Or` it takes two cases; for `False` it takes none. So the recursor of `False` asks for nothing but `h : False` and returns a value of whatever type you name, and `False.elim` is that recursor with the type fixed in advance. The `Sort u` in its type matters: a proof of `False` gives you data (a `Nat`, a `String`) as well as proofs. That is safe only because no closed proof of `False` exists; a single one would let you build every value of every type. This is why the axiom list (lesson 03-03) matters: an axiom that implies `False` would make every theorem provable.

**Worked example** (`examples/NotEditor.lean`): editors can edit, this user cannot edit, so the user is not an editor.

```lean
theorem not_editor_of_not_edit (editor canEdit : Prop) (editRule : editor → canEdit)
    (hNoEdit : ¬canEdit) : ¬editor := by
  intro hEditor -- @at s1 -- @safe
  apply hNoEdit -- @at s2 -- @choice
  exact editRule hEditor -- @at s3 -- @safe
```

After `intro hEditor` the goal is `False`; `hNoEdit` ends in `False`, so `apply hNoEdit` leaves `canEdit`, which `editRule hEditor` proves. As a term: `fun hEditor => hNoEdit (editRule hEditor)`.

**The real mistakes.**

- Switching to `False` too early. On the goal `¬editor`, `exfalso` first leaves `False` with hypotheses that do not clash (`demos/NotGoalMoves.lean`, the theorem `try_exfalso`). In `demos/EarlyExfalso.lean` the same move strands the editor case. Introduce first; switch only where you see the clash.
- Expecting `contradiction` to search. In `demos/ContradictionFails.lean`, `¬canEdit` is only the end of the rule `suspendRule`, so the tactic fails with a message that starts "Tactic `contradiction` failed". Put `suspendRule hSuspended` into the context with `have`, and it works.
- Matching one negation against another (`generated/out/05-connectives/demos/NotGoalMoves.txt`):

```text
error: Type mismatch
  hNoEdit
has type
  ¬canEdit
but is expected to have type
  ¬editor
```

**Read more.** "Propositions and Proofs" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/); "Truth" (`True` and `False`) and "Logical Connectives" (`Not`, `absurd`) in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Basic-Propositions/Truth/).

## 05-04 · If and only if

**The idea.** `p ↔ q`, read "p if and only if q", claims `p → q` and `q → p` together. In Lean, `Iff` is a structure, like `And`, whose two fields are arrows (`demos/PrintConnectives.lean`):

```lean
/--
info: structure Iff (a b : Prop) : Prop
number of parameters: 2
fields:
  Iff.mp : a → b
  Iff.mpr : b → a
constructor:
  Iff.intro {a b : Prop} (mp : a → b) (mpr : b → a) : a ↔ b
-/
#guard_msgs in
#print Iff
```

So an iff is a pair of functions (figure I50). It is not a function, and it is not equality of propositions.

![Figure I50: p ↔ q as two arrows held together, mp from p to q and mpr from q to p.](figures/I50-iff-as-two-arrows.svg)

To **prove** it, build the pair: `constructor` leaves one goal per field, tagged `case mp` (left to right) and `case mpr` (right to left), or write `Iff.intro hpq hqp`. To **use** `h : p ↔ q`, take one arrow out: `h.mp` turns proofs of `p` into proofs of `q`, and `h.mpr` goes back. Pick the arrow whose conclusion is your goal.

**Goals with names.** `case mp => tac` runs `tac` on the goal named `mp`, wherever it sits. `next => tac` runs it on the first goal, whatever its name. `all_goals tac` runs it on every open goal, and `t1 <;> t2` runs `t2` on every goal `t1` produced. A tactic on its own line still acts on the first goal only. `case` is the robust choice. A dot takes the first goal, whatever it is. Suppose a lemma you call changes, and its goals come out in a different order, or an extra goal appears in front. A proof built from `·` bullets and `next` blocks takes goals by position, so each block can land on a goal it was not written for, and the first complaint can come several lines after the real cause, as in 04-06. A proof built from `case` blocks takes goals by name: it keeps working as long as the names exist, and when a name disappears, the `case` line itself is where the proof stops. Proofs that must survive library updates use `case` (chapter 42).

**For programmers.** An iff is like an `encode` and `decode` pair kept in one value: you call `codec.decode`, never `codec`. Unlike a codec, no round trip is promised.

**For mathematicians.** A paper iff proof is two proofs, (⇒) and (⇐); `↔` is that pair. `p ↔ q` and `p = q` are different statements in Lean. The axiom `propext` says equivalent propositions are equal; chapter 41 places it among Lean's axioms.

**Worked example** (`examples/EditPolicy.lean`, the edit policy): the policy's two rules make an iff, and the iff gives an owner edit access.

```lean
theorem edit_policy (owner editor canEdit : Prop) (grantRule : owner ∨ editor → canEdit)
    (needRule : canEdit → owner ∨ editor) : canEdit ↔ owner ∨ editor := by
  constructor -- @at s1 -- @safe
  case mp => exact needRule -- @at s2 -- @safe
  case mpr => exact grantRule -- @at s3 -- @safe
```

```lean
theorem edit_of_owner (owner editor canEdit : Prop) (hPolicy : canEdit ↔ owner ∨ editor)
    (hOwner : owner) : canEdit := by
  exact hPolicy.mpr (Or.inl hOwner) -- @at s4 -- @safe
```

**The real mistakes.**

- Handing over the whole iff where one arrow is wanted (`generated/out/05-connectives/demos/IffNotAnArrow.txt`):

```text
error: Type mismatch
  hPolicy
has type
  canEdit ↔ owner ∨ editor
but is expected to have type
  owner ∨ editor → canEdit
```

  The fix is `exact hPolicy.mpr`.
- Applying the iff as if it were a function, `hPolicy (Or.inl hOwner)`. Lean's message for `demos/IffApplied.lean` starts "Function expected at". Take the arrow out first.
- Taking the wrong arrow, `hPolicy.mp hRole` with `hRole : owner ∨ editor` (`demos/WrongDirection.lean`): Lean underlines `hRole`, because `hPolicy.mp` starts from `canEdit`.
- Expecting `intro` after `constructor` to act on both goals. It acts on `case mp` only (`demos/IffGoals.lean`, the theorem `first_goal_only`); `constructor <;> intro h` acts on both. And `constructor <;> exact needRule` fails on the `mpr` goal, because `<;>` runs the same step on both (`same_step_both` in the same file).
- `exact nomatch h` on an equation that still mentions an unknown value, `h : canPublish r = true` (`demos/NomatchUnknownRole.lean`). Lean reports "Missing cases:" followed by a lone `_`: `canPublish r` cannot compute while `r` is a variable, so Lean cannot see that the two sides differ. Split on `r` first, `cases r <;> exact nomatch h`; on `h : false = true` alone, `nomatch` works at once.

**Read more.** "Propositions and Proofs" (logical equivalence) and "Tactics" (`case`, `next`, `all_goals`, `<;>`) in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Tactics/); `Iff` in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Basic-Propositions/Logical-Connectives/).

## 05-05 · Vacuous truth

**The idea.** A proof of `p → q` is a function from proofs of `p` to proofs of `q`. `False` has no proofs, so a function out of `False` can never be called, and it may promise anything: `False.elim` turns `h : False` into a proof of any goal. Clashing hypotheses work the same way: from `hp : p` and `hnp : ¬p`, `hnp hp` is a proof of `False`. A theorem whose hypotheses can never all hold is **vacuous**: true, and about nothing, because no case meets its hypotheses. The truth table agrees: `p → q` is true in every row where `p` is false (figure I48). Each verdict of the chapter's truth tables is re-checked in Lean by `decide` on Booleans. Anything Lean proves from these connectives, with or without the classical axiom, is a tautology (soundness); without the axiom, the converse fails (`p ∨ ¬p`, 05-06). That convention is what lets "for every `n`, if `4 ∣ n` then `2 ∣ n`" be true, although most `n` fail the premise.

![Figure I48: the truth table of False → q beside a Lean proof of the same formula.](figures/I48-truth-table-beside-proof.svg)

Lean does not check that a theorem's hypotheses can hold together. It checks that the proof proves the statement as written. So the check is yours: a **witness**, one concrete case in which every hypothesis holds. If the hypotheses implied `False`, applying the theorem to the witness's values would prove `False` outright, which is impossible; so a witness shows the theorem is about something. In this chapter you write it as an application of the theorem itself: choose `True` or `False` for each atom (a letter that stands for a whole proposition) and a number for each numeric variable, apply the theorem to those values, and prove each hypothesis with `(by decide)`. Lean does the substitution. The witness's own statement is the theorem's conclusion with the same values put in: for `edit_of_role` at `canEdit := True` it is stated `: True`. In the Core exercises the `apply` line is supplied, so the witness is tied to the theorem, and you prove each hypothesis that remains; the gate's hidden witness proves the shared hypotheses of several laws at the values directly. Chapter 06 writes the same check with `∃`.

**For programmers.** A property test whose precondition rejects every generated input passes and checks nothing. The witness is the habit of asking for one input that reaches the assertion.

**For mathematicians.** "Every element of the empty set is purple", or "every natural number `n` with `n < 0` is prime", is true for the same reason. You already check that a definition's hypotheses are satisfiable; Lean will not do it for you, so you write the check down. A less visible example: a theorem about groups of order six in which every element other than the identity has order two is true and empty, because a finite group of that kind has order a power of two. A witness is a model of the hypotheses, and by soundness a theory with a model proves no contradiction.

**More from the lesson: why Lean cannot warn.** To warn about vacuous hypotheses, Lean would have to decide, for each theorem, whether `False` follows from them. That is itself a theorem-proving problem. For propositional atoms it is decidable, by a truth table with one row per assignment. Once hypotheses quantify over numbers or functions it is not: Church and Turing showed in 1936 that no algorithm decides which first-order statements are valid. So the course makes the check a habit with a cheap tool, a witness.

**Worked example** (`demos/Vacuous.lean`, the parity clash): "`n` is even" and "`n` is not even" prove `n = 7`.

```lean
theorem parity_clash (n : Nat) (hEven : 2 ∣ n) (hNotEven : ¬ 2 ∣ n) : n = 7 := by
  exact absurd hEven hNotEven
```

The file builds with no warning. Hunt for a witness: `n = 4` makes `hEven` true and `hNotEven` false; `n = 3` the opposite; every `n` fails one of the two. A failed hunt is the signal to prove `False` from the hypotheses, here `hNotEven hEven`. Compare `edit_of_role` from 05-02: `edit_of_role True False True (by decide) (by decide) (by decide)` proves its three hypotheses at `owner := True`, `editor := False`, `canEdit := True` (`examples/VacuousTruth.lean`).

**The real mistakes.**

- Trusting a green build. `demos/Vacuous.lean` holds three vacuous theorems and builds with no error and no warning (`generated/out/05-connectives/demos/Vacuous.txt`).
- Not reading the answer when a witness fails. `decide` evaluates the hypothesis after the substitution and reports that it is false (`generated/out/05-connectives/demos/WitnessFails.txt`):

```text
error: Tactic `decide` proved that the proposition
  True → ¬True
is false
```

  Change the values once or twice. If every choice fails, prove `False` from the hypotheses instead.
- Treating a witness as proof that the rules are right, or writing a witness as a separate closed statement: nothing then ties it to the theorem's hypotheses, and a wrong substitution still passes. It shows the hypotheses are consistent in one case, not that they are the rules anyone meant.

**Read more.** "Propositions and Proofs" (`False.elim`, ex falso) in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Propositions-and-Proofs/). Why no tool decides in general whether hypotheses are consistent: Alonzo Church, "A note on the Entscheidungsproblem", and Alan Turing, "On computable numbers, with an application to the Entscheidungsproblem", both published in 1936.

## 05-06 · Contradiction, contrapositive and classical reasoning

**The idea.** A **constructive** proof builds everything it claims from the pieces it was given, using excluded middle only for propositions a program can decide; a **classical** proof may use **excluded middle**, `p ∨ ¬p`, for every `p`. Lean's core rules are constructive; its library proves excluded middle as `Classical.em`, from the axiom `Classical.choice`, and `#print axioms` (or `./prove axioms`) lists that axiom for every theorem that depends on it. Four moves look alike, and Lean keeps them apart.

- **Cases on a proposition.** `by_cases hp : p` gives a case with `hp : p` (tagged `pos`) and one with `hp : ¬p` (tagged `neg`). It behaves like `rcases` on `p ∨ ¬p`. Lean builds it from a decision procedure for `p` when one exists, and otherwise from `Classical.propDecidable`, which rests on `Classical.choice`.
- **Proof by contradiction.** To prove `p`, assume `¬p` and reach `False`: `apply Classical.byContradiction`, then `intro`. That `apply` is SAFE: its new goal `¬p → False` is provable whenever `p` is (from `hp`: `intro hnp; exact hnp hp`). The move is classical.
- **Modus tollens.** From `a → b` and `¬b`, conclude `¬a`: `mt`. It proves a negation, so `intro` does the work, and it needs no axiom. It is the 05-03 proof of "a user who cannot edit is not an editor", with the names removed.
- **Proof by contraposition.** To prove `p → q`, prove `¬q → ¬p`. This direction is classical: without a classical step, `¬q → ¬p` and `p` give only `¬¬q`.

Proving `¬p` is not proof by contradiction: `¬p` is `p → False`, so assuming `p` is `intro` (figure I166). Proving `p` from `¬p → False` is different, because that hypothesis holds no proof of `p`; it needs excluded middle.

Whether a case split costs the classical axiom depends on the proposition, not the tactic. `3 ∣ n` has a decision procedure, so `by_cases` on it adds no classical axiom (`propext` may appear; it comes with the library's divisibility and is not classical). An arbitrary `p : Prop` has none, and `Classical.choice` appears. Of the four de Morgan laws, three need only the moves of 05-01 to 05-03 (`constructor`, `intro`, `obtain`, `rcases`, `Or.inl`/`Or.inr`); the fourth, `¬(p ∧ q) → ¬p ∨ ¬q`, needs a classical principle (excluded middle is enough; weak excluded middle, `¬p ∨ ¬¬p`, is exactly enough), because it must choose a side without knowing which of `p` and `q` fails (figure I51). A truth table calls all four tautologies, because it assumes every atom is true or false: it judges classically. Anything Lean proves from these connectives, with or without the classical axiom, is a tautology (soundness); without the axiom, the converse fails (`p ∨ ¬p`).

![Figure I51: the four de Morgan laws at the corners of a square; the fenced corner needs a classical principle.](figures/I51-de-morgan-square.svg)

From a rule `p → q` only the contrapositive `¬q → ¬p` follows; the converse `q → p` and the inverse `¬p → ¬q` can fail (figure I167). For the edit rule, the inverse fails for an owner who is not an editor.

**For programmers.** A proof may split on any proposition; a program may not. `if p then … else …` needs a decision procedure for `p` (`demos/NoDecisionForProp.lean` fails on an arbitrary `p` with "failed to synthesize").

**For mathematicians.** Classical mathematics takes excluded middle and double negation elimination for granted: a proof that establishes a statement by assuming its negation and reaching a contradiction uses them (a proof of a negation that way does not). Lean lets you use them, and reports them in the axiom list. Constructive mathematics, from Brouwer to Bishop, drops excluded middle and asks every existence proof to construct its object; in exchange, a proof that something exists carries a way to find it. Classical logic is complete for truth tables; constructive logic is not, as the classical corner shows. The library's proof of excluded middle is Diaconescu's: R. Diaconescu ("Axiom of choice and complementation", 1975) showed that a choice principle, with extensionality for propositions (`propext`) and for functions (proved from `Quot.sound`), proves excluded middle, which is why the three standard axioms appear together in every classical proof's axiom list.

**More from the lesson: why the classical corner has no constructive proof.** Over constructive logic, `¬(p ∧ q) → ¬p ∨ ¬q` is equivalent to **weak excluded middle**, `¬p ∨ ¬¬p` for every `p`: weaker than excluded middle, and still not constructive. That no constructive proof exists is a theorem about intuitionistic logic. The standard proof uses a Kripke model: worlds ordered by "later", where a fact once true stays true, and `¬A` holds at a world when `A` holds at no later world. Take a root world `w0` and two later worlds `w1`, `w2` that do not see each other; make `p` true at `w1` only and `q` true at `w2` only. At `w0`, `p ∧ q` holds at no later world, so `¬(p ∧ q)` holds; but `¬p` fails (`p` holds later, at `w1`) and `¬q` fails (at `w2`), so `¬p ∨ ¬q` fails. Intuitionistic logic is sound for these models, so the law has no constructive proof. Two worlds cannot refute it (in a chain, a later world holding `p` and one holding `q` coincide), but excluded middle already fails in two worlds `w0`, `w1`, with `p` true at `w1` only. Sources: D. van Dalen, *Logic and Structure*, chapter 5; A. S. Troelstra and D. van Dalen, *Constructivism in Mathematics*, volume 1, chapter 2.

**Worked example** (`examples/UndecidedSplit.lean`, the undecided split): the policy file says a user who is not signed in cannot edit; by contraposition, a user who can edit is signed in.

```lean
theorem signed_in_of_contrapositive (signedIn canEdit : Prop)
    (signInRule : ¬signedIn → ¬canEdit) : canEdit → signedIn := by
  intro hEdit -- @at s1 -- @safe
  by_cases hSigned : signedIn -- @at s2 -- @safe
  · exact hSigned -- @at s3 -- @safe
  · exact absurd hEdit (signInRule hSigned) -- @at s4 -- @safe
```

`examples/DecidedSplit.lean` proves the same shape about `3 ∣ n` and `6 ∣ n` with the same lines. Of `generated/out/05-connectives/examples/UndecidedSplit.txt` and `generated/out/05-connectives/examples/DecidedSplit.txt`, only the first lists `Classical.choice`.

**The real mistakes.**

- Choosing a side before splitting. `demos/ClassicalStuck.lean` starts the classical de Morgan law with `left` (`generated/out/05-connectives/demos/ClassicalStuck.txt`):

```text
error: unsolved goals
case right
p q : Prop
h : ¬(p ∧ q)
hp : p
⊢ q
```

  `case right` is the tag `constructor` put on the second half of `p ∧ q`, not the tactic `right`.
- Using proof by contradiction to prove a negation. It works, and adds `Classical.choice` for nothing (AI item 05-ai1). Gate 05 asks for the three constructive de Morgan laws, and the iff built from two of them, with no axiom at all, so there it fails.
- Calling modus tollens "the contrapositive" and concluding that contraposition is free. `mt` is constructive; proving `p → q` from `¬q → ¬p` is classical (`demos/ClassicalMovesAxioms.lean` locks in both axiom lists).
- Reading the inverse as the contrapositive. From `editor → canEdit` follows `¬canEdit → ¬editor`, not `¬editor → ¬canEdit` (`demos/InverseError.lean`).

**Read more.** "Axioms and Computation" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Axioms-and-Computation/) and "Axioms" in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Axioms/). Radu Diaconescu, "Axiom of choice and complementation", Proceedings of the American Mathematical Society, 1975. Dirk van Dalen, *Logic and Structure*, chapter 5 (intuitionistic logic and Kripke semantics). Errett Bishop, *Foundations of Constructive Analysis*, 1967, chapter 1.
