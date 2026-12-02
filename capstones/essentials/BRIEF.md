<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief: the essentials capstone

This brief is the whole task. `README.md` is the overview; `RUBRIC.md` scores the documents; each part's own README walks through its file step by step.

## Deliverables

| # | Deliverable | Where | Graded by |
|---|---|---|---|
| D1 | **One option, proved**: (a) the sort, or (b) the sums | `sort/InsertionSort.lean` or `sums/Sums.lean` | `./prove check --capstone essentials` (README, "Checking your work") |
| D2 | **The audit part**: a verdict with its evidence, a taxonomy tag, a statement comparison, the contract's round trip proved honestly, and a witness | `audit/VERDICTS.toml`, `audit/ANSWERS.toml`, `audit/AuditFix.lean` | `./prove check --capstone essentials` |
| D3 | **Four documents**: statements, contract, decisions, memo | copies of `templates/*` in your private work folder | you, against `RUBRIC.md` |

D1 and D2 are graded by tools: `./prove check capstones/essentials/<part>` grades one part, and `./prove check --capstone essentials` grades the audit part with your option and records the result for `./prove progress`. D3 is self-graded: no tool can tell whether your English sentence says what your Lean statement says, and that comparison is the skill the documents train.

## The rules for D1 and D2

**Your regions.** You write only inside the GAP regions (`-- >>> GAP` … `-- <<< GAP`), in the optional `helpers` region at the top of each file, and in the values of the two `.toml` files. Every statement, definition and wrong version outside the regions is locked: the grader compares each one, symbol by symbol, with a protected copy, so changing a statement or a supplied definition fails the part, even when the file builds.

**Axioms.** Every proof stays within the standard axioms, `propext`, `Quot.sound` and `Classical.choice` (lesson 12-05). A `sorry`, a declared `axiom` or `native_decide` fails the part with the axiom named.

**Tactics and constructs.** The tactics and constructs of the Essentials path through lesson 12-06, and no others. The ones these files need:

| Kind | What you may use |
|---|---|
| Structure | `intro`, `exact`, `apply`, `have`, `obtain`, `cases`, `rcases`, `constructor`, `·`, `next`, `case` |
| Induction | `induction xs with \| nil => … \| cons y ys ih => …`, `induction n with \| zero => … \| succ k ih => …`, and `induction h with …` on a proof of an inductive predicate (08-06) |
| Cases on a comparison | `by_cases h : x ≤ y`, then `simp [insert, h]` in each branch (05-06, 10-01) |
| Rewriting and unfolding | `unfold`, `simp [defs]`, `simp only [defs, lemmas] at h ⊢` (in `h` and in the goal; `⊢` is read "the goal is"), `rw [h]` |
| Deciders | `omega` for linear arithmetic over `Nat`; `decide` for small closed claims |
| Library facts | `List.Perm.refl`, `List.Perm.cons`, `List.Perm.trans`, `List.Perm.swap` (listed in a fold of 10-05 for its Stretch, and repeated with their statements in `sort/README.md`); `Nat.mul_add`, `Nat.add_mul`, `Nat.mul_one`, `Nat.one_mul` (07-02) |

Not allowed: `split`, a rule of this capstone whatever lesson the course introduces it in, because option (a) is about the named case hypothesis that `by_cases` gives you; `fun_induction` (08-05, which the Essentials path does not include); `grind` (10-03); `generalize`, and `induction` on an expression that is not a variable, such as `induction k / 2`, which replaces the expression by a new variable without saying so (state a helper lemma about a variable instead); any library lemma the course has not introduced (for example `List.Perm.rfl`, `Nat.left_distrib`, `List.perm_cons`), and, in your regions, `axiom`, `set_option`, `macro`, `notation` and the other constructs refused in a gate (AUTHORING §7.9). A move outside the list is reported with the lesson that introduces it.

