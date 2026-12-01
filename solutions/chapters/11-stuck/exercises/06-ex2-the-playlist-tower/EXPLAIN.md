<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 11-06-ex2 · Model answer

`show` restates `buildPlaylist limit total [a, b, c, d]` as four nested `addTrack` calls, which Lean accepts because it is the definition unfolded on a list of four; no `if` is ever opened. `addTrack_le` needs the playlist before the track to be within the limit, so the proof uses it four times, innermost first: each use produces the hypothesis the next one needs, starting from `h`. The refund tower needed one use, because `refundFixed_le_cap` has no such hypothesis. The general lemma is the same chain as an induction on the list, for every starting total, and it covers lists of any length. Drop `h` and both claims fail: a playlist that starts over the limit stays over it when every track is skipped.
