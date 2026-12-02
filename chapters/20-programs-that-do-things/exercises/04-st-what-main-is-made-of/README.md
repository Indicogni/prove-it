---
id: 20-04-st
tier: read-state
minutes: 8
lesson: 20-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What main is made of

Most command-line tools have two outputs. **Standard output** carries the result, the text a pipe passes on to the next program. **Standard error** carries complaints and warnings, so that they reach your terminal even when the result goes into a file. `IO.println` writes to the first, `IO.eprintln` (read "e-print-line", for error) to the second. The tool in `ShellReading.lean` writes one line to each. This item asks what a theorem, a `#print` and an axiom list can tell you about it.

1. Open the file. The line `#print IO.eprintln` shows the first step down from `IO.eprintln`. In a file of your own (in `my-proofs/`, for example), `#print` the function it calls, then the first action that function runs, until `#print` shows the word `opaque`. Answer question 1 in `ANSWERS.toml`.
2. Prove `main_wiring` in GAP `g1`. Then read `runWith` and the theorem together, and answer question 2.
3. Run, from the repository root:

   ```sh
   ./prove axioms chapters/20-programs-that-do-things/exercises/04-st-what-main-is-made-of/ShellReading.lean
   ```

   Answer question 3 from the line for `main_wiring`, in any order. Those axioms come from library definitions that the constants in the statement rest on, such as the string and array code under `complaint`; none of them is about the terminal. Then run `./prove axioms IO.getStderr` and read what it says about the constant you found in step 1.
4. In `chapters/20-programs-that-do-things/NOTES.md` (written by `./prove notes 20`), under 20-04, write two or three sentences: what `main_wiring` tells you about the program, and whether any axiom list in step 3 mentions the operating system's standard error.

Done when: `./prove check 20-04-st` prints "goal met: pass".