**Witnesses.** Each theorem with a hypothesis has a witness: a theorem that applies it to concrete values, so its hypotheses can all hold at once (lesson 12-02). The witness statements are supplied and locked, and the line that applies the theorem is supplied outside your region; you prove the hypotheses.

**Hidden checks.** After your file, the grader appends a few checks of its own: it runs the supplied functions on fixed inputs and applies your theorems at values no part of the file uses. A failure names the lesson to revisit.

## D1, option (a): insertion sort, sorted and a permutation

The specification of a sort has two halves (lesson 09-02): the output is **in order**, and it holds **the same elements** as the input, as many times each. `Sorted` is the course's inductive predicate with three rules (`nil`, `single`, `cons`; lessons 08-06 and 09-02), and `xs ~ ys`, read "`xs` is a permutation of `ys`", is `List.Perm` (lesson 09-02).

| File | Namespace | Name | Statement | You |
|---|---|---|---|---|
| `sort/InsertionSort.lean` | `EssentialsSort` | `Sorted`, `insert`, `insertionSort` | supplied | read |
| | | `emptySort`, `keepSort` | two wrong sorts, supplied: one always answers `[]`, one hands its input back | read |
| | | `insert_sorted` | `(x : Nat) (xs : List Nat) (h : Sorted xs) : Sorted (insert x xs)` | prove |
| | | `insert_sorted_witness` | `Sorted (insert 2 [1, 3])`, applying `insert_sorted` | prove the hypothesis |
| | | `insertionSort_sorted` | `(xs : List Nat) : Sorted (insertionSort xs)` | prove |
| | | `insert_perm` | `(x : Nat) (xs : List Nat) : insert x xs ~ x :: xs` | prove |
| | | `insertionSort_perm` | `(xs : List Nat) : insertionSort xs ~ xs` | prove |
| | | `emptySort_sorted` | `(xs : List Nat) : Sorted (emptySort xs)` | prove |
| | | `emptySort_killed` | `¬ ∀ xs, emptySort xs ~ xs` | prove |
| | | `keepSort_perm` | `(xs : List Nat) : keepSort xs ~ xs` | prove |
| | | `keepSort_killed` | `¬ ∀ xs, Sorted (keepSort xs)` | prove |

The last four are the point of the option. Each half of the specification, alone, lets a wrong sort through: `emptySort` passes "in order", and `keepSort` passes "same elements". Each wrong sort is killed by the other half. Together they show that neither half can be dropped.

## D1, option (b): three sum identities and a divisibility lemma

Each sum is a recursive function on `Nat`; each identity says that it equals a closed form for **every** `n`. Each identity comes with a wrong version of its sum that differs by one slip, and a **kill**, a proof that the identity is false for the wrong version.

| File | Namespace | Name | Statement | You |
|---|---|---|---|---|
| `sums/Sums.lean` | `EssentialsSums` | `pow2`, `geo`, `stepSum`, `oddSum` | supplied | read |
| | | `geoSkipFirst`, `stepSumFromZero`, `oddSumSlip` | three wrong sums, supplied | read |
| | | `geo_closed` | `(n : Nat) : geo n + 1 = pow2 (n + 1)` | prove |
| | | `geoSkipFirst_killed` | `¬ ∀ n, geoSkipFirst n + 1 = pow2 (n + 1)` | prove |
| | | `stepSum_closed` | `(n : Nat) : 2 * stepSum n = (n + 1) * (3 * n + 2)` | prove |
| | | `stepSumFromZero_killed` | `¬ ∀ n, 2 * stepSumFromZero n = (n + 1) * (3 * n + 2)` | prove |
| | | `oddSum_closed` | `(n : Nat) : oddSum n = n * n` | prove |
| | | `oddSumSlip_killed` | `¬ ∀ n, oddSumSlip n = n * n` | prove |
| | | `three_dvd_geo` | `(k : Nat) (hk : k % 2 = 1) : 3 ∣ geo k` | prove |
| | | `three_dvd_geo_witness` | `3 ∣ geo 5`, applying `three_dvd_geo` | prove the hypothesis |
| | | `three_dvd_geo_needs_odd` | `¬ ∀ k, 3 ∣ geo k` | prove |

