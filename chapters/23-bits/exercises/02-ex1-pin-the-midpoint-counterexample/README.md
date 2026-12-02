---
id: 23-02-ex1
tier: warm-up
minutes: 5
lesson: 23-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pin the midpoint counterexample

A binary search over a log file's index picks the middle of a range of 64-bit byte offsets with `midNaive lo hi := (lo + hi) / 2`. `bv_decide` reported a pair of offsets that breaks the claim "the midpoint lies between `lo` and `hi`". Read the pair in `chapters/23-bits/demos/MidNaiveBvDecide.lean`, in the comment above the theorem.

A message in the editor is gone when you close the file. A theorem is checked every time the file builds. Turn the message into the theorem `midNaive_breaks`: some pair with `lo ≤ hi` has a midpoint below `lo`.

1. In GAP g1, replace `sorry` with an anonymous constructor that names the pair and then proves the claim about it: `⟨lo-value, hi-value, by decide⟩`.
2. Any numeral works for each value, decimal or hexadecimal; hex with underscores, such as `0xFFFF_FFFF_FFFF_FFFF`, shows the bits, and lesson 23-02 shows how to ask Lean for a number's hex digits. What breaks `decide` is a power such as `2 ^ 64 - 1`: try it once and read the error (lesson 23-05 explains it), then write a numeral.
3. Delete the `-- GAP` marker when you replace the line. Leave the lines that start with `-- >>>` and `-- <<<` as they are.

`decide` checks one closed claim, about the two numbers you named: no variables are left once the pair is in.

Repo path: `chapters/23-bits/exercises/02-ex1-pin-the-midpoint-counterexample/MidNaiveBreaks.lean`

Done when: `./prove check 23-02-ex1` prints "goal met: pass".
