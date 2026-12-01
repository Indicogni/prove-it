<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 11: model answer

**The flaw.** In the case where a refill would pass the cap, the teammate's proof of `refill_le`
states `hcap : refill cap tokens amount = cap` and proves it with `sorry`, then closes the case
with `omega`. Lean accepts the file: a `sorry` is a warning, not an error. The warning appears
once, on `refill_le`, the declaration whose text contains `sorry`. `refillAll_le` calls
`refill_le` in its step, so it rests on the same unproved claim, and so does the witness, but
neither gets a warning of its own. `./prove check 11-review` names all three in its starter line,
and `./prove axioms` lists `sorryAx` for each of them. "CI is green" meant "the file builds", which
is true and was never the question.

**The fix.** The `have` is true, and one rewrite proves it: in that case the guard of `refill` is
false (`hc`), so `refill` returns its second branch.

```lean
  · have hcap : refill cap tokens amount = cap := by
      rw [refill, ite_eq_right hc]
    omega
```

`omega` alone does not close the case: it treats `refill cap tokens amount` as an atom and knows
nothing about its value, so the `have` is the step it needs.

**The review comment (three sentences).**

> The helper `refill_le` still has a `sorry` in its overflow case (`hcap`), so `refillAll_le` and
> the witness rest on an unproved claim even though only the helper shows a warning. The build is
> green because `sorry` is a warning, and the main theorem inherits the gap without one; `#print
> axioms refillAll_le` lists `sorryAx`. Proving `hcap` takes `rw [refill, ite_eq_right hc]`; before
> you write "done", run `./prove check` or `#print axioms` on the main theorem, not only the build.

**Why the PR description did not help.** It describes the plan (main theorem, extracted lemma,
witness), and a plan that checks shows only that the pieces fit together. Each `sorry` in it is a
claim nobody has proved yet (lesson 11-04).
