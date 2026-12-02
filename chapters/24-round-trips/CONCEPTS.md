<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Concepts: 24 · Parsers, encoders and round trips

A recap of each lesson in plain words, for when you come back to this chapter. It is not a replacement for the lessons: they have the predictions, the proof states and the exercises. Each section gives the idea from first principles, a note for readers who program and one for readers who write proofs, one worked example that is not an exercise, the real mistakes with Lean's real messages (copied from the course's generated output on the pinned toolchain), and where to read more.

## The chapter on one card

Four properties of the frame codec, each a theorem in this chapter. "Rules out" names a wrong decoder or encoder the theorem rejects; "still allows" names one it does not. Each statement assumes the length cap, `payload.length < 256`, where an encoding is involved.

| Property | Statement for the frame codec | Rules out | Still allows | Lesson |
|---|---|---|---|---|
| Weak round trip | `decodeExact (encodeFrame payload) = some payload` | a decoder that drops, reverses or replaces the payload | a decoder that accepts the short frame `[5, 7, 8]` (`decodeLoose`) | 24-01 |
| Stream round trip | `decodeFrame (encodeFrame payload ++ rest) = some (payload, rest)` | a decoder that loses or swallows the bytes after a frame | the take-based decoder, which still accepts `[5, 7, 8]` (`decodeTake`) | 24-02 |
| Injectivity | `encodeFrame p ++ r = encodeFrame q ++ s → p = q ∧ r = s` | an encoder that writes two messages as one byte string | everything about the decoder on bytes no encoder wrote | 24-04 |
| Canonicity | `decodeFrame bytes = some (payload, rest) → bytes = encodeFrame payload ++ rest` | the take-based decoder at `[5, 7, 8]` (in a varint format, the same statement rejects a decoder that accepts a padded form) | a decoder that refuses every byte string | 24-04 |
| What no codec theorem covers | none: every statement above is about the Lean definitions, on lists that hold the whole stream | nothing about the code that runs | a service whose handler calls another decoder (`demos/ModelGap.lean`), a compiled replacement, a read past the end of a buffer, a `none` taken as "reject" while bytes are still arriving | 24-05 |

The round trips and canonicity are two halves: a codec specification needs a round trip and canonicity together. Injectivity is a corollary of the stream round trip, not a third half.

## 24-01 · Round trip, the weak form

**The idea.** A byte is a whole number from 0 to 255, Lean's `UInt8`. `b.toNat` reads a byte as a `Nat`; `UInt8.ofNat n` writes a `Nat` into one byte and keeps only the remainder of `n` divided by 256, without a warning. A **frame** is one length byte, then that many payload bytes; a **TLV record** puts a tag byte in front, and its length counts the value only (figure I2404). The **weak round trip** for an encoder and a decoder says: decoding what the encoder wrote gives the message back, `decode (encode p) = some p`, also written `decode ∘ encode = some` (`∘` is read "after"). The decoder returns an `Option` because some byte strings are not frames. For frames the statement needs the **length cap**, `payload.length < 256`, and every proof uses one bridge fact, `toNat_lenByte`: below 256, the length byte reads back as the length.

The weak round trip rules out a decoder that loses or changes what the encoder wrote. It says nothing about **junk**, byte strings no encoder writes (figure I136). `decodeLoose` (take as many bytes as the length byte says) and `decodeExact` (accept only when the count matches) both satisfy it, and they disagree on a frame with trailing bytes and on a short frame, whose length byte promises more bytes than arrive. Rejecting junk is canonicity, lesson 24-04.

**For programmers.** A property test `decode(encode(x)) == x` over generated `x` never sends the parser a malformed buffer. The theorem has the same blind spot, for every `x` at once.

**For mathematicians.** The decoder is a left inverse of the encoder on payloads under the cap. An injective map from a nonempty set has a left inverse; it need not be unique, because it is determined only on the image, and it says nothing off the image: `half 7 = half 6`, although `half (double n) = n` for every `n` (`demos/HalvingInverse.lean`).

**Worked example.** Run both decoders on the empty payload's encoding, the single byte 0. `decodeLoose` takes zero bytes from an empty rest and returns `some []`; `decodeExact` compares a length of zero with zero and returns `some []` too (`demos/WeakSamples.lean`). On the empty buffer both return `none`: there is no length byte to read.

**The real mistakes.**

- Expecting the round trip to make the decoder refuse a short frame. `demos/ShortFrameDecide.lean` asks `decide` to confirm that `decodeLoose [5, 7, 8]` is `none`, and `decide` computes the opposite (`generated/out/24-round-trips/demos/ShortFrameDecide.txt`):

```text
error: Tactic `decide` proved that the proposition
  decodeLoose [5, 7, 8] = none
is false
```

  `List.take` returns the bytes that are there when fewer than asked for remain; the result is `some [7, 8]`.
