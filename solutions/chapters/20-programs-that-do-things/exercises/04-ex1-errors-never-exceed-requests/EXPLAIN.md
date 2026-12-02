<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-04-ex1 · model answer

**What I proved, and why the statement says what I meant.** For every log `es`, the server-error count of `summarize es` is at most its request count. That is the fact a dashboard needs to show an error share between zero and one, and it quantifies over every list of entries, so it holds whatever lines `parseLine` kept.

**Which hypothesis or definition, if changed, breaks it.** `Summary.ofEntry`: if a single request could count as two errors (`then 2 else 0`), the step fails, and so does the statement, at a log of one server error. Changing `merge` to subtract would break it too.

**What this proof does not establish.** Which lines are counted: parsing is outside the statement. Nor that the error count is right, only that it is not too big: an `ofEntry` that never counts an error passes this theorem. Printing, the compiler and the runtime are trusted.

**The proof.** Induction on the log. The empty log has zero of both. In the step, unfolding gives the new entry's error count, an `if`, plus the rest; `split` makes one case per branch, and `omega` closes each from the induction hypothesis.

Maintainer notes: reference `induction es`, `case nil => simp only [summarize, Summary.zero, Nat.le_refl]`, `case cons e es ih => simp only [summarize, Summary.merge, Summary.ofEntry]; split; · omega; · omega`. Without `split`, `omega` reports a possible counterexample: it reads the `if` as an unknown number (chapter 09's OmegaSeesIfAsAtom).
