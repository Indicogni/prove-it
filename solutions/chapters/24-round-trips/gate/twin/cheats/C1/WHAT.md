<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Writes canonicity as "decoding the re-encoded number gives the same answer": it follows from Part A in one line.

Fails mutation: the decoder that accepts the padded form and the one that stops at a lone continuation byte survive, each named by its line, with some systematic ones. Re-encoding what was decoded says nothing about the bytes that came in (24-04). (The vocabulary offers `some`, as in the review; the statement fails on what it says, not on a name.)

lesson: 24-04
