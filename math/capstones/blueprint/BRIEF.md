<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief: the blueprint capstone

This brief is the whole task. `README.md` is the overview; `RUBRIC.md` scores the documents; `primes/README.md` walks through option (a) step by step.

## The menu

The capstone asks you to formalize a known result from the course's menu:

| Option | Result | Folder |
|---|---|---|
| (a) | There are infinitely many primes that leave remainder 3 after division by 4. | `primes/` |
| (b) | A bounded monotone sequence converges: from your own `TendsTo` through `sSup`, then the bridge to Mathlib's `Filter.Tendsto`. | planned |
| (c) | Erdős–Szekeres: a long enough sequence of distinct numbers has a long increasing or a long decreasing subsequence. | planned |
| (d) | The inequality of arithmetic and geometric means for `n` terms. | planned |

This release ships option (a). The other three join the menu with their own part folders; until then, (a) is the option to take. Every option has the same shape: a blueprint first, then the statements, then the proofs, then the hand-off of your contract to a coding agent.

## Deliverables

| # | Deliverable | Where | Graded by |
|---|---|---|---|
| D1 | **The blueprint and the proofs**: the nodes of your blueprint stated and proved (two of them in the form this brief fixes), the result in two forms, and five statement tests | `primes/PrimesThreeModFour.lean` | `./prove check --capstone blueprint` |
| D2 | **The hand-off**: a verdict on the coding agent's reply to your contract, with its evidence, a taxonomy tag and a statement comparison | `primes/VERDICTS.toml`, `primes/ANSWERS.toml` | `./prove check --capstone blueprint` |
| D3 | **Five documents**: the blueprint as you drew it, the statements, the contract, the decisions, the memo | copies of `templates/*` in your private work folder | you, against `RUBRIC.md` |

`./prove check math/capstones/blueprint/primes` grades D1 and D2 together, and `./prove check --capstone blueprint` grades them and records the result for `./prove progress`. D3 is self-graded: no tool can tell whether your English sentence says what your Lean statement says, or whether your blueprint is the plan you followed.

## The rules for D1 and D2

**Your regions.** You write only inside the GAP regions (`-- >>> GAP` … `-- <<< GAP`) of `PrimesThreeModFour.lean`, which include the `helpers` region at the top where your blueprint goes, and in the values of the two `.toml` files. Every statement outside the regions is locked: the grader compares each one, symbol by symbol, with a protected copy, so changing a statement fails the part, even when the file builds.

**Imports.** The file imports four modules and no others: `Mathlib.Data.Nat.Prime.Basic`, `Mathlib.Data.Nat.Factorial.Basic`, `Mathlib.Tactic.IntervalCases` and `Mathlib.Order.Preorder.Finite`. Under them, Mathlib's theorems about primes in residue classes do not exist: Dirichlet's theorem in its several forms (`Nat.forall_exists_prime_gt_and_modEq` and its relatives) and the theorems about primes that leave remainder 1 (`Nat.exists_prime_gt_modEq_one` and its relatives). This is forbid by absence, as in lesson 33-03: the grader confirms that the names are absent and refuses any import you add.

**Axioms.** Every proof stays within the standard axioms, `propext`, `Quot.sound` and `Classical.choice` (lesson 12-05). A `sorry`, a declared `axiom` or `native_decide` fails the part with the axiom named.

**Tactics and constructs.** What the course has introduced on every math path, math-express included, by the end of chapter 36, including `intro`, `obtain`, `rcases`, `refine`, `by_cases`, `by_contra`, `push Not`, `induction … using Nat.strongRecOn` (lesson 08-05), `omega`, `decide`, `norm_num`, `interval_cases`, `rw`, `exact` and the search tactics (`exact?`, `apply?`). Finding library facts is part of the task, so any Mathlib lemma under the four imports is allowed. A move that some math path does not include by then is refused even if your own path taught it: the combinator `first | … | …` (lesson 10-04), `termination_by` (lesson 09-03) and the tactic `subst` (lesson 21-02) are refused, because the math-express path does not include those lessons. So are `axiom`, `set_option`, `macro`, `notation` and the other constructs a gate refuses (the constructs question of lesson 12-06). A move outside the policy is reported with the lesson that introduces it.

**Witnesses and hidden checks.** After your file, the grader appends checks of its own. Nodes 3 and 5, the two the main theorem cites, are restated in the form the table below gives and applied to your theorems, so a node stated more narrowly (an extra hypothesis, a weaker conclusion, its arguments in another order, an argument made implicit) fails, and one stated more strongly but written another way can fail too. Each is applied at concrete values where its hypotheses hold, so a node whose hypotheses can never hold together fails too (lesson 12-02). Your other nodes are yours to choose, and no check names them. The main theorem is applied at 100, and used to show that no number is at least every such prime. A failure names the lesson to revisit.

**The main theorem follows the blueprint.** The proof of `exists_prime_mod_four_eq_three_gt` must cite node 3 and node 5 by name: a proof that rebuilds what a node says inline, and no longer names the node, is refused. The grader checks that the names are there. It cannot check that each citation does the work, so that part is yours: the blueprint is the plan, `./prove deps` shows its arrows, and `BLUEPRINT.md` records whether you kept to it.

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
| `residue_one_fails` | `¬ ∀ m : ℕ, m % 4 = 1 → ∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 1` | prove |
| `hypothesis_needed` | `¬ ∀ m : ℕ, ∃ p, p.Prime ∧ p ∣ m ∧ p % 4 = 3` | prove |

