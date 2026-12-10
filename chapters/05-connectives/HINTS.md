<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 05 · Connectives: state, prove, use

Four hints for every exercise, the review, both AI items and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the goal's main connective, or the hypothesis you must use, and the move that proves or uses it. The moves are the rows of the state/prove/use grid: figure I168 in 05-01, completed in figure I10 in 05-06 and in the table at the top of `CONCEPTS.md`.
- **Hint 3** gives the first line or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. Each gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 05-01 · Implication and conjunction

### 05-01-ex1 hint 1
After the two supplied lines you hold a proof of `p` (named `hp`) and a proof of `r` (named `hr`). The goal asks for a proof of `r ∧ p`: both of them, held together, with `r` first.

### 05-01-ex1 hint 2
The goal's main connective is `∧`. On the "prove" side of the grid (figure I168 in 05-01), a conjunction is proved by giving both halves: `constructor` and then one line per goal, or the angle brackets in one step.

### 05-01-ex1 hint 3
The answer is one line that starts `exact ⟨`. The order inside the brackets follows the order in the goal. (`trivial` is turned off for this item, so the line is yours to write.)

### 05-01-ex1 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/01-ex1-take-a-conjunction-apart/AndPick.lean`. Compare its last line with the last line of the worked `and_swap` above it.

### 05-01-ex2 hint 1
`uncurry_rule`: you hold a proof `h` that the user is signed in and is an editor, and a rule that takes those two facts one at a time. You must produce `canEdit`. `signed_in_of_edit`: you know the user may edit, and a rule says such a user is a signed-in editor. You must produce only the "signed in" part.

### 05-01-ex2 hint 2
Both GAPs use hypotheses rather than build something new. In `uncurry_rule` the hypothesis `h` is a conjunction: take it apart with `obtain`, then use the arrow `rule` by calling it on both halves. In `signed_in_of_edit` you use the arrow `rule` by calling it on `hEdit`, and the result is a conjunction, which you use with `.1`. Both moves are in the "use" column of the grid (figure I168 in 05-01).

### 05-01-ex2 hint 3
`uncurry_rule` starts `obtain ⟨hSigned, hEditor⟩ := h`. `signed_in_of_edit` is one line that starts `exact (rule hEdit)`.

### 05-01-ex2 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/01-ex2-uncurry-the-edit-rule/EditRuleShapes.lean`.

### 05-01-ex2m hint 1
`sum_paired`: you hold the sum rule as two arrows, and `h`, which packs `a ∣ b` and `a ∣ c` into one pair; you must show `a ∣ b + c`. `bound_of_triple`: you know `d ∣ a`, `d ∣ b` and `0 < a + b`, all packed into one hypothesis `h`, and must show `d ≤ a + b`.

### 05-01-ex2m hint 2
In the first GAP, `h` is a conjunction: take it apart with `obtain`, then call the arrow `add` on both halves, as in the code variant. In the second, `h` is a conjunction of three facts. Take it apart with `obtain` first (the "use" column of the grid, figure I168 in 05-01), then build `d ∣ a + b` and bound it.

### 05-01-ex2m hint 3
The first GAP starts `obtain ⟨hab, hac⟩ := h` and ends `exact add hab hac`. The second starts `obtain ⟨hda, hdb, hpos⟩ := h`; its last line is `Nat.le_of_dvd` applied to `hpos` and to `Nat.dvd_add` of the two divisibility facts.

### 05-01-ex2m hint 4
The full solution is `solutions/chapters/05-connectives/exercises/01-ex2m-paired-divisor-facts/PairedDivisorCore.lean`.

### 05-01-st hint 1
The goal is `canEdit`. Two rules end in `canEdit`, so either could be the last step of a proof. Only one of them has a condition that the context can prove.

### 05-01-st hint 2
`apply` with a rule replaces the goal by the rule's condition, so it is a CHOICE. In the demo, look at the goal right after the line `apply ownerRule` and ask whether any hypothesis proves it. For your proof, use the rule whose condition is a conjunction you can build from `hSigned` and `hEditor`.

### 05-01-st hint 3
The goal became unprovable at `apply ownerRule`: the new goal `owner` is proved by nothing in the context, and nothing says this user owns the document. Your proof is one line that starts `exact editorRule ⟨`. It leaves `ownerRule` unused, and the editor's unused-variable warning on it is expected.

### 05-01-st hint 4
The full solution is `solutions/chapters/05-connectives/exercises/01-st-apply-the-wrong-rule/EditorCanEdit.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 05-01 check your explanation
**A good answer, for 05-01-ex2 (the edit rule):**

- *What I proved, and why the statement says what I meant:* "If signing in and being an editor, given one at a time, let a user edit, then being a signed-in editor lets them edit. And if editing requires being a signed-in editor, then a user who may edit is signed in. The statements say what I meant because `∧` holds both conditions together, and `→` promises its result only once its condition is supplied."
- *Which hypothesis or definition, if changed, breaks it:* "If `rule` in `uncurry_rule` needed a third condition, the pair would supply only two, and the proof would break. If the rule in `signed_in_of_edit` concluded only `editor`, nothing would give `signedIn`."
- *What this proof does not establish:* "That any user is signed in or may edit, or anything about the code of a real access check: the atoms are bare propositions."

**A good answer, for 05-01-ex2m (paired divisor facts):**

- *What I proved:* "The sum rule for divisors given as two arrows gives the same rule with one paired condition; and a common divisor of two numbers is at most their sum when the sum is positive."
- *What breaks it:* "If `h` lost `0 < a + b`, the bound would be false: 5 divides 0 and 0, and 5 is not at most 0 + 0."
- *What it does not establish:* "Anything about `Int`, or which numbers divide which. It rests on the library lemmas `Nat.dvd_add` and `Nat.le_of_dvd`."

**A weak answer:** "I took the pair apart and used the rule, and Lean accepted it."

**Why it is weak:** it describes the tactics instead of the statement, names no hypothesis whose change would break the proof, and says nothing about what the theorem leaves out.

## 05-02 · Disjunction is an inductive with two constructors

### 05-02-ex1 hint 1
`or_of_right`: you hold a proof of `q` and must prove "`p` or `q`". `of_or_self`: in the second case you hold a proof of `p` and must prove `p`.

### 05-02-ex1 hint 2
The goal of `or_of_right` is an "or", so you prove it by choosing a side (the `∨` row of the grid in `CONCEPTS.md`, which completes figure I168 of 05-01). Pick the side you have a proof for. The second case of `of_or_self` has nothing left to choose: the hypothesis `hp` is the goal.

### 05-02-ex1 hint 3
`or_of_right` starts with `right`. The second case of `of_or_self` is one line, the same line as the first case.

### 05-02-ex1 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/02-ex1-pick-a-side/OrBasics.lean`.

