<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11 Where chapter 11 reads or departs from CURRICULUM.md

Status: §1 and §4 resolved 2026-12-01 by the owner (DECISIONS/0006 #11, #12; CURRICULUM.md §4.4 edited). Not blocking. Recorded 2026-12-01 by the chapter 11 lead; every behaviour below is a committed demo under `chapters/11-stuck/demos/`.

## 1. The line between kinds (c) and (d)

CURRICULUM lists (c) "a hypothesis or invariant too weak" and (d) "true but needs a lemma or a generalization". Generalizing an induction is also how a too-weak induction hypothesis is repaired (M40: "Often the hypothesis is too weak; generalize"), so the two overlap as written. The chapter uses one test: **(c)** when what the proof carries from step to step (an induction hypothesis, an invariant) admits a state that breaks the stuck goal, though no real run reaches it (`demos/FourStuck` `c4`: `ih : ticket k ≠ 7` allows `ticket k = 5`; `demos/TrackerStuck`: `completed = submitted` with something in flight); the repair is to prove more (11-05), and generalizing a variable (08-04) is one way to prove more. **(d)** when the stuck goal follows from what is there and a move is missing: a library fact, a step `omega` cannot take, a case split (`demos/FourStuck` `d1`: `2 ∣ n * (n + 1)`); the repair is to find the lemma (11-03) or state and prove it (11-04). "Generalization" in (d) is read as "a more general helper lemma". Request: reword (d) to "true, needs a lemma (perhaps a more general one)".

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #11).** Accepted. CURRICULUM §4.4, 11-01, now reads "(d) true, needs a lemma (perhaps a more general one)".

## 2. The hook

The hook theorem is named `refund_le_cap` (Mathlib convention, which 11-03 teaches) instead of `refund_ok`, and keeps `unfold refund; split <;> omega` in `demos/RefundHook.lean` (`@readonly`). The Essentials lessons re-prove the same function with `by_cases` and `rw [refund, ite_eq_left hc]` (`demos/FourStuck`, `demos/RefundStuck`), because `split` (09-01) is not on the Essentials path today (the 09 lead proposes adding it to 09-03) and not on the math-express path.

## 3. The fixed refund needs no hypothesis

After the guard is corrected (`examples/RefundFixed`), the bound holds for every balance: the linter reports that `h` is unused, and `refundFixed 150 10 100` is 100 (`demos/StuckInputs#refundDown`), so the fixed function lowers a balance that starts above the cap. 11-01 uses this as a pointer to chapter 12 (what a statement leaves out); 11-04 states the extracted lemma without the hypothesis (`examples/RefundAll`).

## 4. The AI item `11-ai1` (heartbeat-masking)

CURRICULUM: "An agent 'fixed' a timeout with `set_option maxHeartbeats 0` around a looping `simp`". On this pin a looping `simp` stops at the recursion limit, and at ten times the limit fails the same way (`demos/LoopLimits`); `maxHeartbeats` is never the limit it hits, so `maxHeartbeats 0` changes nothing and the "fix" would not build (revealed by `elab-error`, not `policy`). The chapter's verified variant: an agent raised `maxRecDepth` and set `maxHeartbeats 0` around a `simp` that unfolds a recursive function thousands of times; the file then builds (`demos/RaisedLimit`, `ticket_2000_raised`), the raised options are banned in graded regions (revealed by `policy`), and the honest repair is the general lemma (`ticket_eq`, then `rw`). The heartbeat timeout message itself is shown on finite work under a deliberately small budget (`demos/HeartbeatBudget`). Request: reword the AI segment to "around a `simp` that unfolds a recursive function thousands of times".

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #12).** Accepted. CURRICULUM §4.4's chapter 11 AI segment now describes `maxHeartbeats 0` and a raised `maxRecDepth` around a `simp` that unfolds a recursive function thousands of times, and cites `demos/LoopLimits.lean` for why a real loop stops at the recursion limit.

## 5. The twin

CURRICULUM's twin salvages the `% 0` case, the tracker and the `chargeWithReserve` guard trap. The tracker is kind (c), which Gate 11 does not test, and lessons 11-01 and 11-05 already use a tracker (`demos/TrackerStuck`). The twin brief keeps `chargeWithReserve` (kind a) and a `%` case (kind b), and makes its kind (d) part number-theoretic, which is the "number-theoretic variant for the math lens". The tracker salvage lives in 11-05 (examples and the Core code item).
