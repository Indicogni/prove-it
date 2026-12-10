<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Hints: 24 · Parsers, encoders and round trips

Four hints for every exercise, the review, the AI item, the mixed item and both gates. Open one at a time, and try again after each. On the site they sit behind reveal buttons; in the terminal, `./prove hint <ID>` prints the next level you have not opened, and `./prove hint <ID> 2` prints level 2.

- **Hint 1** restates the goal in plain words.
- **Hint 2** names the shape of the claim (a round trip, a stream round trip, injectivity, canonicity, a fact about `takeExact`) and the move that settles it.
- **Hint 3** gives the first line, the key lemma or the byte string that is the evidence.
- **Hint 4** says where the full solution is. It never pastes it here.

Opening hint 3 or 4 marks the item "passed with help". That is recorded on your machine only, and it is an honour system.

Each lesson also has a "check your explanation" section: a good answer and a weak answer to the three EXPLAIN IT prompts in `NOTES.md`, and why the weak one is weak. The gate has a rubric for its paper item. You grade your own notes; nobody else does. Write yours before you read these.

## 24-01 · Round trip, the weak form

### 24-01-ex1 hint 1
Find two byte strings that `decodeLoose` turns into `some [7, 8]`, neither of which is `encodeFrame [7, 8]`: one longer than the encoding, and one exactly as long as it but different from it.

### 24-01-ex1 hint 2
Each claim is "there is a byte string such that …", so you give the byte string and a proof of each part, inside `⟨ ⟩` (an anonymous constructor). Every part is a closed claim about concrete bytes, which `decide` evaluates. Ask what `decodeLoose` does with bytes after the payload, and what `take` does when the length byte asks for more bytes than there are.

### 24-01-ex1 hint 3
For `trailing_accepted`, add one byte after the encoding, `[2, 7, 8, 0]`. For `short_accepted`, keep the payload bytes and change the length byte to anything from 3 up: the line starts `exact ⟨[3, 7, 8], by decide, …`.

### 24-01-ex1 hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/01-ex1-a-second-byte-string/LooseJunk.lean`.

### 24-01-ex2 hint 1
Write `RoundTrip dec`: for every payload that fits the length byte, decoding the encoding of that payload with `dec` gives back that same payload. It must be true for `decodeExact` and false for each wrong decoder the check tries.

### 24-01-ex2 hint 2
The statement is a `∀` with a hypothesis, the length cap, and an equation between `Option` values. "The decoder succeeds" is too weak: a decoder that returns the wrong bytes also succeeds. A cap lower than 256 is too weak too: the check asks your statement about every payload below 256 bytes. For the proof, `intro` the payload and the cap, rewrite with the definitions, use the bridge lemma on the length byte, and close the `if` with the lemma for its first branch.

### 24-01-ex2 hint 3
The statement is `∀ payload, payload.length < 256 → dec (encodeFrame payload) = some payload`. The proof starts `intro payload h`, then `rw [encodeFrame, decodeExact, toNat_lenByte payload.length h]`, in that order, and ends with `exact ite_eq_left rfl`.

### 24-01-ex2 hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/01-ex2-state-the-round-trip/FrameRoundTrip.lean`.

### 24-01-st hint 1
Three answers: the step after which the goal holds an `if`; the step after which the length byte is gone from the goal; and the hypothesis that step uses.

### 24-01-st hint 2
Run `./prove goals chapters/24-round-trips/examples/WeakRoundTrip.lean` and read the goal after each anchored step. The `if` comes from the decoder's definition. The length byte is the `UInt8.ofNat …` term inside the comparison.

### 24-01-st hint 3
The `if` appears after the step that rewrites with `decodeExact`. The length byte disappears after the rewrite with `toNat_lenByte`, whose second argument is the hypothesis.

### 24-01-st hint 4
The answers are in `solutions/chapters/24-round-trips/exercises/01-st-where-the-cap-is-used/ANSWERS.toml`, with a model explanation in `EXPLAIN.md` beside it.

### 24-01 check your explanation
**A good answer, for 24-01-ex2 (state the round trip):**

- *What I proved, and why the statement says what I meant:* "`RoundTrip dec` says that for every payload shorter than 256 bytes, `dec` turns the encoding of the payload back into `some` of that payload. That is what a decoder owes the encoder: nothing the encoder wrote is lost, changed or refused. I proved it for `decodeExact`, and the check found it false for the wrong decoders it tried."
- *Which hypothesis or definition, if changed, breaks it:* "Drop the cap `payload.length < 256` and the proof stops at the rewrite with `toNat_lenByte`, which needs it: one byte cannot hold a larger length. Weaken `= some payload` to `≠ none` and the decoders that drop, reverse or replace the payload survive."
- *What this proof does not establish:* "Anything about byte strings `encodeFrame` never writes. `decodeLoose` satisfies the same statement and accepts the short frame `[5, 7, 8]`. Nothing for long payloads, and nothing about bytes from a real socket."

