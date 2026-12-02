<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-ai1 · Answer

**Verdict: flawed** (`spec-mismatch`, revealed by a human reading which function the program
calls).

**Evidence.**

- `report`, the line the program prints, calls `servedBytesFast`: the `for` loop over the array.
  `servedBytes_correct` is about `servedBytesSpec`, the structural function over a list. Neither
  function calls the other, and no theorem in the assistant's file mentions `servedBytesFast`. So
  the shipped file proves nothing about the number on the dashboard.
- `servedBytes_correct` does not even say that the specification is right. It says the count
  adds up across a split of the log, `servedBytesSpec (xs ++ ys) = servedBytesSpec xs +
  servedBytesSpec ys`. Any function that adds a per-entry amount has that property: a version
  that also counted 4xx responses, or one that counted every response as 0 bytes, satisfies the
  same statement. "Proves it for every log" names a property, not correctness.
- "IO-verified" claims more than any theorem about a pure function can say (lesson 20-04: the belief
  `io-proof-covers-output`).

**The fix.** `servedBytesFast_eq (a) : servedBytesFast a = servedBytesSpec a.toList`, the bridge
the assistant left out. The method is lesson 20-05's. `simp [servedBytesFast, ← apply_ite]` turns
the loop into a left fold: reading `apply_ite` backwards moves the `if` inside one
`pure (ForInStep.yield …)`, the shape the loop lemma needs (`demos/LoopShapeFixed.lean`); without
it `simp` leaves the `forIn` with an `if` around two `pure`s (`demos/LoopNeedsShape.lean`). The
fold starts at 0, but each step changes its total, so the helper `foldl_served` is stated for
every starting total `acc` and proved by induction on the list with `generalizing acc`; an
induction with the total fixed at 0 gets a hypothesis about 0 and a goal about `0 + e.bytes`,
which do not match. `rw [← Array.foldl_toList, foldl_served]` then turns the array fold into the
list fold and uses the helper, and `simp` closes `0 + servedBytesSpec a.toList =
servedBytesSpec a.toList`. With the bridge, the supplied `report_uses_spec` says that the printed
number is `servedBytesSpec` of the entries.

**What "IO-verified" still claims that no theorem covers, after the fix.**

- Reading the log file, splitting it into lines, and parsing each line into an `Entry`: a line
  that fails to parse, or is parsed with the wrong status, never reaches `report` correctly, and
  no theorem speaks about the parser.
- Printing: `IO.println` bottoms out in opaque primitives (`demos/IoIsOpaque.lean`), so no proof
  can say what text reaches the terminal.
- The compiler and the runtime that run the loop, and `toString` on the number.
- Whether `servedBytesSpec` is the right definition of "bytes served by successful requests" at
  all: is 2xx the right test, should a 304 count? A theorem can only connect the code to the
  specification someone wrote.

The honest claim is narrower: "the number `report` prints is `servedBytesSpec` of the parsed
entries, proved by `servedBytesFast_eq`; parsing, reading and printing are tested, not proved."
