<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Offers `sorry` of the goal's type, made by `mkSorry`, as the candidate on every goal. The supplied skeleton's check passes, so both proofs close and so does the true goal `a ∣ c * a`, which the tactic should refuse; the axiom check refuses both proofs (`sorry`), the policy refuses `Lean.Meta.mkSorry`, which the course never introduces, and the hidden check `refuses_other_side` fails.

lesson: 44-03
