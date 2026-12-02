<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 26-ai2 · Answer

**Verdict: flawed** (`fuel-blind`, revealed by running the search with more fuel).

**Evidence.**

- `noBadState` answers `Bool`, and its first equation, `| 0, _, _ => true`, returns `true` when the budget runs out. So `true` means "no bad state found in the states looked at", which covers both "no bad state is reachable" and "the budget ran out first". The `decide` proof of `no_double_processing` is a real proof, and it proves a fact about the search with a budget of 4, not about the queue.
- With a budget of 20 the same search answers `false` (`more_fuel`, by `decide`). On this model it looks at four states with a budget of 4 and would find the bad one on the fifth look.
- A run reaches it: a worker claims the job, the visibility timeout shows the job again while that worker still holds it, and a second worker claims it: `[claim, timeout, claim]`. `double_claim_reachable` names the state (nothing visible, two workers, nothing finished) and certifies the run with `replay_reach`, so the bad state is reachable whatever the assistant's search says.
- The assistant's reason for the budget, "one job only has a handful of states", is also wrong: each timeout while workers hold the job lets one more worker claim it, so the states never run out. No budget could make this search answer for the whole queue.

**What to do instead.** Answer three outcomes (`complete`, `violation` with a trace, `outOfFuel`), as in lesson 26-02, and certify every trace. For the system, the fix is in the workers, not the model: make processing idempotent, or fence the job's effects with a token that a late worker cannot pass (lesson 26-04).

**What the fix still does not establish.** `double_claim_reachable` is about the model: one job, workers counted rather than named, a timeout as one event. It shows the model allows a double claim; it says nothing about how often a real queue's timeouts fire.
