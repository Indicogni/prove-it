---
id: 45-05-ex2
tier: core
minutes: 8
lesson: 45-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What the check covered

A team ships its scoreboard library with release notes, `RELEASE.md`, next to this README. The notes make three claims and say the proofs are checked by Lean's kernel. That is true; the question is what the checked theorems say. The library is `ReleaseCoverage.lean`: the honest top score `best` and four theorems about it, all proved, and the team's model of its leaderboard page, `pageShows`.

1. In `ANSWERS.toml`, for each claim, write the name of the theorem whose statement covers it, or `none` if no theorem in the file states it. Read each statement, its hypotheses included, not only its name and doc comment.
2. The release's main theorem, `best_is_max`, has a hypothesis: the board is not empty. A theorem whose hypotheses can never hold together says nothing (lesson 12-02). Prove the witness `best_is_max_witness` (GAP `g1`): apply `best_is_max` to the board `[3, 7, 5]` and prove its hypothesis. A proof that does not apply `best_is_max` is refused, even when Lean accepts it, because only an application shows that the theorem's hypothesis can hold.

3. Claim 3 is the one the page's users care about, and the caller, the leaderboard page, assumes it without a proof. State it: in GAP `s1`, write `PageClaim page`, "for every board, the number `page` shows is the top score", as a statement about any function `page`. It may use `best`, `≤`, `∈`, `[]`, `∀`, `∧`, `→`, `=` and `≠`, and not `pageShows`. The check decides your statement on wrong page models written as a teammate might write them, such as a page that shows the first score: it must be false for each, and one it still accepts is named in its author's words. Then, in GAP `g2`, prove it for `pageShows`, the team's model of the page.

   That proof is short, because `pageShows` is defined as `best`: the model says, by definition, that the page shows the top score. So the claim is `page xs = best xs` for every board, and a statement which recomputes `best` in place of naming it passes the check too and inherits `best`'s bugs, if it has any. What the proof covers is the model. The page itself is other code, which may not call `best` at all; that gap between a proved model and the shipped code is the model gap of lesson 12-05's evidence table.

The files are in `chapters/45-proofs-in-an-ai-world/exercises/05-ex2-what-the-check-covered/`.

Done when: `./prove check 45-05-ex2` prints "goal met: pass".
