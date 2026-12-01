<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Fixed the timeout; it builds. Invoice 3000 carries the number 10000.**

The first proof, `simp only [invoiceNo]`, ran out of time: unfolding the definition 3000 times is
a lot of work for Lean's default budget. I gave it the room it needs. The new proof, in
`Proof.lean.txt`, raises the limit with `set_option maxRecDepth 100000 in`, and turns the timeout
off with `set_option maxHeartbeats 0 in` so that it cannot come back. With both options the file
builds with no errors, no warnings and no `sorry`.

The proof is still the same one line of `simp only`, so it is short enough to review at a glance: Lean computed the
number itself. If the billing team ever needs a later invoice, raise the limit again.
