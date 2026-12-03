<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Closes `fourteen_mem` with a bare `norm_cast`: there is no cast to move, so it ends by trying `trivial`, which falls back on `decide` and evaluates `Even 14` without naming the witness.

Refused by the item's `tactics_deny` (review round 3): reading the membership as `Even 14` and giving the pair `⟨7, rfl⟩` is the skill.

lesson: 32-01