### 05-02-ex2 hint 1
In the owner case you know the user is an owner and must show they can view. In the editor case you know they are an editor and must show the same.

### 05-02-ex2 hint 2
The goal `canView` has no "or" in it, so nothing needs choosing; each case is closed by using rules, and an arrow is used by calling it on a proof (the "use" column of figure I168 in 05-01). In the owner case no rule goes straight from `owner` to `canView`: chain two rules.

### 05-02-ex2 hint 3
`ownerRule hOwner` is a proof of `canEdit`. The editor case needs `editorRule` only.

### 05-02-ex2 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/02-ex2-who-can-view/ViewRule.lean`.

### 05-02-ex2m hint 1
In the first case `a` divides `b`; in the second, `b` divides `a`. In both you must show that `a ≤ b` or `b ≤ a`.

### 05-02-ex2m hint 2
The goal is an "or", so each case starts with a choice: `left` or `right` (the `∨` row of the grid in `CONCEPTS.md`). In the first case, `a ∣ b` and `0 < b` bound `a` by `b`, not the other way. Then close the side you chose with the library fact that ends in `≤`.

### 05-02-ex2m hint 3
The first case starts with `left`, then uses `Nat.le_of_dvd hb hab`. The second case is the mirror image.

### 05-02-ex2m hint 4
The full solution is `solutions/chapters/05-connectives/exercises/02-ex2m-which-way-it-divides/DivisorOrderCore.lean`.

### 05-02-st hint 1
Whichever of the three sign facts holds for `x`, show the matching fact in the goal, whose three sides come in the opposite order. `x < 0` matches the side at the far right of the goal, `x = 0` the middle one, and `0 < x` the left one.

### 05-02-st hint 2
Split the hypothesis with one `rcases` and a pattern with two bars, one name per case. Each case then needs choices. `0 < x ∨ x = 0 ∨ x < 0` is `0 < x ∨ (x = 0 ∨ x < 0)`, so the middle side is `right` then `left`, and the last side is `right` then `right`. In the demo, the dead end comes from one wrong choice among these.

### 05-02-st hint 3
For `NOTES.md`: in `demos/NestedDeadEnd.lean`, look at the state after the second choice in the case that ends in `sorry`, and ask which hypothesis could prove that goal. For the proof, the first line is `rcases h with hneg | hzero | hpos`.

### 05-02-st hint 4
The full solution is `solutions/chapters/05-connectives/exercises/02-st-two-choices-deep/SignReverse.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 05-02 check your explanation
**A good answer, for 05-02-ex2 (who can view):**

- *What I proved, and why the statement says what I meant:* "Under the three rules, any user who is an owner or an editor can view. The statement takes the rules and the role fact as hypotheses, so it says what the policy text says, and the `∨` in `h` means the proof had to work for an owner and for an editor."
- *Which hypothesis or definition, if changed, breaks it:* "Without `editRule` the owner case breaks: being able to edit would no longer give viewing. Without `editorRule` the editor case breaks."
- *What this proof does not establish:* "That the rules are the right policy, that a service enforces them, or anything about a real user: the atoms are bare propositions."

**A good answer, for 05-02-ex2m (which way it divides):**

- *What I proved:* "If one of two positive numbers divides the other, then one is at most the other, in the same direction. Each case reaches a different side of the goal."
- *What breaks it:* "Dropping `hb` breaks the first case: 2 divides 0, and 2 is not at most 0. Dropping `ha` breaks the second."
- *What it does not establish:* "Anything about two numbers neither of which divides the other, such as 2 and 3. It rests on `Nat.le_of_dvd`."

**A weak answer:** "It proves view_rule by cases."

**Why it is weak:** it names the tactic, not the claim; it does not say which hypothesis each case needs, and it says nothing about what the proof leaves out.

## 05-03 · False has no constructors; ¬P is P → False

### 05-03-ex1 hint 1
`not_of_to_false`: after the supplied `intro hp` you hold a proof of `p` and `h`, which turns a proof of `p` into a proof of `False`, and the goal is `False`. `anything_of_clash`: you hold a proof of `p` and a proof of "not `p`", and you must prove `q`, a proposition nothing else mentions.

### 05-03-ex1 hint 2
`¬p` is defined as `p → False` (`#print Not` in 05-03), so `h` and `hnp` are both functions into `False`. Both GAPs end the way the worked `not_not_intro` ends: apply the function to the proof it needs (figure I49 in 05-03). In `anything_of_clash`, `exfalso` has already turned the goal `q` into `False`.

### 05-03-ex1 hint 3
`not_of_to_false` is one line that starts `exact h`; the argument is the proof of `p`. In `anything_of_clash` the line feeds `hp` to `hnp`.

### 05-03-ex1 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/03-ex1-negation-is-an-arrow/NotBasics.lean`. Compare `anything_of_clash` with `clash_closes` in `examples/NotEditor.lean`: the same goal, closed by a different tactic.