**A weak answer:** "I proved the round trip, so the decoder is correct and rejects bad input." It reads the round trip as a statement about every byte string. The third prompt is the point of this lesson: the statement is about encoder outputs only, and a decoder that accepts junk passes it.

## 24-02 · The stream form

### 24-02-ex1 hint 1
Prove that the two-byte header of any `n` below 65536, followed by any bytes `rest`, reads back as `n`, with `rest` handed back unchanged.

### 24-02-ex1 hint 2
This is a stream round trip, and the move is the one `decodeFrame_encodeFrame` makes in the lesson: show the decoder its input in the shape it matches on (two bytes, then `rest`), let `simp only` use the decoder's definition, read each byte back with `toNat_lenByte`, and finish the arithmetic with `omega`. Each use of `toNat_lenByte` needs its number below 256; `omega` proves that from `h`.

### 24-02-ex1 hint 3
The first line is `show decodeU16 (_ :: _ :: rest) = _`. The second is `simp only [decodeU16, toNat_lenByte (n / 256) (by omega), toNat_lenByte (n % 256) (by omega)]`. What is left is an equation between two `some` pairs that differ only in `n / 256 * 256 + n % 256` against `n`. `omega` cannot see inside `some (…, rest)`, so state the arithmetic on its own, `have hn : n / 256 * 256 + n % 256 = n := by omega`, and finish with `rw [hn]`.

### 24-02-ex1 hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/02-ex1-a-two-byte-header/U16Header.lean`.

### 24-02-ex2 hint 1
Write `StreamRoundTrip dec`: for every payload that fits the two-byte header, and every byte string after it, `dec` on the payload's frame followed by those bytes returns the payload and those bytes unchanged. Then prove that `decodeFrame16` meets it.

### 24-02-ex2 hint 2
The statement quantifies over one pair `c : List UInt8 × List UInt8`, with `c.1` the payload and `c.2` the rest; it is an implication from the length cap to an equation. If you fix the rest to `[]`, the check names two wrong versions that survive: one that always hands back an empty rest, and one that ignores the header and returns everything as the payload. Both look right when nothing follows the frame. That is why the stream form has `rest` in it. For the proof, `intro` the pair and the cap, then rewrite with the definitions and the two supplied lemmas.

### 24-02-ex2 hint 3
The statement is `∀ c : List UInt8 × List UInt8, c.1.length < 65536 → dec (encodeFrame16 c.1 ++ c.2) = some (c.1, c.2)`. The proof starts `intro c h`, then one `simp only` with `decodeFrame16`, `encodeFrame16`, `List.append_assoc`, `decodeU16_encodeU16 _ _ h` and `takeExact_append`.

### 24-02-ex2 hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/02-ex2-state-the-stream-form/Frame16Stream.lean`.

### 24-02-st hint 1
Four answers about the proof of `decodeN_encodeAll`: which step uses the frame lemma, which `rest` Lean chose for it, which step made that possible, and which bytes the induction hypothesis talks about.

### 24-02-st hint 2
Run `./prove goals chapters/24-round-trips/examples/StreamRoundTrip.lean` and read the `cons` case from the top. A `_` in a tactic is filled in by Lean, so the tactic line does not tell you what went there: compare the goal before and after the step.

### 24-02-st hint 3
The step that applies the frame lemma is the `rw` that names it. Before it, `decodeFrame` is applied to the first frame followed by a list in parentheses; after it, that call is replaced by a pair. The second part of the pair is the answer to `rest_at_frame_step`.

### 24-02-st hint 4
The answers, with a short explanation, are in `solutions/chapters/24-round-trips/exercises/02-st-the-rest-it-uses/ANSWERS.toml` and `EXPLAIN.md` in the same folder.

### 24-02 check your explanation
**A good answer, for 24-02-ex2 (the stream form of the two-byte frame):**

