-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PlaylistTower
Core exercise (code) for lesson 11-06. A playlist builder adds tracks in order and skips a track
that would take the playlist over its time limit. Unfold everything and the goal is a tower of
`if`s. Prove the claims without reading the tower: restate the goal as nested calls, and use a
lemma about one track.
-/
namespace PlaylistTower

/-- Add a track of `len` minutes to a playlist of `total` minutes if it fits within `limit`;
otherwise skip the track and keep `total`. -/
def addTrack (total len limit : Nat) : Nat :=
  if total + len ≤ limit then total + len else total

/-- Add the tracks of a list in order, starting from a playlist of `total` minutes. -/
def buildPlaylist (limit : Nat) : Nat → List Nat → Nat
  | total, [] => total
  | total, len :: rest => buildPlaylist limit (addTrack total len limit) rest

/-- One track: a playlist within the limit stays within it. A skipped track keeps `total`, so
this lemma needs the hypothesis `h`. -/
theorem addTrack_le (total len limit : Nat) (h : total ≤ limit) :
    addTrack total len limit ≤ limit := by
  unfold addTrack
  split <;> omega

/-- Four tracks, added to a playlist that starts within the limit. -/
theorem buildPlaylist_four (limit total a b c d : Nat) (h : total ≤ limit) :
    buildPlaylist limit total [a, b, c, d] ≤ limit := by
  -- >>> GAP g1 (core): restate the goal as four nested addTrack calls, then use addTrack_le.
  show addTrack (addTrack (addTrack (addTrack total a limit) b limit) c limit) d limit ≤ limit
  exact addTrack_le _ d limit (addTrack_le _ c limit (addTrack_le _ b limit (addTrack_le total a limit h)))
  -- <<< GAP g1

/-- Any list of tracks, added to a playlist that starts within the limit. -/
theorem buildPlaylist_le (limit : Nat) (tracks : List Nat) (total : Nat) (h : total ≤ limit) :
    buildPlaylist limit total tracks ≤ limit := by
  -- >>> GAP g2 (core): induction on the tracks, for every starting total; one step is one track.
  induction tracks generalizing total
  · exact h
  · rename_i len rest ih
    exact ih (addTrack total len limit) (addTrack_le total len limit h)
  -- <<< GAP g2

/-- Witness: a 60-minute limit, a playlist of 10 minutes, four tracks; the third is skipped. -/
theorem buildPlaylist_four_witness : buildPlaylist 60 10 [20, 25, 30, 5] ≤ 60 :=
  buildPlaylist_four 60 10 20 25 30 5 (by decide)

/-- Witness: the same playlist through the general lemma. -/
theorem buildPlaylist_le_witness : buildPlaylist 60 10 [20, 25, 30, 5] ≤ 60 :=
  buildPlaylist_le 60 [20, 25, 30, 5] 10 (by decide)

end PlaylistTower
