<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief: the blueprint capstone

This brief is the whole task. `README.md` is the overview; `RUBRIC.md` scores the documents; `primes/README.md` and `monotone/README.md` walk through options (a) and (b) step by step.

## The menu

The capstone asks you to formalize a known result from the course's menu:

| Option | Result | Folder |
|---|---|---|
| (a) | There are infinitely many primes that leave remainder 3 after division by 4. | `primes/` |
| (b) | A bounded monotone sequence converges: from your own `TendsTo` through `sSup`, then the bridge to Mathlib's `Filter.Tendsto`. | `monotone/` |
| (c) | Erdős–Szekeres: a long enough sequence of distinct numbers has a long increasing or a long decreasing subsequence. | planned |
| (d) | The inequality of arithmetic and geometric means for `n` terms. | planned |

This release ships options (a) and (b); take one of them. (c) and (d) join the menu with their own part folders in a later release. Option (a) is elementary number theory with one strong induction; option (b) is real analysis, where the completeness of the real numbers does the work. Every option has the same shape: a blueprint first, then the statements, then the proofs, then the hand-off of your contract to a coding agent.

## Deliverables

| # | Deliverable | Where | Graded by |
|---|---|---|---|
| D1 | **The blueprint and the proofs**: the nodes of your blueprint stated and proved (the ones this brief fixes in its form: two in (a), three in (b)), the result in two forms, and five statement tests | `primes/PrimesThreeModFour.lean` or `monotone/BoundedMonotone.lean` | `./prove check --capstone blueprint` |
| D2 | **The hand-off**: a verdict on the coding agent's reply to your contract, with its evidence, a taxonomy tag and a statement comparison | `VERDICTS.toml` and `ANSWERS.toml` in your option's folder | `./prove check --capstone blueprint` |
| D3 | **Five documents**: the blueprint as you drew it, the statements, the contract, the decisions, the memo | copies of `templates/*` in your private work folder | you, against `RUBRIC.md` |

`./prove check math/capstones/blueprint/primes` (or `…/monotone`) grades D1 and D2 of that option together, and `./prove check --capstone blueprint` grades them and records the result for `./prove progress`. D3 is self-graded: no tool can tell whether your English sentence says what your Lean statement says, or whether your blueprint is the plan you followed.

## The rules for D1 and D2

**Your regions.** You write only inside the GAP regions (`-- >>> GAP` … `-- <<< GAP`) of your option's Lean file, which include the `helpers` region at the top where your blueprint goes, and in the values of the two `.toml` files. Every statement outside the regions is locked, and so is option (b)'s definition of `TendsTo`: the grader compares each one, symbol by symbol, with a protected copy, so changing a statement fails the part, even when the file builds.

**Imports.** Each option's file fixes its imports, and the grader refuses any import you add. Option (a)'s file imports four modules and no others: `Mathlib.Data.Nat.Prime.Basic`, `Mathlib.Data.Nat.Factorial.Basic`, `Mathlib.Tactic.IntervalCases` and `Mathlib.Order.Preorder.Finite`. Under them, Mathlib's theorems about primes in residue classes do not exist: Dirichlet's theorem in its several forms (`Nat.forall_exists_prime_gt_and_modEq` and its relatives) and the theorems about primes that leave remainder 1 (`Nat.exists_prime_gt_modEq_one` and its relatives). Option (b)'s file imports three: `Mathlib.Algebra.Order.Archimedean.Real.Basic` (the real numbers, their order and `sSup`), `Mathlib.Topology.MetricSpace.Pseudo.Defs` (`Filter.Tendsto` and the bridge lemma `Metric.tendsto_atTop`) and `Mathlib.Tactic.Linarith`. Under them, Mathlib's monotone convergence theorems do not exist: `tendsto_atTop_ciSup`, which lesson 35-05 used as a tool, `tendsto_atTop_isLUB` and their relatives, all in a module the list leaves out. This is forbid by absence, as in lesson 33-03: the grader confirms that the names are absent.