- *What I proved, and why the statement says what I meant:* "`StreamRoundTrip dec` says that for every payload shorter than 65536 bytes and every byte string after it, `dec` returns the payload and that byte string unchanged. I proved it for `decodeFrame16`. The rest is in the statement because a stream decoder must hand back the next frame; with the rest fixed to `[]`, a decoder that drops the rest would pass."
- *Which hypothesis or definition, if changed, breaks it:* "Without the length cap the proof fails, because the header wraps a length of 65536 or more. Change `decodeFrame16` to return an empty rest, or to read the header low byte first, and the check finds an input where the statement is false."
- *What this proof does not establish:* "Anything about byte strings no encoder wrote, such as a short frame or junk: the statement only feeds the decoder encodings. Nothing about payloads too long for the header, and nothing about a decoder that runs on a socket where the bytes arrive in pieces."

**A weak answer:** "I proved the decoder works on streams, so it is correct." It does not say what the statement quantifies over, names no wrong version that the rest rules out, and claims more than the theorem: it says nothing about bytes that no encoder wrote.

## 24-03 · Proving codec lemmas

### 24-03-ex1 hint 1
Prove that asking `takeExact` for more items than a list holds gives `none`, for every count and every list.

### 24-03-ex1 hint 2
`takeExact` recurses on the count, so induct on `n`. Its step reads from the tail of the list, so the induction hypothesis must be about every list: `induction n generalizing xs`. Without the `generalizing`, `ih` speaks about the list you started with, `x :: tl` in the step, and cannot be applied to `tl`. After `cases xs`, the step for `x :: tl` opened with `simp only [takeExact]` is a `match` on `takeExact n tl`, the inner read; `ih tl` turns it into `none` once you supply `tl.length < n`.

### 24-03-ex1 hint 3
`induction n generalizing xs with`; `| zero => omega`; in `| succ n ih =>`, `cases xs with`, `| nil => rfl`, and for `| cons x tl =>` first `have hlt : tl.length < n` (by `simp only [List.length_cons] at h` and `omega`), then `simp only [takeExact, ih tl hlt]`.

### 24-03-ex1 hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/03-ex1-one-too-many/TakeTooMany.lean`.

### 24-03-ex2 hint 1
Write `Sound take`: for every count and every byte string, whenever `take` answers `some (chunk, rest)`, say how long `chunk` is and what `chunk` and `rest` make when put back together. Then prove that `takePayload` meets it.

### 24-03-ex2 hint 2
The statement quantifies over one pair `c`, then over every answer `r ∈ take c.1 c.2`, and ends in a conjunction: one part about `r.1.length`, one about `r.1 ++ r.2`. With only the length part, the check names take functions that reverse the chunk or lose the rest; with only the other part, it names one that hands back a short chunk. Do not cap the count or the input: the check asks your statement about every pair. For the proof, open `takePayload` in the answer hypothesis and split on its guard.

### 24-03-ex2 hint 3
The statement is `∀ c : Nat × List UInt8, ∀ r ∈ take c.1 c.2, r.1.length = c.1 ∧ r.1 ++ r.2 = c.2`. The proof is `intro c r hr`, `unfold takePayload at hr`, `split at hr`; in the first case `exact takeExact_sound c.1 c.2 r.1 r.2 hr`, and in the second, where `hr` says `r ∈ none`, `contradiction`.

### 24-03-ex2 hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/03-ex2-state-what-take-exact-returns/TakeSound.lean`.

### 24-03-st hint 1
Three answers about the proof of `takeExact_sound`: what the induction hypothesis quantifies over, which step takes `some` off `h`, and what one of the pair's equations says.

### 24-03-st hint 2
Run `./prove goals chapters/24-round-trips/examples/TakeExactLemmas.lean`. For the first question read the step case of `takeExact_sound`: `ih` is listed among the hypotheses; read the variables after its `∀`. For the others read `takeExact_cons_some`: `injection` replaces `h`, then `hpair`; compare them before and after each `injection` line.

### 24-03-st hint 3
The induction line says `generalizing xs chunk`, and those are the variables `ih` quantifies over. The first `injection` of `takeExact_cons_some` leaves an equation between two pairs; the second splits it into `h1` and `h2`.

### 24-03-st hint 4
The answers, with a short explanation, are in `solutions/chapters/24-round-trips/exercises/03-st-what-ih-is-about/ANSWERS.toml` and `EXPLAIN.md` in the same folder.

### 24-03 check your explanation
**A good answer, for 24-03-ex2 (what a take function returns):**

