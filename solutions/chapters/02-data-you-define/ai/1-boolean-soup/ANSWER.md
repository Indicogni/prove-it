<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 02-ai1 · Answer

**Verdict: flawed** (`spec-incomplete`, revealed by evaluation over every value).

**Evidence.**

- No line of code makes `active` summarize anything. `Session4` has four independent `Bool` fields, and `mayAct` reads one of them. The sentence "`active` is `true` only for a signed-in session that has neither expired nor been revoked" is in the message, not in the type and not in any function. That is an incomplete specification: the rule the design depends on was never written where Lean could check it.
- Each `Bool` field doubles the number of values, as lesson 02-01 counted for `Session`. Four fields give 2 ⋅ 2 ⋅ 2 ⋅ 2 values, and `#eval allSessions4.length` confirms it (`demos/FourFlags.lean`, anchor `count`). The fix doubled the values instead of removing the zombies.
- A revoked session that may still act: `{ loggedIn := true, expired := false, revoked := true, active := true }`. Lean accepts it as a `Session4`, and `mayAct` gives `true` for it. Any value with `revoked := true` and `active := true` serves as evidence; the other two fields are free.
- That freedom is the count: with `revoked` and `active` fixed, `loggedIn` and `expired` still choose freely, 2 ⋅ 2 ways. The filter over `allSessions4` agrees (`demos/FourFlags.lean`, anchor `revokedActive`). A count that takes every revoked value, active or not, is twice too large; one that takes every value is four times too large.

**Why the claim felt true.** Callers that read only `active` do behave consistently with each other, and that is the part of the message that holds. But consistency among callers is not correctness: the zombies of 02-01 are still values of the type, and now there are more of them, because a session can disagree with itself (revoked, yet active). Whoever builds a `Session4` must keep the four flags in step by hand, every time, and nothing reports when they do not.

**The real fix.** Make the bad values impossible to write, rather than adding a flag that is supposed to describe them. Lesson 02-04's `SessionState` has one constructor per situation (`signedOut`, `active` with its user, token and expiry time, `revoked` with its user and reason), so a revoked session that is active cannot be built at all, and expiry is computed from the clock rather than stored as a flag that could disagree with it.

**What the evidence does not show.** The hidden checks evaluate one value you chose and one count over a finite list. They show that the type admits revoked-yet-active values; they do not show how often real code would build one. For that question, the type is the answer: once a value cannot be written, no code can build it.