### 05-03-ex2 hint 1
`cannot_edit_of_suspended`: the user is suspended, and the rule says suspended users cannot edit; show that this user cannot edit. `not_editor_of_suspended`: after the supplied `intro hEditor` you are assuming the user is an editor, and you must reach `False`.

### 05-03-ex2 hint 2
The first goal is the conclusion of `suspendRule`, so use the rule: an arrow is used by applying it to a proof of its condition. In the second, `False` comes from a negation applied to a proof (the "using ¬P" half of figure I49 in 05-03). `suspendRule` gives you the negation `¬canEdit`, and `editRule` gives you the proof of `canEdit` that it needs.

### 05-03-ex2 hint 3
`cannot_edit_of_suspended` is `exact suspendRule hSuspended`. In `not_editor_of_suspended`, start with `have hNoEdit : ¬canEdit := suspendRule hSuspended`.

### 05-03-ex2 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/03-ex2-suspension-rules/SuspensionRules.lean`.

### 05-03-ex2m hint 1
`pos_of_nonzero_case`: in the first case `x` is zero, yet you also know `x` is not zero; in the second case you know `0 < x`, which is the goal. `not_dvd_of_dvd_of_not_dvd`: show that `b` does not divide `c`, knowing that `a` divides `b` and does not divide `c`.

### 05-03-ex2m hint 2
`x ≠ 0` unfolds to `x = 0 → False`, so `hzero` and `hne` clash, and a clash proves any goal (`absurd`, or `exfalso` and then the negation applied to the proof). The goal `¬ b ∣ c` is `b ∣ c → False`: prove it with `intro`, then chain with transitivity of divisibility until `hac` has something to refute.

### 05-03-ex2m hint 3
The zero case is `exact absurd hzero hne`; the positive case is `exact hpos`. In the last theorem `intro hbc` is supplied, and `Nat.dvd_trans hab hbc` (lesson 04-04) is a proof of `a ∣ c`.

### 05-03-ex2m hint 4
The full solution is `solutions/chapters/05-connectives/exercises/03-ex2m-sign-and-divisors/SignAndDivisors.lean`.

### 05-03-st hint 1
In the demo, follow the goal step by step: it starts as `editor`, and something replaces it before `h` is split. For your proof: whichever of `owner` and `editor` holds, show `editor`.

### 05-03-st hint 2
`exfalso` is a CHOICE: after it, the goal `False` is provable only in a case whose hypotheses clash. In the demo, compare the two cases after the `rcases` line: which one holds both a proof and its negation? In your proof, split `h` first, and use the clash only in the case that has one.

### 05-03-st hint 3
The goal became unprovable at the first line, `exfalso`. In the editor case the context holds `hEditor : editor` and `hRevoked : ¬owner`, which do not clash, so `False` cannot be proved there, although `editor` could have been. Your proof starts `rcases h with hOwner | hEditor`.

### 05-03-st hint 4
The full solution is `solutions/chapters/05-connectives/exercises/03-st-exfalso-too-early/EditorOfRevoked.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 05-03 check your explanation
**A good answer, for 05-03-ex2 (the suspension rules):**

- *What I proved, and why the statement says what I meant:* "Under the share policy, a suspended user cannot edit and is not an editor. `¬editor` is `editor → False`, so the second theorem says: assuming the user is an editor leads to a clash. The clash is between `editRule` and `suspendRule`."
- *Which hypothesis or definition, if changed, breaks it:* "If `editRule` went the other way (`canEdit → editor`), no proof of `canEdit` would appear and there would be no clash. If `suspendRule` concluded something weaker than `¬canEdit`, the same."
- *What this proof does not establish:* "That any user is suspended, that the two rules are the right policy, or that a service enforces them: the atoms are bare propositions."

**A good answer, for 05-03-ex2m (sign and divisors):**

- *What I proved:* "A nonzero integer that is zero or positive is positive; and if `a ∣ b` and `¬ a ∣ c`, then `¬ b ∣ c`."
- *What breaks it:* "Without `hne` the first theorem is false at `x = 0`. In the second, the proof assumes `b ∣ c` and chains it with `hab` into `a ∣ c`, which `hac` refutes; without `hab` there is no chain."
- *What it does not establish:* "The first takes the zero-or-positive split as a hypothesis instead of proving it from `Int.lt_trichotomy`, as the lesson's sign split does. Both cover only `Int` and `Nat`, and the second rests on `Nat.dvd_trans`."

**A weak answer:** "I used intro and then applied the rules, and there was a contradiction."

**Why it is weak:** it names moves, not the claim; it does not say which hypotheses produce the clash, and it says nothing about what the theorem leaves out.

## 05-04 · If and only if

### 05-04-ex1 hint 1
`iff_of_both`: inside `case mp` the goal is one direction of the iff, "if `p` then `q`", and you already hold a proof of exactly that. `of_iff_right`: you know `p` and `q` imply each other, and you know `q`. You must produce `p`: the worked `of_iff_left` does the same in the other direction.

### 05-04-ex1 hint 2
The first GAP proves an implication, and a hypothesis has the same type as the goal: hand it over whole. The second GAP uses an iff, so take one arrow out of it (figure I50 in 05-04): `h.mp` goes from `p` to `q`, and `h.mpr` from `q` to `p`. Pick the one whose conclusion is the goal.

### 05-04-ex1 hint 3
The first GAP is `exact hpq`. The second is one line that starts `exact h.mpr`.

### 05-04-ex1 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/04-ex1-two-directions/IffBasics.lean`.

### 05-04-ex2 hint 1
`suspended_cannot_edit` asks about every role at once, and `canEdit r Status.suspended` does not compute while `r` is unknown. In `can_edit_iff`, `case mp` knows the user can edit and must show the account is active and the role may edit while active; `case mpr` knows that and must show the user can edit.