**Axioms.** Every proof stays within the standard axioms, `propext`, `Quot.sound` and `Classical.choice` (lesson 12-05). A `sorry`, a declared `axiom` or `native_decide` fails the part with the axiom named.

**Tactics and constructs.** What the course has introduced on every math path, math-express included, by the end of chapter 36, including `intro`, `obtain`, `rcases`, `refine`, `by_cases`, `by_contra`, `push Not`, `induction … using Nat.strongRecOn` (lesson 08-05), well-founded recursion with `termination_by` and `decreasing_by` (lesson 09-03, or 33-02 on math-express), `omega`, `decide`, `norm_num`, `interval_cases`, `linarith`, the cast tactics `push_cast` and `exact_mod_cast` (lesson 31-02), `show`, `split`, `rw`, `exact` and the search tactics (`exact?`, `apply?`). Finding library facts is part of the task, so any Mathlib lemma under the four imports is allowed. A move that some math path does not include by then is refused even if your own path taught it: the combinator `first | … | …` (lesson 10-04, which the math-express path skips) and the tactic `subst` (lesson 21-02, on the software branch, which no math path includes) are refused, and so is `dsimp`, which the course never introduces (`show` writes a goal out instead). So are `axiom`, `set_option`, `macro`, `notation` and the other constructs a gate refuses (the constructs question of lesson 12-06). A move outside the policy is reported with the lesson that introduces it.

**Witnesses and hidden checks.** After your file, the grader appends checks of its own. The nodes this brief fixes, the ones the result cites (nodes 3 and 5 in option (a), nodes 1, 2 and 4 in option (b)), are restated in the form the table below gives and applied to your theorems, so a node stated more narrowly (an extra hypothesis, a weaker conclusion, its arguments in another order, an argument made implicit) fails, and one stated more strongly but written another way can fail too. Each is applied at concrete values where its hypotheses hold, so a node whose hypotheses can never hold together fails too (lesson 12-02). Your other nodes are yours to choose, and no check names them. In option (a) the main theorem is applied at 100, and used to show that no number is at least every such prime; in option (b) both forms of the result are applied to a constant sequence, and node 2 to counting, which has no bound. A failure names the lesson to revisit.

**The result follows the blueprint.** In option (a), the proof of `exists_prime_mod_four_eq_three_gt` must cite node 3 and node 5 by name; in option (b), the proof of `tendsTo_sSup` must cite nodes 1 and 2, and the proof of `tendsto_sSup` must cite `tendsTo_sSup` and node 4: a proof that rebuilds what a node says inline, and no longer names the node, is refused. The grader checks that each name is used, not only written: a name that appears only in an unused `have` does not count as a citation. For example, `have h5 := lt_of_prime_dvd_four_mul_factorial_sub_one` followed by a proof that never mentions `h5` again, and proves the bound another way, is refused. Whether each citation carries the step the blueprint gives it is still yours to keep: the blueprint is the plan, `./prove deps` shows its arrows, and `BLUEPRINT.md` records whether you kept to it.

## D1: option (a), primes that leave remainder 3

**The result.** For every natural number `n` there is a prime `p` with `n < p` and `p % 4 = 3`; equivalently, the set of such primes is infinite. `%` is read "mod", the remainder after division; `p % 4 = 3` says that `p` leaves remainder 3 after division by 4, which a number theorist writes `p ≡ 3 (mod 4)`. The primes 3, 7, 11, 19, 23, 31, 43 and 47 are the first few.

**The paper proof.** It is a standard result of elementary number theory, proved for example in chapter 2 of Hardy and Wright, *An Introduction to the Theory of Numbers*. Euclid's argument (lesson 33-03) builds a number that no small prime divides; this one builds a number that leaves remainder 3, then shows that such a number has a prime factor that leaves remainder 3.

