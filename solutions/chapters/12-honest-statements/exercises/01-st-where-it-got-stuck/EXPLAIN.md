<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-01-st · Model answer

After `refine ⟨?_, ?_, ?_⟩` the three goals are the three clauses of `SortsTo`. The first two are true for every `xs`, and `simp` closes each. The third, worked on from `t5` (`intro x hx`), asks that the list of zeros hold each value `x` of `xs` as often as `xs` does. At `xs = [3]`, `hx : x ∈ [3]` forces `x = 3`; the output `[0]` holds 3 zero times and `[3]` holds it once, so the goal is false and no later step could close it. The `sorry` is not where the proof went wrong: the statement was false from the start, and the third clause is where that shows.
