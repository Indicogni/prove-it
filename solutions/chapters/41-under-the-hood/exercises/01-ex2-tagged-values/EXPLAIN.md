<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 41-01-ex2 · model answer

`Tagged.map f t` builds a new tagged value from the old tag and `f` applied to the old value, `⟨t.tag, f t.val⟩`. `proof_tag` and `box_tag` hold by `rfl`: the tag field of that structure computes to the old tag. In `proof_tag`, `α` is the proposition `2 + 2 = 4`, so `α` lives in `Prop`, `Sort 0`, and the value is a proof; in `box_tag`, `α` is `Box`, which lives in `Type 1`. The same `map` serves both because its header ranges over `Sort u`.

The two statements are the interesting part. `theorem map_tag {α β} (f : α → β) (t : Tagged α) : (t.map f).tag = t.tag` leaves the binders' types for Lean to infer: each becomes `Sort u_1` for a fresh level, so the theorem holds on every floor without the learner writing `Sort`. Writing `{α β : Type}` instead gives a theorem about one floor only, and the hidden check that uses it on `Sort v` fails with a universe mismatch. `map_id {α} (t : Tagged α) : t.map (fun a => a) = t` is proved by `cases t` and `rfl` (or `rfl` alone, by eta for structures). A `map` that reset the tag to 0, or added one to it, fails `proof_tag` or `box_tag`.