- Stating the round trip as "the decoder succeeds" (`≠ none`). A decoder that drops, reverses or replaces the payload also succeeds; say what comes back, `= some payload`.
- Leaving out the length cap. The bridge fact needs it, and a 256-byte payload gets the length byte 0 (lesson 24-03).

**Read more.** [RFC 8200, §4.2](https://www.rfc-editor.org/rfc/rfc8200#section-4.2), where IPv6 options are TLV-encoded with a one-byte length that counts the option data only. [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/), for `List`, `Option` and pattern matching.

## 24-02 · The stream form

**The idea.** Frames arrive back to back, in a log file or on a socket. A whole-buffer decoder, of type `List UInt8 → Option (List UInt8)`, returns at most one payload and has no place to put the bytes after the frame, so it either drops them (`decodeLoose`) or refuses the stream (`decodeExact`). A **stream decoder** returns the payload and every byte after the frame: `decodeFrame : List UInt8 → Option (List UInt8 × List UInt8)`. Its specification is the **stream round trip**: for every payload under the length cap and **every** byte string `rest`, `decodeFrame (encodeFrame payload ++ rest) = some (payload, rest)`. The decoder must read the frame without looking past it and hand `rest` back unchanged (figure I84). It reads the payload with `takeExact n xs`, which returns exactly `n` items and what follows them, or `none` when fewer remain; `List.take` returns a shorter list instead and never refuses. The whole proof rests on `takeExact_append`: `takeExact xs.length (xs ++ rest) = some (xs, rest)` (proved in 24-03). The stream form composes: reading the frames of `encodeAll ps` one after another (`decodeN_encodeAll`) is induction on `ps`, and each step uses the frame lemma at a different rest, the later frames followed by the original rest.

**For programmers.** This is the contract of any parser that returns the unconsumed input, and of a reader whose position stops right after the message: the next read starts there, so the contract has to say what happens to every byte after the message.

**For mathematicians.** The stream form is a left inverse with a parameter: for each fixed `rest`, `p ↦ encodeFrame p ++ rest` followed by the decoder gives `p` back, paired with `rest`. The set of frame encodings is a prefix code. `decodeN_encodeAll` proves the equal-count case of unique decodability: two lists of fitting payloads of the same length with the same `encodeAll` are equal. The case of lists of different lengths also follows from the prefix property: decode both lists frame by frame until the shorter runs out, and what is left of the longer is a nonempty list of payloads whose encoding is empty, which cannot be, since every frame has its length byte. It is not proved in 24-02.

**Worked example** (not an exercise). A log of events stores each event as a frame. Reading three frames from `encodeAll [[1, 2], [3], []]` followed by two trailing bytes returns the three payloads and the two trailing bytes; `demos/StreamBasics.lean` evaluates it. The proof for any list of payloads is `decodeN_encodeAll` in `examples/StreamRoundTrip.lean`. Its step for `p :: ps` regroups the bytes with `List.append_assoc` into `encodeFrame p ++ (encodeAll ps ++ rest)` and applies the frame lemma with `rest := encodeAll ps ++ rest`.

**The real mistakes.**

- Proving the frame lemma for the end of the buffer only. It cannot be used when another frame follows (`demos/WeakLemmaStuck.lean`):

```text
error: Tactic `rewrite` failed: Did not find an occurrence of the pattern
  decodeFrame (encodeFrame p)
in the target expression
  decodeFrame (encodeFrame p ++ encodeFrame q) = some (p, encodeFrame q)
```

  The lemma's left side is not a piece of the goal. Quantify over `rest` in the statement.
- Stating the stream form with the rest fixed to `[]`. A decoder that always hands back an empty rest, and one that returns everything after the header as the payload, both satisfy it; the 24-02 Core check names them.
- Building the decoder on `List.take`. It accepts a short frame without a word, because `take` returns whatever is there.

**Read more.** "Induction and Recursion" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/Induction-and-Recursion/); pairs and `×` in the "Polymorphism" section of [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/).

## 24-03 · Proving codec lemmas

**The idea.** Codec proofs rest on a few facts about lists, proved by induction. `takeExact_append` (reading `xs.length` items from `xs ++ rest` gives `xs` and leaves `rest`) is an induction on `xs`; `rest` is the same in every step and stays fixed. `takeExact_sound` (an answer `some (chunk, rest)` has `chunk.length = n` and `chunk ++ rest = xs`) is an induction on the count `n`, and its step changes two variables: the input shrinks to its tail and the chunk to the inner call's chunk. The step reads one step of `takeExact` backwards (`takeExact_cons_some`). The induction hypothesis is about whatever was fixed when the induction started, so both must be generalized: `induction n generalizing xs chunk` (figure I2402). Taking the answer apart needs **injection**: constructors (`some`, pairs, `::`) store their arguments, so two values built by the same constructor are equal only when the arguments are (injective), and values built by different constructors are never equal (disjoint, figure I2401). `injection h with h1 h2` turns `h : (a, b) = (c, d)` into `h1 : a = c` and `h2 : b = d`; on `some p = none` it closes the goal. A defined function such as `half` is not injective, and `injection` refuses it. The **length cap** `payload.length < 256` is the format's limit: a 256-byte payload gets the length byte 0, and its frame decodes as an empty payload followed by everything else.

