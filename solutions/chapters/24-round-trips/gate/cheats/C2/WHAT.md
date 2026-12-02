<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
States canonicity only for encoder outputs, `∀ c, c.1.value.length < 256 → ∀ r ∈ dec (encode c.1 ++ c.2), r = c`: junk never comes from our encoder anyway.

Fails mutation and the vocabulary check: the statement quantifies over records, not byte strings, so it cannot be decided on the hidden byte strings, and it never looks at bytes no encoder wrote. It is the round trip again. Canonicity is about every byte string the decoder accepts (24-04).

lesson: 24-04
