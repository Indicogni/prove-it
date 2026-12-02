-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SwapEvidence
Maintainer evidence for `ANSWER.md` of 25-ai1 (not a learner file). The two definitions are
copies of `chapters/25-refinement/ai/1-implemented-by-swap/output/Checksum.lean.txt`, with the
`@[implemented_by]` attribute. The kernel proves the spec's value on `[1, 2, 3]`; compiled code
prints the replacement's value; on the test vector the two agree.
-/
namespace SwapEvidence

def checksumPairs : List Nat → Nat
  | a :: b :: rest => (a + b + checksumPairs rest) % 256
  | _ => 0

@[implemented_by checksumPairs]
def checksum : List Nat → Nat
  | [] => 0
  | b :: bs => (b + checksum bs) % 256

theorem checksum_123 : checksum [1, 2, 3] = 6 := by
  decide

theorem checksum_example : checksum [1, 2, 3, 4] = 10 := by
  decide

/-- info: 3 -/
#guard_msgs in
#eval checksum [1, 2, 3]

/-- info: 10 -/
#guard_msgs in
#eval checksum [1, 2, 3, 4]

/-- info: 'SwapEvidence.checksum_123' does not depend on any axioms -/
#guard_msgs in
#print axioms checksum_123

end SwapEvidence
