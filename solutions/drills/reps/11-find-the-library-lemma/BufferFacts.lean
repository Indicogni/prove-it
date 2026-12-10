-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BufferFacts
Rep 11: find the library lemma. Three facts about message buffers, each one lemma of Lean's
standard library applied to the right arguments. Write each proof as a term, with no `by`: the
lemma's name, then its arguments, or `_` where Lean can work them out.
-/
namespace BufferFacts

/-- A buffer filled with `n` copies of a padding message holds `n` messages. -/
theorem filled_length (n : Nat) (pad : String) : (List.replicate n pad).length = n :=
  -- >>> GAP g1 (rep): one library lemma about the length of `List.replicate`.
  List.length_replicate
  -- <<< GAP g1

/-- Reversing a log twice gives the log back. -/
theorem replay_twice (log : List String) : log.reverse.reverse = log :=
  -- >>> GAP g2 (rep): one library lemma about reversing twice.
  List.reverse_reverse log
  -- <<< GAP g2

/-- A size clipped to a limit with `min` is at most the limit. -/
theorem clipped_le (size limit : Nat) : min size limit ≤ limit :=
  -- >>> GAP g3 (rep): one library lemma about `min` and its right argument.
  Nat.min_le_right size limit
  -- <<< GAP g3

end BufferFacts