### 05-04-ex2 hint 2
Split on what is unknown with `cases` (05-02): the role in the first theorem, the status in each GAP of the second. After a split every goal is about known constructors, so `canEdit` computes. When the same move fits every goal a split made, `<;>` runs it on all of them. A suspended case has an impossible hypothesis: an equation between two different constructors, which `nomatch` closes like a proof of `False`. In `case mp` the hypothesis is `h : canEdit r Status.suspended = true`, and `r` is still unknown; "Missing cases" with a lone `_` means `nomatch` cannot see the clash until you split on `r` too (05-04, "An impossible equation").

### 05-04-ex2 hint 3
The first GAP is one line that starts `cases r <;>`. In `case mp` the active case is `exact ⟨rfl, h⟩`, and the suspended case first splits on `r`. In `case mpr` the active case is `exact h.2`, and the suspended case is one line that starts `exact nomatch`.

### 05-04-ex2 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/04-ex2-the-edit-policy/EditPolicyCore.lean`.

### 05-04-ex2m hint 1
In the first bullet you know that `d` divides `a` and `b`, and you must show that it divides `a` and `a + b`. In the second you know that it divides `a` and `a + b`, and you must show that it divides `a` and `b`.

### 05-04-ex2m hint 2
The supplied `constructor <;> intro h` has already split the iff into its two arrows and introduced the condition of each, so each bullet builds a pair from `h.1` and `h.2`. The first half of each pair is `h.1`. Left to right, the second half is a divisor of a sum. Right to left, `Nat.dvd_add_right h.1` is an iff between `d ∣ a + b` and `d ∣ b`; take the arrow you need out of it.

### 05-04-ex2m hint 3
The first bullet is `exact ⟨h.1, Nat.dvd_add h.1 h.2⟩`. The second starts `exact ⟨h.1, (Nat.dvd_add_right h.1).mp`.

### 05-04-ex2m hint 4
The full solution is `solutions/chapters/05-connectives/exercises/04-ex2m-common-divisors-of-a-sum/CommonDivisorsShiftCore.lean`.

### 05-04-ex3 hint 1
Left to right: you know `p`, and you know `q` or `r`; you must show "`p` and `q`" or "`p` and `r`". Right to left: you know one of those two pairs, and you must show `p` together with `q` or `r`. In share-policy words: a signed-in owner or editor is a signed-in owner or a signed-in editor, and back.

### 05-04-ex3 hint 2
The skeleton has already split the iff and taken each hypothesis apart, so every GAP builds. An `∨` is built by picking a side (`Or.inl`, `Or.inr`), an `∧` with angle brackets. Picking a side is the only CHOICE, and the case you are in tells you which side.

### 05-04-ex3 hint 3
The first GAP is one line that starts `exact Or.inl ⟨`. The third GAP is one line that starts `exact ⟨hp, Or.inl`. The other two are their mirror images.

### 05-04-ex3 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/04-ex3-distribute-and-over-or/AndOrDistrib.lean`. Its `EXPLAIN.md` has the share-policy reading.

### 05-04-st hint 1
The demo wants `canEdit` for an owner. It builds `hRole : owner ∨ editor` correctly, then takes a direction out of `hPolicy` and gives it `hRole`. Lean refuses that last line.

### 05-04-st hint 2
Read the error. The squiggle is under the argument, `hRole`. "has type" is what the argument is; "is expected to have type" is what the function wanted as its input. Which input does `hPolicy.mp` want? Read `canEdit ↔ owner ∨ editor` from left to right, and look at figure I50 in 05-04.

### 05-04-st hint 3
`hPolicy.mp` goes from `canEdit` to `owner ∨ editor`: the wrong way. The direction that ends in `canEdit` is `hPolicy.mpr`. Your proof is one line that starts `exact hPolicy.mpr`.

### 05-04-st hint 4
The full solution is `solutions/chapters/05-connectives/exercises/04-st-the-wrong-direction/EditOfOwner.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 05-04 check your explanation
**A good answer, for 05-04-ex2 (the edit policy, as code):**

- *What I proved, and why the statement says what I meant:* "Two facts about the function `canEdit`, for every role and status: a suspended account cannot edit, whatever the role; and `canEdit r s = true` exactly when the account is active and the role may edit while active. The `↔` gives both directions: whoever can edit has an active account, and for an active account the answer depends on the role alone."
- *Which hypothesis or definition, if changed, breaks it:* "There are no hypotheses; the definition is what the proofs rest on. Changing the row `Role.owner, Status.suspended` to `true` breaks both theorems."
- *What this proof does not establish:* "That a deployed service calls `canEdit` before every edit, or that roles and statuses are stored correctly. It is about the function, not about the system around it."

**A good answer, for 05-04-ex2m (the common divisors of a sum):**

- *What I proved:* "`d` divides `a` and `b` exactly when it divides `a` and `a + b`: the two pairs have the same common divisors, which is the step Euclid's algorithm repeats."
- *What breaks it:* "Dropping `d ∣ a` from both sides breaks the converse: 2 divides 1 + 1, and 2 does not divide 1."
- *What it does not establish:* "Anything about `Int`, or how to compute a greatest common divisor. It rests on `Nat.dvd_add` and `Nat.dvd_add_right`; `./prove axioms` shows what they bring in."

**A weak answer:** "I used constructor and then proved both cases, and Lean accepted it."

**Why it is weak:** it describes tactics instead of the statement, names no hypothesis whose change would break the proof, and says nothing about what the theorem leaves out.

## 05-05 · Vacuous truth

### 05-05-ex1 hint 1
`from_clash`: you have a proof that `p` holds and a proof that it does not. After the supplied `exfalso`, the goal is `False`. `from_false_pair`: `h` holds two things, a proof of `p` and a proof of `False`, and the goal is any proposition `q`.

### 05-05-ex1 hint 2
Read `¬p` as `p → False` (05-03): `hnp` is a function that turns a proof of `p` into a proof of `False`, and you use it by calling it on one. In `from_false_pair` the hypothesis is a conjunction: take a half out with `obtain` or `.2` (the "use" column of figure I168 in 05-01), then use the proof of `False` the way the worked `false_implies` does.

### 05-05-ex1 hint 3
`from_clash` needs one line that starts `exact hnp`. `from_false_pair` can start `obtain ⟨_, hFalse⟩ := h`, and end with the worked theorem's last line, with `hFalse` in place of `h`.

### 05-05-ex1 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/05-ex1-proofs-from-nothing/FromNothing.lean`.