1. Given `n`, let `M = 4 · n! - 1`, where `n!` is `1 · 2 · … · n`. Since `n! ≥ 1`, `M` leaves remainder 3 after division by 4.
2. Every divisor of a number that leaves remainder 3 is odd, since an even divisor would make the number even. An odd number leaves remainder 1 or 3.
3. If `a` leaves remainder 1 and `a · b` leaves remainder 3, then `b` leaves remainder 3: the remainder of a product is the product of the remainders, reduced again. The table shows every case for odd numbers:

   | `×` mod 4 | 1 | 3 |
   |---|---|---|
   | **1** | 1 | 3 |
   | **3** | 3 | 1 |

4. A number `m` that leaves remainder 3 has a prime factor that leaves remainder 3. By strong induction on `m`: `m` is not 1, so its smallest factor above one, `q`, is prime. By sentence 2, `q` leaves remainder 1 or 3. If 3, `q` is the prime. If 1, write `m = q · k`; by sentence 3, `k` leaves remainder 3, and `k < m` because `q ≥ 2`, so `k` has such a prime factor, and it divides `m` too.
5. A prime `p` that divides `4 · n! - 1` is larger than `n`. Otherwise `p ≤ n`, so `p` divides `n!` and `4 · n!`. It would then divide the difference of `4 · n!` and `4 · n! - 1`, which is 1, and no prime divides 1.
6. So sentence 4, applied to `M`, gives a prime that leaves remainder 3, and sentence 5 says it is larger than `n`.

Why does the same argument not give primes that leave remainder 1? Sentence 4 fails for remainder 1: `9 = 3 · 3` leaves remainder 1, and neither of its prime factors does. The primes that leave remainder 1 are infinitely many too, but the proof needs another idea; Dirichlet's theorem, which Mathlib proves with analysis, covers every remainder that shares no factor with the modulus.

**The interface.** One file, `primes/PrimesThreeModFour.lean`, namespace `PrimesThreeModFour`. `ℕ` and `Nat` are the same type. In the "You" column, *state and prove* means you write the Lean statement from the English and the argument order given, in the `helpers` region, under exactly that name; the grader checks it. *Suggested* means the row is one way to plan that sentence of the paper proof: state it under that name, under a name of your own, split it in two or fold it into another node, as your blueprint decides. The grader does not check suggested nodes, and `BLUEPRINT.md` records what you chose.

