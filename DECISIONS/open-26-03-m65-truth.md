<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-26-03 The truth text of M65 (owner of `site/misconceptions/`)

Status: resolved 2026-12-02 ("Integrator, branch fixes (2026-12-02)"). Recorded 2026-12-02 by the chapter 26 fixer, round 1; requested truth revised by the fixer, round 2 (the round-1 wording, "can use only the claim", was itself imprecise: the context also holds `hs`).

## Evidence

`site/misconceptions/M65.json` says: truth "Induction also checks unreachable states; a CTI forces strengthening." The round-1 review of chapter 26 (merged mathematics, beginner and Lean-truth finding on 26-03) showed that both halves are imprecise. In the stuck `deliver` case of `demos/LeaderNotInductive.lean` the context holds `hs : Reachable s`, so the goal is true; it does not follow from the claim and the guard by arithmetic, because the CTI satisfies both. Induction on `Reachable` does not "check unreachable states"; its step case has, about the state before the step, the claim and the guard as arithmetic facts, and `hs`, a derivation that gives no arithmetic fact until a lemma about every reachable state is proved first. A CTI forces strengthening only when no run reaches it; a reachable one shows the claim is false.

## What the chapter does now

Lesson 26-03 states it precisely once (REASON, "Be precise about what failed": "The step case has three facts: `ih` and `hd`, which are arithmetic, and `hs`, a derivation. `omega` uses the first two. To use the third you need a lemma that turns reachability into arithmetic, and proving that lemma is the strengthening."), and its `:::misconception M65` box reads: "A claim that holds in every state you have seen need not be inductive. The step case has the claim and the guard about the state before the step, as numbers, and a derivation that the state is reachable, which gives no arithmetic fact until you prove a lemma about every reachable state. With the claim alone, every state the claim allows must step back inside it, reached or not." The Tactic Predictor prompt of 26-03 says the same ("knowing, as numbers, only s.leaders ≤ 1 and a grant in flight (hs says s is reachable, but gives no number yet)"). The chapter's local tag `doubts-the-claim` agrees (`cti-is-a-bug` was deleted in round 2: no commit tested it, and M65 carries the belief).

## Request

Change the truth of M65 to: "The step case has the claim and the guard about the state before the step, as numbers, and a derivation that the state is reachable, which gives no arithmetic fact until a lemma about every reachable state is proved. With the claim alone, every state the claim allows must step back inside it, reached or not; a CTI that no run reaches calls for a stronger claim."

## Integrator, branch fixes (2026-12-02)

Resolved: M65's truth is the wording proposed above.
