---
tier: checkpoint
minutes: 25
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 2, classify

Ten questions, mixed on purpose. Each asks you to name the kind of problem in front of you, not to solve it. That is the first move on any proof you get stuck on, and the move a chapter does for you by its title.

Answer all ten on paper or in your own notes, without running Lean, then compare with `solutions/checkpoints/CP2-after-12/classify/ANSWERS.md`. For each miss, write down the lesson the answer file names. Two words used below:

- the **four reasons a proof is stuck**: (a) a bug in the code, (b) a false statement, (c) what the proof carries is too weak, (d) a missing lemma;
- the **rungs of the trust ladder**, from the weakest check to the strongest: green build, warnings, axioms, statement lock, kernel replay, comparator (planned).

---

**1.** Readings are packed into crates of `b` each, and the crates in use hold `a / b * b` readings. You are proving `∀ a b : Nat, 0 < b → a / b * b ≤ a`: the full crates never hold more readings than there are. `#eval` on every `a` and `b` from 1 to 20 finds no case where it fails. `omega` fails and prints a possible counterexample. Which of the four reasons is it, most likely, and what would you look for next?

**2.** A statement has three hypotheses about a whole number `t`: `9 ≤ t`, `t ≤ 17` and `t % 24 = 20`. Can all three hold at once? If yes, give a value of `t`; if no, say why.

**3.** Which tool can settle `∀ a b : Nat, a < b → 2 * a + 1 < 2 * b + 1` as written: `decide`, `omega`, both, or neither?

**4.** A teammate's statement for a list filter is `spec f := ∀ xs, (f xs).length ≤ xs.length`. Does it kill the wrong version `fun _ => []`, which drops every element? If it does, at which input; if not, why not?

**5.** A file builds with no errors and no warnings. It declares `axiom slot_bound : ∀ n, slots n ≤ 64` and proves the theorem the pull request is about from it. Which rung of the trust ladder is the first to show this?

**6.** A proof that `reverse` keeps the first element, `∀ xs : List Nat, xs.reverse.head? = xs.head?`, is stuck. `#guard [1, 2].reverse.head? == some 2` and `#guard [1, 2].head? == some 1` both pass. Which of the four reasons is it?

**7.** A statement has two hypotheses about a whole number `n`: `10 / n = 0` and `n ≤ 5`. Can both hold at once? If yes, give a value; if no, say why.

**8.** Which tool can settle `∀ n : Nat, n ≤ n * n` as written: `decide`, `omega`, both, or neither? If neither, what would you do instead?

**9.** The statement for a cap at 10 is `spec f := ∀ n, f n ≤ 10 ∧ (n ≤ 10 → f n = n)`. Does it kill the wrong version `fun n => min n 9`, which caps at 9? If it does, at which input; if not, why not?

**10.** A locked theorem in a course exercise has two hypotheses, `(hx : x ≤ 10) (hy : y ≤ 5)`. You write them the other way round, `(hy : y ≤ 5) (hx : x ≤ 10)`, and prove the theorem. It means the same thing. Which rung of the trust ladder refuses it, and why does it refuse a statement that means the same?