- *What I proved, and why the statement says what I meant:* "`Sound take` says that for every count `n` and byte string `bytes`, every answer of `take n bytes` is a chunk of exactly `n` bytes and a rest, and the chunk followed by the rest is `bytes`. I proved it for `takePayload`. That is what a decoder needs from its reader: the payload is the next `n` bytes, and the rest is everything after them, with nothing lost, added or reordered."
- *Which hypothesis or definition, if changed, breaks it:* "Each clause rejects different wrong readers. The length clause rejects a reader built on `List.take`, which answers a short buffer with a short chunk, and one that reads a byte too few. The append clause rejects a reader that reverses the chunk, skips a byte or drops the rest. In the proof, the induction must generalize the input and the chunk; with nothing generalized, the hypothesis is about the wrong lists."
- *What this proof does not establish:* "Anything about when a take function answers `none`: a reader that always answers `none` meets the statement. It is about lists with the whole input present, not about a buffer that fills up over time."

**A weak answer:** "I proved that `takeExact` is correct." It does not say what the statement promises, which wrong readers it rules out, or that it is silent about `none`; "correct" claims more than the theorem says.

## 24-04 · Injectivity and canonicity

### 24-04-ex1 hint 1
Prove that a ping followed by any bytes and a data message followed by any bytes never form the same stream, as long as the data payload is not empty and fits the length byte.

### 24-04-ex1 hint 2
Assume the two streams are equal (`intro h`) and apply the decoder to both sides. The two supplied round trips say what each side decodes to; the equation between the two answers then has `some` and a pair around two different messages. Take one constructor off at a time with `injection`: when two different constructors of `Msg` meet, `injection` closes the goal.

### 24-04-ex1 hint 3
`intro h`, then `have hd := congrArg decodeMsg h`, then `rw [decodeMsg_ping r, decodeMsg_data p s hne hp] at hd`. Three `injection`s finish it: on `hd`, on the pair it leaves, and on `Msg.ping = Msg.data p`.

### 24-04-ex1 hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/04-ex1-a-ping-is-not-data/PingNotData.lean`.

### 24-04-ex2 hint 1
Write `Canonical dec`: whenever `dec` answers on a byte string, that byte string is the frame of the payload it returned, followed by the rest it returned. Then prove that `decodeFrame16` meets it.

### 24-04-ex2 hint 2
Quantify over one byte string, and over the decoder's answers on it with `∀ r ∈ dec bytes, …` (the `∈` idiom of 24-03), so that the check can decide the statement one byte string at a time. The body is one equation between byte strings, built from `encodeFrame16`, `++`, `r.1` and `r.2`. A statement that does not compare the input with the encoder (for example "the decoder gives one answer") rejects no wrong version; one that forgets the rest is false for `decodeFrame16` itself on a frame with a byte after it. For the proof: introduce, unfold `decodeFrame16` in the membership hypothesis, `split at` it, then use the two supplied lemmas and rewrite.

### 24-04-ex2 hint 3
The statement is `∀ bytes, ∀ r ∈ dec bytes, bytes = encodeFrame16 r.1 ++ r.2`. The proof starts `intro bytes r hr`, `unfold decodeFrame16 at hr`, `split at hr`; the `none` case is a `contradiction`, and in the other one `rename_i len rest hu` names the header's parts. `takeExact_sound len rest r.1 r.2 hr` gives the payload's length and `r.1 ++ r.2 = rest`; finish with one `rw` that uses `decodeU16_canonical bytes len rest hu`, both facts backwards, `encodeFrame16` and `List.append_assoc`.

### 24-04-ex2 hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/04-ex2-state-canonicity/Frame16Canonical.lean`.

### 24-04-ex3 hint 1
Prove that whenever `decodeN n` accepts a byte string, that string is the frames of the payloads it returned, written back to back, followed by the rest it returned.

### 24-04-ex3 hint 2
Induction on `n`. The step reads its next frames from the bytes after the first frame and returns a shorter list of payloads, so the induction hypothesis must leave the input and the payload list free (24-03). In each case, take the `match`es in `h` apart with `split at h`, name the new pieces with `rename_i`, and turn `some (…) = some (…)` into equations with `injection`.

### 24-04-ex3 hint 3
Start with `induction n generalizing bytes ps with`. In the step, after the two `split at h` and the `injection`s, the goal is `bytes = encodeAll (p :: ps') ++ rest'` (with your names). `rw [encodeAll, List.append_assoc, ← ih rest1 ps' hn]` turns it into the canonicity of one frame, which `decodeFrame_canonical` closes.

### 24-04-ex3 hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/04-ex3-batches-are-canonical/BatchCanonical.lean`.

### 24-04-st hint 1
Three answers about the goal where `demos/CanonicalSkipStuck.lean` stops: the byte string that makes it false, the term that carries the bug, and how many bytes the decoder loses.

### 24-04-st hint 2
In the goal, `len` is the first byte, `p` the payload `takeExact` read, and `r` what `takeExact` left after it. Both sides agree up to `p`. For each candidate byte string, work out `r`, then compare `r` with what the right side has in its place.

