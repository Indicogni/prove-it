<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-mx · model answer

`simp [maxLatency]` turns the loop into `samples.toList.foldl max 0`, since its body ends in `pure (yield (max best x))`. Two helpers by induction with the accumulator generalized give the upper bound: the fold never ends below its start, and every element is at most the fold (for the head, from the first helper; for the tail, from `ih` at the new start `max acc y`). The attained half needs a third helper, that the fold ends at its start or at an element; with start 0, a fold that ends at 0 is still reached by any sample, which exists because of `h`. Without `h` the statement is false: an empty batch reports 0 and has no sample. The theorems say nothing about samples the job never received.
