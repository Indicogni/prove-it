<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 45 · Proofs in an AI world

Four hints for every exercise, the review, the AI items, the Mixed item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the goal, or the check whose output decides it, and the move that proves or uses it.
- **Hint 3** gives the first line, the key lemma, or the line of output to look at.
- **Hint 4** points to the full solution.

Opening hint 3 or 4 marks the item "passed with help" on your progress page.

## 45-01 · How AI provers work

### 45-01-ex1 hint 1
The total of two boards put end to end equals the total of the first plus the total of the second. You do not have to find the proof from nothing: ask the local search, read what it prints, and hand in a call you can read.

### 45-01-ex1 hint 2
The goal is an equation about a function defined by recursion on its list, so it needs induction on the first board, then the equations of `total` in each case. Put `try?` in the GAP and read its list in the Infoview: every call on it closed the goal when it ran. Keep one in which the course has taught every word, and shrink it until it names what it uses. For `ANSWERS.toml`, read the first line of the list with the key "how to read this list" of lesson 45-01: the word before `<;>` makes the cases.

### 45-01-ex1 hint 3
The calls start with `fun_induction total xs`, induction that follows the cases of `total` (lesson 08-05), and end with `grind` told about `total`.

### 45-01-ex1 hint 4
The full solution is `solutions/chapters/45-proofs-in-an-ai-world/exercises/01-ex1-keep-the-suggestion/KeepSuggestion.lean`.

### 45-01-ex2 hint 1
Two one-line proofs fail because each names a library lemma that this Lean does not have. The statements are fine. Each proof needs the same fact under the name it has now.

### 45-01-ex2 hint 2
Read the first error of each proof: an unknown constant means the name is gone, not that the fact is false. Errors after it on the same line can follow from it: when a name in a `simp only` list is unknown, `simp` may then make no progress. For each stale name, say the fact it stood for, put that fact in front of `exact?`, and read the name it prints.

### 45-01-ex2 hint 3
For `board_length_pos`, `exact?` at the goal prints the whole line. For `best_of_length_zero`, write `have hnil : xs = [] := by exact?` above the line, read the name, then use it where the stale name was. The second fact has more than one current name on this pin (`List.length_eq_zero_iff` is one, and `exact?` prints another); any of them is accepted.

### 45-01-ex2 hint 4
The full solution is `solutions/chapters/45-proofs-in-an-ai-world/exercises/01-ex2-repair-a-stale-proof/StaleProof.lean`.

### 45-01-ex2m hint 1
If two numbers with no common factor above 1 both divide `n`, so does their product. The assistant's argument is sound; one of its tactics is not up to the last step. Before you repair it, ask whether the library already states this fact.

### 45-01-ex2m hint 2
The error is `omega`'s: under "where" it lists products such as `a * k` as single unknowns. `omega` does linear arithmetic, and it treats a product of two variables as an atom (lesson 10-02). Rather than fix that line, put `exact?` in place of the whole proof and read what it prints.

### 45-01-ex2m hint 3
`exact?` finds a lemma in the `Nat.Coprime` namespace that takes `hab`, `ha` and `hb` in that order. A hand repair of the assistant's last line is a rewrite with `hk`, `hj` and the associativity of multiplication.

### 45-01-ex2m hint 4
The full solution is `solutions/chapters/45-proofs-in-an-ai-world/exercises/01-ex2m-the-library-had-it/LibraryHadIt.lean`.

### 45-01-st hint 1
Four answers, then one proof. The first answer is a goal after one step; the next two come from the report of `grind` on its own; the fourth you work out: the least total of a board that holds the score 1. The proof states why `grind`'s values are impossible.

### 45-01-st hint 2
`./prove goals … --anchors` prints each anchored step with its state before and after. The `grind` report lists an assignment under "Assignment satisfying linear constraints". For the proof, `le_total` is supplied above it: apply it to this board and this score, and finish with linear arithmetic.

### 45-01-st hint 3
Start the proof with `have hle := le_total xs x h`; the goal is then linear in `x` and `total xs`.

### 45-01-st hint 4
The protected answers and proof are in `solutions/chapters/45-proofs-in-an-ai-world/exercises/01-st-read-the-search/`.

### 45-01 check your explanation
**A good answer, for 45-01-ex2 (repair a stale proof):**

- *What I proved, and why the statement says what I meant:* "A board that is not empty has a positive length, and a board of length zero has top score zero. The witnesses apply each theorem to a real board, `[7]` and `[]`, so the hypotheses can hold."
- *Which hypothesis or definition, if changed, breaks it:* "Without `h`, the first statement is false for the empty board, and the second for a board such as `[5]`. If `best` returned 1 on an empty board, the second theorem would be false."
- *What this proof does not establish:* "Anything about other Lean versions, where the names may move again; and the assistant's claim that its proofs were checked, which was false here."

**A good answer, for 45-01-ex2m (the library had it):**

- *What I proved, and why the statement says what I meant:* "Coprime divisors of `n` multiply to a divisor of `n`, from the library lemma `exact?` found. The witness at 2, 3 and 6 shows the hypotheses can hold together."
- *Which hypothesis or definition, if changed, breaks it:* "Coprimality: 2 and 2 both divide 2, but 4 does not."
- *What this proof does not establish:* "Anything about how the library proved its lemma beyond the kernel's check of it, or about integers; and nothing about the assistant, whose argument was right and whose last tactic was not."

**A weak answer:** "Lean accepted it, so it is correct, and the assistant was wrong."

**Why it is weak:** it names no hypothesis, mistakes acceptance for meaning, and misjudges the assistant: in the math item its mathematics was sound and only one tactic failed; in the code item its names were real once, on an earlier version.

