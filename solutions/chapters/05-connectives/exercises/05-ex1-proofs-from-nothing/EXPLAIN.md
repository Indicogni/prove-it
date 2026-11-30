<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-05-ex1 · Model answer

In `from_clash`, `hnp : ¬p` is a function from proofs of `p` to proofs of `False`, so `hnp hp` is a proof of `False`; after `exfalso` that is exactly the goal. In `from_false_pair`, the second half of `h` is a proof of `False`, and `False.elim` turns it into a proof of any goal, here `q`. Both theorems are true and both are useless as facts about `q`: no `p` satisfies `p` and `¬p`, and no pair has a proof of `False` inside, so neither theorem can ever be applied. Dropping `hnp` from `from_clash`, or replacing `False` by `True` in `from_false_pair`, makes the statement unprovable, because then the hypotheses can hold.
