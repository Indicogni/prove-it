-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NamelessHypothesis
Read-the-state item 04-01-st. A teammate's proof, `demos/DaggerCannotBeTyped.lean`, takes its
hypothesis with `fun _ =>` and then tries to use it by the name the proof state shows. Here you
prove a statement of the same shape about the share service: a user who is signed in, and then
verified, is signed in. The atoms are bare propositions, not facts about a real request.
-/
namespace NamelessHypothesis

/-- Two conditions arrive one after the other; the conclusion repeats the first. -/
theorem keep_signed (signedIn verified : Prop) : signedIn → verified → signedIn :=
  -- >>> GAP g1 (read-state): take both conditions, under names you can type, and return one.
  fun hSigned _ => hSigned
  -- <<< GAP g1

end NamelessHypothesis