**For programmers.** `injection` is the proof side of destructuring a value in a `match`: the fields you bind are equal when the values are. The cap is a classic adversarial input: the first size the field cannot count, where nothing fails and the reader falls out of step with the writer without a word.

**For mathematicians.** Injectivity and disjointness of constructors make lists, options and pairs a term algebra: for lists, the initial algebra of `nil` and `cons`. `++` is not a constructor, which is why cancelling a prefix needs a length condition: `[1] ++ [2, 3] = [1, 2] ++ [3]`. The math half of the lesson's pair, the prefix cancellation (`xs ++ ys = xs' ++ ys'` with equal prefix lengths gives equal prefixes and suffixes), is the library's `List.append_inj`, found with `exact?`.

**Worked example** (not an exercise). `examples/PrefixCancel.lean` proves the prefix cancellation by induction on `xs`, generalizing `xs'`, which shrinks with it. The mixed cases (one prefix empty, the other not) contradict the equal lengths; `omega` closes them. When both are nonempty, `injection h with hxy htail` splits the equation of two `::` cells into heads and tails, and `ih` takes the tails.

**The real mistakes.**

- Inducting with nothing generalized. The step holds a fact about the tail, and the hypothesis wants the whole input (`demos/IHStuck.lean`):

```text
error: Application type mismatch: The argument
  heq
has type
  takeExact n tl = some (c, rest)
but is expected to have type
  takeExact n (x :: tl) = some (x :: c, rest)
```

- Leaving out the length cap. `omega` cannot show the length survives the byte, and its counterexample is a length of 256 or more (`demos/RoundTripNoCap.lean`):

```text
a possible counterexample may satisfy the constraints
  b ≥ 1
  a ≥ 0
  0 ≤ a - 256*b ≤ 255
where
 a := ↑payload.length
 b := ↑payload.length / 256
```

- Writing a line after `injection` to close a goal it has already closed. When an equation it produces is the goal, the next line meets `No goals to be solved` (`demos/InjectionClosesGoal.lean`).

**Read more.** "Inductive Types" and "Induction and Recursion" in [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/); the `injection` tactic in the [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/Tactic-Proofs/Tactic-Reference/).

## 24-04 · Injectivity and canonicity

**The idea.** The stream round trip of 24-02 feeds the decoder only encodings followed by a rest, so it says nothing about other byte strings. `decodeTake`, built on `List.take` and `List.drop`, passes it and still decodes the short frame `[5, 7, 8]` to the payload `[7, 8]`: two byte strings, `[2, 7, 8]` and `[5, 7, 8]`, one message (figure I85). **Canonicity** is the missing half: whatever byte string the decoder accepts is the frame of the payload it returned, followed by the rest it returned. It is not "reject anything odd": a stream decoder accepts `[2, 7, 8, 9]` and hands back `[9]` as the rest. It forbids an answer that does not account for the bytes. **Injectivity** of the encoder (different messages, different byte strings) needs no canonicity: apply the decoder to both sides of `encodeFrame p ++ r = encodeFrame q ++ s` and use the round trip twice. Neither half implies the other: `decodeTake` has the round trip only, a decoder that refuses everything is canonical only (figure I2403). The same question arises for LEB128, the variable-length integer of DWARF and of Gate 24's twin: a lax decoder also reads the padded form `[128, 0]` as 0, a second byte string for one number, and the twin's `decodeVarint` refuses it. The twin's README has a primer on LEB128 (seven bits per byte, lowest group first, figure I2405) and on why its encoder carries a step budget, `fuel`.

Written for any decoder so that a check can decide it, canonicity quantifies over the byte string and then over the decoder's answers on it. For an `Option`, `r ∈ o` (read "is in", typed `\in`) says `o = some r`, so the statement ranges over the one answer the decoder gave on each byte string, or over nothing at `none`. That keeps it a finite check per input, which is what lets the mutation check run it on sample byte strings (`demos/OptionMembership.lean`).

**For programmers.** Canonicity is the property test whose generator produces arbitrary bytes: whenever the decoder succeeds, re-encode its answer and compare with the input. Formats that are signed, hashed or used as keys want one encoding per value; ITU-T X.690's distinguished encoding rules select one encoding for each value.

