<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 04 · The proof state

Four hints for every exercise, the review, the AI item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the goal (or of the hypothesis you must use) and the move that fits it: the table "The chapter on one card" at the top of `CONCEPTS.md` lists every move of this chapter with what it does to the proof state.
- **Hint 3** gives the first line or the key lemma.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. Each gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 04-01 · Anatomy of a proof state

### 04-01-ex1 hint 1
The context holds three facts about one user: signed in, verified, and a member of the workspace. Each goal asks for one of those three facts, and nothing more.

### 04-01-ex1 hint 2
The goal is an atom, a bare statement with no arrow and no `∧`. A goal of that shape is closed by `exact` with a term whose type is the goal (the first row of "The chapter on one card" in `CONCEPTS.md`). Look for the hypothesis whose type, after its colon, is the goal.

### 04-01-ex1 hint 3
In `member_user` the goal is `member`, and the line is `exact` followed by the name whose type is `member`. Write the name of a hypothesis, not the name of the statement: `exact member` hands over the statement itself, of type `Prop`, and Lean reports a type mismatch. (`trivial` is turned off for this item, so the choice is yours to make.)

### 04-01-ex1 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/01-ex1-pick-the-hypothesis/PickHypothesis.lean`. Compare each line you wrote with the last line of the worked `example` at the top of the file.

### 04-01-ex2 hint 1
`may_view_link`: the user arrived through a share link, and two rules say who may view. Show that this user may view. `may_comment`: the user is a member and is verified. Show that the user may comment.

### 04-01-ex2 hint 2
Each rule is a hypothesis whose type is an arrow, so it is a function: what it takes is left of the arrow, what it gives is right of it. The move is `exact` with the rule applied to proofs of what it takes (the first row of "The chapter on one card" in `CONCEPTS.md`). In `may_view_link`, only one rule takes something the context has. In `may_comment`, `commentRule` takes two proofs in order; the first one is not in the context yet, and another rule makes it.

### 04-01-ex2 hint 3
`may_view_link` is one line that starts `exact linkRule`. `may_comment` is one line that starts `exact commentRule (viewRule`: the parentheses make the inner call happen first, and its result is the first argument of `commentRule`.

### 04-01-ex2 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/01-ex2-feed-the-rule/FeedTheRule.lean`.

### 04-01-ex2m hint 1
`dvd_self_of`: every number divides itself. `dvd_link_of`: if a divides b and b divides c, then a divides c. `le_of_dvd_of_dvd`: m divides b, b divides c, and c is positive; so m is at most c.

### 04-01-ex2m hint 2
Each goal is closed by `exact` with a term of that type (the first row of "The chapter on one card" in `CONCEPTS.md`). Read the goal's shape first: `∣` or `≤`. `Nat.dvd_refl` takes a number, `Nat.dvd_trans` takes two links that meet in the middle, and `Nat.le_of_dvd` takes a proof that the larger number is positive and a proof that the smaller divides it. Their `#check` cards are in `demos/LibraryCards.lean`.

### 04-01-ex2m hint 3
`dvd_self_of` is `exact Nat.dvd_refl a`; without the `a`, Lean sees a statement about every number where the goal is about one. `dvd_link_of` starts `exact Nat.dvd_trans hab`. `le_of_dvd_of_dvd` starts `exact Nat.le_of_dvd hc`, and its second argument is a proof of `m ∣ c` that you build with `Nat.dvd_trans`, in parentheses.

### 04-01-ex2m hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/01-ex2m-match-the-lemma/MatchTheLemma.lean`.

### 04-01-st hint 1
The teammate's proof receives a proof of `p` and must give back a proof of `p`. It receives it with `fun _ =>`, so the proof has no name the teammate chose.

### 04-01-st hint 2
Put the cursor at the start of the `exact` line in the demo and read the context: the hypothesis is listed with a dagger. A dagger name is shown, never typed. For your proof, the goal is an arrow taken with `fun`: give each condition a name you can type, then return the one the conclusion asks for.

### 04-01-st hint 3
For `NOTES.md`: Lean reports the error on the `exact x✝` line of the demo; it reads `x` as a name it does not know and then stops at the dagger. For the proof: it starts `fun hSigned _ =>`.