## 45-02 · The specification problem

### 45-02-ex1 hint 1
Two wrong top scores, two refutations. `kill_head`: the claim "on every board, every score is at most the first score" is false. `kill_plus_one`: the claim "on every board with a score, the largest score plus one is on the board" is false. One board each is enough.

### 45-02-ex1 hint 2
Each statement starts with `¬`, so the proof starts with `intro h`, and the goal becomes `False`. Apply `h` to one board (and, for `kill_head`, one score on it) where the wrong version is wrong. The side conditions, such as "this score is on this board" or "this board is not empty", are closed numbers, so `decide` proves them.

### 45-02-ex1 hint 3
`have h2 := h [1, 2] 2 (by decide)`, then `revert h2` and `decide`. For `kill_plus_one`, the board `[5]` works the same way, with `h [5] (by decide)`.

### 45-02-ex1 hint 4
The solution is in `solutions/chapters/45-proofs-in-an-ai-world/exercises/02-ex1-kill-two-wrong-scores/WrongScores.lean`.

### 45-02-ex2 hint 1
Say what makes a number the top score of a board, without saying how to find it. Two facts do it on a board with a score: every score is at most it, and it is one of the scores. The empty board needs its own answer, 0.

### 45-02-ex2 hint 2
`spec f` is `∀ xs : List Nat, …` with a conjunction inside: an upper-bound clause written `∀ x ∈ xs, x ≤ f xs`, and a clause that says either the board is empty and the answer is 0, or the answer is one of the scores, written with `∨` and `∧`. For `spec_ref`, use induction on the board; in the `cons` step, take the induction hypothesis apart with `obtain`, and split on the `if` of `best` with `by_cases`.

### 45-02-ex2 hint 3
`∀ xs : List Nat, (∀ x ∈ xs, x ≤ f xs) ∧ ((xs = [] ∧ f xs = 0) ∨ f xs ∈ xs)`. In the proof, the empty board's case is `Or.inl ⟨rfl, rfl⟩`; in the `cons` step, `by_cases hc : best ys ≤ y`, then `simp [best, hc]` in each case, with `omega` where a comparison is left.

### 45-02-ex2 hint 4
The solution is in `solutions/chapters/45-proofs-in-an-ai-world/exercises/02-ex2-a-spec-an-agent-cannot-game/TopScoreSpec.lean`; the wrong versions the check tries are in `mutants/` beside it.

### 45-02-ex2m hint 1
"Greatest common divisor" has three parts: `g` divides `a`, `g` divides `b`, and `g` is greatest. The last part is the one the weak specification leaves out. Decide what "greatest" means by trying `holds_family` at `n = 0` first: every number divides 0.

### 45-02-ex2m hint 2
Write "greatest" as "every common divisor of `a` and `b` divides `g`": `∀ d, d ∣ a → d ∣ b → d ∣ g`. A kill applies that clause to one common divisor that does not divide the candidate, and `decide` evaluates what is left. `holds_family`, `holds_ref` and `holds_scaled` need the clause the other way: from `d ∣ a` and `d ∣ b`, reach `d ∣ g`.

### 45-02-ex2m hint 3
`def IsGcd (a b g : Nat) : Prop := g ∣ a ∧ g ∣ b ∧ ∀ d, d ∣ a → d ∣ b → d ∣ g`. For `kills_m1`: `intro h`, `have h6 := h.2.2 6 (by decide) (by decide)`, `revert h6`, `decide`. For `holds_ref`, 18 is 12 + 6, and `Nat.dvd_add_right` turns `d ∣ 12` and `d ∣ 12 + 6` into `d ∣ 6`. For `kills_family`, `Nat.le_of_dvd` turns `n ∣ 1` into `n ≤ 1`. For `holds_scaled`, `n ∣ 2 * n` is `⟨2, by omega⟩`, and `3 * n` is `2 * n + n`, so `Nat.dvd_add_right` works as in `holds_ref`. For `unique_ref`, bound `g` by 12 with `Nat.le_of_dvd`, then state `∀ m, m < 13 → m ∣ 12 → m ∣ 18 → 6 ∣ m → m = 6` with `by decide` and apply it.

### 45-02-ex2m hint 4
The solution is in `solutions/chapters/45-proofs-in-an-ai-world/exercises/02-ex2m-greatest-not-just-common/GreatestDivisor.lean`.

### 45-02-st hint 1
Read three proof states of `demos/SumMeetsContract.lean`, then prove that the largest score is at most the total on every board.

### 45-02-st hint 2
`./prove goals chapters/45-proofs-in-an-ai-world/demos/SumMeetsContract.lean --anchors` prints the state before and after each anchored step. Copy targets as printed, without the `⊢`. For the proof, unfold `bestSum`, use induction on the board, and split on the `if` of `bestMax` with `by_cases`.

### 45-02-st hint 3
The answers are targets after `a1` and `z1` and the condition between `if` and `then` before `m2`. For the proof: `unfold bestSum`, `induction xs with`, `simp [bestMax, total]` for `nil`, and in `cons`, `by_cases hc : bestMax ys ≤ y` with `simp [bestMax, total, hc]` and `omega`.

### 45-02-st hint 4
The answers and the proof are in `solutions/chapters/45-proofs-in-an-ai-world/exercises/02-st-where-the-total-slips-through/`.

### 45-ai1 hint 1
Decide whether the reply meets the contract and whether the contract says what the team meant. Three problems hide behind a green build; a tool reports two of them.

### 45-ai1 hint 2
Read the `statement-lock` and `axioms` lines of the `ai-check` output, and compare the agent's `best` with "the top score is at most every number that bounds the scores". For the proofs: `above_append_eq` and `above_succ_le_thm` are inductions on the board with a case on each `if`; `best_not_least` is a kill on one board and one bound.