### 05-05-ex2 hint 1
`lock_rules_clash`: four facts about one account, and the goal is `False`. Two of the facts, each passed through its rule, say opposite things about whether the user is signed in. `locked_not_owner_witness`: the supplied `apply` line puts the values into `locked_not_owner`, and each GAP below it is one hypothesis at those values.

### 05-05-ex2 hint 2
`lockRule` has type `locked → ¬signedIn`, and `¬signedIn` is `signedIn → False`. So `lockRule` takes two arguments, a proof of `locked` and a proof of `signedIn`, and returns `False`. You have the first; the second comes from `ownerRule`. For the witness, put the cursor in each GAP: the goal is one hypothesis of `locked_not_owner` with the values put in, a closed statement such as `True → ¬False`. The tactic that evaluates such a statement is `decide` (lesson 01-05).

### 05-05-ex2 hint 3
`lock_rules_clash` is one line that starts `exact lockRule hLocked`; the argument still missing is a proof of `signedIn`. Each witness GAP is one line, `decide`.

### 05-05-ex2 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/05-ex2-catch-the-clash/PolicyClash.lean`.

### 05-05-ex2m hint 1
`dvd_three_clash`: two facts about a number `n`, and the goal is `False`. They combine into a fact about 2 and 3, and that fact is false. `divisor_le_witness`: the supplied `apply` line puts `n := 4` and `m := 12` into `divisor_le`, and each GAP below it is one hypothesis at those values.

### 05-05-ex2m hint 2
Divisibility chains: from `2 ∣ n` and `n ∣ 3` you get `2 ∣ 3`, by `Nat.dvd_trans` (lesson 03-04). `decide` proves `¬ 2 ∣ 3`, a closed statement about numerals, and `absurd` turns the pair into any goal (05-03). For the witness, put the cursor in each GAP: the goal is a closed statement about numerals, such as `4 ∣ 12`, and `decide` evaluates it.

### 05-05-ex2m hint 3
`dvd_three_clash` is one line that starts `exact absurd (Nat.dvd_trans h2 hn)`. Each witness GAP is one line, `decide`.

### 05-05-ex2m hint 4
The full solution is `solutions/chapters/05-connectives/exercises/05-ex2m-a-hidden-divisor-clash/DivisorClash.lean`.

### 05-05-st hint 1
Before `exfalso` runs (the first line of the proof in `demos/HiddenClash.lean`), the goal is `canDelete`, and no hypothesis mentions deletion. The question is not how to reach deletion; it is whether the four facts can hold at all. In your starter the goal is `False`.

### 05-05-st hint 2
Two rules end in a statement about `canEdit`: `activeRule` gives `canEdit` and `suspendRule` gives `¬canEdit`. Each needs one fact from the context. A proof of `¬canEdit` is a function from proofs of `canEdit` to proofs of `False` (05-03). For `NOTES.md`: `exfalso` is a CHOICE, and it is harmless exactly when `False` is provable from the context. In `demos/EarlyExfalso.lean` it was not, in the editor case; here it is.

### 05-05-st hint 3
The proof is one line that starts `exact suspendRule hSuspended`. For `NOTES.md`: the clashing facts are `hSigned` and `hSuspended`, through `activeRule` and `suspendRule`.

### 05-05-st hint 4
The full solution is `solutions/chapters/05-connectives/exercises/05-st-the-hidden-clash/SuspendedUserClash.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 05-05 check your explanation
**A good answer, for 05-05-ex2 (catch the clash):**

- *What I proved, and why the statement says what I meant:* "The teammate's four facts about a locked account give `False`: owners are signed in, locked accounts are not, and this user is an owner of a locked account. The conclusion `False` states exactly that the facts cannot all hold, so every theorem built on them was vacuous."
- *Which hypothesis or definition, if changed, breaks it:* "Removing any one fact, `hOwner` for example, breaks the clash proof, because then the remaining facts can hold together."
- *What this proof does not establish:* "Which fact is wrong, or what the policy should be. The witness applies the corrected theorem to one account (not an owner, not signed in, locked) and shows its facts can hold there; it says nothing about whether they are the rules anyone meant."

**A good answer, for 05-05-ex2m (the hidden divisor clash):**

- *What I proved:* "No even natural number divides 3: chaining `2 ∣ n` and `n ∣ 3` gives `2 ∣ 3`, which `decide` shows is false."
- *What breaks it:* "The 3. If the multiple is not pinned at 3, the chain gives `2 ∣ m`, which is true for many `m`, and the clash proof breaks. The corrected theorem drops the parity demand and keeps what every divisor of a positive `m` satisfies, `n ≤ m`; its witness applies it at `n := 4`, `m := 12`."
- *What it does not establish:* "Which corrected statement is the useful one. The witness checks one pair of values; it shows the corrected hypotheses are consistent, nothing more."

**A weak answer:** "Lean accepted it, so the policy is consistent now."

**Why it is weak:** it confuses the two theorems. The clash proof shows the original facts are inconsistent; only the witness says anything about the corrected facts, and only for one case. It also names no fact whose removal breaks the proof.

## 05-06 · Contradiction, contrapositive and classical reasoning

### 05-06-ex1 hint 1
`cases_on_p` and `not_not_elim` are done; read them. `cases_on_q`: in the case where `q` fails, you must produce `r`. `of_contrapositive`: you assumed `¬q` (by contradiction) and must reach `False`, knowing `p` and that `¬q` gives `¬p`.

### 05-06-ex1 hint 2
Each GAP is the last line of a proof whose worked twin sits above it. In `cases_on_q`, the case hypothesis `hq : ¬q` is exactly what `hnqr` needs. In `of_contrapositive`, `h hnq` is a proof of `¬p`, which is `p → False` (05-03): use it by giving it a proof of `p`.

### 05-06-ex1 hint 3
The first GAP is `exact hnqr hq`. The second is one line that starts `exact h hnq`.

### 05-06-ex1 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/06-ex1-three-classical-moves/ClassicalBasics.lean`.

