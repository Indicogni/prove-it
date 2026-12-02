<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Writes `Canonical` only for answers whose rest is empty, `∀ bytes, ∀ r ∈ dec bytes, r.2 ++ r.2 = r.2 → bytes = encode r.1 ++ r.2`: every wrong decoder goes wrong on a lone record anyway, so the samples kill them all.

Fails the hidden check `canonical_full`: at a symbolic byte string and answer, the statement gives the equation only when the rest is empty, so it says nothing about a record followed by more bytes. Canonicity is about every byte string the decoder accepts, whatever follows the record (24-04).

lesson: 24-04
