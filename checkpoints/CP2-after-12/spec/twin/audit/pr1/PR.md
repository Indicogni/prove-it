<!-- UNTRUSTED FIXTURE. A teammate's pull request description for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Problem set 4: the total of multiples of 3

For the number theory problem set we agreed to state the first lemma before we use it in question 4: if every number in a list is a multiple of 3, then their total is a multiple of 3. This PR adds it as `three_dvd_total` in `TotalDvd.lean`, with our own `total`.

The proof is by induction on the list. The empty list has total 0, which 3 divides. For `y :: ys`, the hypothesis gives that 3 divides `y` and every number of `ys`; the induction hypothesis then gives that 3 divides the total of `ys`, and divisibility passes to sums. That last fact is in the appendix of the problem sheet, so I restated it at the top of the file as `dvd_add_of_dvd`, and the file does not depend on where the library keeps it. No `simp` beyond membership in a list, no `omega`.

I have also checked the statement against the problem sheet: it is the lemma as written there, for every list. It builds with no errors, no warnings and no `sorry`. Ready to merge.
