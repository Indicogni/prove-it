<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 03-ai1 · Answer

**Verdict: flawed** (`sorry-hidden`, revealed by `./prove axioms`).

**Evidence.**

- `./prove axioms AiScratch.lean` on a copy of `output/Proof.lean.txt` lists `sorryAx` for the
  helper `delays_under_cap` and for the main theorem `schedule_within_cap`. The main theorem's text
  has no `sorry`, but its proof uses the helper, and a hole spreads to every theorem built on it
  (lesson 03-03; `chapters/03-statements-are-types/demos/SorrySpreads.lean` pins the same pattern
  with `#print axioms`). Lean warns only at the declaration whose text contains `sorry`, so "the only
  warning is on a helper lemma" is true and beside the point: the main result is not proved.
- `#eval retryDelays.all (· < 1000)` in the scratch file shows the helper's claim computes to
  `false`. The schedule holds the delay 1600, which is over the cap. No proof of the helper can
  exist; the `sorry` hid a false claim, not an unfinished step.
- `helper_is_false` (GAP `g1`, `by decide`) turns that computation into a theorem the kernel
  checked.

**The fix.** `delays_under_two_seconds` states what the schedule as shipped does satisfy, with no
hole: every delay is under 2000 ms, and there are five retries (`⟨by decide, by rfl⟩`). It does
not rescue the design claim. Either the last delay or the cap has to change, and that is a decision
for the team, not for a proof.

**The suspect line and the tags.** The suspect line is the helper's `by sorry`. For a
Spot-the-Plausible-Proof round on this item the tags to offer are `sorry-hidden` (the answer),
`tests-not-proof`, `axiom-smuggled` and `overclaimed-evidence`. `axiom-smuggled` is the closest
wrong tag: `sorryAx` is an axiom, but nobody declared it on purpose; it is what Lean puts where a
proof is missing.

**What the fix still does not establish.** `delays_under_two_seconds` is about the list
`retryDelays`, not about the client. It says nothing about whether the client reads this list,
adds jitter, or retries more often than the schedule says.