### 24-04-st hint 3
`List.drop 1 r` is `r` without its first item. It equals `r` only when `r` is empty, that is, when nothing follows the payload.

### 24-04-st hint 4
The answers are in `solutions/chapters/24-round-trips/exercises/04-st-the-skipped-byte/ANSWERS.toml`, with a model explanation in `EXPLAIN.md` beside it.

### 24-04 check your explanation
**A good answer, for 24-04-ex2 (state canonicity):**

- *What I proved, and why the statement says what I meant:* "`Canonical dec` says that every byte string `dec` accepts is the frame of the payload it returned, followed by the rest it returned. That is what the round trip leaves out: it speaks about byte strings no encoder wrote. I proved it for `decodeFrame16`, and the check found it false for every hand-written wrong decoder."
- *Which hypothesis or definition, if changed, breaks it:* "Build the decoder on `List.take` and the statement fails on `[0, 5, 7, 8]`, a header that promises five bytes followed by two: the decoder returns `[7, 8]`, whose frame starts with a different header. Drop `++ r.2` from the statement and it is false for `decodeFrame16` itself on a frame with a byte after it."
- *What this proof does not establish:* "That encodings decode: a decoder that refuses everything is canonical too, so the round trip is still needed. Nothing about decoders that run outside Lean or bytes that arrive in pieces."

**A weak answer:** "Canonicity means the decoder rejects bad input, so with it the decoder is correct." It misses both limits. Canonicity does not reject trailing bytes on a stream: it hands them back as the rest. And it says nothing about whether encodings decode; that is the other half, the round trip.

## 24-05 · What the proof does not model

### 24-05-ex1 hint 1
Prove that when `takeExact n xs` is `none`, `xs` has fewer than `n` items. The other direction is supplied (it is 24-03-ex1), and the file puts the two together.

### 24-05-ex1 hint 2
`takeExact` recurs on `n` and, at each step, reads one item and goes on with the tail, so induct on `n` with `generalizing xs`. In the `zero` case, `takeExact 0 xs` is never `none`, so the hypothesis is impossible. In the step, take `xs` apart with `cases`. When it has an item in front, `simp only [takeExact] at h` exposes the `match` on the shorter read, and `split at h` gives one case per branch; `omega` finishes the arithmetic.

### 24-05-ex1 hint 3
The proof starts `induction n generalizing xs with`; the `zero` case is `contradiction`. For the empty list in the step, `simp only [List.length_nil]` then `omega`. For `x :: tl`, after `split at h`, the `some` branch is a `contradiction`; in the `none` branch, `rename_i heq`, then `ih tl heq` gives `tl.length < n`, and `simp only [List.length_cons]` with `omega` finishes.

### 24-05-ex1 hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/05-ex1-what-none-means/TakeExactNone.lean`.

### 24-05-ex2 hint 1
Write `Agrees dec`: on every byte string, `dec` gives exactly the answer the model gives. Then prove that `decodeAcc` does: its reader collects the payload newest first and reverses it once at the end, so it should end up with the model's payload. The supplied `takeAcc_eq` says how.

### 24-05-ex2 hint 2
The statement `Agrees` is one `∀` and one equation between two decoders' answers, for every byte string: a statement about encoder outputs only, or about short byte strings only, is too weak. The proof takes the byte string apart and uses `takeAcc_eq` with an empty `acc`: then `acc.reverse ++ r.1` must become `r.1`.

### 24-05-ex2 hint 3
The statement is `∀ bytes, dec bytes = decodeFrame bytes`. The proof starts `intro bytes`, then `cases bytes`; the empty case is `rfl`. For `len :: bytes`, `simp only [decodeAcc, decodeFrame, takeAcc_eq, List.reverse_nil, List.nil_append]`, then `cases` on `takeExact len.toNat bytes`, and `rfl` in each case.

### 24-05-ex2 hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/05-ex2-the-code-that-runs/FastFrame.lean`.

### 24-05-st hint 1
Four answers about `examples/BufferedEncoder.lean`: the function `send` calls; what the induction hypothesis says, on its left side; which buffer the goal needs after the encoder is opened; and the step that uses the hypothesis.

### 24-05-st hint 2
Read `send` first: its body names the code that runs. Then run `./prove goals chapters/24-round-trips/examples/BufferedEncoder.lean` and read the `cons` case. `ih` starts with `∀ (acc : List UInt8),` because of `generalizing acc`.

