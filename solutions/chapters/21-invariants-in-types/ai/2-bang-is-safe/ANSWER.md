<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 21-ai2 · Answer

**Verdict: flawed.** Tag: `overclaimed-evidence`. Revealed by: `eval`.

The code builds, and that is all the message's evidence shows. The sentence that is wrong is
"Lean checks array bounds at compile time, so this can never read out of range". The evidence:

- **Which reader.** `fields[2]!` is the reader with `!` (lesson 09-06). Lean accepts it with no
  proof about the index, because it checks the index while the program runs. Only the plain read
  `fields[2]` needs a proof that `2 < fields.size` before the file compiles.
- **What it does on a short line.** `#eval statusOf #["GET"]` reports a panic ("index out of
  bounds") and still returns an empty string; a `#guard statusOf #["GET"] == ""` passes. Out of range, `!` reports the panic and
  returns the default value of `String`, and the program carries on. A truncated log line is
  counted as a status of `""`, with no error a caller can catch.
- **The theorem.** `statusOf_short : statusOf #["GET"] = ""` is proved by `decide`: Lean computes
  the default value itself. The proof does not run the program, so no panic message appears; a
  theorem about a `!` read sees only the value it returns.
- **The fix.** Lesson 21-01's `statusOr` decides the bound and names its proof:
  `if h : 2 < fields.size then fields[2] else "-"`. Inside the `then` branch,
  `h : 2 < fields.size` is in scope and the plain read uses it. A plain
  `if 2 < fields.size then fields[2] else "-"` fails with "failed to prove index is valid": it
  decides the bound but keeps no proof (`demos/PlainIfForgets.lean`).

**The review comment.** "This compiles because `!` is checked while the program runs, not when it
compiles: on a line with fewer than three fields `statusOf` panics and returns `\"\"`, and
`statusOf #[\"GET\"] = \"\"` is a theorem. Read the field with `if h : 2 < fields.size` and answer a
value the log format means, such as `\"-\"`."
