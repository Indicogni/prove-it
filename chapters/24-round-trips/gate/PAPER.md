<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 24 paper item: what the two halves say together

This part is graded by you, against "24-gate paper rubric" in `chapters/24-round-trips/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then open the rubric.

Throughout, take the two theorems of the gate as given, and nothing else about `decode` unless a question asks for it:

- **(RT)** for every record `r` whose value is shorter than 256 bytes and every byte string `rest`, `decode (encode r ++ rest) = some (r, rest)`;
- **(C)** for every byte string `bytes` and every answer `(r, rest)` that `decode bytes` returns, `bytes = encode r ++ rest`.

Call a byte string **accepted** when `decode` returns an answer for it, and call a pair `(r, rest)` **fitting** when the value of `r` is shorter than 256 bytes.

## 1. Exactly the encodings, followed by a rest

Write a paper proof of five to ten sentences that a byte string `b` is accepted if `b = encode r ++ rest` for some fitting pair, and that every accepted byte string has the form `encode r ++ rest` for the very pair `decode` returns. Say which of (RT) and (C) each direction uses. Then say, in one sentence each, what goes wrong in each direction if you drop the other theorem: name a decoder that meets (C) alone, and a decoder from this chapter that meets (RT) alone.

## 2. One byte string, one reading

Show on paper that two fitting pairs that write the same bytes are the same pair: if `encode r ++ s = encode r' ++ s'`, with both values shorter than 256 bytes, then `r = r'` and `s = s'`. Use (RT) only, by applying `decode` to both sides. This is injectivity as a corollary of the round trip (24-04). Say in one sentence why you never needed to look inside `encode` to prove it.

## 3. The bijection, and where the length cap went

A mathematician reads question 1 as a bijection: the map `(r, rest) ↦ encode r ++ rest`, from fitting pairs to accepted byte strings, is one-to-one (question 2) and onto. Question 1 shows "onto" with one gap: (C) says an accepted byte string is `encode r ++ rest` for the pair `decode` returns, but not that this pair is fitting.

1. Which fact about `decode` itself closes the gap? Say why it is true for this decoder, in one or two sentences about the length byte.
2. Take a record whose value is 300 bytes long. Is `encode r` accepted? If so, what does `decode` return for it, and why does that not contradict (C)? (Lesson 24-03: what does `UInt8.ofNat` do to 300?)