### 24-05-st hint 3
Compare the goal before and after `e3`: opening `encodeAcc` once moves one frame into the buffer, and the call that remains is on the longer buffer. The step whose tactic names `ih` is the one that rewrites that call.

### 24-05-st hint 4
The answers are in `solutions/chapters/24-round-trips/exercises/05-st-which-function-runs/ANSWERS.toml`, with a model explanation in `EXPLAIN.md` beside it.

### 24-05 check your explanation
**A good answer, for 24-05-ex2 (the code that runs):**

- *What I proved, and why the statement says what I meant:* "`Agrees dec` says that `dec` gives the model's answer on every byte string: frames, short frames and junk alike. I proved it for `decodeAcc`. With that equation, every theorem about `decodeFrame`, canonicity included, holds for the decoder the service ships. A statement only about encoder outputs would not do this, and the check showed a take-based decoder that passes it."
- *Which hypothesis or definition, if changed, breaks it:* "The final `reverse` in `takeAcc`: without it the payload comes back last byte first and the equation fails on any payload of two different bytes. And the supplied `takeAcc_eq` holds for every `acc`, because each step calls `takeAcc` with a longer one; stated for one `acc`, its induction would be stuck."
- *What this proof does not establish:* "Anything about the compiled program, a decoder written outside Lean, a buffer that fills in pieces, reads past the end of memory, or time. It covers `decodeAcc` as Lean defines it, on lists that hold the whole stream."

**A weak answer:** "I proved the fast decoder correct, so the service is safe." "Correct" names no statement, and "the service" is more than `decodeAcc`. The third prompt is the point of this lesson: the equation reaches the Lean definition, and the deployed service needs evidence of other kinds for the rest.

## Mixed item

### 24-mx hint 1
Prove the stream round trip for a payload that carries its own length cap, then show that a 255-byte payload fits the type.

### 24-mx hint 2
The cap is not a hypothesis of the theorem; it is inside `p`. Take `p` apart with `obtain` and the anonymous-constructor pattern to name the byte string and the proof that it fits. Then make Lean see `decodeFrame` read the length byte: `show` the goal as a call of `takeExact`, rewrite the length byte with `toNat_lenByte`, and finish with `takeExact_append`.

### 24-mx hint 3
The proof starts `obtain ⟨payload, h⟩ := p`, then `show takeExact _ (payload ++ rest) = _`, then `rw [toNat_lenByte payload.length h]`. For the witness, rewrite with `length_zeros` and let `omega` compare the numbers, or use `decide +kernel` (23-05).

### 24-mx hint 4
The full solution is `solutions/chapters/24-round-trips/exercises/mx-the-cap-in-the-type/ShortPayload.lean`.

## Review, AI item and gate

### 24-review hint 1
The teammate's `HeaderSpec` should say what the header decoder accepts: nothing but a header's encoding, followed by the rest of the stream. Find a wrong decoder it still accepts, then write the statement that rejects it, and prove it for `decodeHeader`.

### 24-review hint 2
A codec specification has two halves (24-04): the round trip (every encoding is read back) and canonicity (nothing else is accepted). Ask which half the teammate wrote. Their statement re-encodes the decoder's answer and decodes it again; it never compares the answer with the bytes that came in. `./prove check 24-review` names the wrong versions it lets through. For a statement the check can decide one byte string at a time, quantify over the byte string first and then over the decoder's answers on it, with the `∈` idiom (24-03).

### 24-review hint 3
Take the byte string `[1, 7, 5, 8]`: a name of one byte, then a value that promises 5 bytes and brings 1. Work out what the `take`-based decoder returns, then write that answer back with `encodeHeader`. The statement you need is `bytes = encodeHeader r.1.1 r.1.2 ++ r.2`. For its proof, first prove in `helpers` that a byte string `decodeFrame` accepts is its payload's length byte followed by the payload and the rest: split the bytes into `[]` and `len :: bytes`, use `takeExact_sound`, and rewrite with `ofNat_toNat_byte`. Then unfold `decodeHeader` in the hypothesis, and take its two `match`es apart with `split at h`.

### 24-review hint 4
The fixed file is `solutions/chapters/24-round-trips/review/HeaderCodec.lean`, and a model review comment is `solutions/chapters/24-round-trips/review/REVIEW-ANSWER.md`.

### 24-ai1 hint 1
The assistant says its decoder is specified and verified. Decide whether its specification says what you asked for: a decoder that reads records and accepts nothing else. Then write the missing half and prove both halves for the course's fixed decoder.

