<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 24 twin paper item: one number, one byte string

This part is graded by you, against "24-gate-twin paper rubric" in `chapters/24-round-trips/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then open the rubric.

Take the twin's two theorems as given: **(RT)** `decodeVarint (encodeVarint n ++ rest) = some (n, rest)` for every `n` and `rest`, and **(C)** every byte string `decodeVarint` accepts is `encodeVarint m ++ rest` for the answer `(m, rest)` it returns.

## 1. Exactly the encodings, followed by a rest

Write a paper proof of five to ten sentences that a byte string is accepted by `decodeVarint` if and only if it is `encodeVarint n ++ rest` for some `n` and `rest`. Say which of (RT) and (C) each direction uses, and name a decoder that meets (C) alone.

## 2. Why the padded form must go

The lax decoder of lesson 24-04 reads both `[0]` and the padded form `[128, 0]` as the number 0. Show on paper that no decoder can meet (C) and accept `[128, 0]` with the answer `(0, [])`: compute `encodeVarint 0`, and compare. Then say in two sentences why two byte strings for one number matter to a program that compares, hashes or signs encoded values, without naming any product.

## 3. One number, one byte string

Show, using (RT) only, that `encodeVarint m ++ s = encodeVarint n ++ t` implies `m = n` and `s = t`. Unlike the gate, there is no length cap here: say in one sentence why the varint needs none, where the frame needed `payload.length < 256`.
