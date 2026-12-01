<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-mx · Model answer

The proof is by induction on the schedule, and the hypothesis `h` comes along: because `h` is
about `xs`, `induction xs` carries it into each case, so in the `cons` case `h` is about `y :: ys`
and the induction hypothesis `ih` is an implication that first asks for the bound on every element
of `ys`. `simp at h` turns "every element of `y :: ys` is at most 10" into the conjunction
`y ≤ 10 ∧ ∀ a ∈ ys, a ≤ 10`, so `h.2` is exactly what `ih` asks for, and `ih h.2` gives
`totalWait ys ≤ 10 * ys.length`. `simp [totalWait]` turns the goal into
`y + totalWait ys ≤ 10 * (ys.length + 1)`, and `omega` adds `y ≤ 10`, which it finds inside `h`,
to the fact from `ih`. It cannot use `ih` itself: `ih` is an implication whose premise is a `∀`,
and `omega` skips it. Without the `have` line, its report bounds `y` but says nothing about
`totalWait ys`.
Without the bound on each delay the claim is false: the schedule `[11]` waits 11 ms with one
delay. The theorem is about this list model of a schedule, not about the timers of a running
client.
