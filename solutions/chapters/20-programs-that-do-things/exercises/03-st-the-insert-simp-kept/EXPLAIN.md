<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-03-st · model answer

**What the goal showed.** With `deriving BEq, Hashable`, `simp [bump]` unfolded `bump` and stopped at `(m.insert c (m.getD c 0 + 1)).getD c 0 = m.getD c 0 + 1`. The lemma for that shape is `Std.HashMap.getD_insert_self`, and its `#check` card asks for `[EquivBEq α] [LawfulHashable α]`. A derived `BEq` comes with neither, so `simp` could not use the lemma and left the goal as it was; nothing failed loudly. `#synth BEq ClientId` names `instBEqClientId`, the derived function: nothing in it is a promise. Derive the promise itself, `deriving BEq, ReflBEq, LawfulBEq, Hashable`, and `#synth LawfulBEq ClientId` names `instLawfulBEqClientId`; both instances the lemma asks for are then built from it, and `simp [bump]` proves `bump_count` in the copy. `DecidableEq` is one way to get `LawfulBEq`, not the only one.

**The goal after `simp only [bump]` in `bump_twice`.** Unfolding the outer `bump` puts the inner map, `m.insert c (m.getD c 0 + 1)`, into both places the outer `insert` reads it, so the left side holds three `insert`s, not two.

**The proof.** `simp [bump]` unfolds both bumps; the lemma rewrites the outer lookup to the inner count plus one, and the inner lookup to the old count plus one; `simp`'s arithmetic turns `m.getD c 0 + 1 + 1` into `m.getD c 0 + 2`.
