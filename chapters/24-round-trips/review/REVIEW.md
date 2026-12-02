<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text written by the course, not a fixture. `PR.md` and the teammate's file are the fixture.

# Review 24: the header decoder

A teammate opened a pull request with a specification for the gateway's header decoder, `HeaderSpec`, and its proof, `headerSpec_decodeHeader`. A header is a name and a value, each written as a frame: a length byte, then the bytes. Read `PR.md` for their description. Then review it the way this chapter taught: a codec specification has two halves (24-04), so ask which half this statement is, and let a tool find the problem before you read closely.

The teammate's statement and proof sit in two GAP regions marked `-- @shipped`: they are the teammate's text, and the GAP markers say that you have not judged them yet.

1. Run the check and read the whole report, not only its last line:

   ```
   ./prove check 24-review
   ```

   The report runs the statement against wrong versions of `decodeHeader` that the course wrote, and names each one the statement still accepts by its author's one-line description.

2. Run the systematic wrong versions on the teammate's own sample byte strings:

   ```
   ./prove mutate chapters/24-round-trips/review/HeaderCodec.lean --spec HeaderSpec --impl decodeHeader
   ```

   For one surviving hand-written version, pick a byte string it accepts, work out by hand what it returns, and write that answer back with `encodeHeader`. Are the bytes you get the bytes that came in?

3. Replace the statement in region `s1` with the specification the gateway needs: every byte string the decoder accepts is a header's encoding followed by the rest. Then prove it in region `g1`, and delete both `-- GAP` markers. The file's lemmas `takeExact_sound` and `ofNat_toNat_byte` are what the proof needs; you may add your own lemmas in `helpers`.

4. Write a review comment of three sentences for the teammate: what the statement lets through, why "stable under re-encoding" is not the same as "accepts only encodings", and how to catch this next time. Put it in `chapters/24-round-trips/NOTES.md` (written by `./prove notes 24`) under "24-review".

Done when: `./prove check 24-review` prints "goal met: pass". Then compare your comment with `solutions/chapters/24-round-trips/review/REVIEW-ANSWER.md`.
