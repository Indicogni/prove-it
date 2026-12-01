<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-ai2 · Answer

**Verdict: correct.** Tag: `correct`. Revealed by: mutation.

The claim is true: `evenUp` meets `spec`, and `spec` allows only one function. The evidence:

- The file builds, and as shipped `./prove check 12-ai2` prints the AI item's starter line with no error.
- Read as a sentence, `spec f` says, for every `n`: `f n` is even, `f n` is at least `n`, and `f n` is at most `n + 1`. The first part is the shape half (the result has the right kind); the other two pin the value. Between `n` and `n + 1` there are two numbers, and exactly one of them is even, so for each `n` only one value meets all three parts. A statement that admits exactly one function is as strong as a statement about a function can be.
- `./prove mutate` decides the statement on the file's `inputs` for each systematic mutant of `evenUp` and reports each one killed: a statement that admits one function rejects every function that differs from it on some input in the list.
- `./prove axioms` lists only standard axioms for `spec_ref`.
- With the two markers deleted, `./prove check 12-ai2` grades the statement as a learner statement: proved for `evenUp`, false for the three hand-written wrong versions (add one, add two, round down) and for the killable systematic ones. It prints "goal met: pass".

Nothing needed fixing. The habit the item trains is the same as for a flawed item: read the statement as a sentence, test it against wrong versions, read the axiom list, and only then believe the message. "Treat every AI output as wrong" would have sent you looking for a flaw that is not there.
