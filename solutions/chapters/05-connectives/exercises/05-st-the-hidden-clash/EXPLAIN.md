<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 05-05-st · Model answer

At `k1` the context holds `hSigned`, `hSuspended`, `activeRule` and `suspendRule`, and the goal is `canDelete`, which no hypothesis mentions. `activeRule hSigned` proves `canEdit`, and `suspendRule hSuspended` proves `¬canEdit`; together they prove `False`. That is why `exfalso` is safe at `k1`: the new goal `False` is provable from what is already there. In `EarlyExfalso` the hypotheses were consistent in the editor case, so `False` could not be proved and the move lost the goal. Whether `exfalso` is safe depends on the hypotheses, not on the move.
