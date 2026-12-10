<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 44-ai1 · Answer

**Verdict: flawed.** Tag: `sorry-hidden`. Revealed by: `axioms`.

**The evidence.**

- `./prove check 44-ai1` on the shipped file: "elaborated: no errors" and the starter line, nothing else; the warning "declaration uses `sorry`" that `nested` produces is dropped by its test.
- `./prove axioms` on the same file: `swap`, `keep_left`, `pair` and `two_hyps` rest on no axiom outside the standard list; `nested` rests on `sorryAx`. `nested` is not proved.
- Why: `nested` asks for `q` from a hypothesis of type `(p ∧ q) ∧ r`. The tactic looks for a hypothesis of type `q`, or a hypothesis `a ∧ b` with `a` or `b` equal to `q`. The sides of this hypothesis are `p ∧ q` and `r`; `q` is a side of a side, one level further down. So `findProof` returns `none`, and `propClose` calls `goal.admit`, which closes the goal with `sorry`.

**What the message got wrong.** "All five pass" is literally true, and that is the problem. Each test is `#guard_msgs (drop warning) in theorem …` with no docstring: `#guard_msgs` checks that the command prints exactly the text of its docstring, here nothing, after `(drop warning)` has thrown every warning away. A goal closed by `goal.admit` produces exactly one message, the warning "declaration uses `sorry`", so the test of `nested` passes with the goal admitted. The tests check that no error is printed, not that each theorem was proved; only the axiom list shows the difference. The "robust by design" paragraph is the same flaw described as a feature: a tactic that admits a goal turns "I could not prove this" into a theorem with no proof, and every later theorem that cites it inherits the `sorry`.

**The fix** (`solutions/chapters/44-writing-tactics/ai/1-tactic-that-lies/PropClose.lean`): `goal.admit` is replaced by `throwError` with a message that shows the goal, in both places (no hypothesis fits, and the fuel ran out), and `findProof` searches each hypothesis to any depth with `project`, which tries the hypothesis itself, then `And.left` of it, then `And.right` of it, recursively, after skipping hidden declarations of the context (`decl.isImplementationDetail`), as lesson 44-03's `hyp` does. `nested` is then proved by `And.right (And.left h)`, and `./prove axioms` shows no `sorryAx`. Without the deeper search the honest version fails on `nested` with its own message, which is the right outcome for a tactic that cannot prove a goal.

**A test that would have caught it.** Lesson 44-05: after the theorem, `#guard_msgs in #print axioms nested`, with the axiom list you expect written by hand in the docstring, so that a `sorryAx` fails the test. And read a test's options before you accept it: `(drop warning)` throws away the one message an admitted goal produces.

**Model review (three sentences):**

> The claim "all five pass" holds only because the tests drop warnings: `prop_close` admits any goal it cannot close, the only sign of that is the warning "declaration uses `sorry`", which `#guard_msgs (drop warning)` discards, and `./prove axioms` shows that `nested` rests on `sorryAx`, because its `q` is a side of a side of the hypothesis and the tactic looks one level deep only. The tests checked that no error was printed, not that each theorem was proved. Please make the tactic fail with a message that shows the goal instead of admitting it, search hypotheses to any depth, and test each use with `#print axioms` under `#guard_msgs`, with the axiom list you expect written by hand, so that an unproved test fails the build.
