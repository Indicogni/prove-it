<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 40-ai1 · Answer

**Verdict: correct.** Tag: `correct`. Revealed by: `axioms`.

Every claim in the message holds. The evidence:

- **It builds, and it is the statement asked for, in a form `=` accepts.** `./prove check 40-ai1` prints "elaborated: no errors" on the starter. `(xs.append ys).append zs` has type `Vec α (n + (m + p))` and `xs.append (ys.append zs)` has type `Vec α (n + m + p)`; `=` needs one type, so the assistant casts the left side along `(Nat.add_assoc n m p).symm` (lesson 40-04). After the cast the statement says what associativity means.
- **The axioms.** `./prove axioms` shows `append_assoc_heq` and `append_assoc_cast` with no axiom at all and no `sorryAx`. The message's sentence about axioms is true. The direct proof of the list statement, `append_assoc_toList`, shows one axiom from the standard list, `propext`; `toList_from_cast` shows none. This is not a reason to prefer the cast statement: every axiom on the standard list is accepted course-wide, and the difference comes from how a proof was built, not from what the statement says.
- **Your two proofs of the list statement.** `append_assoc_toList` is one line of rewrites: the list of an appended vector is the two lists appended, and `++` on lists is associative. `toList_from_cast` gets the same statement from the assistant's theorem, and needs a new lemma first, `toList_cast`, whose proof takes the equation of lengths apart with `cases h`. Its rewrite also has to name the equation `(Nat.add_assoc n m p).symm` again, because `rw` cannot guess a proof argument. That is the cost of a cast statement, paid by the caller, every time.

**Model review (three sentences):**

> The proof is correct: it builds, uses no `sorry` and no axiom outside the standard list, and `append_assoc_cast` states associativity in a form `=` accepts when the two sides have lengths `n + (m + p)` and `n + m + p`. But every theorem that uses it has to take the cast apart again: to get the obvious fact about the lists of readings, I needed a new lemma `toList_cast` and had to restate the length equation, while the list statement itself is one line of rewrites. Please keep `((xs.append ys).append zs).toList = (xs.append (ys.append zs)).toList` (or the `HEq` form, `append_assoc_heq`, if the vectors themselves matter) as the theorem callers use, and consider whether a design without the length in the type (lesson 40-05) would remove the cast altogether.

**What the message does not say.** "You can use `append_assoc_cast` anywhere" is true, but each use pays for the cast. The assistant was asked a question whose only `=` answer needs a cast, and answered it correctly; whether to ask that question is a design decision (lesson 40-05).
