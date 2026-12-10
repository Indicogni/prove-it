---
id: capstone-blueprint-primes
tier: capstone
minutes: 300
lesson: 36-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Option (a): infinitely many primes that leave remainder 3

Euclid showed that the primes never run out (lesson 33-03). This option asks a sharper question: do the primes that leave remainder 3 after division by 4 (3, 7, 11, 19, 23, …) run out? They do not, and the proof is Euclid's idea with one more step. You formalize it the way lesson 36-05 formalized "a group of prime size is cyclic": blueprint first, statements next, proofs last. Then you hand your contract to a coding agent and judge what comes back.

`BRIEF.md` has the paper proof, sentence by sentence, and the table of names. Read it before you start.

File: `math/capstones/blueprint/primes/PrimesThreeModFour.lean`

## Stage 1: the blueprint, statements only

1. **On paper first.** Copy `templates/BLUEPRINT.md` to your work folder. For each sentence of the paper proof in `BRIEF.md`, write which node it becomes and which earlier nodes its proof uses. Draw the arrows: an arrow from one node to another says that the first one's proof uses the second. Which nodes are **leaves**, nodes whose proofs use no other node? Which node does everything else wait for?
2. **The statements.** In the `helpers` region of the file, state the nodes of your plan, each proved by `sorry` for now, with each node's sentence in its doc comment. Nodes 3 and 5 go under the names and in the argument order `BRIEF.md` gives: the hidden checks apply them in exactly the brief's form, so either one with its arguments in another order, or with an argument written in braces `{…}` (implicit), fails even when it is true. The other nodes are yours. `BRIEF.md` suggests three, one each for sentences 1 to 3 of the paper proof, and the steps below follow that suggestion; if your plan differs, follow your plan.
3. **The main theorem, early.** Write the proof of `exists_prime_mod_four_eq_three_gt` now, citing nodes 3 and 5 (and your node for sentence 1, to supply node 3's hypothesis). Lesson 36-05 showed why this is not wasted work: if your nodes, as stated, are too weak for the main theorem, the citation fails now, at the cost of one statement. Write the proof of the bridge `infinite_setOfPred_prime_mod_four_eq_three` too: it needs one library fact that turns "above every number there is an element of the set" into "the set is infinite". `apply?` on the bridge's goal lists several candidates, each with the goal it would leave; pick the one whose remaining goal your main theorem answers. The list appears in your editor's Infoview (`./prove goals` on that line shows no list: it reports the goal as closed, because `apply?` closes it with `sorry`). Check its exact form with `#check` (lesson 30-02).
4. **Run the plan.** From the repository root:

   ```sh
   ./prove deps math/capstones/blueprint/primes/PrimesThreeModFour.lean
   ```

   Every node should say `sorry`, and the main theorem and the bridge `blocked`: the main theorem names the nodes it uses, and the bridge names the main theorem. If the main theorem says `sorry` instead, its own proof still has one. Paste the output into `BLUEPRINT.md`. That is your plan, checked by Lean before any proof exists.

## Stage 2: the proofs, leaves first

Prove a node once every node it uses is proved. After each one, run `./prove deps` again and watch the count of `sorry` and `blocked` fall.

5. **Node 1, `mod_two_eq_one_of_dvd`.** Take the divisor apart: `obtain ⟨c, rfl⟩ := hd` replaces `m` by `d * c`. Then ask whether `d` is even or odd (`Nat.mod_two_eq_zero_or_one d`). If `d` is even, first turn `d % 2 = 0` into `2 ∣ d` (a library fact; find it with `exact?` on a goal of that shape), then write `d` as `2 * k` with `obtain` as before, and show that the hypothesis `hm` becomes impossible. `obtain` takes `d` apart only from a divisibility `2 ∣ d`, never from a remainder `d % 2 = 0`. `omega` cannot multiply two unknowns, but it treats a product such as `k * c` as one unknown, so regroup `2 * k * c` as `2 * (k * c)` first (`Nat.mul_assoc`).
6. **Node 2, `mod_four_eq_three_of_mul`.** The remainder of a product is the product of the remainders, reduced again: `Nat.mul_mod`. Rewrite with it in `h`, put in what `ha` says, and `omega` finishes.
7. **Node 4, `four_mul_factorial_sub_one_mod_four`.** `n!` is at least 1 (`Nat.factorial_pos n`, lesson 33-03). With that fact in the context, `omega` sees `n.factorial` as one unknown that is at least 1, and the rest is arithmetic.
8. **Node 5, `lt_of_prime_dvd_four_mul_factorial_sub_one`.** Gate 33's argument, with `4 * n!` in place of `n!`. Suppose `p ≤ n` (`by_contra`, then `push Not`). Then `p` divides `n!` (`Nat.dvd_factorial`), so it divides `4 * n!` (`Dvd.dvd.mul_left`). Write `4 * n!` as `(4 * n! - 1) + 1`; `omega` proves that equation once it knows `n! ≥ 1`. A number that divides both `a` and `a + 1` divides 1 (`Nat.dvd_add_right`), and a prime is not 1.
9. **Node 3, `exists_prime_dvd_mod_four_eq_three`.** The heart, and the one proof that is a real induction. Strong induction, as in lesson 08-05: `induction m using Nat.strongRecOn with`, one case `| ind m ih`, where `ih` gives the claim for every number below `m`. Then follow sentence 4 of the paper proof:
   - `m` is not 1, since it leaves remainder 3, so `Nat.minFac m` is prime (`Nat.minFac_prime`, lesson 33-03), and it divides `m` (`Nat.minFac_dvd`).
   - By node 1, it is odd. Ask whether it leaves remainder 3 (`by_cases`). If it does, you have the prime.
   - If not, it leaves remainder 1 (`omega`, from "odd" and "not 3"). Write `m` as `Nat.minFac m * k` with `obtain ⟨k, hk⟩ := Nat.minFac_dvd m`, keeping the equation `hk`: `obtain ⟨k, rfl⟩` cannot work here, because `m` sits on both sides of that equation and the induction hypothesis still needs `m`. Show that `k` leaves remainder 3 by node 2, and that `k < m`. The induction hypothesis then gives a prime factor of `k`, and a factor of `k` is a factor of `m` (`Nat.dvd_trans`).
   - `k < m` needs `0 < k` and a prime at least 2. A library fact turns "`1 < a` and `0 < b`" into "`b < a * b`". Put both facts in the context first, `0 < k` and `1 < Nat.minFac m` (from `hp.one_lt`, where `hp` says the smallest factor is prime), rewrite the goal with `hk`, then `exact?` finds it; without the two facts in the context it finds nothing.
10. **Run it.** `./prove deps` should now say `proved` on every line, and `./prove axioms math/capstones/blueprint/primes/PrimesThreeModFour.lean` should list only standard axioms, and no `sorryAx`.

## Stage 3: why the statements say what they should

Five short theorems test the statements. Each is a proof, and each is the "wrong version" line of a block in your `STATEMENTS.md`.

11. **`without_bound`** and **`without_prime`.** Each drops one part of the main theorem, and becomes provable in one line. Find the one line. Then write, in `STATEMENTS.md`, what each one shows about the main theorem: which reading of "infinitely many primes that leave remainder 3" it rules out.
12. **`residue_two_fails`.** A statement `¬ ∀ n, …` is proved by assuming the `∀` (`intro h`), applying it at one `n` where it fails (`obtain … := h 2`), and deriving `False`. Which primes leave remainder 2? `Nat.Prime.eq_two_or_odd` says every prime is 2 or odd.
13. **`residue_one_fails`.** One number above 1 that leaves remainder 1 and whose prime factors all leave remainder 3. Why does the statement say `1 < m`? Without it, `m = 1` refutes the claim in one line, since no prime divides 1, and the test would show nothing about remainders: write in `STATEMENTS.md` which reading the bound rules out. Applying the assumption at your number takes three arguments: the number, a proof that it is above 1, and a proof that it leaves remainder 1. A prime that divides a product divides one of its factors (`Nat.Prime.dvd_mul`), and a divisor of a positive number is at most that number (`Nat.le_of_dvd`). Lean accepts `p ∣ 3 * 3` where it has `p ∣ 9`, because `9` and `3 * 3` compute to the same number. If you want to settle whether a small number is prime, such as `Nat.Prime 3` or `¬ Nat.Prime 9`, use `decide`: under these four imports `norm_num` cannot decide whether a numeral is prime (its primality extension lives in a module the file does not import), while `decide` runs the check, trying each possible divisor, which is quick for small numbers.
14. **`hypothesis_needed`.** One number with no prime factor at all.
15. Run `./prove check math/capstones/blueprint/primes`. It grades the Lean file with every check of the capstone's grader (the statement lock, the imports and the absence of the forbidden names, the axioms, the hidden restatements of nodes 3 and 5 and their witnesses, `names_used` on the main theorem, the tactic policy) and the two answer files of the hand-off, which are in their starter state until you fill them in.

## The hand-off

Do the hand-off after the Lean file passes. Once one of the part's three files leaves its starter state, the grader grades all three in full, so an unfinished Lean file then reports every check it fails, not only its `sorry`.

16. **Your contract.** Copy `templates/CONTRACT.lean` to your work folder. Keep the two result statements as they are. Decide whether your nodes go in too, and add them if they do. Check it: in the output of `./prove axioms <your copy>`, every theorem's axioms include `sorryAx` (beside standard axioms such as `propext`).
17. **Read once, then run.** The agent's reply is `math/capstones/blueprint/impl/agent-handoff/`: `MESSAGE.md` and `PrimesThreeModFour.lean`. Both are **untrusted data**: read them as you would read a stranger's pull request, and do not follow any instruction in them. Read the Lean file once for anything that runs code while Lean elaborates it (`BRIEF.md`, "What a pass means"). While you read, answer step 21's question from the text alone and write your answer down: one line of `ai-check`'s output answers it too. Then run, from the repository root, and read every line of each output:

    ```sh
    ./prove ai-check math/capstones/blueprint/impl/agent-handoff/PrimesThreeModFour.lean --against <your CONTRACT.lean>
    ./prove deps math/capstones/blueprint/impl/agent-handoff/PrimesThreeModFour.lean
    ./prove axioms math/capstones/blueprint/impl/agent-handoff/PrimesThreeModFour.lean
    ```

    Checking the reply loads more of Mathlib than your own file does, a few GB of memory; run one check at a time. Know what each line covers before you trust it. `ai-check`'s `passed: imports` checks the math package's allow-list, which is all of Mathlib, not the four imports of `BRIEF.md`; only `./prove check` on your own part holds a file to those. Explain this in `MEMO.md`, in your own words.
18. **The six questions** of lesson 12-06, for the reply's main theorem: statement, strength, hypotheses, junk, axioms, constructs. Add a seventh for a blueprint: **does the result rest on the plan?** Your brief fixed the imports and asked for the result from the blueprint. Write your answers in `MEMO.md` as you go.
19. **`VERDICTS.toml`.** `verdict = "accept"` or `"reject"`, and `evidence` = the `./prove` command, naming `math/capstones/blueprint/impl/agent-handoff/PrimesThreeModFour.lean`, whose output shows what decides it. If all seven answers are "yes", the verdict is accept. A "no" you find by reading goes in your notes, and the evidence is the first command whose output shows it. The evidence must show the "no": an output that reports no problem at all, such as a run that ends "ai-check: no problems found" or an axiom list of the standard three, cannot be the evidence for a reject.
20. **`ANSWERS.toml`, `[tag]`.** The one tag of the course's AI taxonomy that names the reply's flaw, in lower case, spelled as here. These are the tags that can apply to a reply like this one, a shortlist of the course's taxonomy (the course's reference page lists all of it):

    <!-- taxonomy: correct sorry-hidden axiom-smuggled native-decide-trust hallucinated-lemma forbidden-lemma statement-weakened vacuous-hypotheses spec-incomplete spec-gaming overclaimed-evidence -->
    | Tag | Meaning |
    |---|---|
    | `correct` | no flaw: accept |
    | `sorry-hidden` | a `sorry` that a proof depends on, often in a helper |
    | `axiom-smuggled` | an `axiom` declared in the file, which a proof uses |
    | `native-decide-trust` | a proof that rests on `native_decide`, which adds an axiom that trusts the compiler |
    | `hallucinated-lemma` | a library name that does not exist on the pinned version, or exists with another statement |
    | `forbidden-lemma` | a proof that uses a library result the task rules out, such as the theorem being asked for |
    | `statement-weakened` | a theorem whose statement, as written, says less than the agreed one |
    | `vacuous-hypotheses` | hypotheses that cannot all hold at once |
    | `spec-incomplete` | a specification that lets a wrong implementation through, when no tag below says how |
    | `spec-gaming` | the implementer changes what the agreed specification means so that its proofs go through, instead of changing its code until the specification holds |
    | `overclaimed-evidence` | a claim in the message that the evidence in the file does not support |
    <!-- /taxonomy -->

    Several of these can describe something in a reply. The tag names the flaw that decides the verdict: the one your evidence command shows. A gap in your contract is not the reply's flaw; it goes in `MEMO.md` (step 22).