**For mathematicians.** The round trip makes `decode` a left inverse of `encode` on fitting pairs; canonicity says `encode ∘ decode = id` on the domain of `decode`. Both together make the two maps inverse bijections between fitting (payload, rest) pairs and accepted byte strings. The division example: `10 * (n / 10) + n % 10 = n` is canonicity, and uniqueness of the split with remainder below 10 is the round trip (`demos/DivisionBijection.lean`).

**Worked example.** Canonicity of `decodeFrame`, in prose: the empty input is refused; otherwise the input is a length byte `len` and a tail, the decoder read exactly `len` (as a number) bytes from the tail, so by `takeExact_sound` the payload has that length and the payload followed by the rest is the tail. The frame of the payload starts with the byte for that length, which is `len` (`UInt8.ofNat_toNat`). So the frame followed by the rest is the input (`examples/FrameCanonical.lean`).

**The real mistakes.**

- Expecting the stream round trip to reject a short frame. It never feeds the decoder one; `decodeTake_not_canonical` in `demos/TakeDecoder.lean` is the kill.
- Trying to prove canonicity of the take-based decoder. The proof stops with unsolved goals (`generated/out/24-round-trips/demos/CanonicalTakeStuck.txt`): the length byte on the right is rebuilt from `min len.toNat bytes.length`, the length of what `take` returned. The `min` differs from `len.toNat` exactly on a short frame.
- Writing canonicity as "the decoder gives one answer". Every function does; that statement rejects no wrong version. Compare the input with the encoder.

**Read more.** [ITU-T Recommendation X.690](https://www.itu.int/rec/T-REC-X.690), its introduction on basic, canonical and distinguished encoding rules. LEB128 in the [DWARF 5 standard](https://dwarfstd.org/doc/DWARF5.pdf), section 7.6.

## 24-05 · What the proof does not model

**The idea.** Every theorem of this chapter is about a **model**: `decodeFrame`, `encodeFrame` and their helpers as Lean defines them, on a list that holds the whole stream. A theorem covers the function its statement names, and only that one. The program a service runs is another object, and gaps separate it from the model (figure I86). Different code can run: in `demos/ModelGap.lean` the handler calls `decodeFast`, built on `List.take`, so a canonicity proof about `decodeFrame` leaves the service accepting a short frame. Memory: a list has nothing after its end, so the model cannot state a read past the end of a buffer. Arrival in pieces: the model's `none` means "too few bytes so far" (the Warm-up proves exactly that), where a decoder on a network connection must tell "wait for more" from "reject". And the length cap is a hypothesis that each caller of the encoder must make true.

Each gap is closed by evidence of its own kind: a proof that the shipped code equals the model on every input (the Core), review that the entry point calls the proved function, differential tests against the model (lesson 25-05), the deployed language's bounds checks, a size check at each call of the encoder, or the cap carried in a type (the Mixed item). Under one name, `@[implemented_by]` can make the compiled program differ from the definition a proof sees: in `demos/ImplementedBySwap.lean` a theorem proves that `decodeModel [5, 7, 8]` is `none`, while `#eval` of the same expression runs the take-based replacement and prints `some [7, 8]`. Lesson 25-04 teaches the attribute.

**For programmers.** The model is the reference implementation. A theorem that the shipped decoder equals it on every byte string is the test between reference and production, run on every input instead of a sample.

**For mathematicians.** A theorem about a structure applies to the world only through the claim that the structure is a faithful picture. Exact fractions are not `Float`: one tenth plus two tenths equals three tenths in `Rat` and not in `Float` (`demos/FloatGap.lean`).

**Worked example.** The shipped encoder `encodeAcc` appends each frame to an output buffer. `encodeAcc_eq` (`examples/BufferedEncoder.lean`) proves `encodeAcc ps acc = acc ++ encodeAll ps` by induction on `ps`, generalizing `acc`, because each step calls the encoder with a longer buffer. At `acc = []`, everything proved about `encodeAll` holds for what the service sends.

**The real mistakes.**

- Citing the model's theorem for the shipped function. `demos/WrongDecoderProof.lean` (`generated/out/24-round-trips/demos/WrongDecoderProof.txt`):

```text
error: Application type mismatch: The argument
  h
has type
  decodeFast bytes = some (payload, rest)
but is expected to have type
  decodeFrame bytes = some (payload, rest)
```

  The statement it tried to prove is false: `decodeFast` accepts the short frame `[5, 7, 8]`.
- Stating agreement on encoder outputs only. The take-based decoder agrees with the model on every encoding and still accepts short frames.
- Rejecting on the model's `none` while reading from a socket, which drops every frame that arrives in two pieces.

**Read more.** The [Lean reference manual](https://lean-lang.org/doc/reference/4.36.0/), for compiled code and attributes. [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/), for tail recursion and accumulators.