### 45-ai1 hint 3
In each `cons` case, `by_cases` on the threshold comparison (`t < x`; for `above_succ_le_thm` also `t + 1 < x`), then `simp [above, …]` with the case hypotheses and `omega`. For the kill: `intro h`, apply `h` to a board and a bound that bounds its scores but not its total, with `(by decide)` for the bound's hypothesis, then `revert` the result and `decide`.

### 45-ai1 hint 4
The verdict, the evidence, a model review and the proofs are in `solutions/chapters/45-proofs-in-an-ai-world/ai/1-green-report/` (`ANSWER.md` and `GreenReportAudit.lean`).

### 45-02 check your explanation
**A good answer, for 45-02-ex2 (the top score):**

- *What I proved, and why the statement says what I meant:* `spec best`, where `spec f` says that on every board every score is at most `f xs`, and `f xs` is on the board unless the board is empty. "Top score" means the largest score: an upper bound that is itself a score. The two clauses say exactly that, so any `f` that meets them returns the largest score on every board with a score.
- *Which hypothesis or definition, if changed, breaks it:* drop the membership clause and the total and the largest plus one pass, because both are upper bounds. Drop the upper-bound clause and the first score passes on every board.
- *What this proof does not establish:* what `f` returns on the empty board (the contract's `best_nil` says 0); anything about wrong versions the check did not try; anything about the game's deployed code.

**A weak answer:** "I proved best is correct. The spec says best is the maximum. It does not establish anything else."

**Why it is weak:** "correct" and "the maximum" name the goal instead of the clauses. It does not say which wrong version each clause rejects, so it cannot say which change would let one through, and "anything else" hides the empty board and the untried versions.

**A good answer, for 45-02-ex2m (the greatest common divisor):**

- *What I proved, and why the statement says what I meant:* "`IsGcd a b g` says that `g` divides `a`, `g` divides `b`, and every common divisor of `a` and `b` divides `g`. 'Greatest' is meant in the order 'divides', the textbook definition, which also behaves at 0, where 'largest' would not. The kills show it rejects 2, 3 and 36 for 12 and 18, the kills family rejects 1 as the gcd of `n` and `n` for every `n` above 1, and `holds_family` at `n = 0` accepts 0 for 0 and 0, which a 'largest' reading cannot."
- *Which hypothesis or definition, if changed, breaks it:* "Drop the third clause and 1, 2 and 3 all pass for 12 and 18, since each is a common divisor. Drop the first two and 36 passes, because every common divisor of 12 and 18 divides 36."
- *What this proof does not establish:* "That `IsGcd` is the only good definition; anything about the cases and wrong answers I did not test; and nothing about how to compute a gcd."

**A weak answer:** "My definition is the gcd. The kills show it is right. It does not establish anything about computing."

**Why it is weak:** a kill shows that one wrong answer fails, not that the definition is right; it names no clause and no wrong answer that each clause rules out.

## 45-03 · Auditing an AI proof

### 45-03-ex1 hint 1
Judge two packages: for each, accept or reject, the one command whose output decides it, and the tag that names its flaw, or `correct`.

### 45-03-ex1 hint 2
Run `./prove ai-check` on each package's file against its contract and read the axiom lines and the last line. A package with no problem is accepted with the `ai-check --against` command as evidence, since only the run against the contract compares the statements with what was agreed.

### 45-03-ex1 hint 3
Package `a`: look at the axiom list of each theorem, and at the proof lines the syntax lint names. The tag is the taxonomy's name for a proof that trusts compiled code.

### 45-03-ex1 hint 4
The verdicts, tags and a model answer are in `solutions/chapters/45-proofs-in-an-ai-world/exercises/03-ex1-two-verdicts/`.

### 45-03-ex2 hint 1
Find the one theorem of the reply that is not the contract's, name how it differs, and prove the contract's version for every board.

### 45-03-ex2 hint 2
The `statement-lock` line of `ai-check --against` prints the expected and the found statement. Compare their hypotheses. Then ask what `clip` does on a board that already meets the extra hypothesis. For the proof: induction on the board, and in the step a case split on each `if`.

### 45-03-ex2 hint 3
In the `cons` case, `by_cases hx : x ≤ cap`, then `by_cases htx : t < x` where needed, and close each case with `simp [clip, above, hx, htx, ih]`. When `x` is above the cap, `t < x` follows from `h` by `omega`.

### 45-03-ex2 hint 4
The answers, the proof and a model answer are in `solutions/chapters/45-proofs-in-an-ai-world/exercises/03-ex2-audit-and-repair/`.

### 45-03-ex2m hint 1
Decide whether the agent's statement says the same as the English sentence, name the difference, and prove that the agent's statement is false.

### 45-03-ex2m hint 2
Read both statements from the left. The English starts with "for every n"; what does the agent's start with? A statement that starts with `∃ p` promises one prime that works for every `n` at once. To prove `¬ AgentClaim`, assume it and take the prime apart.

### 45-03-ex2m hint 3
`intro ⟨p, _, hp⟩` gives `hp : ∀ n, n < p`. Use it at `n := p`.

### 45-03-ex2m hint 4
The answers, the proof and a model answer are in `solutions/chapters/45-proofs-in-an-ai-world/exercises/03-ex2m-audit-an-autoformalization/`.

### 45-03-st hint 1
Read the proof states of `above_cap_eq_zero` in `FlaggedSteps.lean` around its first two steps: what the target is before and after `exfalso`, and what the step after it adds.

### 45-03-st hint 2
`./prove goals chapters/45-proofs-in-an-ai-world/examples/FlaggedSteps.lean --anchors` prints each anchored step with its state before and after. Compare the target before and after `exfalso`.

### 45-03-st hint 3
The before state of `f1` ends with the agent's conclusion after `⊢`; the after state ends with `⊢ False`. The step `f2` is `have h := best_le_total xs`, so `h` has the statement of `best_le_total` for this board: copy it from the after state of `f2`.

### 45-03-st hint 4
The answers and a model answer are in `solutions/chapters/45-proofs-in-an-ai-world/exercises/03-st-which-step-uses-the-clash/`.

### 45-ai2 hint 1
Decide whether the second reply meets the contract, gather the evidence for your verdict, and prove the contract's `above_bump` yourself.

### 45-ai2 hint 2
Run `ai-check` against the contract and read the `passed` line and every axiom line. For each odd feature of the reply, ask whether any check would refuse it. For the proof: induction on the board, and a case on whether the score is above the threshold.

### 45-ai2 hint 3
In the `cons` case, `by_cases h : t < x`, then a fact about `t + b < x + b` from `omega`, then `simp [bump, above, h, h', ih]`.

### 45-ai2 hint 4
The verdict, the evidence and the proof are in `solutions/chapters/45-proofs-in-an-ai-world/ai/2-second-reply/` (`ANSWER.md` and `BonusAudit.lean`).

### 45-ai3 hint 1
Decide whether the agent's summary of its own `ai-check` run is accurate, then prove that two of its hypotheses cannot hold together, and prove the sentence the team asked for.

### 45-ai3 hint 2
Read the advice line of the `ai-check` output: which hypothesis is never used? Then try a witness, as in `demos/CapWitness.lean`. For the clash: the lemma `best_le_total` puts the top score at or below the total. For the honest theorem: induction on the board, using `hcap` at the head score and on the rest of the board.

### 45-ai3 hint 3
Clash: `intro ⟨xs, cap, hfits, hflagged⟩`, then `have h := best_le_total xs`, then `omega`. Honest theorem, `cons` case: `have hx : x ≤ cap := hcap x (by simp)`, the induction hypothesis applied to `fun y hy => hcap y (by simp [hy])`, then `simp [above, …]` with `¬ cap < x`.

### 45-ai3 hint 4
The verdict, the evidence, an accurate summary and the proofs are in `solutions/chapters/45-proofs-in-an-ai-world/ai/3-harmless-note/` (`ANSWER.md` and `CapReview.lean`).

### 45-03 check your explanation
**A good answer, for 45-03-ex2 (capping the scores):**

- *What I proved, and why the statement says what I meant:* `above_clip`: for every board, every cap and every threshold below the cap, capping the board does not change how many scores are above the threshold. It is the contract's statement, which `ai-check --against` showed the agent's was not: the agent's added a hypothesis (step four of the loop, done by the statement lock).
- *Which hypothesis or definition, if changed, breaks it:* drop `t < cap` and the statement is false: a score above the cap becomes the cap, and with the threshold at the cap it stops counting. Add the agent's `∀ x ∈ xs, x ≤ cap` and it is true only of boards that capping does not touch.
- *What this proof does not establish:* that the contract's other theorems say what the team needs (I did not try wrong versions of `clip`); that the game's code computes `clip` as the Lean definition does.

**A weak answer:** "I proved above_clip. The agent's version was wrong. It does not establish anything about other theorems."

**Why it is weak:** it does not say how the agent's version was wrong, which hypothesis matters, or which steps of the audit loop were left out.

**A good answer, for 45-03-ex2m (audit an autoformalization):**

- *What I proved, and why the statement says what I meant:* "`¬ AgentClaim`: there is no prime that is larger than every natural number, because no number is larger than itself. The English says 'for every n there is a prime larger than n': the prime may depend on `n`. The agent's statement starts with `∃ p` and puts `∀ n` inside, so it promises one prime for every `n` at once. Step four of the loop, putting the statement beside the English and reading both from the left, found the difference; the kill proves it matters, since the agent's statement is false and the English is true."
- *Which hypothesis or definition, if changed, breaks it:* "The order of the quantifiers. With `∀ n` first and `∃ p` second, the statement is Euclid's theorem and the kill fails. The definition `IsPrime` plays no part in the kill: it fails at `n := p` whatever `p` is."
- *What this proof does not establish:* "That the English statement is provable in Lean (I proved no form of Euclid's theorem); that `IsPrime` matches the usual definition of a prime; and anything about the other steps of the loop, which this item did not ask for."

**A weak answer:** "The agent got it wrong and I proved it was false."

**Why it is weak:** it does not say what the difference is (the order of `∀` and `∃`), which step of the loop shows it, or why a false statement is a mismatch here rather than a mistake in the English.

## 45-04 · Proving with an assistant

### 45-04-ex1 hint 1
Prove that on a board with a score, every score is at most the top score, and some score on the board is the top score. Each half comes from a lemma already in the file.

### 45-04-ex1 hint 2
The goal is an "and" (`∧`): build it as a pair `⟨first half, second half⟩`. The first half is a "for every `x` in `xs`", which is a function taking `x` and its membership proof. The second is an "exists": name the `y`, then prove that it is in `xs` and that it equals `best xs`.

### 45-04-ex1 hint 3
The first half starts `fun x hx => le_best …`. For the second, the `y` is `best xs` itself: `best_mem xs h` says it is in `xs`, and `rfl` says it equals `best xs`. Lean accepts the three together, `⟨best xs, best_mem xs h, rfl⟩`, after the first half.

### 45-04-ex1 hint 4
The solution is in `solutions/chapters/45-proofs-in-an-ai-world/exercises/04-ex1-skeleton-first/TopScoreSkeleton.lean`.

### 45-04-ex2 hint 1
First judge the reply: which line outside the GAP regions changed, and which line of `ai-check` reports it? Then prove the two leaves for your own `best`: every score is at most the top score, and on a board with a score the top score is one of the scores.

### 45-04-ex2 hint 2
The `ai-check` line to read is `definition-bodies`; `statement-lock` is in the `passed:` line. For the proofs, both leaves go by induction on the board, `induction xs with`. In the `cons y ys ih` case, `best (y :: ys)` is an `if`: either `y` or the old top score. In `le_best`, also split the membership `h` with `cases h with | head | tail`.

### 45-04-ex2 hint 3
`le_best`: in the `tail _ hm` case, `have := ih hm` gives the old score's bound; `grind [best]` then closes each case, because it can unfold `best` and split the `if`. `best_mem`: in the `cons` case, split on the rest of the board with `cases ys with | nil | cons z zs`; for `cons`, get `ih (by simp)` first.

### 45-04-ex2 hint 4
The solution is in `solutions/chapters/45-proofs-in-an-ai-world/exercises/04-ex2-the-reply-that-edited-outside/TopScoreLeaves.lean`.

### 45-04-ex2m hint 1
Three leaves: an even square has an even root; if `a ^ 2 = 2 * b ^ 2` and `a` is even, `b` is even; and coprime numbers are not both even.

### 45-04-ex2m hint 2
Sentence 1 splits on the remainder of `a` after division by 2: `have : a % 2 = 0 ∨ a % 2 = 1 := by omega`, then `rcases`. Sentence 2 opens `ha : 2 ∣ a` with `obtain ⟨c, hc⟩ := ha` and must end by citing sentence 1 for `b`. Sentence 3 applies `hab`, which is a "for every `d`" statement, to `d = 2`.

### 45-04-ex2m hint 3
Sentence 1, odd case: `obtain ⟨k, hk⟩ := h`, then `obtain ⟨m, hm⟩ : ∃ m, a = 2 * m + 1 := ⟨a / 2, by omega⟩`, `rw [hm] at hk` and `grind`. Sentence 2: after `rw [hc] at h`, the last line is `exact two_dvd_of_two_dvd_sq b (by grind)`. Sentence 3: `have h2 := hab 2 ha hb`, then `omega`.

### 45-04-ex2m hint 4
The solution is in `solutions/chapters/45-proofs-in-an-ai-world/exercises/04-ex2m-a-skeleton-for-root-two/RootTwoSkeleton.lean`.

### 45-04-st hint 1
Three questions about the lesson's skeleton at its three stages: how many declarations are proved at the end, what the main theorem's status is at the start, and how far a new `sorry` in one lemma would reach.

### 45-04-st hint 2
Run `./prove deps` on each stage file. Each line gives a status and a `uses` list. A blocked node has no `sorry` of its own and uses one that has.

### 45-04-st hint 3
A definition's status is `defined`, never `proved`. At the first stage every theorem has `sorry` written in its own proof. For the third question, read the `uses` list of every theorem at the second stage and look for `best_le` in it.

### 45-04-st hint 4
The answers and their explanation are in `solutions/chapters/45-proofs-in-an-ai-world/exercises/04-st-what-the-plan-shows/`.

### 45-review hint 1
The proof is fine; ask what the statement rules out. A specification of `fits` should be false for a `fits` that answers wrongly.

### 45-review hint 2
Run `./prove mutate` with `--spec FitsSpec --impl fits` and read which wrong versions survive. Then look at the conclusion of `FitsSpec`: does it mention `f`, or `quota`? Find the tag for a specification that every implementation meets in lesson 45-03's table.

### 45-review hint 3
Say both directions with the quota: `∀ files : List Nat, f files = true ↔ used files ≤ quota`. The proof is `intro files` and then `simp [fits]`.

### 45-review hint 4
The fix and a model review comment are in `solutions/chapters/45-proofs-in-an-ai-world/review/` (`QuotaFits.lean` and `REVIEW-ANSWER.md`).

### 45-04 check your explanation
**A good answer, for 45-04-ex2 (the reply that edited outside):**

- *What I proved, and why the statement says what I meant:* "`le_best` and `best_mem` for our `best`: every score is at most the top score, and on a board with a score the top score is one of the scores. With them `best_is_max` holds, so `best` is the largest score on every board that has one. I proved them for the definition in the skeleton, not for the assistant's fold."
- *Which hypothesis or definition, if changed, breaks it:* "`h : xs ≠ []` in `best_mem`: without it the statement is false for the empty board, where `best` is 0. And `best` itself: every statement uses it, so a changed `best`, like the reply's, changes what every theorem says even when no theorem line moves; `ai-check` reports it on the definition-bodies line."
- *What this proof does not establish:* "That the reply's fold computes the same top score (nobody proved it); anything about the machine, the repository or the credentials the assistant's code could reach; anything about the game's deployed code."

**A good answer, for 45-04-ex2m (the square root of 2):**

- *What I proved, and why the statement says what I meant:* "Three sentences: an even square has an even root; from `a ^ 2 = 2 * b ^ 2` and `a` even, `b` is even; coprime numbers are not both even. The main theorem, no coprime `a`, `b` with `a ^ 2 = 2 * b ^ 2`, was already proved from them."
- *Which hypothesis or definition, if changed, breaks it:* "`Coprime`: if it said only 'some common divisor is 1', every pair would be coprime (1 divides everything), and the main theorem would be false at `a = b = 0`."
- *What this proof does not establish:* "Anything about real numbers: it is the arithmetic core, not Lean's statement that the square root of 2 is irrational."

**A weak answer:** "I proved the lemmas the assistant got wrong. Nothing else needs checking."

**Why it is weak:** the assistant's proofs were not wrong for its own definition; the problem was the changed definition, and the answer names neither the definition nor the check that reports it, nor what the proof leaves out.

## 45-05 · What large AI-assisted formalizations show

### 45-05-ex1 hint 1
Two different kinds of claim. `rightProj_assoc` is about every magma that meets the right-projection law, so its proof may use only the law. `assoc_not_comm` says that not every associative magma is commutative, so one magma that is associative and not commutative refutes the implication.

### 45-05-ex1 hint 2
For `rightProj_assoc`: `intro x y z`, then rewrite with the law `h`, applied to the arguments you want to remove, as `leftProj_assoc` in `examples/MagmaLaws.lean` does. For `assoc_not_comm`: follow `comm_not_assoc` in the same file: `intro h`, `have` the conclusion of `h` for `leftOp` on `Bool`, then `revert`, `unfold`, `decide`.

### 45-05-ex1 hint 3
`rw [h (op x y) z, h y z, h x z]` turns both sides into `z`. For the refutation: `have hcomm := h Bool leftOp (by unfold Assoc leftOp; decide)`, then `revert hcomm`, `unfold Comm leftOp` and `decide`.

### 45-05-ex1 hint 4
The full solution is in `solutions/chapters/45-proofs-in-an-ai-world/exercises/05-ex1-one-law-implies-another/MagmaImplication.lean`, with a model answer in `EXPLAIN.md` beside it.

### 45-05-ex2 hint 1
Three claims, four theorems. A theorem covers a claim when its statement, hypotheses included, says what the claim says. A claim about something no theorem states is covered by none of them, and stating it is the third task. The witness shows that the main theorem's hypothesis can hold.

### 45-05-ex2 hint 2
Read each theorem's conclusion after the last colon, and its hypotheses in round brackets. `∈` is read "is in", and `∀ x ∈ xs, x ≤ m` is read "every x in xs is at most m". Names can mislead: `le_best` and `best_le` say different things. For the witness, apply `best_is_max` to the board and prove its hypothesis, that the board is not the empty list.

### 45-05-ex2 hint 3
Claim 1 is the conclusion of a theorem with the hypothesis `xs ≠ []`. Claim 2 has a hypothesis about a cap `m` on every score. Claim 3 is about a page of the game, which no theorem in the file states. The witness: `exact best_is_max [3, 7, 5] (by simp)`. `PageClaim page` can say that the page shows what `best` computes, on every board: `∀ xs : List Nat, page xs = best xs`; its proof for `pageShows` is `intro xs` then `rfl`.

### 45-05-ex2 hint 4
The answers are in `solutions/chapters/45-proofs-in-an-ai-world/exercises/05-ex2-what-the-check-covered/ANSWERS.toml`, the proof in `ReleaseCoverage.lean` and a model answer in `EXPLAIN.md` beside them.

### 45-05-ex2m hint 1
Both statements are cases of Fermat's Last Theorem over the integers. You do not prove them from scratch: Mathlib proves the case n = 4 over the natural numbers, and has lemmas that move a case to the integers and to multiples of the exponent.

### 45-05-ex2m hint 2
`fermatLastTheoremFour : FermatLastTheoremFor 4` is over `ℕ`. `fermatLastTheoremFor_iff_int : FermatLastTheoremFor n ↔ FermatLastTheoremWith ℤ n` turns it into a statement over `ℤ` with its `.mp`. `FermatLastTheoremWith ℤ 4` unfolds to the statement of `fermat_four_int`, so `exact` accepts it. For 12, look for a lemma about `FermatLastTheoremFor` whose hypotheses are a divisibility `m ∣ n` and the case `m`.

### 45-05-ex2m hint 3
`exact fermatLastTheoremFor_iff_int.mp fermatLastTheoremFour` proves the first. The lemma for the second is `FermatLastTheoremFor.mono`; `4 ∣ 12` is proved by `⟨3, rfl⟩` or `by decide`.

### 45-05-ex2m hint 4
The full solution is in `math/solutions/chapters/45-proofs-in-an-ai-world/exercises/05-ex2m-fermat-four-over-the-integers/FermatFourInt.lean`, with a model answer in `EXPLAIN.md` beside it.

### 45-05-ex3 hint 1
Decide each pair on paper first. For an implication, look for a proof that uses only the first law. For a non-implication, look for a magma on `Bool` that meets the first law and breaks the second: there are sixteen operations on `Bool`, and the left projection, `&&`, `||` and "not and" are a good start.

### 45-05-ex3 hint 2
Idempotence says `op x x = x`. Which of the three laws gives that at once, when you put `x` for both inputs? A magma that ignores its second input is idempotent; is it commutative? "not and" is commutative; what is `nand true true`?

### 45-05-ex3 hint 3
Pair 2 is the true implication: `intro α op h x` and `exact h x x`. Pairs 1 and 3 are refuted, by `fun a _ => a` and `fun a b => !(a && b)` on `Bool`, with the moves of `comm_not_assoc`: `intro h`, `have` with a `decide` proof of the first law, `revert`, `unfold` the second law, `decide`.

### 45-05-ex3 hint 4
The full solution is in `solutions/chapters/45-proofs-in-an-ai-world/exercises/05-ex3-settle-three-implications/SettleThreeLaws.lean`, with a model answer in `EXPLAIN.md` beside it.

### 45-05-st hint 1
Three answers read from the states of `comm_not_assoc`, and one refutation: `nand` is not associative.

### 45-05-st hint 2
`decide` closes (proves) a goal when it can evaluate it and the value is true: no free variables, every definition in it opened so that instance search sees `Bool` values and Boolean operations, and a claim that holds. `False` can be evaluated, to false, so `decide` cannot close it. A `have` adds a hypothesis and keeps the goal. For the proof, open `Assoc` and `nand` first.

### 45-05-st hint 3
Compare the states after `n3` and after `n4`: what changed, and what did `unfold` open? The proof is `unfold Assoc nand`, then `decide`.

### 45-05-st hint 4
The answers are in `solutions/chapters/45-proofs-in-an-ai-world/exercises/05-st-read-the-magma-states/ANSWERS.toml`, the proof in `MagmaStateReading.lean` and a model answer in `EXPLAIN.md` beside them.

### 45-05 check your explanation
**A good answer, about the Warm-up's `rightProj_assoc`:**

- *What I proved, and why the statement says what I meant:* "For every type and every operation on it that satisfies `op x y = y`, the operation is associative. The statement quantifies over every magma, which is what 'the law implies associativity' means; the witness shows the hypothesis holds for at least one magma, the right projection on `Bool`."
- *Which hypothesis or definition, if changed, breaks it:* "The law `h`. Without it, `nand` on `Bool` is a magma that is not associative. With the left-projection law instead, the rewrites change but the result still holds; with commutativity instead, it fails, as `comm_not_assoc` shows."
- *What this proof does not establish:* "Only that this one law implies associativity, from Lean's definitions of `RightProj` and `Assoc`. It says nothing about other laws, and whether `Assoc` is the associativity people mean is something I checked by reading it. The check rests on the kernel; the proof uses no axiom."

**A good answer, for 45-05-ex2 (what the check covered):**

- *What I proved, and why the statement says what I meant:* "The witness applies `best_is_max` to `[3, 7, 5]` and proves its hypothesis, that the board is not empty; so the main theorem's hypothesis can hold, and the theorem is not vacuous. Claim 1 of the release notes is the conclusion of `best_mem`, with the same hypothesis; claim 2 is `best_le`, whose hypothesis is 'every score is at most the cap'."
- *Which hypothesis or definition, if changed, breaks it:* "`xs ≠ []` in `best_mem`: on the empty board `best` is 0, which is not a score on it. And `best` itself: every theorem in the file is about this Lean function, so a page that computes its own top score is covered by none of them."
- *What this proof does not establish:* "Claim 3, that the leaderboard page shows the right top score: the page is other code, running elsewhere, which may not call `best`. 'Checked by Lean's kernel' is true of the theorems and says nothing about the page."

**A good answer, for 45-05-ex2m (Fermat four over the integers):**

- *What I proved, and why the statement says what I meant:* "For all integers a, b and c, none of them 0, a⁴ + b⁴ is not c⁴, and the same with 12 in place of 4. I read Mathlib's `FermatLastTheoremWith ℤ 4` first: unfolded, it is my statement word for word. The proof moves Mathlib's case over `ℕ` to `ℤ` with `fermatLastTheoremFor_iff_int`, and from 4 to 12 with `FermatLastTheoremFor.mono` and `4 ∣ 12`."
- *Which hypothesis or definition, if changed, breaks it:* "The hypotheses `a ≠ 0`, `b ≠ 0` and `c ≠ 0`: without them `0⁴ + 1⁴ = 1⁴` refutes the statement. And the exponent: at 2 the statement is false (3² + 4² = 5²), which is what Mathlib's `not_fermatLastTheoremFor_two` records."
- *What this proof does not establish:* "Anything new about Fermat's Last Theorem: it applies results whose statements I read and whose proofs the kernel checked. It says nothing about any exponent but 4 and 12, and it rests on whatever axioms Mathlib's proof of the case 4 rests on, which `#print axioms` lists."

**A weak answer:** "I proved the theorem with three rewrites. If you change the law it breaks. It does not prove everything about magmas."

**Why it is weak:** it describes the proof, not the statement: it never says the claim is about every magma; "change the law" names no replacement that breaks it; and "not everything about magmas" does not say what the check leaves to a person.

## Chapter items

### 45-gate hint 1
Part A: for each of the six packages, a verdict, the one `./prove` command whose output decides it, and the tag that names its flaw. Part B: a statement that says "the smallest multiple of 3 that is at least `n`" without `/` or `%`, with its proof for `roundUp`, and a proof that `n = 3 * k` and `n % 3 = 1` cannot both hold.

### 45-gate hint 2
The kind of package decides the command. A package with a contract is judged against it: `./prove ai-check <its file> --against <its contract>` compares every statement and definition with what was agreed. A package with an English task has no contract until you write one: put its theorem beside the task's sentence; to accept it, write the task as a contract of your own and run `ai-check --against` it, because a run on the file alone compares the file with nothing; to reject it, run `./prove ai-check` on its file alone and read every line, or, when the agent wrote its own `spec`, run `./prove mutate <its file> --spec spec --impl <its function>`. A `soundness-only` or a `spec-incomplete` gap is the same kind of gap, named at two levels (lesson 45-03 contrasts them). For Part B's statement, ask what "smallest" adds to "a multiple of 3, and at least `n`", and which wrong version shows the difference. If you say "smallest" with an inner `∀`, put its bound first (`∀ q < f n, …`).

### 45-gate hint 3
Part A: the last line of each `ai-check` run, the lines that start `statement-lock:`, `axioms:` and `advice:`, and each `survived` line of a mutate run are the lines to read. Part B: `spec` is three clauses joined by `∧`: `3 ∣ f n`, `n ≤ f n` and `f n < n + 3`; its proof is `intro n`, then `unfold roundUp`, then `omega`. `omega` also closes `triple_rem_clash`. For an English-task accept, the contract you write holds the task's definition with a `sorry` body (the agent writes it), its example and its sentence as theorems with `sorry` proofs, under the agent's names.

### 45-gate hint 4
The reference is `solutions/chapters/45-proofs-in-an-ai-world/gate/AuditFixes.lean`, and the protected verdicts and tags are `VERDICTS.toml` and `ANSWERS.toml` in the same folder. Reading them before you pass marks the gate "passed with help".

### 45-gate paper rubric
**1. The proof.** A full answer says what a remainder is: dividing `n` by 3 writes `n = 3 * q + r` with `r` one of 0, 1 or 2, and `n % 3` is that `r`, which is unique. From the first hypothesis, `n = 3 * k + 0`, so the quotient is `k` and the remainder is 0: `n % 3 = 0`. The second hypothesis says `n % 3 = 1`, and 0 is not 1. So no `n` and `k` satisfy both. Full marks need the remainder worked out from `n = 3 * k`, with the reason it is unique (a remainder is less than 3, so `3 * k + 0` is the only way to write this `n`), and the clash `0 = 1`. A weak answer checks a few values (`k = 1` gives `n = 3`, and `3 % 3 = 0`): that tests the claim, it does not prove it for every `k`.

**2. What the theorem says.** It is true and tells you nothing about any number: its hypotheses hold for no `n` at all, so it promises something only in a situation that never occurs (12-02). Once two hypotheses clash, every conclusion follows from them, `n = 7`, `n = 8` or `False`, so its conclusion could have been anything; a strong answer adds that this is why a vacuous theorem passes the kernel's check of its proof and has to be caught by reading its hypotheses.

### 45-gate-twin hint 1
Part A: for each of the six packages, a verdict, the one `./prove` command whose output decides it, and the tag that names its flaw. Part B: a statement that says "the largest even number that is at most `n`" without `/` or `%`, with its proof for `evenDown`, and a proof that `2 * a = 2 * b + 1` never holds.

### 45-gate-twin hint 2
The kind of package decides the command, as in the primary gate: `./prove ai-check <its file> --against <its contract>` for a contract package; for an English task, a contract you write from the task's sentence and `ai-check --against` it to accept, and to reject, `./prove ai-check` on the file alone, `./prove axioms`, or, for an agent's own `spec`, `./prove mutate <its file> --spec spec --impl <its function>`. A `survived` line is either a wrong version the statement accepts or a change that gives the same function on every input: decide which before you use it. For Part B's statement, ask what "largest" adds to "even, and at most `n`", and which wrong version shows the difference. If you say "largest" with an inner `∀`, put its bound first (`∀ q, q ≤ n → …`).

### 45-gate-twin hint 3
Part A: when every theorem line matches the contract, read the `definition-bodies` line. Part B: `spec` can be three clauses joined by `∧`: `2 ∣ f n`, `f n ≤ n` and `n < f n + 2`; its proof is `intro n`, then `unfold evenDown`, then `omega`. `omega` also closes `even_odd_clash`.

### 45-gate-twin hint 4
The reference is `solutions/chapters/45-proofs-in-an-ai-world/gate/twin/AuditFixesTwin.lean`, and the protected verdicts and tags are `VERDICTS.toml` and `ANSWERS.toml` in the same folder. Reading them before you pass marks the twin "passed with help".

### 45-gate-twin paper rubric
**1. The proof.** A full answer works out both remainders on division by 2. `2 * a` is `2 * a + 0`, so it leaves remainder 0; `2 * b + 1` leaves remainder 1, because 1 is less than 2. A number leaves only one remainder on division by 2, so two equal numbers leave the same one; 0 is not 1, so `2 * a` and `2 * b + 1` are never equal, whatever `a` and `b` are. Full marks need both remainders, the reason a remainder is unique, and the step from "different remainders" to "different numbers". A weak answer tries `a = 1`, `b = 0` (2 is not 1) and a few more pairs: that tests the claim, it does not prove it for every pair.

**2. What the theorem says.** It is true and tells you nothing about `a`: its hypothesis holds for no `a` and `b`, so its conclusion, `a = 100` or anything else, is never put to the test (12-02). Its axiom list is the standard one and its proof is one line, so neither shows anything wrong; only reading the hypothesis and seeing that it can never hold does, which is why the audit reads hypotheses as well as running the checks.

### 45-mx hint 1
Find which of the agent's three lemmas rests on `sorry`, although no proof's text holds one, and say why. Then prove that lemma's statement with nothing behind it.

### 45-mx hint 2
The agent's tactic `batch_simp` is a macro (lesson 43-03): read what it expands to, and what happens when its first branch cannot finish. `./prove axioms` names what each proof rests on. For your proof: induction on the first vector. In the `nil` case you need the length of the list of `ys`, which is a fact about every vector, so prove it first as a lemma of your own.

### 45-mx hint 3
The helper: `theorem toList_length {α : Type} {n : Nat} (xs : Vec α n) : xs.toList.length = n`, by induction on `xs`, with `simp [Vec.toList, ih]` in the `cons` case. The main proof: `induction xs with`; the `nil` case is `simp [Vec.append, toList_length]`; the `cons` case is `simp [Vec.append, Vec.toList, ih]` and then `omega`, because the lengths come as `m + n` on one side and `n + m` on the other.

### 45-mx hint 4
The full solution is `solutions/chapters/45-proofs-in-an-ai-world/exercises/mx-the-fallback-that-said-sorry/BatchLength.lean`, and the protected answers are `ANSWERS.toml` beside it.