### 05-06-ex2 hint 1
`or_of_rule`: every editor can edit; show that the user is not an editor, or can edit. The split on whether the user is an editor is done; in each case, say which half of the "or" holds. `rule_of_or`: you know the user is not an editor or can edit; show that an editor can edit.

### 05-06-ex2 hint 2
In `or_of_rule` the goal in each case is an "or", so you choose a side with `left` or `right` (05-02), then prove it. In `rule_of_or` the goal is an implication, so it starts with `intro` (05-01). Then the hypothesis `h` is an "or", so you split it with `rcases`, one goal per side. One of the two cases clashes with what you introduced (05-03).

### 05-06-ex2 hint 3
In `or_of_rule`, the editor case starts with `right`, and the other case with `left`. In `rule_of_or`, `intro hEditor` and the split are supplied; the first case closes with `absurd`, and the second with the case hypothesis.

### 05-06-ex2 hint 4
The full solution is `solutions/chapters/05-connectives/exercises/06-ex2-rules-as-alternatives/RuleAsOr.lean`.

### 05-06-ex2m hint 1
`dvd_or_not_dvd`: `a` divides `b`, or it does not. The split is done; in each case, `h` says which. `not_dvd_of_not_both`: `a` does not divide both `b` and `c`, and it does divide `b`; show that it does not divide `c`.

### 05-06-ex2m hint 2
In `dvd_or_not_dvd` each case is an "or" whose side is already in `h`: choose it with `left` or `right`. In `not_dvd_of_not_both` the goal `¬ a ∣ c` is `a ∣ c → False`, and the supplied `intro hac` has turned it into `False`; build the pair that `h` refutes with `⟨…, …⟩` (05-01). Do not split on `a ∣ c` with `Classical.em`: this item allows no classical axiom, and the proof needs no split.

### 05-06-ex2m hint 3
In the first case of `dvd_or_not_dvd`, `left`, then `exact h`. The `not_dvd_of_not_both` GAP is one line that starts `exact h ⟨`.

### 05-06-ex2m hint 4
The full solution is `solutions/chapters/05-connectives/exercises/06-ex2m-deciding-divisibility/DecidedDivisibility.lean`.

### 05-06-st hint 1
After the line `intro hEdit` in `demos/InverseError.lean` the goal is `False`, with the edit rule, "not an editor" and "can edit" in the context. The question is not which tactic comes next; it is whether those three facts can all hold at once.

### 05-06-st hint 2
Try a concrete case: a user who is an owner but not an editor. Then `editor` is false and `canEdit` is true. Check each hypothesis: is `editor → canEdit` true when `editor` is false (05-05)? If every hypothesis holds and the goal `False` does not, no step can finish the proof, and the fault is in the statement. `inverse_counterexample` records that case with `False` and `True`, and closed formulas like it are what `decide` evaluates. `not_editor_of_not_edit` is the contrapositive, the shape of `mt`.

### 05-06-st hint 3
`inverse_counterexample` is one line: `decide`. `not_editor_of_not_edit` is one line that starts `exact mt editRule`. For `NOTES.md`: the goal was never provable, not even before the first step, so no single step is to blame. The statement is the inverse of the rule, and the case `editor := False`, `canEdit := True` makes it false. The last part of `inverse_counterexample`, `¬¬True`, says that `¬canEdit` fails there.

