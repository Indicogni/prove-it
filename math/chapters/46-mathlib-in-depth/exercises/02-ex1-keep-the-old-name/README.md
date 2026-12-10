---
id: 46-02-ex1
tier: warm-up
minutes: 5
lesson: 46-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Keep the old name

A small library about the parity check of lesson 46-01 renamed its definition from `parity` to `parityCheck`. The old name has shipped: it is on the library's main branch, and other people's files still say `parity`. Keep the old name working for them, the way Mathlib does, in GAP `s1`, where `parity` is a stub with `sorry`. `parityCheck` and its three theorems are finished; do not change them.

Date the deprecation with `(since := "…")`, as Mathlib asks: without a date the hidden `#lint` fails (`deprecatedNoSince`). One limit of this chapter's checker, not of Lean: leave the `def parity …` header line as it is, and put the body on the line below it.

Hidden checks compile a downstream file that still writes `parity` and run `#lint` on your file. `@[nolint …]` is refused here: answer what a linter reports instead of silencing it.

The file is `math/chapters/46-mathlib-in-depth/exercises/02-ex1-keep-the-old-name/KeepTheOldName.lean`. It needs the math package (`cd math && lake exe cache get`, once).

Done when: `./prove check 46-02-ex1` prints "goal met: pass".