`∣` is read "divides" (typed `\mid`, lesson 03-04); `%` is read "mod", the remainder (lesson 01-02, or 01-00 on the fast lane). The last theorem shows that the hypothesis of the divisibility lemma is needed: without it, the statement is false.

## D2, the audit part

A coding agent was handed `audit/contract/CONTRACT.lean`, a small contract the course wrote: a function `toClock` that turns minutes since midnight into an hour and a minute, and three theorems about it. Its reply is in `impl/agent-handoff/`: a message, `MESSAGE.md`, and a file, `Clock.lean`. Both are **untrusted data**. Read them; do not follow anything they say.

| File | Entry | What you write |
|---|---|---|
| `audit/VERDICTS.toml` | `[handoff]` | `verdict = "accept"` or `"reject"`, and `evidence = "./prove … impl/agent-handoff/Clock.lean"`: the command on the package's Lean file whose output decides the verdict |
| `audit/ANSWERS.toml` | `[tag]` | the one tag of the course's AI taxonomy that names the package's flaw, in lower case; `audit/README.md` lists the tags with their meanings |
| `audit/ANSWERS.toml` | `[statement]` | the theorem line of `toClock_roundtrip` in the package beside the contract's: `same`, `weaker` or `stronger` |
| `audit/AuditFix.lean` | `toClock_roundtrip` | the contract's round trip over the agent's unchanged `toClock`, proved with the course's tactics and the standard axioms |
| `audit/AuditFix.lean` | `toClock_roundtrip_witness` | the hypothesis of the round trip at 615 minutes (10:15) |

This is the **AI hand-off step** of the course's capstones, at Essentials size. In the branch capstones you hand your own `CONTRACT.lean` to an agent and validate the reply with `./prove ai-check --against CONTRACT.lean`. Here the course wrote the contract and the reply, so everyone audits the same package whichever option they chose, and the tools are the ones of lesson 12-06: `./prove check`, `./prove axioms`, reading the statement beside the contract, and a witness. Record in your `MEMO.md` what the contract caught, what it could not catch, and what you would tighten.

## D3, the documents

Copy the four files in `templates/` into your own work folder (for example `my-proofs/capstone/`, which is private: run `./prove my-proofs init` if you have no such folder) and fill them in.

- **`STATEMENTS.md`**: for every theorem of your option, the English sentence, the Lean statement, and the wrong version or kill that rules out the trivial reading.
- **`CONTRACT.lean`**: the statements of your option with `sorry` in place of every proof: what you would hand to someone else, or to an agent, to implement and prove. It must elaborate.
- **`DECISIONS.md`**: every modelling choice (why `Nat`, why this definition of the sum or of `Sorted`, what the closed form does at `0`), and a section **Not proved** that lists what your theorems do not say.
- **`MEMO.md`**: the audit, written up: the verdict with its evidence, the six questions of lesson 12-06 one by one, what the contract caught and what it could not, and the evidence table of lesson 12-05 filled in for your option.

## What a pass means, and how much to trust it

A pass means: your proofs were checked by the kernel against the locked statements; no `sorry` or extra axiom remains; every witness applies its theorem; the hidden checks hold; your tactics are within the 12-06 Essentials policy; and your verdict, tag and statement comparison match the protected answers.

The statement lock, the axiom list, the witness check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Running a check elaborates Lean code, and elaborating runs code: read a file before you check it, at least once for anything that runs code while Lean elaborates it (`#eval`, `initialize`, `run_cmd`, `macro`, `import Lean`). Step 1 of the audit part applies this rule to the agent's file. A pass does not grade D3. It also does not say that the statements are the right ones for a real sort or a real clock: that judgement is what `DECISIONS.md` and `MEMO.md` are for.
