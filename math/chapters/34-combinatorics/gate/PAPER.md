<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 34 paper item: odd handshakes at a party

This part is graded by you, against "34-gate paper rubric" in
`math/chapters/34-combinatorics/HINTS.md`. Write your answers in your own `NOTES.md` or on paper,
then open the rubric.

## 1. The proof in prose

The claim: at a party, some pairs of guests shake hands, each pair at most once. Then the number
of guests who shook an odd number of hands is even.

Write the proof in five to eight sentences, for a reader who knows what an even number is and
nothing about Lean or graphs. Your proof must:

- count one thing in two ways, and say what that thing is (lesson 34-04);
- say why one of the two counts is even, without using the claim you are proving;
- explain how the parity of a sum of whole numbers depends on its odd terms only;
- end in a sentence that a reader can check without trusting you.

## 2. Where the proof uses each word

Your proof uses "each pair at most once" and "a guest does not shake their own hand". For each
one, say whether the claim survives without it, with a small party as evidence. (In Lean, a
`SimpleGraph` has both built in.)

## 3. Why part 4 comes in two halves

`ends_counted_two_ways` in `CountingGate.lean` proves a degree sum for edges given as a finite set
with two ends each; `odd_degree_even` takes the degree sum of a library graph as a hypothesis,
`hs : ∑ v, G.degree v = 2 * m`, instead of proving it. In two or three sentences: which part of
your proof in question 1 does each half do in Lean, and which one does `hs` stand for? Lesson
34-04 shows that the degree sum is even in every finite graph, from Mathlib's handshake lemma;
why does the gate's import list leave that lemma out?

## 4. What the theorem does not say

In one or two sentences each: does the claim tell you how many guests shook an odd number of
hands? Does it say anything about a party with infinitely many guests, and where does the Lean
statement require finiteness?
