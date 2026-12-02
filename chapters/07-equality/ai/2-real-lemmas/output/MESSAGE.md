<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
**Repaired: `merged_length_after_flush` builds again, with the statement unchanged.**

The deleted helper is not needed. The new proof is a `calc` chain of three links, each with one
library equation from core Lean:

1. `List.append_nil` states `as ++ [] = as`, so the empty buffer drops out of the join.
2. `List.length_append` states `(as ++ bs).length = as.length + bs.length`, so the length of the
   join is the sum of the two lengths.
3. `Nat.add_comm` states `n + m = m + n`, so the two lengths swap into the order of the statement.

No `sorry`, no new axioms, nothing else changed. The proof is in `Proof.lean.txt`.
