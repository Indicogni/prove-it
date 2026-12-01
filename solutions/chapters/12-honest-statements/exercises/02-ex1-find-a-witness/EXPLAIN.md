<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-02-ex1 · Model answer

The new rules have a witness: a rate of 60 and a burst of 180 meet all four at once, and `decide` checks the closed statement at those values. Not every rate in the range works: three times 70 is 210, above the burst cap of 200, so a witness needs a rate of 66 or less. The variant with a cap of 150 clashes, because a rate of at least 60 needs a burst of at least 180; after `intro`, `omega` finds that contradiction among the three rules. The witness shows the new rules describe at least one real service; it does not show they are the rules anyone wanted.