### 24-ai1 hint 2
The round trip only feeds a decoder the encoder's outputs (24-01). Kind bytes of 16 and more are never among them, so `RoundTrip` says nothing about what a decoder does with them. The `./prove mutate` survivor is a decoder that differs from the assistant's only on such bytes. Try `[19, 2, 5]` in step 2. The missing half is canonicity (24-04), in the decidable shape `∀ bytes, ∀ r ∈ dec bytes, …`.

### 24-ai1 hint 3
`decodeRecord [19, 2, 5]` drops the bit worth 16: the kind it returns encodes as 3, not 19. The statement is `bytes = encodeRecord r.1 ++ r.2`. `assistant_evidence` starts `intro h`; apply `h` at `[19, 2, 5]`, the record the assistant's decoder returns there and `rfl`, and the equation you get is false, which `decide` shows (`exact absurd … (by decide)`). In `canonical_strict`, split `bytes` into the cases with fewer than three bytes and `k :: hi :: lo :: rest`, then `simp only [decodeRecordStrict] at h` and `split at h`. In the accepted branch, after `injection` and `subst`, `omega` needs `UInt8.toNat_lt hi` and `UInt8.toNat_lt lo` to rewrite the division and the remainder; `exact?` finds the lemma that turns `UInt8.ofNat k.toNat` back into `k`. `roundTrip_strict` follows the assistant's proof, with `ite_eq_left` (11-01) for the `if`.

### 24-ai1 hint 4
The full solution is `solutions/chapters/24-round-trips/ai/1-roundtrip-only/RecordCodec.lean`, and the verdict with its evidence is `solutions/chapters/24-round-trips/ai/1-roundtrip-only/ANSWER.md`.

### 24-gate hint 1
Part A: decoding one record, written by `encode` and followed by any bytes, gives back the record and those bytes. Part B: write that every byte string `decode` accepts was written that way, by the record it returns, and prove it. If the check refuses a name in your statement (vocabulary), state it with `∀ bytes, ∀ r ∈ dec bytes, …` and the names the interface table allows (24-04).

### 24-gate hint 2
Part A is a stream round trip (24-02) through three reads: the kind byte, the length byte and `takeExact`. Each read needs a lemma about its own round trip, and the length byte needs the cap (24-03). Part B is canonicity (24-04): from the hypothesis that `decode` returned an answer, take `decode` apart with `split at h` until you know what each byte was, then rebuild the input from the answer. After taking the record `r` apart into its kind and value, restate the cap about the value itself (for example `have h : v.length < 256 := h`), or `omega` treats the two as unrelated. The kind byte needs its own canonicity lemma, which rests on a library fact of the shape `b.toNat = 1 → b = 1` (search for it), and `takeExact` needs one that says what it returned (24-03).

### 24-gate hint 3
Helpers that carry the proofs: `decodeKind (encodeKind k) = some k` (`cases k`, then `rfl` three times); `takeExact_append` (24-03); `takeExact_sound`, which says the chunk has length `n` and the chunk followed by the rest is the input (induction on `n` generalizing `xs` and `chunk`); and `decodeKind b = some k → encodeKind k = b` (unfold, `split at h`, then a library fact that two bytes with the same `toNat` are equal; `exact?` finds it). Part A starts `rcases r with ⟨k, v⟩` and a `show` that writes `encode` out. Part B starts `intro bytes r hr` and `rcases bytes with _ | ⟨t, _ | ⟨len, bytes⟩⟩`; in the last case, `have h : decode (t :: len :: bytes) = some r := hr`.

### 24-gate hint 4
The reference is `solutions/chapters/24-round-trips/gate/TlvCodec.lean`. Reading it before you pass marks the gate "passed with help".

### 24-gate-twin hint 1
Part A: decoding a number, written by `encodeVarint` and followed by any bytes, gives back the number and those bytes. Part B: write that every byte string `decodeVarint` accepts was written that way, by the number it returns, and prove it.

### 24-gate-twin hint 2
Part A is an induction on the number, but not one step at a time: `encode_step` writes a number of 128 or more as one byte followed by `encodeVarint (n / 128)`, so the step needs the round trip at `n / 128`, a smaller number. `induction n using Nat.strongRecOn` (08-05) gives `ih` for every smaller number. Part B is canonicity, by induction on the byte string generalizing the number and the rest (24-03); the supplied `encode_small` and `encode_step` write `encodeVarint` one byte at a time.