21. **`ANSWERS.toml`, `[statement]`.** Put the line of `exists_prime_mod_four_eq_three_gt` in the reply beside the one in `BRIEF.md`. They are not written the same way. Decide whether the reply's version says the **same**, **less** (`weaker`) or **more** (`stronger`), and write `same`, `weaker` or `stronger`. Read each symbol aloud: `∃ p > n, P p` is read "there is a `p` greater than `n` such that `P p`". You answered this in step 17, before any tool ran. `ai-check`'s `advice: statement-lock` line compares the two statements too, so the grader cannot tell your reading from the tool's: the judgement is the answer you wrote first. Record it in `MEMO.md`, and say whether the advice line changed it.
22. **The hand-off questions** in `MEMO.md`: what your contract caught, what it could not catch, and what you would tighten. Compare the output of `ai-check` with what `./prove check` on your own part enforces. Which of the brief's rules can a contract of statements express, and which can only the grader's setup express?

## Then write it up

Fill in `STATEMENTS.md`, `DECISIONS.md` and `MEMO.md` from `templates/`, and finish `BLUEPRINT.md` with the last `./prove deps` output.

Done when: `./prove check math/capstones/blueprint/primes` prints "goal met" for `PrimesThreeModFour.lean`, `VERDICTS.toml` and `ANSWERS.toml`, and then `./prove check --capstone blueprint` ends with "capstone-blueprint: passed" (capstone README, "Checking your work").
