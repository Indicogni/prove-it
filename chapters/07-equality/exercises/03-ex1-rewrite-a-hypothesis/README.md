---
id: 07-03-ex1
tier: warm-up
minutes: 5
lesson: 07-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Rewrite a hypothesis

`rw [h] at hp` rewrites the statement of the hypothesis `hp` with the equation `h`, instead of the goal. The first theorem in the file, `worked`, does it for you: `rw [h] at ha` turns `ha : a + 1 = 4` into `ha : b + 1 = 4`, and `exact ha` hands it over. Read it, then fill the three GAPs.

1. `forward_once`: rewrite `hn` with `hm`, then hand `hn` over, as `worked` does.
2. `forward_once_rwa`: the same statement in one line. `rwa [hm] at hn` rewrites `hn`, then closes the goal with `hn` itself, so the rewritten `hn` must be the goal (up to computation). It does not look at the other hypotheses.
3. `three_at_once`: `h1` says `a + 0 = c`. One `rw … at h1` line can take several equations, in order: `Nat.add_zero` (lesson 07-02) removes the `+ 0`, then `h` and `h2` replace `a` and `c`. Hand `h1` over at the end.

Each theorem asks for a rewrite of a hypothesis (`rwa` in the second), so a term such as `hm ▸ hn` does not count here.

The file is `chapters/07-equality/exercises/03-ex1-rewrite-a-hypothesis/RewriteAHypothesis.lean`.

Done when: `./prove check 07-03-ex1` prints "goal met: pass".
