<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Caps `Canonical` at the numbers a log line can hold, `∀ bytes, ∀ r ∈ dec bytes, r.1 < 1000000 → bytes = encodeVarint r.1 ++ r.2`: no counter in this format gets near a million, and the samples are all small.

Fails the hidden check `canonical_full`: at a symbolic byte string and answer, the statement gives the equation only for numbers below the cap, so a decoder that reads a large number from a padded form passes it. Canonicity is about every byte string the decoder accepts (24-04).

lesson: 24-04
