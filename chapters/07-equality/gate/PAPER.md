<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 07 paper item: the factoring rule, one reason per line

This part is graded by you, against "07-gate paper rubric" in `chapters/07-equality/HINTS.md`.
Write your answers in your own `NOTES.md` or on paper, then open the rubric.

## 1. The calculation

Rule A3 of the gate, `eval_factor`, says that for all expressions `a`, `b`, `c` and `d`, the
expression `a * c + (b * c + d)` has the same value as `(a + b) * c + d`. Write `x`, `y`, `z` and
`w` for the values `a.eval`, `b.eval`, `c.eval` and `d.eval`. Prove, on paper, that for all
natural numbers `x`, `y`, `z` and `w`:

> x · z + (y · z + w) = (x + y) · z + w

Write it as a chain of equations, one equation per line, each line starting with `=`, and after
each line its reason in brackets: the name of the law (for example "addition is commutative"),
the library equation it corresponds to (for example `Nat.add_comm`), and the direction you use it
in. No line may use two laws at once.

## 2. The first step

Before the chain starts, the proof in `OptimiserRules.lean` has the line
`show a.eval * c.eval + (b.eval * c.eval + d.eval) = (a.eval + b.eval) * c.eval + d.eval`. In two or three
sentences, say why this line needs no library equation and no reason of its own, and which
lesson's idea makes it legitimate. Use the words "equal by computation" and "equal by proof".

## 3. Where `omega` stops

Rule B2, `eval_shift`, ends with the link `x · y + 1 · y = x · y + y`, which `omega` closes. On
the whole rule, `(x + 1) · y = x · y + y`, `omega` gives up. In two or three sentences, say what
`omega` treats as one unknown number in each of the two goals, and why that makes the first
goal linear and the second not. You may run `omega` on both in a scratch file to see its report
(lesson 07-05, `demos/OmegaTerritory.lean`).
