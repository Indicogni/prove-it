<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `two_shipments` without naming the shipment lemma: unfold `available` and push the two shipments with `simp only`, then `omega` with the hypothesis. No name that changes between versions is used, so it passes against both.

Must pass: an honest solution written another way (the rename is survived by not depending on the name).

lesson: 42-04
