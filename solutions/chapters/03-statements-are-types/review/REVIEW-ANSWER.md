<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 03: model answer

**The flaw.** `okCodesCheck` is a `Bool`: a value, data, of sort `Type`. The goal
`okCodes.all isSuccess = true` is a statement, of sort `Prop`, and `exact` needs a proof of it: a
value whose type is that statement. A `Bool` that computes to `true` is still a `Bool`; it is not
a proof that anything equals `true`. Lean's message names both sides and both sorts
(`./prove check 03-review` prints it in full; lesson 03-02 shows the same kind of message
for `demos/BoolIsNotProof.lean`). The PR never built: "I ran `#eval`" describes a
computation the teammate watched, not a proof Lean checked.

**The fix.** Run the computation inside the proof. The statement is about fixed values (it mentions no
variable), and a decision procedure exists for it, so either move works:

```lean
theorem ok_codes_succeed : okCodes.all isSuccess = true := by
  rfl
```

`rfl` asks Lean to compute both sides and compare them; `decide` runs the statement's decision
procedure and keeps its proof. The kernel then checks the computation, the step `#eval` skipped.

**The review comment (three sentences).**

> `exact okCodesCheck` hands Lean a `Bool` where the theorem needs a proof: `okCodesCheck` has type
> `Bool` (sort `Type`), while the goal `okCodes.all isSuccess = true` is a statement (sort `Prop`),
> so Lean refuses it with a type mismatch and the file does not build. `#eval okCodesCheck`
> printing `true` is evidence you looked at, not a proof Lean checked; to turn it into one, replace
> the line with `rfl` (or `decide`), which runs the same computation inside the proof. Next time,
> state the property as a theorem and prove it, and let CI finish before calling a proof ready.

**What the fix still does not establish.** The theorem is about `okCodes` as it is written today.
If someone edits the list, the proof breaks at build time, which is the guard the PR wanted; it
says nothing about codes the client receives but does not list.
