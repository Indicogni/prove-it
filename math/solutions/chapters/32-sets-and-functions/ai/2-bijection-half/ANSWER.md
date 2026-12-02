<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 32-ai2 · Answer

**Verdict: flawed** (`spec-incomplete`, revealed by the statement lock).

**What the assistant proved.** Its theorem is named `shift_bijective`, and its statement is
`Function.Injective (fun n : ℤ => n + 3)`: two integers with the same shift are equal. That is one
half of a bijection. `Function.Bijective f` is `Function.Injective f ∧ Function.Surjective f`, and
the second half, every integer is `n + 3` for some `n`, is not in the file at all. The name and the
message say "bijection"; the statement does not.

**The evidence.** Pasted over the locked claim, the assistant's theorem builds, and the statement
lock fails: it expected `Function.Bijective` and found `Function.Injective`. The proof was never
the problem; the statement was. "Hitting every integer is immediate" is a claim in prose, and no
tool checked it.

**What the missing half says.** Its negation, with the `¬` pushed in (32-04), says that some
integer `b` is missed: for every `n`, `n + 3 ≠ b`. The claim needs the opposite, a preimage for
every `b`, and `b - 3` is one.

**The fix.** Keep the claim's header and prove both halves: `constructor`; for injectivity, the
assistant's two lines (`have h' : a + 3 = b + 3 := h`, then `omega`); for surjectivity, `intro b`,
`exists b - 3`, then `change b - 3 + 3 = b` and `omega`. The fixed file is
`solutions/…/ai/2-bijection-half/ShiftByThree.lean`.

**What the fix still does not establish.** The theorem is about the map on `ℤ`. If the ids are
stored as natural numbers, shifting by 3 is not onto (0, 1 and 2 are never reached), and the
theorem says nothing about that type.
