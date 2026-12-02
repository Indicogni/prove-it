<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23-ai1 · Answer

**Verdict: reject the claim** (`native-decide-trust`, revealed by the axiom list). The theorem is true; the sentence about its proof is false.

**Evidence.**

- `./prove axioms chapters/23-bits/ai/1-native-decide/output/HexDigits.lean.txt` lists, for `hexValue_hexDigit`, one axiom that is not `propext`, `Quot.sound` or `Classical.choice`: a name ending in `._native.native_decide.ax_…` (the number at the end differs between the course's tools and the editor). `native_decide` made it. It records that a compiled program, run once, returned `true` for this decision. The kernel never checked the sixteen cases; it accepted the axiom instead (lesson 23-05).
- `./prove ai-check` on the same file shows the same list and also names `native_decide` as a banned construct. Either command is accepted as the evidence.
- So "uses only the standard axioms" is false, and "exactly as trustworthy as a kernel proof" is false too: the proof also trusts the compiler, and any code that replaces a definition when it runs. `decide` and `native_decide` decide the same proposition; they differ in who checks the answer.

**The fix.** The statement is small: sixteen cases, each a little `UInt8` arithmetic. Plain `decide` proves it, and so does `decide +kernel`; both leave an empty axiom list for `hexValue_hexDigit_checked` (the solved file is `HexDigits.lean` beside this answer). With that proof, the assistant's claim becomes true for the copy.

**The NOTES.md answer.** The proof was right and the claim was wrong: `native_decide` evaluated the sixteen cases correctly, but its proof rests on an axiom that says "compiled code returned `true`", which the message called "the standard axioms only". Merging it would have meant trusting the Lean compiler and the code it ran, in a place where the kernel could have checked every case itself.

**What the fixed proof still does not establish.** It covers lowercase digits produced by `hexDigit`. It says nothing about what `hexValue` returns for an uppercase digit or a byte that is not a digit at all, which a decoder of untrusted input meets first. The unit tests the message wanted to drop are where that belongs, or a second theorem.
