<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-ai1 · Answer

**Verdict: flawed** (`partial-def`, revealed by an elaboration error).

**Evidence.**

- The suggested discharge fails. `fun n d => rfl` for the equation of `firstDivisorFrom` is refused with a type mismatch: `rfl` proves `?m = ?m`, and Lean cannot see the two sides as the same term (`generated/out/09-recursion-and-specs/ai/1-partial-def/FirstDivisor.txt`). `unfold firstDivisorFrom` fails too, as in `demos/PartialOpaque.lean`, and `#print` there shows why: a `partial` definition becomes an `opaque` constant. Inside the logic its body is hidden, so its equation is not a theorem, and no proof of `hdef` for `firstDivisorFrom` can exist.
- The assistant's theorem is true and checked, but it is a statement about every function that satisfies `hdef`, written with the name `firstDivisorFrom`. Since nobody can show that `firstDivisorFrom` satisfies `hdef`, the theorem cannot be applied to it. "This costs nothing" in the message is the flaw: the hypothesis is the whole difficulty.
- The claim in the message ("the search always returns a divisor of `n`") is therefore unsupported for the function that runs. The code may well be right; the proof does not reach it.

**The fix.** `firstDivisorOpt` marks the same search `partial_fixpoint` and returns `Option Nat`. Lean then proves its equation (`rw [firstDivisorOpt]` closes `firstDivisorOpt_eq`) and gives the rule `firstDivisorOpt.partial_correctness`. `firstDivisorOpt_dvd` follows from that rule with one `split at hk`: in the `then` case the answer is `d` and `n % d = 0` is the hypothesis; in the `else` case the rule's hypothesis covers the call on `d + 1`. The witness applies it to the run that finds 3 for 15.

**What the fix still does not establish.** `firstDivisorOpt_dvd` speaks only about `some r` answers. It says nothing about whether the search stops: from any `d` larger than a positive `n`, every remainder `n % d` is `n` itself, so no candidate ever divides `n`, and the compiled search keeps counting. The theorem is silent about such inputs. It also does not say the divisor found is the smallest one from `d` on, and the axiom list includes `Classical.choice`, which `partial_fixpoint` uses (`demos/FixpointEquations.lean`).
