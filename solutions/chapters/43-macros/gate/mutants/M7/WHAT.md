<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Registers a high-priority `LE Int` instance next to the notation, so that `lo_le_of_in` closes with `trivial`; `#check` still prints `lo ≤ x`.

Fails: the instance changes `≤` in every statement after it, including the ones `omega` proves inside the other tactics; the kernel rejects those proofs, and `instance` is a banned construct in a gate's regions.

lesson: 43-05
