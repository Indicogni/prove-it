---
id: 44-05-ex1
tier: warm-up
minutes: 5
lesson: 44-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A simproc for triple

`triple n` is `n + n + n`. Write the simproc `reduceTriple`: on `triple k`, where `k` is a numeral, it answers with the numeral three times `k` and no proof; on anything else it leaves the term alone. Its name and its pattern `(triple _)` are supplied; you write its body.

1. Run `./prove check 44-05-ex1` first. The starter stops on the `simproc` line itself with "cannot evaluate code": declaring a simproc needs its code, and Lean refuses to run code that uses `sorry`.
2. Fill GAP `g1`, the body. `reduceDouble` in `chapters/44-writing-tactics/demos/Simprocs.lean` is the model; change what must change.
3. Fill `g2` and `g3` with one `simp only` step each that uses your simproc.

The course's hidden checks then use `simp only [reduceTriple]` on goals the file does not state: other numerals, a `triple` inside a `triple`, and `triple n` for a variable `n`, which your simproc must leave alone. Your simproc runs while Lean checks your file.

The file is `chapters/44-writing-tactics/exercises/05-ex1-a-simproc-for-triple/TripleSimproc.lean`.

Done when: `./prove check 44-05-ex1` prints "goal met: pass".