### 04-01-st hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/01-st-the-nameless-hypothesis/NamelessHypothesis.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 04-01 check your explanation
**A good answer, for 04-01-ex2 (the share service's rules):**

- *What I proved, and why the statement says what I meant:* "A user who arrived through a share link may view, given the link rule; and a verified member may comment, given the view rule and the comment rule. The statements say what I meant because each rule is a hypothesis with an arrow, and the goal is what the last rule gives."
- *Which hypothesis or definition, if changed, breaks it:* "If `commentRule` took `member` in place of `canView`, my term would hand it the wrong proof. If `hLink` were missing, no rule in `may_view_link` could be fed, because nothing proves `member` there."
- *What this proof does not establish:* "That any real user may view or comment, or anything about the code of the share service: the atoms are bare propositions and the rules are assumed."

**A good answer, for 04-01-ex2m (divisibility):**

- *What I proved:* "Every natural number divides itself; divisibility chains along two links; and a divisor of a divisor of a positive number is at most that number."
- *What breaks it:* "Without `hc : 0 < c`, `le_of_dvd_of_dvd` would be false: every number divides 0, so with c = 0, b = 0 and m = 5 the other hypotheses hold and 5 ≤ 0 fails. If one link were turned around, for example `c ∣ b` in place of `b ∣ c`, the links would not meet in the middle."
- *What it does not establish:* "Anything about `Int`, or which numbers divide which. It rests on the library facts `Nat.dvd_refl`, `Nat.dvd_trans` and `Nat.le_of_dvd`, and the axioms that `./prove check` lists."

**A weak answer:** "I used `exact` with the right hypothesis and Lean accepted it."

**Why it is weak:** it names the tactic instead of the statement, says nothing about which hypothesis matters, and says nothing about what the theorem leaves out.

## 04-02 · The goal stack

### 04-02-ex1 hint 1
You know that the user is a member (`hMember`) and that their email address is verified (`hVerified`). You must show both at once: that they are verified and a member, in that order.

### 04-02-ex1 hint 2
The goal's main connective is `∧`. `constructor` replaces it by one goal per part (the table "The chapter on one card" at the top of `CONCEPTS.md`), and a tactic works on the first goal only. The first goal is the left part of the goal, whatever order the hypotheses come in. Close each goal in its own `·` block, as the worked proof above it does.

### 04-02-ex1 hint 3
The supplied `constructor` leaves `verified` first, so GAP g1, in the first bullet, closes `verified`, and GAP g2 closes `member`.

### 04-02-ex1 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/02-ex1-split-the-check/SplitTheCheck.lean`. Compare its two bullets with those of the worked `example`.

### 04-02-ex2 hint 1
The user may view the document, is verified, and is signed in: all three must hold. For the first, you know they are a member, and a rule says members may view.

### 04-02-ex2 hint 2
`∧` groups to the right, so the goal is `canView ∧ (verified ∧ signedIn)`, and the supplied `constructor` leaves two goals, not three. The first, `canView`, is no hypothesis's type: the view rule is a function from proofs of `member` to proofs of `canView`, so call it on the right fact. The second goal is a conjunction again, and the supplied `constructor` splits it into the goals of the two nested `·` blocks.

### 04-02-ex2 hint 3
GAP `g1` is one line that starts `exact viewRule`. GAP `g2` is `exact hVerified`, and GAP `g3` closes the last part with a hypothesis.

### 04-02-ex2 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/02-ex2-three-checks/ThreeChecks.lean`.

### 04-02-ex2m hint 1
You must show three things about `d`: it is positive, it is at most `a`, and it is at most `b`. You know that `a` and `b` are positive, and that `d` divides each of them.

### 04-02-ex2m hint 2
`∧` groups to the right, so the goal is `0 < d ∧ (d ≤ a ∧ d ≤ b)`, and the supplied `constructor` leaves two goals. The first, `0 < d`, is the library fact of lesson 04-02: a divisor of a positive number is positive. The second is a conjunction again, and the supplied `constructor` splits it into the goals of the two nested `·` blocks. Both use the library fact of lesson 04-01, with different hypotheses.

### 04-02-ex2m hint 3
GAP `g1` is `exact Nat.pos_of_dvd_of_pos hda ha`. GAP `g2` starts `exact Nat.le_of_dvd ha`; GAP `g3` is the same move for `b`.

### 04-02-ex2m hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/02-ex2m-common-divisor/CommonDivisorCore.lean`.

### 04-02-st hint 1
The statement needs three facts at once: signed in, verified, member. Every one of them has a hypothesis. Find the one the teammate's proof never uses.

### 04-02-st hint 2
Each `·` block must close the goal it focuses on. Run `./prove goals` on the demo and look at the goal list after the line `· constructor`: how many goals does that block make, and how many does it close? An error about a goal left open is reported at the dot that owns the goal, not at the last line.

### 04-02-st hint 3
The goal left open is `member`, tagged `right.right`, and Lean reports it at the line `· constructor`. In the starter, both splits and every bullet are supplied, including the nested bullet the teammate forgot; GAP g1 closes `verified` and GAP g2 closes `member`.

### 04-02-st hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/02-st-the-bullet-left-open/AllThreeChecks.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 04-02 check your explanation
**A good answer, for 04-02-ex2 (the three checks):**

- *What I proved, and why the statement says what I meant:* "If a member may view the document, and this user is a member, is verified and is signed in, then the user may view, is verified and is signed in, all three at once. The `∧` signs make it one claim with three parts, and the proof has to prove each part."
- *Which hypothesis or definition, if changed, breaks it:* "Without `hMember`, nothing proves `canView`: the view rule needs a member. Without `hVerified` or `hSigned`, the matching part has no proof."
- *What this proof does not establish:* "That any real user passes the checks, or anything about the code of the share service: the atoms are bare propositions."

**A good answer, for 04-02-ex2m (the common divisor):**

- *What I proved:* "A common divisor of two positive natural numbers is positive and at most each of them, so two positive numbers have finitely many common divisors."
- *What breaks it:* "Without `hb : 0 < b`, the third part fails: with b = 0, every d divides b, and d = 5 is not at most 0 (take a = 5)."
- *What it does not establish:* "Anything about `Int`, or which number is the greatest common divisor. It rests on the library lemmas `Nat.pos_of_dvd_of_pos` and `Nat.le_of_dvd`."

**A weak answer:** "I used `constructor` and bullets, and each bullet closed its goal."

**Why it is weak:** it describes the moves instead of the statement, names no hypothesis whose loss would break the proof, and says nothing about what the theorem leaves out.

## 04-03 · Working backward: `intro` and `apply`

### 04-03-ex1 hint 1
`comment_of_view` says: if the user may view the document, then they may comment. You already know they are verified (`hVerified`), and the comment rule turns "may view" and "verified" into "may comment".

### 04-03-ex1 hint 2
The goal `canView → canComment` is an implication: `intro` assumes its condition and leaves `canComment`. No hypothesis says `canComment`, but `commentRule` ends in it, so `apply commentRule` works backward and leaves one goal per condition. Both rows are in the table "The chapter on one card" in `CONCEPTS.md`.

### 04-03-ex1 hint 3
The first line is `intro hView`; the second is `apply commentRule`. Then close each of the goals it leaves in its own `·` bullet, with the hypothesis whose type is that goal.

### 04-03-ex1 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/03-ex1-work-backward/WorkBackward.lean`. Compare it line by line with the worked `view_of_invite` above it.

### 04-03-ex2 hint 1
You must show: an invited user who is verified may comment. The three rules form a chain: invited gives member, member gives may view, and may view together with verified gives may comment.

### 04-03-ex2 hint 2
After the supplied `intro hInvited` the goal is still an implication, `verified → canComment`, so the next move is `intro`. Then the goal is `canComment`: apply the one rule that ends in it. It leaves two goals; the first one, `canView`, needs more backward steps through `viewRule` and `inviteRule`.

### 04-03-ex2 hint 3
The GAP starts `intro hVerified` and then `apply commentRule`. The first bullet starts `· apply viewRule`. If you write `apply commentRule` before the second `intro`, it leaves only `canView`: the goal `verified → canComment` matches the end of the rule's type (`demos/ApplyOnArrowGoal.lean`). That route passes too.

### 04-03-ex2 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/03-ex2-the-comment-chain/CommentChain.lean`.

### 04-03-ex2m hint 1
`eq_of_mutual`: if a divides b and b divides a, then a and b are equal. `dvd_sum_of`: if a divides both b and c, then a divides their sum. In both, the `intro` lines are already written, and the goal at the GAP is the conclusion: `a = b` in the first, `a ∣ b + c` in the second.

### 04-03-ex2m hint 2
Read what each library fact ends in. `Nat.dvd_antisymm` ends in an equation `m = n`, and its conditions are `m ∣ n` and `n ∣ m`. `Nat.dvd_add` ends in a divisor of a sum, and its conditions are `a ∣ b` and `a ∣ c`. In each theorem, every goal the right `apply` leaves is the type of a hypothesis you assumed.

### 04-03-ex2m hint 3
`eq_of_mutual` is `apply Nat.dvd_antisymm`, then two bullets, each one `exact` line (or `assumption`). `dvd_sum_of` is `apply Nat.dvd_add`, then two bullets, each one `exact` line.

### 04-03-ex2m hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/03-ex2m-divisor-of-a-sum/DivisorOfSumCore.lean`.

### 04-03-st hint 1
`three_dvd_sum` says that 3 divides 1 + 2. That is true, because 1 + 2 is 3. `dvd_double` says that every natural number a divides a + a.

### 04-03-st hint 2
In the demo, look at the goals right after `apply Nat.dvd_add` and ask whether 3 divides 1, and whether 3 divides 2. For your proof, note that `1 + 2` computes to `3`, and `exact` accepts a term whose type is the goal after computing (lesson 04-01): the library fact that every number divides itself fits. In `dvd_double`, the goals after `apply Nat.dvd_add` are both `a ∣ a`: unlike `3 ∣ 1` and `3 ∣ 2`, they are true.

### 04-03-st hint 3
The goal became unprovable at `apply Nat.dvd_add`: it left `3 ∣ 1` and `3 ∣ 2`, and 3 divides neither. `three_dvd_sum` is one line, `exact Nat.dvd_refl 3` (`decide` also works). `dvd_double` is `apply Nat.dvd_add`, then two bullets, each `exact Nat.dvd_refl a`.

### 04-03-st hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/03-st-the-sum-that-splits-wrong/SumSplit.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 04-03 check your explanation
**A good answer, for 04-03-ex2 (the comment chain):**

- *What I proved, and why the statement says what I meant:* "If invited users are members, members may view, and users who may view and are verified may comment, then an invited user who is verified may comment. The statement says what I meant because both facts about the user are conditions of the arrow: the theorem promises nothing about a user who is not invited or not verified."
- *Which hypothesis or definition, if changed, breaks it:* "If `viewRule` concluded something other than `canView`, nothing would end in `canView`, and the first goal left by `apply commentRule` could not be proved. If the statement dropped `verified →`, the second goal would have no proof."
- *What this proof does not establish:* "That any user is invited or verified, or anything about the code of a real sharing service: the atoms are bare propositions."

**A good answer, for 04-03-ex2m (the divisor of a sum):**

- *What I proved:* "Two natural numbers that divide each other are equal. And a common divisor of b and c divides b + c."
- *What breaks it:* "If the second condition of `eq_of_mutual` were `a ∣ b` again, the goal `b ∣ a` left by `apply Nat.dvd_antisymm` would have no proof, and the claim would be false: 2 divides 4, and 2 is not 4. If the second condition of `dvd_sum_of` were `a ∣ b` again, the goal `a ∣ c` would have no proof."
- *What it does not establish:* "Anything about `Int`, where 2 and -2 divide each other and differ. It rests on the library lemmas `Nat.dvd_antisymm` and `Nat.dvd_add`."

**A weak answer:** "I used intro and apply until Lean said the goal was met."

**Why it is weak:** it names the moves instead of the statement, says nothing about which rule or condition the proof needs, and says nothing about what the theorem leaves out.

## 04-04 · Working forward: `have`, `show` and `suffices`

### 04-04-ex1 hint 1
You know four links: a divides b, b divides c, c divides d and d divides e. You must show that a divides e. The first join, `hac : a ∣ c`, is already done for you.

### 04-04-ex1 hint 2
Nothing in the context ends in `a ∣ e` yet, so work forward: `have` names a new fact built from facts you hold, and keeps the goal (the table "The chapter on one card" in `CONCEPTS.md`). One `Nat.dvd_trans` joins two links that share a middle number, such as `a ∣ c` and `c ∣ d`.

### 04-04-ex1 hint 3
The first line of the GAP is `have had : a ∣ d := Nat.dvd_trans hac hcd`. The second hands `had` and the last link to `Nat.dvd_trans`, with `exact`.

### 04-04-ex1 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/04-ex1-name-the-middle/NameTheMiddle.lean`. Compare it with the worked `example` above it.

### 04-04-ex2 hint 1
`may_share`: the user is a member, verified and signed in, and you must show they may share the document. `may_export`: the user is a member and verified, and you must show they may export it. `may_comment_first`: a verified member may comment, with the last step stated first. Each rule turns facts you have into a new fact.

### 04-04-ex2 hint 2
In g1 and g2 you write a term, not a tactic: the statement is already after the colon, and after `:=` you give its proof. A rule is a function (lesson 03-02): call it on proofs of its conditions, in the order its arrows list them, as in `viewRule hMember`. In g3 and g4, `have` adds a named fact and keeps the goal, and `exact` hands the last rule its arguments.

### 04-04-ex2 hint 3
g1 is `viewRule hMember`, and g2 starts `commentRule hView`. g4 starts `have hView : canView := viewRule hMember`, and its last line starts `exact exportRule hView`. g5 is `exact commentRule hView hVerified`; g6 is `show canView`, then `exact viewRule hMember`.

### 04-04-ex2 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/04-ex2-share-forward/ShareForward.lean`.

### 04-04-ex2m hint 1
`dvd_and_le`: from "c is positive", "a divides b" and "b divides c", show that a divides c and that a is at most c. `cycle_eq`: from a cycle of three divisors, show that a equals b, by way of "b divides a".

### 04-04-ex2m hint 2
g1 is a term: one `Nat.dvd_trans` join. The goal of g2 is a conjunction, so `constructor` splits it into two goals, `a ∣ c` first, each under its own bullet `·` (lesson 04-02); the second needs the library fact that ends in `≤`. In `cycle_eq`, the name `hba` exists only inside the `suffices` block: after the block the goal is `b ∣ a` and `hba` is gone, so g4 proves `b ∣ a` from the hypotheses themselves.

### 04-04-ex2m hint 3
g1 is `Nat.dvd_trans hab hbc`. In g2 the first bullet is `· exact hac`, and the second starts `· exact Nat.le_of_dvd hc`. g3 is one `exact` line with `Nat.dvd_antisymm`; g4 starts with the checkpoint `show b ∣ a`, then one `Nat.dvd_trans` join of `hbc` and `hca`.

### 04-04-ex2m hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/04-ex2m-a-fact-used-twice/FactUsedTwice.lean`.

### 04-04-st hint 1
The goal is `releaseOk`, and `releaseRule` needs `sumsMatch` and `feeFits`. Two rules end in `sumsMatch`: `fitsSums`, which needs `feeFits`, and `auditRule`, which needs a passed audit. Only one of them has a condition the context can supply.

### 04-04-st hint 2
`suffices` is a CHOICE: you choose the statement, and the goal becomes it. In the demo, read the goal right after the `suffices` line and ask whether any hypothesis proves it. For your proof, work forward from `hCap` with `have` (the table in `CONCEPTS.md`).

### 04-04-st hint 3
The goal became unprovable at the line `suffices hAudit : auditPassed by`: no hypothesis proves `auditPassed`, and with `auditPassed` false and every other atom true, every hypothesis is true and the goal false. Your proof starts `have hFits : feeFits := capFits hCap` and ends with one `exact releaseRule` line. It leaves `auditRule` unused, and the editor's unused-variable warning on it is expected.

### 04-04-st hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/04-st-the-claim-that-cannot-be-shown/ClaimCannotBeShown.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 04-04 check your explanation
**A good answer, for 04-04-ex2 (the share service):**

- *What I proved, and why the statement says what I meant:* "A member who is verified and signed in may share the document, and a member who is verified may export it, given the service's rules. The statements say what I meant because each rule is an arrow from its conditions to its conclusion, and the facts about the user are the hypotheses."
- *Which hypothesis or definition, if changed, breaks it:* "If `commentRule` also needed `signedIn`, `may_export` would break: nothing in its context says the user is signed in. Without `hMember` neither proof can start, since every chain begins with `viewRule hMember`."
- *What this proof does not establish:* "That any real user is a member or verified, or anything about the code of an access check: the atoms are bare propositions, and the rules are assumed."

**A good answer, for 04-04-ex2m (the fact used twice):**

- *What I proved:* "A divisor of a divisor of a positive number c divides c and is at most c, with the fact `a ∣ c` proved once and used in both halves. And three numbers that divide each other in a cycle have equal first two."
- *What breaks it:* "Without `hc : 0 < c` the bound is false: every number divides 0. Without `hca`, `cycle_eq` is false: 1 divides 2, 2 divides 2, and 1 is not 2."
- *What it does not establish:* "Anything about `Int`, or which numbers divide which. It rests on the library lemmas `Nat.dvd_trans`, `Nat.le_of_dvd` and `Nat.dvd_antisymm`."

**A weak answer:** "I used `have` to make the proof shorter, and Lean accepted it."

**Why it is weak:** it describes the tactic instead of the statement, names no hypothesis whose change would break the proof, and says nothing about what the theorem leaves out.

## 04-05 · Tactics build terms

### 04-05-ex1 hint 1
`may_comment` says: an invited user with a verified email address may comment, given three rules. The script `example` above it proves this. You must write, as one expression, the proof that script builds.

### 04-05-ex1 hint 2
Each `apply rule` writes `rule` applied to one hole per condition, and each `exact e` writes `e` into a hole (the table "What each move writes" in lesson 04-05, or the move table at the top of `CONCEPTS.md`). The worked pair shows it once: `apply viewRule` then `exact hMember` builds `viewRule hMember`.

### 04-05-ex1 hint 3
The term starts with the rule the script applies first: `commentRule (`. Its first argument is a proof of `canView`, built from `viewRule` and a proof of `member`; its second argument is `hVerified`. Once your term passes, `demos/PrintExerciseTerms.lean` pins the term the script builds, to compare with yours.

### 04-05-ex1 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/05-ex1-write-the-term/WriteTheTerm.lean`.

### 04-05-ex2 hint 1
`view_and_comment`: the pair's first half, a proof that the user may view, is supplied; inside the `by` block you prove that the user may comment. `may_share`: after the share rule is applied, the first open goal is "the user may comment", and you prove it with one term, for a user who was invited rather than a known member.

### 04-05-ex2 hint 2
Inside the `by` block the goal is `canComment`, an atom that a rule concludes: work backward with `apply` on that rule, then close one goal per bullet. After `from`, you are in term mode: apply rules to proofs, from the outside in.

### 04-05-ex2 hint 3
The block starts `apply commentRule`. The term after `from` starts `commentRule (viewRule (`.

### 04-05-ex2 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/05-ex2-mixed-modes/MixedModes.lean`.

### 04-05-ex2m hint 1
`le_sum_three`: d divides a, b and c, so it divides their sum, and the sum is positive. `le_both_ways`: a divides b and b divides a, and both are positive. `cycle_ends`: the term needs a divides c first; the rest is supplied.

### 04-05-ex2m hint 2
Write each argument from the inside out. A bound comes from `Nat.le_of_dvd`, which takes a positivity fact and a divisibility fact; a divisor of a sum comes from `Nat.dvd_add`, which takes the two divisibility facts. A pair is proved by its two halves inside angle brackets.

### 04-05-ex2m hint 3
`le_sum_three` starts `Nat.le_of_dvd hpos (Nat.dvd_add (`. The pair starts `⟨Nat.le_of_dvd hb hab, `. The `have` needs `Nat.dvd_trans` applied to the two links that lead from `a` to `c`.

### 04-05-ex2m hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/05-ex2m-divisor-facts-as-terms/DivisorTerms.lean`.

### 04-05-st hint 1
The statement says: a workspace member with a verified email address may view and may comment. The teammate's pair has a term half and a tactic half, and Lean reports one error. Find which half it is in.

### 04-05-st hint 2
Put the cursor at the start of each line of the tactic block and read the goal there. After `apply commentRule` the block has one goal per condition of the rule; compare the type of the hypothesis each bullet hands over with the goal that bullet faces.

### 04-05-st hint 3
The error is at `exact hMember` in the first bullet: the goal there is `canView`, and `hMember` proves `member`. The view rule was skipped. Your proof can keep the teammate's shape with one change, `exact viewRule hMember`.

### 04-05-st hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/05-st-the-error-inside-the-term/ErrorInsideTerm.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 04-05-ex3 hint 1
`release_ok`: the payout release may go ahead when the fee is capped, given the three rules; write the proof the supplied script `example` builds. `share_chain`: a member with a verified email address who is signed in may share, given three rules; no script is given.

### 04-05-ex3 hint 2
An `apply` with a rule of two conditions writes the rule applied to two arguments, one per bullet, in order; an `apply` inside a bullet writes a rule inside that argument. For `share_chain`, start from the goal `canShare`: which rule concludes it, and what does that rule take?

### 04-05-ex3 hint 3
`release_ok` starts `releaseRule (fitsSums (capFits hCap))`, and `capFits hCap` appears twice, because the script proves `feeFits` twice. `share_chain` starts `shareRule (commentRule (`. Once your terms pass, `demos/PrintExerciseTerms.lean` pins the term of the `release_ok` script, to compare with yours.

### 04-05-ex3 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/05-ex3-the-term-behind-the-script/TermBehindScript.lean`.

### 04-05 check your explanation
**A good answer, for 04-05-ex2 (mixed modes):**

- *What I proved, and why the statement says what I meant:* "A workspace member with a verified email address may view and may comment, and an invited user who is verified and signed in may share, given the service's rules as hypotheses. The pair `∧` says both rights hold at once, and each rule's arrows say which facts it needs."
- *Which hypothesis or definition, if changed, breaks it:* "If `inviteRule` concluded something other than `member`, nothing would connect an invited user to the view rule, and the term after `from` would not fit `canComment`."
- *What this proof does not establish:* "Anything about real users or real access-check code: the atoms are bare propositions and the rules are assumed. That I wrote parts as tactics is not recorded anywhere; the kernel checked only the term."

**A good answer, for 04-05-ex2m (divisor facts as terms):**

- *What I proved:* "A common divisor of three numbers is at most their sum when that sum is positive; two positive numbers that divide each other are each at most the other; and three numbers that divide each other in a cycle have equal ends."
- *What breaks it:* "Dropping a positivity hypothesis breaks a bound, because every number divides 0. Dropping `hca` breaks `cycle_ends`: with a = 1, b = 2 and c = 2, the links `a ∣ b` and `b ∣ c` hold, and 1 is not 2."
- *What it does not establish:* "Anything about `Int`. It rests on the library's divisibility facts, and on the axiom that `#print axioms Nat.le_of_dvd` lists in `demos/LibraryCards.lean`."

**A weak answer:** "I wrote the term instead of the tactics and it compiled, so the proof is right."

**Why it is weak:** it describes how the proof was typed, not what the statement says; it names no hypothesis whose change would break it; and "it compiled" says only that the term fits the statement as written.

## 04-06 · Reading errors

### 04-06-ex1 hint 1
The share rule takes "may comment" first and "signed in" second. The statement asks for the same rule with "signed in" first. Introduce the two conditions, then hand each goal that `apply shareRule` leaves the proof it asks for.

### 04-06-ex1 hint 2
The goal is an arrow, so the first move is `intro` (SAFE): it names the conditions from the left of the goal, whatever the names say. Pick names that match the types in the order the statement lists them, then `apply shareRule` (a CHOICE that is harmless here) and one `exact` per goal, as in the worked `may_comment`.

### 04-06-ex1 hint 3
The first line is `intro hSigned`. Before the `apply`, put the cursor at the end of your `intro` lines and check that each name sits next to the type it names.

### 04-06-ex1 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/06-ex1-fix-the-names/FixTheNames.lean`.

### 04-06-ex2 hint 1
The first bullet must show that this user may view the document. Two rules end in "may view"; this user was invited, and nothing says they arrived through a share link.

### 04-06-ex2 hint 2
The goal `canView` is the conclusion of two rules, so the move is `apply` with one of them, a CHOICE. In the teammate's demo, look at the goal right after the line `apply linkRule` and ask whether any hypothesis proves it. For your proof, pick the rule whose condition you can reach from `hInvited`, through `inviteRule`.

### 04-06-ex2 hint 3
In the demo, the goal became unprovable at `apply linkRule`: the new goal `linkUser` is proved by nothing in the context. Your bullet starts `apply viewRule`. It leaves `linkRule` unused, and the editor's unused-variable warning on it is expected.

### 04-06-ex2 hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/06-ex2-the-rule-that-fits/RuleThatFits.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 04-06-ex2m hint 1
You know `b ∣ d` (the supplied `have`) and `a ∣ b` (a hypothesis). The goal is `a ∣ d`. The fact `a ∣ e` is in the context too, but no fact starts at `e` and reaches `d`.

### 04-06-ex2m hint 2
The goal `a ∣ d` is a link in a chain, so the move is `exact` with `Nat.dvd_trans` and two facts that share a middle number. In the teammate's demo, the first line chose `e` as that middle number: look at the goal right after it and ask whether any hypothesis proves it.

### 04-06-ex2m hint 3
The answer is one line that starts `exact Nat.dvd_trans hab`. It leaves `hae` unused, and the editor's unused-variable warning on it is expected.

### 04-06-ex2m hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/06-ex2m-the-missing-link/MissingLinkCore.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 04-06-st hint 1
After the teammate's tactic block, one condition of the comment rule is still unproved. The user is verified.

### 04-06-st hint 2
`apply commentRule` leaves two goals, `canView` and `verified`, in that order; `exact viewRule hMember` closes only the first. A tactic block that ends with a goal open is reported at the `by` that opened it (lesson 04-06, "The reverse: a goal left open"); here that `by` sits on the line `⟨by`, inside the pair. In the demo, put the cursor at the end of the line `exact viewRule hMember, hSigned⟩` and count the goals.

### 04-06-st hint 3
The message's body names the open goal: `verified`, with the case tag `a`. The missing step is one more line at the end of the tactic block, `exact` and the hypothesis that proves `verified`.

### 04-06-st hint 4
The full solution is `solutions/chapters/04-the-proof-state/exercises/06-st-where-lean-noticed/WhereLeanNoticed.lean`. The model answer for `NOTES.md` is `EXPLAIN.md` in the same folder.

### 04-06 check your explanation
**A good answer, for 04-06-ex2 (the rule that fits):**

- *What I proved, and why the statement says what I meant:* "If invited users are members, members may view, and viewers with a verified address may comment, then an invited user with a verified address may comment. The teammate's proof failed, not the statement: their `apply linkRule` asked for a share link this user does not have, and the error showed up one line later."
- *Which hypothesis or definition, if changed, breaks it:* "Without `inviteRule`, nothing turns the invitation into membership, and `canView` has no proof. If the user had `hLink : linkUser` instead of `hInvited`, the link rule would be the one to apply."
- *What this proof does not establish:* "That any real user may comment, or anything about the code of a sharing service: the atoms are bare propositions. The link rule is assumed and never used."

**A good answer, for 04-06-ex2m (the missing link):**

- *What I proved:* "If a divides b, b divides c and c divides d, then a divides d; the extra fact that a divides e is not needed. The teammate's first step chose e as the middle number, and the error appeared two lines below it."
- *What breaks it:* "If `hbc` were missing from the statement, nothing would link b to c, and the `have` line would fail with an unknown identifier. If `hab` were missing, the only fact starting at a would be `a ∣ e`, and nothing leads from e to d."
- *What it does not establish:* "Anything about `Int`, or which numbers divide which. It rests on the library lemma `Nat.dvd_trans`."

**A weak answer:** "Lean showed an error on the last line, so I changed the last line until it built."

**Why it is weak:** it fixes the line Lean underlined instead of the step that caused the error, names no hypothesis the proof depends on, and says nothing about what the theorem leaves out.

## Review, AI item and gates

### 04-review hint 1
The theorem says that an invited user who is verified and signed in may share. The teammate's proof uses the right rules and the right facts. Lean still rejects it: read the goal the report prints at the first error, and the line where it noticed it, before you change anything.

### 04-review hint 2
A bullet `·` focuses on the first goal and must close it before the bullet ends; which bullet a line belongs to is decided by its indentation (lesson 04-02). Put the cursor at the end of each line from `· apply viewRule` on and read the goal list: which goal does each line act on, and which goal was it written for?

### 04-review hint 3
The goal left open is `member`, inside the bullet `· apply viewRule`. The line that proves it is already in the file, one level too far left. Move it; change nothing else.

### 04-review hint 4
The fixed proof is `solutions/chapters/04-the-proof-state/review/CanShare.lean`, and a model review comment is `solutions/chapters/04-the-proof-state/review/REVIEW-ANSWER.md`. Write your own comment before you open the second one.

### 04-ai1 hint 1
The assistant's message makes two kinds of claim: what Lean said about one line, and where the cause is and how to fix it. Lean's message can support the first kind only. Decide for each sentence which kind it is before you decide whether it is right.

### 04-ai1 hint 2
The two `?m` in the message are two different holes: the middle number in `?m ∣ d`, and the argument `hbd` that Lean set aside in `Nat.dvd_trans ?m hab`. A diagnosis is a claim you can test. Put the cursor after the `have` line: did it elaborate, and is the fact it names true? Then read the card of `Nat.dvd_trans` in `demos/LibraryCards.lean`: it takes `h₁ : a ∣ b` first and `h₂ : b ∣ c` second. Which link of the chain starts at `a`, and which ends at `d`?

### 04-ai1 hint 3
The `have` line is correct; the cause is the order of the two arguments on the last line, which is also where Lean noticed it. Keep the `have` line and change only the last line, so that the link starting at `a` comes first.

### 04-ai1 hint 4
The solved file is `solutions/chapters/04-the-proof-state/ai/1-explains-error/ChainOrder.lean`, and the verdict with its evidence, sentence by sentence, is `solutions/chapters/04-the-proof-state/ai/1-explains-error/ANSWER.md`. Write your own verdict in `NOTES.md` before you open the answer.

### 04-gate hint 1
Six proofs about the release pipeline. `merge_and_sign`: the release is signed, the change may be merged, and the tests pass, all three. `deploy_backward`: if the tests pass, the change is reviewed and the build is staged, the build may be deployed. `announce_forward`: from those three facts, the release may be announced. `merge_term`: the change may be merged and the release is signed, written as a term. `deploy_now` and `announce_now`: the build may be deployed, and the release may be announced, from the facts given; a teammate's attempt at each got stuck.

### 04-gate hint 2
One shape and one move per theorem; each move has its row in "The chapter on one card" at the top of `CONCEPTS.md`.

- `merge_and_sign`: the goal is a conjunction of three parts, grouped to the right. The supplied `constructor` lines split it twice, and the first bullet closes `signed`. Read the goal stack to see which goal each of your two bullets holds (lesson 04-02); one needs a rule.
- `deploy_backward`: the supplied `intro` line names the three conditions. The goal `canDeploy` is the conclusion of `deployRule`, so `apply` it, and do the same for `canMerge` (lesson 04-03).
- `announce_forward`: `hMerge` is supplied, and so is the line `have hDeploy : canDeploy := by`. Prove that fact from the facts above it, then close the goal with the last rule and the two names (lesson 04-04).
- `merge_term`: a pair is written `⟨_, _⟩`, and a rule applied to its conditions is a function applied to its arguments (lesson 04-05).
- `deploy_now` and `announce_now`: two rules conclude the goal. Choose the one whose conditions the context can prove, all of them.

### 04-gate hint 3
First lines of each GAP: in `merge_and_sign`, `apply mergeRule` (the bullet whose goal is `canMerge`) and `exact hTests`. In `deploy_backward`, `apply deployRule`. In `announce_forward`, `exact deployRule hMerge hStaged` inside the `have`, then `exact announceRule hMerge hDeploy`. `merge_term` is a pair whose first part is `mergeRule hTests hReview`. `deploy_now` starts with `apply deployRule`. `announce_now` starts with `suffices hDeploy : canDeploy by exact announceRule hMerge hDeploy`.

### 04-gate hint 4
The reference solution is `solutions/chapters/04-the-proof-state/gate/ReleasePipeline.lean`. Before you open it, run `./prove check --gate 04` and read which theorem and which check the report names. Opening this hint marks the gate "passed with help"; a pass of the twin without hints 3 and 4 counts for mastery.

### 04-gate-twin hint 1
Six proofs about the divisors of natural numbers. `refl_and_bounds`: `a` divides itself, and `a` and `b` are at most the positive number `c` they divide. `eq_backward`: if divisibility of `c` by `a` carries back to `c ∣ a`, then a chain from `a` through `b` to `c` gives `a = c`. `sum_forward`: a common divisor of three numbers divides their sum and is at most it. `mutual_term`: of two numbers that divide each other, with `b` positive, `a` is positive and `a = b`, written as a term. `dvd_sum_now` and `dvd_end_now`: `a` divides a sum, and `a` divides `d`, from the links given; a teammate's attempt at each got stuck.

### 04-gate-twin hint 2
One shape and one move per theorem; each move has its row in "The chapter on one card" at the top of `CONCEPTS.md`.

- `refl_and_bounds`: a conjunction of three parts, grouped to the right. The supplied `constructor` lines split it twice, and the first bullet closes `a ∣ a`. Read the goal stack to see which goal each of your two bullets holds (lesson 04-02); both end in `≤`.
- `eq_backward`: the supplied `intro hab hbc` names the links. The goal `a = c` is the conclusion of `Nat.dvd_antisymm`, so `apply` it; of the two goals it leaves, one is a chain and the other is the conclusion of `hcarry` (lesson 04-03).
- `sum_forward`: the fact `hsum : d ∣ a + b + c` is needed in both parts and is supplied, and so is the split; use `hsum` in each half (lesson 04-04).
- `mutual_term`: a pair `⟨_, _⟩` whose parts are two library facts applied to hypotheses (lesson 04-05).
- `dvd_sum_now`: `c + d` is one number, and `hb` already reaches it from `b`. You do not need the sum rule: a chain of two links closes the goal.
- `dvd_end_now`: two links end at `d`, `c ∣ d` and `e ∣ d`. Choose the one whose start the chain from `a` reaches.

### 04-gate-twin hint 3
First lines of each GAP: in `refl_and_bounds`, `apply Nat.le_of_dvd hc` for `a ≤ c`, and `exact Nat.le_of_dvd hc hbc`. In `eq_backward`, `apply Nat.dvd_antisymm`. In `sum_forward`, `exact hsum`, then `Nat.le_of_dvd` with `hpos`. `mutual_term` is a pair whose first part is `Nat.pos_of_dvd_of_pos hab hb`. `dvd_sum_now` is one line that starts `exact Nat.dvd_trans hab`. `dvd_end_now` starts with `suffices hac : a ∣ c by exact Nat.dvd_trans hac hcd`.

### 04-gate-twin hint 4
The reference solution is `solutions/chapters/04-the-proof-state/gate/twin/DivisorFacts.lean`. Before you open it, run `./prove check --gate 04 --twin` and read which theorem and which check the report names.

### 04-gate read-the-state rubric
**A complete answer names the step and the missing fact, for each attempt.** It applies to both gates. At this stage that is enough; the check that follows each item (an assignment that makes every hypothesis true and the goal false) is the way to be sure, and lesson 04-03 shows it.

1. `GateStuckHotfix` (`deploy_now`): the goal became unprovable after `apply hotfixRule`. That line succeeds and replaces `canDeploy` by two goals, `hotfix` and `onCall`. `exact hHotfix` closes the first, but nothing in the context proves `onCall`: no hypothesis has it as its type or as the conclusion of a rule. To be sure: make every condition true except `onCall`; every hypothesis is then true and the goal `onCall` false. The goal `canDeploy` itself was provable, through `deployRule`.
2. `GateStuckEmergency` (`announce_now`): the goal became unprovable after the `suffices hEm : emergency by …` line. Its `by` part is correct, since `emergencyRule hEm` proves `canAnnounce`, but the goal it leaves, `emergency`, follows from nothing in the context. To be sure: make every condition true except `emergency`.
3. `TwinStuckApply` (`dvd_sum_now`): after `apply Nat.dvd_add`. It asks for `a ∣ c` and `a ∣ d`, and neither follows from `a ∣ b` and `b ∣ c + d`: with `a = b = 2` and `c = d = 1`, every hypothesis holds and `2 ∣ 1` is false.
4. `TwinStuckSuffices` (`dvd_end_now`): after the `suffices hae : a ∣ e by …` line. The goal `a ∣ e` relates `a` to a number the links never reach: with `a = b = c = d = 2` and `e = 1`, every hypothesis holds and `2 ∣ 1` is false.

In each case the step that went wrong is a CHOICE (`apply` or `suffices`) that Lean accepted; the line with the `sorry` is only where the attempt stopped.

**A weak answer:** "The `sorry` line is the problem. The teammate should have used the other rule."

**Why it is weak:** the `sorry` marks where the attempt stopped, not the step that made the goal unprovable; and "use the other rule" gives no reason why the chosen goal cannot be proved, which is the part a reviewer needs: the missing fact, and at best an assignment that makes every hypothesis true and the goal false.

### 04-gate paper rubric
**A complete answer contains these parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. Blank (a): "the change may be merged". Blank (b): "the change may be merged and the build is staged, so by the deploy rule the build may be deployed": it names the rule and both facts. Blanks (c): "the change may be merged" and "the build may be deployed". The fact used twice is "the change may be merged". [04-04]
2. The backward proof: "By the announce rule, it suffices to show that the change may be merged and that the build may be deployed. For the first, by the merge rule it suffices to show that the tests pass and the change is reviewed; both are assumed. For the second, by the deploy rule it suffices to show that the change may be merged, shown already, and that the build is staged, which is assumed." Its first sentence matches `apply announceRule`, which leaves one goal per condition, in order; each later "it suffices" matches an `apply` inside a bullet. [04-03]
3. The emergency step: the sentence is true, but it trades the goal for "there is an emergency", and nothing assumed says there is one. "It suffices to show X" is a choice, and the reader should check that X itself can be shown from what is assumed, not only that X would be enough. [04-04]

**A weak answer:** "(a) merge, (b) deploy rule, (c) merge and deploy. Backward: apply the rules from the end. The emergency step is wrong."

**Why it is weak:** the blanks give names without the facts each step uses; "apply the rules from the end" does not say what is left to show after each step; and the emergency sentence is not wrong, it is a correct step to a goal that cannot be reached, which is the point of the question.

### 04-gate-twin paper rubric
**A complete answer contains these parts.** If one is missing, reread the lesson named in brackets, then rewrite that part.

1. Blank (a): `d ∣ a + b`. Blank (b): "`d ∣ a + b + c`, since a common divisor of `a + b` and `c` divides their sum". Blank (c): "since `d ∣ a + b + c` and `a + b + c > 0`, `d ≤ a + b + c`, because a divisor of a positive number is at most it". The fact used twice is `d ∣ a + b + c`; proving it once before the split means the second half needs one more step instead of three. [04-04]
2. The backward proof of `d ≤ a + b + c`: "It suffices to show `d ∣ a + b + c`. For that, it suffices to show `d ∣ a + b` and `d ∣ c`; the second is assumed. For `d ∣ a + b`, it suffices to show `d ∣ a` and `d ∣ b`; both are assumed." The first sentence matches the `suffices hsum : d ∣ a + b + c by …` line, whose `by` part uses `a + b + c > 0`; the rest matches the line that proves `d ∣ a + b + c` from `hda`, `hdb` and `hdc`. [04-03, 04-04]
3. The step through `e`: the sentence is correct, but `a ∣ e` does not follow from the hypotheses. Numbers: `a = b = c = d = 2`, `e = 1` (any choice that makes the four links true and `a ∣ e` false). The reader should check that X can itself be shown, not only that X would be enough. [04-04]

**A weak answer:** "(a) d divides a + b. Backward: use the sum rule twice. The step through e is wrong because e is not in the chain."

**Why it is weak:** "use the sum rule twice" does not say what is left to show after each step; and "e is not in the chain" is a hunch until a choice of numbers shows the remaining claim can fail.
