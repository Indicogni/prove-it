---
id: 25-05-st
tier: read-state
minutes: 6
lesson: 25-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the long run

Lesson 25-05 follows the shrunk sequence request by request. This item asks the same of the sequence the shrinker started from, the eight requests of `#found` at the end of `chapters/25-refinement/demos/OracleRun.lean`, numbered here from 1 to 8: `put b 2`, `compact`, `del b`, `compact`, `compact`, `put a 1`, `del a`, `get b`. Read them with the definitions of `Model.handle`, `Imp.get`, `Imp.handle` and `Imp.compact` in that file, and follow both programs from empty, one request at a time. To check a value, add an `#eval` in a scratch copy of the file (`cp chapters/25-refinement/demos/OracleRun.lean my-proofs/`), never in the course file.

Answer five questions in `ANSWERS.toml`, in this folder:

1. `first_split`: after which request (give its number) do the two programs' states first answer `get b` differently?
2. `log_after`: how many entries does `Imp`'s log hold right after that request?
3. `model_reply`: what does the model reply to request 8? Write the reply as it is printed, without quotes.
4. `imp_reply`: what does `Imp` reply to request 8?
5. `log_end`: how many entries does `Imp`'s log hold after request 7?

File: `chapters/25-refinement/exercises/05-st-read-the-shrunk-run/ANSWERS.toml`

Done when: `./prove check 25-05-st` prints "goal met".
