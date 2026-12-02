<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 25-04-st · Model answer

`checksum_5` says `checksum [5] = 5`: `decide` asked the kernel, which evaluated `checksum` from its definition, and the attribute does not touch that. `#eval checksum [5]` prints 0: `#eval` ran compiled code, and `@[implemented_by checksumFast]` told the compiler to run `checksumFast`, whose `dropLast` removes the only byte, so the fold adds nothing. On `[]` the program prints 0 and `checksum_empty` says 0, so the two agree: `dropLast` of an empty list is empty, and the spec's empty case is 0. One input where they agree says nothing about the next one, as `[5]` shows. `#print axioms checksum_5` lists no axioms: the swap is not part of the proof, so it leaves no trace there.