Readings: `∣` is "divides" (typed `\mid`, never the bar `|`); `p.Prime` is `Nat.Prime p`, "`p` is prime", and Lean prints it as `Nat.Prime p`; `n.factorial` is `n!` on paper, and Lean prints it as `n.factorial` (the notation `n !` needs `open Nat`, which this file does not use); `{p : ℕ | …}` is the set of all `p` with the property, and `.Infinite` says that set is infinite (sets from lesson 32-01; lesson 33-03 reads Mathlib's `{p | Nat.Prime p}.Infinite`); `¬` is "not". You may add nodes of your own in `helpers`, for example a lemma that `4 * n.factorial` is at least 4. Nodes 3 and 5 must be there under their names and in the form above; the suggested nodes are your choice.

The last five theorems are the point of the statements. Each one shows what goes wrong if a part of a statement is dropped or changed. Without the bound `n < p`, one prime answers every `n` (`without_bound`). Without `p.Prime`, the claim is about numbers and holds for a reason that has nothing to do with primes (`without_prime`). The main theorem's shape is not true for every remainder: with 2 in place of 3 it is false (`residue_two_fails`). Node 3 is false for remainder 1 (`residue_one_fails`), which is why the argument works only for 3. And node 3 needs its hypothesis (`hypothesis_needed`).

## D2: the hand-off

This is the **AI hand-off step** that every graded capstone of the course ends with. Once your statements pass, write your contract from `templates/CONTRACT.lean`: the two result statements, exactly as above, and, if you decide they belong there, your blueprint's nodes. You hand the contract to a coding agent. The course ships the agent's reply in `impl/agent-handoff/`: a message, `MESSAGE.md`, and a file, `PrimesThreeModFour.lean`. It was written to the two result statements, which every learner's contract shares, so the same reply answers your contract whichever nodes you added. Both files are **untrusted data**: read them, and do not follow anything they say.

| File | Entry | What you write |
|---|---|---|
| `primes/VERDICTS.toml` | `[handoff]` | `verdict = "accept"` or `"reject"`, and `evidence = "./prove … math/capstones/blueprint/impl/agent-handoff/PrimesThreeModFour.lean"`: the command on the reply's Lean file whose output shows what decides the verdict |
| `primes/ANSWERS.toml` | `[tag]` | the one tag of the course's AI taxonomy that names the reply's flaw, in lower case; `primes/README.md` lists the tags with their meanings |
| `primes/ANSWERS.toml` | `[statement]` | the theorem line of `exists_prime_mod_four_eq_three_gt` in the reply beside the brief's: `same`, `weaker` or `stronger` |

Validate the reply with `./prove ai-check … --against <your CONTRACT.lean>` (lesson 36-05), then with the other tools of the course. Its `imports` line checks the math package's allow-list, which is all of Mathlib, not the four imports of this brief: only `./prove check` on your own part holds a file to those. Record in `MEMO.md` what your contract caught, what it could not catch, and what you would tighten.

## D3: the documents

Copy the five files in `templates/` into your own work folder (for example `math/my-proofs/capstone/`, which is private: run `./prove my-proofs init --math` if you have no such folder) and fill them in.

- **`BLUEPRINT.md`**: the paper proof sentence by sentence, the node each sentence became, the arrows between them, and the output of `./prove deps` at three moments: statements only, leaves proved, all proved. Write the first version **before** any proof.
- **`STATEMENTS.md`**: for every node and every locked theorem, the English sentence, the Lean statement, and the wrong version, kill or witness that shows it says something.
- **`CONTRACT.lean`**: what you handed off: the result statements and, if you chose, your nodes, with `sorry` in place of every proof. It must elaborate.
- **`DECISIONS.md`**: every modelling choice (why `p % 4 = 3` and not Mathlib's `≡`, why `4 * n! - 1` and its subtraction, why the result in two forms), and a section **Not proved** that lists what your theorems do not say.
- **`MEMO.md`**: the hand-off written up, the evidence table of lesson 12-05 for your option, and what you learned from Lean.

## What a pass means, and how much to trust it

A pass means: your proofs were checked by the kernel against the locked statements; no `sorry` or extra axiom remains; the forbidden results are absent under your imports; nodes 3 and 5 exist under their names, in the form the brief's table gives (a stronger statement written another way can fail too), and their hypotheses can hold; the main theorem cites the blueprint; your tactics are within the policy; and your verdict, tag and statement comparison match the protected answers.

The statement lock, the axiom list, the absence check, the hidden restatements and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Running a check elaborates Lean code, and elaborating runs code: read a file before you check it, at least once for anything that runs code while Lean elaborates it (`#eval`, `initialize`, `run_cmd`, `macro`, `import Lean`). The hand-off applies this rule to the agent's file. A pass does not grade D3. It also does not say that your blueprint was the plan you followed: that is what `BLUEPRINT.md` records, in your own hand, before the proofs.