| Name | Statement | You |
|---|---|---|
| `mod_two_eq_one_of_dvd` | **node 1** (sentence 2): every divisor `d` of a number `m` that leaves remainder 3 after division by 4 is odd, written `d % 2 = 1`. Explicit arguments in this order: `d`, `m`, then `hd : d ∣ m`, then `hm : m % 4 = 3`. | suggested |
| `mod_four_eq_three_of_mul` | **node 2** (sentence 3): if `a` leaves remainder 1 and `a * b` leaves remainder 3, then `b` leaves remainder 3. Explicit: `a`, `b`, then `ha : a % 4 = 1`, then `h : a * b % 4 = 3`. | suggested |
| `exists_prime_dvd_mod_four_eq_three` | **node 3** (sentence 4): a number `m` that leaves remainder 3 has a prime factor `p` that leaves remainder 3. Explicit: `m`, then `hm : m % 4 = 3`. The conclusion has the shape `∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 3`. | state and prove |
| `four_mul_factorial_sub_one_mod_four` | **node 4** (sentence 1): `4 * n.factorial - 1` leaves remainder 3, for every `n`. Explicit: `n`. | suggested |
| `lt_of_prime_dvd_four_mul_factorial_sub_one` | **node 5** (sentence 5): a prime `p` that divides `4 * n.factorial - 1` is larger than `n`. Explicit: `n`, `p`, then `hp : p.Prime`, then `hd : p ∣ 4 * n.factorial - 1`. | state and prove |
| `exists_prime_mod_four_eq_three_gt` | `(n : ℕ) : ∃ p, n < p ∧ p.Prime ∧ p % 4 = 3` (sentence 6, the main theorem) | prove, citing nodes 3 and 5 |
| `infinite_setOfPred_prime_mod_four_eq_three` | `{p : ℕ \| p.Prime ∧ p % 4 = 3}.Infinite` (the bridge to Mathlib's language) | prove, from the main theorem |
| `without_bound` | `∃ p, p.Prime ∧ p % 4 = 3` | prove |
| `without_prime` | `(n : ℕ) : ∃ m, n < m ∧ m % 4 = 3` | prove |
| `residue_two_fails` | `¬ ∀ n : ℕ, ∃ p, n < p ∧ p.Prime ∧ p % 4 = 2` | prove |
| `residue_one_fails` | `¬ ∀ m : ℕ, 1 < m → m % 4 = 1 → ∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 1` | prove |
| `hypothesis_needed` | `¬ ∀ m : ℕ, ∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 3` | prove |

Readings: `∣` is "divides" (typed `\mid`, never the bar `|`); `p.Prime` is `Nat.Prime p`, "`p` is prime", and Lean prints it as `Nat.Prime p`; `n.factorial` is `n!` on paper, and Lean prints it as `n.factorial` (the notation `n !` needs `open Nat`, which this file does not use); `{p : ℕ | …}` is the set of all `p` with the property, and `.Infinite` says that set is infinite (sets from lesson 32-01; lesson 33-03 reads Mathlib's `{p | Nat.Prime p}.Infinite`); `¬` is "not". You may add nodes of your own in `helpers`, for example a lemma that `4 * n.factorial` is at least 4. Nodes 3 and 5 must be there under their names and in the form above; the suggested nodes are your choice.

The last five theorems are the point of the statements. Each one shows what goes wrong if a part of a statement is dropped or changed. Without the bound `n < p`, one prime answers every `n` (`without_bound`). Without `p.Prime`, the claim is about numbers and holds for a reason that has nothing to do with primes (`without_prime`). The main theorem's shape is not true for every remainder: with 2 in place of 3 it is false (`residue_two_fails`). Node 3 is false for remainder 1, even for numbers above 1 (`residue_one_fails`), which is why the argument works only for 3. The bound `1 < m` is what makes that test say something: 1 leaves remainder 1 and has no prime factor at all, so without the bound the claim would fail at 1 for a reason that has nothing to do with remainders, and the obstruction `9 = 3 · 3` would never appear. And node 3 needs its hypothesis (`hypothesis_needed`).

## D1: option (b), a bounded monotone sequence converges

**The result.** A sequence of real numbers `a 0, a 1, a 2, …` that never goes down (`Monotone a`: `m ≤ n` gives `a m ≤ a n`) and is bounded above (`BddAbove (Set.range a)`: some number is at least every term) converges, and its limit is the least upper bound of its terms, `sSup (Set.range a)`. It is stated twice: with the chapter's own definition `TendsTo` (lesson 35-01), which this file fixes, and with Mathlib's `Filter.Tendsto`. Lesson 35-05 used this theorem as a tool; here you prove it.

**The paper proof.** It is the standard proof from the completeness of the real numbers, found in any first course in analysis, for example chapter 2 of Abbott, *Understanding Analysis*.

1. The set of terms is not empty and is bounded above, so it has a least upper bound `L`, which Lean writes `sSup (Set.range a)`. That every such set of reals has one is the completeness of `ℝ`.
2. Every term is at most `L`, because `L` is an upper bound.
3. Let `ε > 0`. `L - ε` is below `L`, so it is not an upper bound, since `L` is the least: some term `a N` is above `L - ε`.
4. For every `n ≥ N`, `a N ≤ a n`, because the sequence never goes down. So `L - ε < a n ≤ L`.
5. A number above `L - ε` and at most `L` is within `ε` of `L`.
6. So every term from `N` on is within `ε` of `L`: `a` tends to `L`.
7. The bridge: the chapter's `TendsTo a L` and Mathlib's `Filter.Tendsto a atTop (nhds L)` say the same thing (lesson 35-04), so the result holds in Mathlib's language too.

Lean adds one twist, the junk value of lesson 31-04. Mathlib defines `sSup` for every set of reals: for a set with no upper bound it is 0. Sentence 3 then still holds, since a sequence with no bound has a term above `0 - ε`, so node 2 below needs no bound among its hypotheses. Sentence 2 does need the bound.

**The interface.** One file, `monotone/BoundedMonotone.lean`, namespace `BoundedMonotone`. The definition `TendsTo` is in the file and locked. The "You" column reads as in option (a).

| Name | Statement | You |
|---|---|---|
| `le_sSup_range` | **node 1** (sentence 2): every term of a sequence bounded above is at most `sSup (Set.range a)`. Explicit, in this order: `a : ℕ → ℝ`, `hbdd : BddAbove (Set.range a)`, `n : ℕ`. Conclusion: `a n ≤ sSup (Set.range a)`. | state and prove |
| `exists_gt_sSup_sub` | **node 2** (sentence 3): for every `ε > 0` some term is above `sSup (Set.range a) - ε`, for every sequence, bounded or not. Explicit: `a : ℕ → ℝ`, `ε : ℝ`, `hε : 0 < ε`. Conclusion: `∃ N, sSup (Set.range a) - ε < a N`. | state and prove |
| `abs_sub_lt_of_lt_of_le` | **node 3** (sentence 5): if `L - ε < x` and `x ≤ L`, then `\|x - L\| < ε`. Explicit: `x L ε : ℝ`, then `h1 : L - ε < x`, then `h2 : x ≤ L`. | suggested |
| `tendsTo_iff_tendsto` | **node 4** (sentence 7): `TendsTo a L ↔ Filter.Tendsto a Filter.atTop (nhds L)`. Explicit: `a : ℕ → ℝ`, `L : ℝ`. | state and prove |
| `tendsTo_sSup` | `(a : ℕ → ℝ) (hmono : Monotone a) (hbdd : BddAbove (Set.range a)) : TendsTo a (sSup (Set.range a))` (sentence 6, the main theorem) | prove, citing nodes 1 and 2 |
| `tendsto_sSup` | the same hypotheses: `Filter.Tendsto a Filter.atTop (nhds (sSup (Set.range a)))` (the result in Mathlib's language) | prove, citing `tendsTo_sSup` and node 4 |
| `without_monotone` | `¬ ∀ a : ℕ → ℝ, BddAbove (Set.range a) → ∃ L, TendsTo a L` | prove |
| `without_bound` | `¬ ∀ a : ℕ → ℝ, Monotone a → ∃ L, TendsTo a L` | prove |
| `bound_on_wrong_side` | `¬ ∀ a : ℕ → ℝ, Antitone a → BddAbove (Set.range a) → ∃ L, TendsTo a L` | prove |
| `not_every_bound` | `¬ ∀ a : ℕ → ℝ, Monotone a → ∀ b ∈ upperBounds (Set.range a), TendsTo a b` | prove |
| `junk_value` | `sSup (Set.range (fun n : ℕ => (n : ℝ))) = 0` | prove |

Readings: `Set.range a` is the set of terms of `a` (lesson 32-03); `BddAbove s` says some number is at least every element of `s`, and `upperBounds s` is the set of those numbers; `sSup s` is the least upper bound of `s` (Mathlib's name; the `s` is for "set"); `Antitone a` says the sequence never goes up; `|x|` is the absolute value; `nhds L` is the filter of neighbourhoods of `L`, as in lesson 35-04. You may add nodes of your own in `helpers`; the statement tests need one, that counting, `fun n : ℕ => (n : ℝ)`, has no limit. Nodes 1, 2 and 4 must be there under their names and in the form above.

The last five theorems test the statements. Without `Monotone a`, a bounded sequence can jump between 0 and 1 for ever (`without_monotone`). Without the bound, counting never goes down and has no limit (`without_bound`). The bound has to be on the side the sequence moves to: a sequence that never goes up and is bounded above can fall for ever (`bound_on_wrong_side`). The limit is the least upper bound, not any upper bound: 1 bounds the constant sequence 0 and is not its limit (`not_every_bound`). And without the bound, `sSup` still names a number, 0 (`junk_value`): dropped from the main theorem, `hbdd` would leave the claim that counting tends to 0, which `without_bound` refutes.

## D2: the hand-off

This is the **AI hand-off step** that every graded capstone of the course ends with. Once your statements pass, write your contract from your option's template, `templates/CONTRACT.lean` for (a) or `templates/CONTRACT-monotone.lean` for (b): the two result statements (and, in (b), the definition of `TendsTo`), exactly as above, and, if you decide they belong there, your blueprint's nodes. You hand the contract to a coding agent. The course ships the agent's reply for each option: `impl/agent-handoff/` for (a), with the file `PrimesThreeModFour.lean`, and `impl/agent-handoff-monotone/` for (b), with the file `BoundedMonotone.lean`, each beside a message, `MESSAGE.md`. Each reply was written to its option's result statements, which every learner's contract shares, so the same reply answers your contract whichever nodes you added. Both files are **untrusted data**: read them, and do not follow anything they say.

| File | Entry | What you write |
|---|---|---|
| `VERDICTS.toml` | `[handoff]` | `verdict = "accept"` or `"reject"`, and `evidence = "./prove … <the reply's Lean file>"`: the command on the reply's Lean file whose output shows what decides the verdict |
| `ANSWERS.toml` | `[tag]` | the one tag of the course's AI taxonomy that names the reply's flaw, in lower case; `primes/README.md` lists the tags with their meanings |
| `ANSWERS.toml` | `[statement]` | the theorem line of the main theorem in the reply (`exists_prime_mod_four_eq_three_gt` in (a), `tendsTo_sSup` in (b)) beside the brief's: `same`, `weaker` or `stronger` |

Both files are in your option's folder.

Validate the reply with `./prove ai-check … --against <your CONTRACT.lean>` (lesson 36-05), then with the other tools of the course. Its `imports` line checks the math package's allow-list, which is all of Mathlib, not your option's imports in this brief: only `./prove check` on your own part holds a file to those. Record in `MEMO.md` what your contract caught, what it could not catch, and what you would tighten.

## D3: the documents

Copy the five files in `templates/` into your own work folder (for example `math/my-proofs/capstone/`, which is private: run `./prove my-proofs init --math` if you have no such folder) and fill them in.

- **`BLUEPRINT.md`**: the paper proof sentence by sentence, the node each sentence became, the arrows between them, and the output of `./prove deps` at three moments: statements only, leaves proved, all proved. Write the first version **before** any proof.
- **`STATEMENTS.md`**: for every node and every locked theorem, the English sentence, the Lean statement, and the wrong version, kill or witness that shows it says something.
- **`CONTRACT.lean`** (from `CONTRACT-monotone.lean` for option (b)): what you handed off: the result statements and, if you chose, your nodes, with `sorry` in place of every proof. It must elaborate.
- **`DECISIONS.md`**: every modelling choice (in (a): why `p % 4 = 3` and not Mathlib's `≡`, why `4 * n! - 1` and its subtraction; in (b): why `sSup (Set.range a)` and not `⨆ n, a n`, why `Monotone` and not `StrictMono`, why node 2 has no bound; in both: why the result in two forms), and a section **Not proved** that lists what your theorems do not say.
- **`MEMO.md`**: the hand-off written up, the evidence table of lesson 12-05 for your option, and what you learned from Lean.

## What a pass means, and how much to trust it

A pass means: your proofs were checked by the kernel against the locked statements; no `sorry` or extra axiom remains; the forbidden results are absent under your imports; the nodes the brief fixes exist under their names, in the form its table gives (a stronger statement written another way can fail too), and their hypotheses can hold; the result cites the blueprint; your tactics are within the policy; and your verdict, tag and statement comparison match the protected answers.

The statement lock, the axiom list, the absence check, the hidden restatements and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Running a check elaborates Lean code, and elaborating runs code: read a file before you check it, at least once for anything that runs code while Lean elaborates it (`#eval`, `initialize`, `run_cmd`, `macro`, `import Lean`). The hand-off applies this rule to the agent's file. A pass does not grade D3. It also does not say that your blueprint was the plan you followed: that is what `BLUEPRINT.md` records, in your own hand, before the proofs.