### 24-gate-twin hint 3
Part A: `induction n using Nat.strongRecOn with | ind n ih =>`, then `by_cases hn : n < 128`. In each case rewrite with `encode_small` or `encode_step`, show the decoder its input as `b :: …`, unfold `decodeVarint`, and settle each `if` with `ite_eq_left` or `ite_eq_right` (11-01); the facts about `(UInt8.ofNat …).toNat` come from `UInt8.toNat_ofNat'` and `omega`, and `ih (n / 128)` reads the rest. Part B: one helper of your own, canonicity as a statement about `decodeVarint bytes = some (n, rest)`, by induction on `bytes` generalizing `n` and `rest`, with `split at h` for each branch of the decoder; give `omega` the fact that a byte's `toNat` is below 256 (`exact?` finds it).

### 24-gate-twin hint 4
The reference is `solutions/chapters/24-round-trips/gate/twin/VarintCodec.lean`. Reading it before you pass marks the twin "passed with help".

### 24-gate paper rubric
Grade each question on three levels. **Full marks**: every step names the theorem or fact it uses, and the answer says what goes wrong without it. **Partial**: the steps are right but at least one is asserted without naming what justifies it. **Weak**: the pattern named at the end of each question. The twin's questions (`gate/twin/PAPER.md`) have their own rubric, "24-gate-twin paper rubric".

**1. Exactly the encodings.** Two directions. If `b = encode r ++ rest` with `r` fitting, (RT) says `decode b = some (r, rest)`, so `b` is accepted. If `b` is accepted with the answer `(r, rest)`, (C) says `b = encode r ++ rest`. Full marks name the theorem each direction uses and the pair in each step. Dropping (RT): the decoder that refuses everything meets (C), because it returns no answer to check (24-04). Dropping (C): `decodeTake` (24-04), or any decoder that reads a short value with `List.take`, meets (RT) and accepts bytes no encoder wrote. A weak answer proves one direction and calls it both, or tests a few byte strings.

**2. One reading.** Apply `decode` to both sides of `encode r ++ s = encode r' ++ s'`: by (RT) the left side gives `some (r, s)` and the right side `some (r', s')`, so `some (r, s) = some (r', s')`, and since `some` and pairs are constructors, `r = r'` and `s = s'` (24-03, `injection`). The proof never looks inside `encode`, because (RT) already says that `decode` undoes it: a map with a left inverse is injective. A weak answer compares the bytes one by one, which works only for this encoder and misses the point.

**3. The bijection.** (1) The value `decode` returns was read by `takeExact len.toNat`, so its length is `len.toNat`, and a byte's `toNat` is below 256: every answer is fitting. (2) Yes. `UInt8.ofNat 300` keeps the remainder of 300 by 256, which is 44, so `encode r` starts with the kind byte and the length byte 44. `decode` reads a record whose value is the first 44 value bytes, and hands back the other 256 as the rest. That agrees with (C): the input is the encoding of the record `decode` returned, followed by the rest it returned. It is not the record that was written, which is why (RT) needs the cap. Full marks give the computation and say which theorem the 300-byte record falls outside of. A weak answer says `encode r` is refused, or that (C) fails for it.

### 24-gate-twin paper rubric
Graded on the same three levels as the gate. Read "number" for "record"; there is no fitting condition, since (RT) holds for every `n`. The canonical-form argument is question 2: a padded zero group is a second byte string for one number, the low group comes first on the wire, and (C) forbids any byte string that is not the encoder's own.

- *Twin 1, exactly the encodings.* As gate question 1: (RT) gives "every `encodeVarint n ++ rest` is accepted", (C) gives "every accepted byte string is `encodeVarint m ++ rest` for the answer `(m, rest)`". The decoder that meets (C) alone is the one that refuses every byte string. A weak answer uses (RT) for both directions.
- *Twin 2, the padded form.* `encodeVarint 0` is `[0]`: 0 is below 128, so it is one byte with the flag bit clear. If a decoder answered `(0, [])` on `[128, 0]`, (C) would demand `[128, 0] = encodeVarint 0 ++ []`, that is `[128, 0] = [0]`, which is false; so no canonical decoder gives that answer. The lax decoder of 24-04 does, so it is not canonical. Consequence, in two sentences: a program that compares, hashes or signs the encoded bytes sees two different byte strings for the same number, so equal values compare unequal, a duplicate check misses a repeat, and a signature over one form does not match the other. Full marks give the computation and one such consequence; a weak answer says "padding wastes a byte".
- *Twin 3, one number, one byte string.* As gate question 2: apply `decodeVarint` to both sides, use (RT) twice, and take `some (m, s) = some (n, t)` apart. No cap is needed because the encoding has no fixed-width length field: it grows by one byte for every seven bits of the number, so every natural number has an encoding and (RT) holds for all of them. A weak answer says "varints are big enough" without naming the missing fixed-width field.
