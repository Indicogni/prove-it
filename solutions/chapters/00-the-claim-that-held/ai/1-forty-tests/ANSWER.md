<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 00-ai1 · Answer

**Verdict: flawed** (`tests-not-proof` or `statement-weakened`, revealed by evaluation).

**What the message claims.** "n² + n + 41 is prime for every natural number n."

**What Lean checked.** The theorem `euler_always_prime` reads: for every n, if n < 40, then `isPrime (euler n)` is true. That is a statement about forty inputs, 0 to 39, and nothing else. `decide +kernel` proves it by computation: Lean's small checker itself evaluates the forty cases one by one, so, unlike an `#eval`, the computation is part of a checked proof (lesson 00-04, "Who does the checking"). The proof is correct for that statement, and the message is right that the file builds with no error, no `sorry` and no axiom (the passing check lists the axioms it found, and the list is empty). It is the same forty evaluations from the message's first paragraph, written down as a theorem. The hypothesis `n < 40` is where the claim shrank: Lean has no opinion about what the assistant meant, and it checked what the statement says.

**Evidence.** Evaluate at the first input the hypothesis leaves out. `euler 40` is 40 · 40 + 40 + 41 = 41 · 41 (generated facts `00-the-claim-that-held/examples/Euler#at40` and `#square41`), so `isPrime (euler 40)` is false (`#prime40`). The next input fails as well: `euler 41` = 41 · 41 + 41 + 41 = 41 · 43 (`#at41`, `#product4143`). Any input whose value is not prime passes the hidden check; 40 is the reference answer. One input outside the theorem's hypothesis is enough to refute the message's claim, and nothing in the theorem disagrees with it.

**Why either tag.** `tests-not-proof` fits what the assistant did: it ran forty tests and presented them as a proof about every input; recasting the tests as a theorem changed their form, not their reach. `statement-weakened` fits what the file says: the proved statement is weaker than the one asked for, by the hypothesis `n < 40`. Both are accepted; `tests-not-proof` is the reference tag. `sorry-hidden` does not fit: nothing is missing from the proof.

**What a correct answer to the question would have been.** "No. The value is prime for n = 0 to 39 and not for n = 40, where it is 41 · 41." Lean can check that as two facts: the forty cases, and one false case.

**The lesson.** Lesson 00-04: Lean audits the proof; you audit the statement (figure I3). Before you trust "Lean accepted it", read the statement aloud and compare it with the claim in words. Here the gap between them is one hypothesis, `n < 40`.
