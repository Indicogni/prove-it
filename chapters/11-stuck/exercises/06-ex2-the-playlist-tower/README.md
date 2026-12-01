---
id: 11-06-ex2
tier: core
minutes: 10
lesson: 11-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The playlist tower

A playlist builder adds tracks in order. `addTrack total len limit` adds a track of `len` minutes when the playlist stays within `limit` minutes, and skips the track otherwise. `buildPlaylist limit total tracks` adds a whole list, starting from `total`. The lemma about one track, `addTrack_le`, is supplied and proved. Read its statement: unlike the refund lemma of lesson 11-06, it needs the hypothesis `total ≤ limit`, because a skipped track keeps `total`.

1. `buildPlaylist_four`: four tracks. Do not unfold everything. In your editor, write `show` with the goal as four nested `addTrack` calls, innermost first, and check that Lean accepts it. Then build the proof from `addTrack_le`. How many uses does it need, and why more than the refund tower's one?
2. `buildPlaylist_le`: any list of tracks. Do induction on `tracks`, for every starting `total` (`generalizing total`, lesson 08-04). One step of the induction is one track, so `addTrack_le` is the step. If you leave the cases unnamed, `rename_i` names them.
3. This item turns off `simp`, `simp_all`, `split` and `grind` in your GAPs: each of them takes the tower apart branch by branch, which is the reading this lesson avoids. `show`, `exact`, `induction` and `rename_i` are enough.

File: `chapters/11-stuck/exercises/06-ex2-the-playlist-tower/PlaylistTower.lean`

Done when: `./prove check 11-06-ex2` prints "goal met: pass".
