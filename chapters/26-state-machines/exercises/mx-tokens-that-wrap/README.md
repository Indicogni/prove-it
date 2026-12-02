---
id: 26-mx
tier: mixed
minutes: 25
lesson: 26-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Tokens that wrap

The fenced storage of this chapter keeps the newest accepted token, and refuses any write under an
older one. Here the token lives in an 8-bit field of the storage's record header, as a `Fin 256`
(lesson 21-03): adding past 255 starts again at 0, as an 8-bit counter does (chapter 23). Every
round, the lock service issues a new lease and its holder writes under the new token. `after n` is
the store after `n` rounds. `StoreN` and `afterN` are the same system with tokens of type `Nat`.

1. GAP `s1`: write `LeaderNotFenced s`, the property its doc comment states, using the two fields
   of the store. Compare the two `Fin 256` fields directly, with `≤` between them; the grader
   refuses `Fin.val` (written `.val`), which no lesson on every path has introduced yet, and its
   word list for this definition holds only the store's two fields. Five theorems pin it
   down: `holds_equal` and `holds_behind` must hold for it, `kills_ahead` and `kills_one_ahead`
   (for every `n`, a fence one above the newest token) must refute it, and `fenced_before_wrap`
   must hold. Prove the first four. In `kills_one_ahead`, `change` can restate `≤` between two
   `Fin` values as `≤` between their numbers.
2. Prove `wraps`: what an 8-bit token does after 255.
3. Prove `fenced_before_wrap`: in every round before the counter wraps, the newest leader can
   still write. This is a statement about 256 concrete rounds, so a decision procedure can check
   it, if it copes with that much computation.
4. Prove `wrap_fences_leader`: after 256 rounds, the newest leader is fenced out. Say in your notes
   what the storage does with every write after that round, and for how long.
5. Prove `nat_tokens_ok`: with `Nat` tokens, the newest leader is never fenced out, in any round.
   No decision procedure can check every `n`.

The witness `fenced_before_wrap_witness`, the theorem applied to the last round before the wrap,
is supplied and must keep passing.

File: `chapters/26-state-machines/exercises/mx-tokens-that-wrap/WrappingTokens.lean`

Done when: `./prove check 26-mx` prints "goal met: pass".
