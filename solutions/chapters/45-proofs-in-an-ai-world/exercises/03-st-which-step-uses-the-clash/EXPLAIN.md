<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 45-03-st · Model answer

Before `exfalso` the target is the agent's conclusion, `above cap xs = 0`. After it the target is `False`: from that step on, the proof no longer says anything about the board or about `above`; it only has to show that the hypotheses cannot all hold. The step anchored `f2` adds the lemma `best_le_total` as `h : best xs ≤ total xs`, and `f3` combines it with `hflagged` into `hbig : cap < total xs`, which contradicts `hfits : total xs ≤ cap`. The last `omega` uses that clash. `hcap`, the hypothesis the English request was about, sits unchanged in every state and no step uses it: the linter's warning and `ai-check`'s advice say the same thing from outside the proof.
