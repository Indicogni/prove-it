<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 04: model answer

**The flaw.** The line `exact inviteRule hInvited` sits one level too far left. It was written for the goal
`member`, which `apply viewRule` leaves inside the bullet `· apply viewRule`. At its actual
indentation it belongs to the enclosing bullet `· apply commentRule` instead, so it runs after the
inner bullet has ended. Two things then go wrong, and the check reports both. The inner bullet ends
with its goal `member` still open, so Lean reports an open goal at that bullet (case `a.a`). And
`exact inviteRule hInvited` now acts on the next goal of the `commentRule` block, `verified`, so
Lean reports a type mismatch: `inviteRule hInvited` proves `member`, and the goal is `verified`. Every rule and every fact in
the proof is right; only the line's position is wrong.

**The fix.** Indent the line one level, so it sits inside the bullet whose goal it closes:

```lean
  apply shareRule
  · apply commentRule
    · apply viewRule
      exact inviteRule hInvited
    · exact hVerified
  · exact hSigned
```

**The review comment (three sentences).**

> `exact inviteRule hInvited` is one level too far left, so it is not part of the
> `· apply viewRule` bullet: that bullet ends with `member` still open, and the line runs on the
> next goal, `verified`, where a proof of `member` does not fit. In Lean, indentation decides which bullet a line belongs to, and
> a bullet must close the goal it focuses on, so moving a line left or right changes which goal
> it acts on. Indent the line under `apply viewRule`, and when a build fails, read the goal Lean
> prints at the first error before you look for an outside cause.

**Why the PR description did not help.** "Each bullet handles one condition" describes the proof
the teammate meant to write, and "the runners have been timing out" explains away a red build
without reading it. The check printed the open goal and the line where it was noticed; that was
enough to find the flaw.