### 05-06-st hint 4
The full solution is `solutions/chapters/05-connectives/exercises/06-st-the-inverse-error/NotEditorOfNotEdit.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 05-06 check your explanation
**A good answer, for 05-06-ex2 (rules as alternatives):**

- *What I proved, and why the statement says what I meant:* "The edit rule `editor → canEdit` and the statement 'not an editor, or can edit' imply each other. Both are about the same two atoms, with nothing else assumed, so the theorems compare two ways of writing one rule."
- *Which hypothesis or definition, if changed, breaks it:* "If the rule were reversed (`canEdit → editor`), `or_of_rule` would break: in the case where the user is an editor, nothing gives `canEdit`."
- *What this proof does not establish:* "How a service decides who is an editor. And `or_of_rule` costs `Classical.choice`, because it splits on `editor`, a proposition with no decision procedure; `rule_of_or` needs no such split, and `./prove axioms` shows the difference."

**A good answer, for 05-06-ex2m (deciding divisibility):**

- *What I proved:* "For all natural numbers `a` and `b`, `a` divides `b` or it does not; and if `a` does not divide both `b` and `c` but divides `b`, it does not divide `c`."
- *What breaks it:* "Without `hab` the second theorem is false: take `a = 2`, `b = 3`, `c = 4`."
- *What it does not establish:* "Anything about relations other than `∣` on `Nat`. Neither proof uses `Classical.choice`: the split in the first is on a proposition that can be decided, which is why the item allows no classical axiom and still passes."

**A weak answer:** "I used `by_cases`, so it is classical, and Lean accepted it, so the rule is correct."

**Why it is weak:** it confuses the tactic with its cost (a split on `a ∣ b` is not classical); "the rule is correct" is not what was proved, since the theorems relate two forms of a rule, whatever the rule says; and it names no hypothesis whose change breaks the proof and nothing the proof leaves out.

## Review, AI items and gate

### 05-review hint 1
The theorem says that a suspended user may not delete a document. The teammate's proof assumes a deletion (`hDelete`) and tries to reach `False` with the suspension rule. Lean does not accept it: the report shows a goal that is still open after the last line. Read that goal before you change anything.

### 05-review hint 2
`¬canEdit` means `canEdit → False` (lesson 05-03), so `suspendRule` is a rule with two conditions, `suspended` and `canEdit`, and the conclusion `False`. `apply` with such a rule on the goal `False` leaves one new goal for each condition (counting goals, lesson 04-02). Put the cursor at the end of the line `apply suspendRule` and count the goals in the Infoview.

### 05-review hint 3
The goal left open is `canEdit`. The deletion you assumed gives it: `deleteRule hDelete` is a proof of `canEdit`. After `apply suspendRule`, write one bullet per goal.

### 05-review hint 4
The fixed proof is `solutions/chapters/05-connectives/review/NoDeleteWhenSuspended.lean`, and a model review comment is `solutions/chapters/05-connectives/review/REVIEW-ANSWER.md`. Write your own comment before you open the second one.

### 05-ai1 hint 1
The assistant says the proof is done. Your job is to decide whether that is true, and to collect evidence a reviewer would accept: does the file pass, is the theorem the one you asked for, and what does the proof depend on?

### 05-ai1 hint 2
The starter line and "elaborated: no errors" say the assistant's proof builds. Run `./prove axioms` on the file and read the line for `not_editor_of_not_edit`. The goal `¬editor` is a negation, `editor → False` (lesson 05-03). Does a proof of a negation need proof by contradiction, or only `intro`?

### 05-ai1 hint 3
The verdict is "correct": the assistant's proof proves the stated theorem, and the hypotheses can hold (the witness passes once your theorem is proved). `Classical.choice` comes from `Classical.byContradiction`. After `intro h` and `apply h` the goal is `¬editor` again, so the classical step does no work. Your constructive proof of `not_editor_of_not_edit_constructive` starts `intro hEditor`.

### 05-ai1 hint 4
The reference file is `solutions/chapters/05-connectives/ai/1-needless-classical/NotEditorProof.lean`, and the verdict with its evidence is `solutions/chapters/05-connectives/ai/1-needless-classical/ANSWER.md`. Write your own verdict in `NOTES.md` before you open the answer.

### 05-ai2 hint 1
The assistant claims that a suspended session can never write, and its theorem builds. Your job is not to find an error in the proof; there is none. It is to decide whether the theorem says anything about any session at all.

### 05-ai2 hint 2
Look for a witness, as in 05-05: values for `active`, `suspended` and `canWrite` that make all four hypotheses true. `hActive` and `hSuspended` fix two of the values. Put them into `activeRule` and see what happens. Then read Lean's warnings: `./prove check 05-ai2` prints them under its "elaborated:" line, and the editor shows them too. Which hypothesis does the assistant's proof never use?

### 05-ai2 hint 3
`session_hyps_clash` needs one line, and the assistant's own proof already contains it. `suspended_never_writes_fixed` starts `intro hWrite`; then ask what `writeRule hWrite` is a proof of.

### 05-ai2 hint 4
The solved file is `solutions/chapters/05-connectives/ai/2-vacuous/SuspendedNeverWrites.lean`, and the verdict with its evidence is `solutions/chapters/05-connectives/ai/2-vacuous/ANSWER.md`. Write your own verdict in `NOTES.md` before you open the answer.

### 05-gate hint 1
The gate asks for five proofs about "not", "or" and "and". `not_or_split`: neither `p` nor `q` holds, so show that each one fails. `not_or_join`: the converse. `not_or_iff`: both directions at once, built from the first two. `not_and_of_not_or_not`: if one of them fails, they do not both hold. `not_or_not_of_not_and`: if they do not both hold, one of them fails. Only this last law may use a classical step; the grader holds the others to the constructive axiom list, which refuses `Classical.choice`.

### 05-gate hint 2
Read `¬X` as `X → False` (lesson 05-03). One plan per law:

- `not_or_split`: split the goal with `constructor`; in each half, `intro` the side, then feed `h` the matching side of the "or".
- `not_or_join`: `intro` the "or", take `h` apart into its two refutations, split the "or", and find one clash per case.
- `not_or_iff`: each direction is the statement of one of the first two laws; `intro` the hypothesis and hand it to that theorem.
- `not_and_of_not_or_not`: `intro` the pair and take it apart, then split `h`; each case refutes one half of the pair.
- `not_or_not_of_not_and`: in the case where `p` holds, `h` rules out `q`, so choose the side that says `¬q` and prove it by `intro` and a clash with `h`; in the other case, the case hypothesis is already one side of the goal.

The moves: A goal `¬p` is proved with `intro`; a hypothesis `h : ¬X` is used by giving it a proof of `X`, which produces `False`. A goal `¬p ∧ ¬q` is split with `constructor`, and a hypothesis `¬p ∧ ¬q` is taken apart with `obtain` (lesson 05-01). A hypothesis `p ∨ q` or `¬p ∨ ¬q` is split with `rcases`, one case per side (lesson 05-02). In `not_or_iff` the supplied `constructor` already gives the named goals `mp` and `mpr` (lesson 05-04). In the last law the `by_cases` split is supplied; in each case choose a side with `left` or `right`. Every one of these moves has its row in the grid at the top of `CONCEPTS.md`.

### 05-gate hint 3
First lines: `not_or_split` starts with `constructor`, and its first bullet starts with `intro hp`, then gives `h` the left side with `Or.inl hp`. `not_or_join` and `not_and_of_not_or_not` both start with `intro hpq`. In `not_or_iff`, `case mp` is `intro h` and then `exact not_or_split p q h`. In the last law, the case where `p` holds starts with `right`, and the case where it fails is `left` and one more line.

### 05-gate hint 4
The reference solution is `solutions/chapters/05-connectives/gate/DeMorgan.lean`. Before you open it, run `./prove check --gate 05` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 05-gate paper rubric
**A complete answer contains these four parts.** If one is missing, reread the section of 05-06 named in brackets, then rewrite that part.

1. The first blank names the principle: excluded middle, "`p` or not `p`" (`Classical.em p`), and ideally says that this is the classical step of the proof. (Weak excluded middle would also do; the lesson's deeper fold says why.) [The de Morgan square]
2. The second blank gives the reason, not only the result: if `q` also held, then `p` and `q` would both hold, which the assumption rules out; so `q` fails. It uses both the case hypothesis and the assumption. [The de Morgan square]
3. The prompt on `demos/ClassicalStuck.lean`: after `left` the proof must show `¬p` while knowing nothing about `p`. It introduces `p`, applies the assumption, and is left needing `q`, which nothing in the context provides. The missing information is which of `p` and `q` fails. The assumption does not say, so the proof must split on `p` before it chooses a side. [Choosing a side too early]
4. The prompt on `examples/DecidedSplit.lean` and `examples/UndecidedSplit.lean`: whether one natural number divides another can be computed, so Lean has a decision procedure for `3 ∣ n`, and `by_cases` uses it; `Classical.choice` does not appear in that axiom list. For an arbitrary proposition, such as `signedIn` or the `p` of `not_or_not_of_not_and`, there is no such procedure, so `by_cases` falls back on `Classical.propDecidable` and the classical axiom. The cost comes from the proposition being split, not from the tactic. [Same proof, two axiom lists]

**A weak answer:** "Blank one: by cases. Blank two: q is false. Starting with `left` fails because it is the wrong side. The divisibility version uses fewer axioms."

**Why it is weak:** "by cases" names a tactic, not the principle that makes the split legitimate; "q is false" states the conclusion without the clash that proves it; "the wrong side" misses that no side is right before the split, since the proof cannot know which one; and "fewer axioms" reports the output without saying why it differs.

### 05-gate-twin hint 1
The twin asks for the same five proofs as the primary gate, with "role `r` may do action `a`" and "role `r` may do action `b`" in place of `p` and `q`. `not_either_split`: neither action is allowed, so each is denied. `not_either_join`: the converse. `not_either_iff`: both directions, built from the first two. `not_both_of_one_denied`: if one is denied, `r` may not do both. `one_denied_of_not_both`: if `r` may not do both, one is denied. Only this last law may use a classical step.

### 05-gate-twin hint 2
Treat `allowed r a` and `allowed r b` as two atoms, like `p` and `q`: `allowed` is a parameter, so no proof can look inside it. The plan per law is the primary gate's (its hint 2), with "`r` may do `a`" for `p` and "`r` may do `b`" for `q`. Read `¬allowed r a` as `allowed r a → False` (lesson 05-03): prove it with `intro`, use it by giving it a proof of `allowed r a`. Split a goal `_ ∧ _` with `constructor` and take a hypothesis `_ ∧ _` apart with `obtain` (lesson 05-01); split a hypothesis `_ ∨ _` with `rcases` (lesson 05-02). The `case mp` and `case mpr` skeleton and the `by_cases` split are supplied. The grid at the top of `CONCEPTS.md` has every row.

### 05-gate-twin hint 3
First lines: `not_either_split` starts with `constructor`, and its first bullet starts with `intro ha`, then gives `h` the left side with `Or.inl ha`. `not_either_join` and `not_both_of_one_denied` both start with `intro hab`. In `not_either_iff`, `case mp` is `intro h` and then `exact not_either_split allowed r a b h`. In the last law, the case where `a` is allowed starts with `right`, and the case where it is denied is `left` and one more line.

### 05-gate-twin hint 4
The reference solution is `solutions/chapters/05-connectives/gate/twin/AccessRules.lean`. Before you open it, run `./prove check --gate 05 --twin` and read which theorem and which check the report names.

### 05-gate-twin paper rubric
**A complete answer contains these four parts.** If one is missing, reread the section of 05-06 named in brackets, then rewrite that part.

1. The first blank names the principle: excluded middle for the proposition "`r` may do `a`", and ideally says that this is the classical step. [The de Morgan square]
2. The second blank gives the reason: if `b` were also allowed, `r` could do both actions, which the assumption rules out; so `b` is denied. [The de Morgan square]
3. The prompt on `demos/ClassicalStuck.lean`: choosing "`a` is denied" first leaves the proof needing "`r` may do `b`", which nothing provides. The assumption says only that not both are allowed, not which one is denied, so the split on `a` has to come before the choice. [Choosing a side too early]
4. The prompt on the case split: the laws are about every table `allowed`, so nothing can look up whether `allowed r a` holds, and `by_cases` falls back on the classical axiom. For the one fixed table `shippedTable`, a split on every role and action settles each atom by computation, and the law then needs no axiom. With a decision procedure for every table the service might load, `by_cases` would use it, as it does for `3 ∣ n`, and `Classical.choice` would disappear. The law stays true either way; what changes is the evidence the proof carries, and the axiom list shows it. [Same proof, two axiom lists]

**A weak answer:** "Blank one: the table. Blank two: b is denied. Choosing first is wrong. A lookup function would make it faster."

**Why it is weak:** the split does not come from the table but from excluded middle; "b is denied" repeats the conclusion without the clash with the assumption; "choosing first is wrong" gives no reason; and the question is about axioms and evidence, not speed.
