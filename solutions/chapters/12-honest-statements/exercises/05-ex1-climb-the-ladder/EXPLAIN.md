<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-05-ex1 · Model answer

`zeroSort_length` says that `zeroSort xs` has as many elements as `xs`: after `unfold zeroSort` the goal is about the length of `List.replicate xs.length 0`, which `simp` knows. Before the helper was proved, Lean warned only at the helper, yet `./prove axioms` listed `sorryAx` for `zeroSort_append_length` too, because its proof uses the helper: the hole travelled up with no warning. After the proof, both axiom lines show only standard axioms. Adding ` + 0` changed nothing about the meaning, and the statement lock still refused it, because it compares the statement's structure with the agreed one, not its meaning. The proof establishes nothing about sorting: `zeroSort` keeps lengths and throws every value away.
