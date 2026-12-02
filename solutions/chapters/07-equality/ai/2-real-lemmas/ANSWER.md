<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-ai2 · Answer

**Verdict: correct.** Tag: `correct`. Revealed by: `axioms`, with the three `#check` cards.

Every part of the assistant's claim holds. The evidence:

- **The build.** As shipped, `./prove check 07-ai2` prints the AI item's starter line with "elaborated: no errors". The statement is the teammate's, unchanged: right after a flush, the merged log has `new.length + old.length` entries.
- **The cards.** The three cards in `chapters/07-equality/demos/PrintEquality.lean` say what the message says. `List.append_nil` states `as ++ [] = as`; its left side is in the first link's goal, inside the length (`old ++ []`). `List.length_append` states `(as ++ bs).length = as.length + bs.length`; the second link's goal starts with `(old ++ new).length`. `Nat.add_comm` states `n + m = m + n`; the third link swaps the two lengths. 07-ai1 failed exactly here: a real name whose card says something else.
- **The axioms.** `./prove axioms` lists `propext` for `merged_length_after_flush`: a standard axiom, no `sorryAx`, nothing declared in the file. It comes from the library lemmas `List.append_nil` and `List.length_append`, which depend on it; "no new axioms" in the message is true in that sense.
- **The kills.** `kills_m1` (the old entries forgotten) and `kills_m2` (the old entries counted twice) are proved at `old := [0]`, `new := []`, so two plausible wrong statements are refuted, and the check proves both.

With the marker deleted, `./prove check 07-ai2` prints "goal met: pass".

**Other honest repairs.** `omega` in place of `rw [Nat.add_comm]` closes the last link too, with `Quot.sound` added to the axiom list. A swapped citation fails loudly: `rw [List.nil_append]` in the first link reports that the pattern `[] ++ ?as` does not occur, because the empty list sits on the right of `old`.

**What the proof does not establish.** The statement is about lengths only: it says nothing about the order of the entries, or that the merger really flushes the buffer before it joins.
