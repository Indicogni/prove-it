<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: the blueprint capstone

Four hints for the option. Open one at a time, and try again after each.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the moves the part turns on.
- **Hint 3** gives the first lines, the key facts or the command whose output is the evidence.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 means the part is "passed with help". The capstone's hints are all in this file, in plain view. A hint you read here or on the capstone's page is recorded nowhere; `./prove hint capstone-blueprint-primes <level>` prints the hint and records the level in your local progress (`./prove progress` shows it). Either way, report it yourself too: one line in your `MEMO.md` naming the hints you opened. It is an honour system, as in every part of the course. Opening the course's blueprint stages (`math/solutions/capstones/blueprint/primes/stages/`) before you pass counts as hint 4.

### capstone-blueprint-primes hint 1
Plan first: write your nodes as Lean statements with `sorry` (nodes 3 and 5 in the brief's form; the brief's three suggested nodes are a good start for the rest), and the main theorem's proof citing them, then run `./prove deps` and check that the main theorem is `blocked` on exactly the nodes you expect. Then prove the leaves (with the suggested plan, nodes 1, 2, 4 and 5), then node 3, which everything waits for. Then the five statement tests, each a few lines. Last, the hand-off: judge the agent's reply against your contract and against the brief.

### capstone-blueprint-primes hint 2
Nodes 1, 2 and 4 are arithmetic about remainders: get the facts into the context (`obtain` on a divisibility, `Nat.mul_mod`, `Nat.factorial_pos`), then `omega`, after you regroup any product of two unknowns into one. Node 5 is gate 33's Euclid argument with `4 * n!`. Node 3 is a strong induction (lesson 08-05) on `m`, following sentence 4 of the paper proof: the smallest factor `Nat.minFac m` is prime and odd; ask with `by_cases` whether it leaves remainder 3; if not, the other factor leaves 3 and is smaller. Each `¬ ∀` test is `intro h`, one input, and `False`. For the hand-off, the seventh question is the one that decides it: does the result rest on the plan, and on what you were allowed to cite? Compare what `ai-check` checks with what your own part's `check.toml` enforces.

### capstone-blueprint-primes hint 3
Node 1's even case goes through `Nat.dvd_of_mod_eq_zero`. Node 3 starts `induction m using Nat.strongRecOn with` and `| ind m ih =>`; its two facts about the smallest factor are `Nat.minFac_prime (by omega)` and `Nat.minFac_dvd m`, the other factor comes from `obtain ⟨k, hk⟩ := Nat.minFac_dvd m`, and `k < m` comes from `Nat.lt_mul_iff_one_lt_left`. Node 5 starts `by_contra hle` and `push Not at hle`. The bridge is `Set.infinite_of_forall_exists_gt`. The tests use `n = 2`, `m = 9` and `m = 1`. In the hand-off, the deciding output is that of `./prove deps math/capstones/blueprint/impl/agent-handoff/PrimesThreeModFour.lean`: read the main theorem's line, then the file's imports and its main proof; the taxonomy row to read is the one about results the task rules out.

### capstone-blueprint-primes hint 4
The reference is `math/solutions/capstones/blueprint/primes/PrimesThreeModFour.lean`, the course's blueprint stages are in `math/solutions/capstones/blueprint/primes/stages/`, and the protected answers of the hand-off are `VERDICTS.toml` and `ANSWERS.toml` beside them. Reading any of them before you pass marks the part "passed with help".
