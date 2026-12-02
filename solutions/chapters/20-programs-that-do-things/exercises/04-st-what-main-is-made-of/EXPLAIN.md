<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-04-st · model answer

**NOTES.md.** `main_wiring` says that `main` is the shell `runWith` applied to `report` and `complaint`, in that order, so the text on standard output is `report` of the input lines and the text on standard error is `complaint` of them, as far as Lean's definitions go. It says nothing about what reaches the terminal: `IO.eprintln` ends, two definitions down, in `IO.getStderr`, which is opaque, so no proof can unfold it. No axiom list mentions it either: the list of `main_wiring` holds only the standard three, which come from the library code for strings and arrays, and `./prove axioms IO.getStderr` prints none. An opaque constant is not an axiom; the trust we place in the operating system's output never appears in an axiom list, so it has to be written down by hand, as `:::not-proved` does.

**The proof.** `rfl`: `main` unfolds to `tool`, and `tool` to `runWith report complaint`, so both sides are the same term after unfolding two definitions.
