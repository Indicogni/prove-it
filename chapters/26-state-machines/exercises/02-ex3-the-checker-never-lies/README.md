---
id: 26-02-ex3
tier: stretch
minutes: 35
lesson: 26-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The checker never lies about a violation

The lesson trusted none of the checker's code: each trace it reported was replayed, and the replay was certified by `replay_reach`. Here you prove, once and for every model, that a `violation` the checker reports always replays to a bad state. The proof follows one promise the search keeps: every entry in its queue replays, from the start, to the state stored beside it.

1. GAP `g1`, `replay_snoc`: replaying one more event at the end of a path is one more call to `next`. Induction on the path. In the step case, `show` the `match` that `replay` unfolds to in the goal, then `split at h`.
2. GAP `g2`, `successors_ok`: every entry that `successors` adds replays to its state. Induction on the list of events; `replay_snoc` handles the new entry. A proof of membership in `x :: xs` comes apart with `cases he with | head => … | tail _ he' => …`.
3. GAP `g3`, `bfs_sound`: the promise holds through the search, so a reported trace replays to a bad state. Induction on the fuel, `cases` on the queue, and `split at h` on each `if` of `bfs`. When the search moves on, the new queue is the old one followed by the successors. An entry of `xs ++ ys` is an entry of `xs` or of `ys`: once both promises are in the context (the old queue's, and `successors_ok` for the new entries), `grind` closes the membership goal.
4. GAP `g4`, `check_sound`: `bfs_sound` with the starting queue `[(start, [])]`.
5. The witness `check_sound_witness` is supplied: it applies `check_sound` to the expiry run of the lesson.

None of this says that the checker finds every bad state, or that `complete` means safe; the lesson's "What this proof does not establish" box lists what that would take.

File: `chapters/26-state-machines/exercises/02-ex3-the-checker-never-lies/BfsSound.lean`

Done when: `./prove check 26-02-ex3` prints "goal met: pass".
