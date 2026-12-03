---
id: 24-04
title: Injectivity and canonicity
minutes: 41
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [UInt8.ofNat_toNat, UInt8.toNat_lt, List.drop, List.take_append_drop, List.length_take]
requires: []
lens: both
lab: mutation-arena
lab_model: 24-round-trips/FrameArena
figures: [I85, I2403]
recall: [24-01-a, 24-02-b, 12-04-a]
skills: [acceptance, adversarial-inputs, search]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 24-01}}: the weak round trip speaks only about encoder outputs, and says nothing about bytes no encoder wrote. From {{lesson 24-02}}: {{name List.take}} returns what is there and never fails, while `takeExact` refuses a short input. From {{lesson 12-04}}: a kill is a proof that a statement is false for a wrong version. Today the stream round trip of 24-02 meets the same limit as the weak one, and a kill shows it.

## COMMIT

This lesson introduces no new tactic. It asks what the stream round trip of {{lesson 24-02}} still allows, and names the statement that closes the gap.

Four teammates each wrote a stream decoder for the frame format, and each has one bug:

- **take and drop:** the payload is `bytes.take n` and the rest is `bytes.drop n` (`List.drop n` removes the first `n` items of a list, or all of them when fewer are there);
- **empty rest:** reads the payload with `takeExact`, then returns `[]` as the rest;
- **to the end:** ignores the length byte and returns everything after it as the payload;
- **one short:** counts the length byte as part of the length, so it reads one payload byte too few.

```commit
id: a
kind: choice
prompt: Which of the four decoders passes the stream round trip `decode (encodeFrame payload ++ rest) = some (payload, rest)` for every fitting payload and every rest?
choice: x | take and drop: it cuts where the length byte says. | correct
choice: y | empty rest: on an encoding alone, the rest is empty anyway. | misc=rest-invisible
choice: z | None of them: a proved round trip pins the decoder down. | misc=M63
choice: w | one short: an off-by-one shows only on malformed frames. | misc=off-by-one-only-on-junk
feedback: x | Right. Given an encoding followed by any rest, `take` and `drop` with the true length cut it exactly where `takeExact` would. Its bug lives on short frames, bytes no encoder wrote, and the round trip never feeds it one.
feedback: y | The stream round trip holds for every rest, including a nonempty one. On the frame of `[7]` followed by the byte 9, this decoder returns the rest `[]` instead of `[9]`, so the statement is false for it.
feedback: z | The round trip speaks about encodings followed by a rest. A decoder that agrees with the honest one on all of those, and differs elsewhere, passes it. The reveal shows one.
feedback: w | It breaks on every encoding of a nonempty payload: the frame of `[7, 8]` comes back as `[7]` with `[8]` in the rest. The round trip catches it.
```

```commit
id: b
kind: choice
prompt: Which of these follows from the stream round trip alone? (A) `encodeFrame` is injective on payloads below 256 bytes: different payloads give different frames. (B) Every byte string the decoder accepts is an encoding followed by the rest.
choice: x | A only | correct
choice: y | Both A and B | misc=M63
choice: z | Neither | misc=injective-needs-canonical
choice: w | B only | misc=canonical-implies-roundtrip
feedback: x | Right. If two frames were equal, decoding them would give the same answer, and the round trip says those answers are the two payloads. B is about byte strings the round trip never feeds the decoder: the short frame `[5, 7, 8]` is accepted by the take-and-drop decoder and is not an encoding.
feedback: y | B is the statement that the take-and-drop decoder breaks: it accepts the short frame `[5, 7, 8]`, which is no frame followed by any rest, and it still has the round trip. So the round trip cannot imply B.
feedback: z | A needs nothing more than the round trip. Apply the decoder to both sides of `encodeFrame p = encodeFrame q`: the left side decodes to `p`, the right side to `q`, and equal inputs give equal outputs.
feedback: w | B is the half the round trip leaves out, and A is the half it gives for free. A decoder can have B without the round trip, too: one that refuses everything accepts no byte string, so every byte string it accepts is an encoding.
```

## LAB

Four statements about a stream decoder, in words. The **weak round trip**: a frame with nothing after it decodes to its payload and an empty rest. The **stream round trip**: a frame followed by any bytes decodes to its payload and exactly those bytes. **Canonical**, for now: whenever the decoder answers on a byte string, that byte string is the frame of the payload it returned, followed by the rest it returned. **Both**: the stream round trip and canonical at once.

Each sample is a pair of byte strings, and the two kinds of statement read it differently. Take the pair `([7], [9])`. The round trips read it as a payload and a rest: the frame of `[7]` followed by 9 is {{fact 24-round-trips/demos/TakeDecoder#sampleStream eval}}, which `decodeFrame` reads as {{fact 24-round-trips/demos/TakeDecoder#sampleStreamDecoded eval}}. Canonicity reads it as one byte string, the two glued together, `[7, 9]`: a length byte 7 and one byte after it, a short frame, on which `decodeFrame` gives {{fact 24-round-trips/demos/TakeDecoder#sampleGlued eval}}. That is how the samples reach short frames and frames with bytes after them. In the lab's code, `Sample` names such a pair, `List UInt8 × List UInt8`, and `Decoder` names the type of a stream decoder, `List UInt8 → Option (List UInt8 × List UInt8)`.

:::lab mutation-arena model=24-round-trips/FrameArena caption="What you're looking at: four statements about a stream decoder, and wrong versions of decodeFrame: one systematic and four hand-written. Predict which wrong versions each statement rejects on the samples, then see what Lean decided."
The honest decoder is `decodeFrame` of {{lesson 24-02}}. The four hand-written wrong versions are the four teammates' decoders. Their code uses `List.take` and {{name List.drop}}, which you read here but which the exercise checks do not accept in your answers yet. A wrong version is rejected when the statement is false for it on at least one sample, as in {{lesson 12-04}}. For each statement, tick the versions you expect it to reject. Then find the one statement that rejects them all, and for each of the others, the wrong version it lets through.
:::

:::reveal a
The take-and-drop decoder, `decodeTake` in `demos/TakeDecoder.lean`:

```lean src=chapters/24-round-trips/demos/TakeDecoder.lean
/-- The teammate's stream decoder: take the payload, drop it, return both. -/
def decodeTake : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat, bytes.drop len.toNat)
```

Its stream round trip is proved in the same file:

```lean src=chapters/24-round-trips/demos/TakeDecoder.lean
theorem decodeTake_encodeFrame (payload rest : List UInt8) (h : payload.length < 256) :
    decodeTake (encodeFrame payload ++ rest) = some (payload, rest) := by
```

and the lab shows the stream round trip rejecting the other three. Off the encodings, `decodeTake` goes wrong:

| Byte string | `decodeTake` |
|---|---|
| `[2, 7, 8]`, the frame of `[7, 8]` | {{fact 24-round-trips/demos/TakeDecoder#takeFull eval}} |
| `[5, 7, 8]`, a short frame | {{fact 24-round-trips/demos/TakeDecoder#takeShort eval}} |

Two different byte strings, one answer. `decodeFrame`, built on `takeExact`, gives {{fact 24-round-trips/demos/TakeDecoder#frameShort eval}} on the short frame. The same file proves a kill of the statement "whatever `decodeTake` accepts is a frame followed by the rest":

```lean src=chapters/24-round-trips/demos/TakeDecoder.lean
theorem decodeTake_not_canonical :
    ¬ ∀ bytes payload rest, decodeTake bytes = some (payload, rest) →
      bytes = encodeFrame payload ++ rest := by
  intro h
  have h578 := h [5, 7, 8] [7, 8] [] (by decide)
  contradiction
```

At the short frame, the statement would say `[5, 7, 8]` equals the frame of `[7, 8]`, which is {{fact 24-round-trips/demos/TakeDecoder#encode78 eval}}. `contradiction` sees the clash.
:::

:::misconception M63 src=chapters/24-round-trips/demos/TakeDecoder.lean
"A round trip means the decoder rejects junk." The weak form of {{lesson 24-01}} spoke only about encodings; the stream form speaks only about encodings followed by a rest. Neither one ever hands the decoder a byte string no encoder wrote, so neither can say what happens to it. That is a separate statement, canonicity.
:::

:::reveal b
A only. Injectivity is a corollary of the round trip, and this lesson proves it. B is **canonicity**, the other half, and `decodeTake` has the round trip without it.
:::

## REASON

If you picked "none of them", you read the round trip as a promise about every byte string; it is a promise about encodings followed by a rest. If you picked "empty rest", the stream round trip feeds every rest, not only the empty one. If you picked "one short", an off-by-one in the length breaks the encodings themselves.

### Two byte strings, one message

Why does a second byte string for the same message matter? A cache keyed by the bytes stores the message twice; a signature computed over one byte string does not match the other; two services that read the bytes differently can be steered apart by an input that only one of them takes for a message. Engineers call a format **canonical** when each message, given what follows it, has exactly one encoding. For a decoder, that is: it accepts a byte string only when it is the frame of the payload it returned, then the bytes it handed back. `decodeFrame` refuses `[5, 7, 8]`; `decodeTake` sends it and `[2, 7, 8]` to the same message.

:::figure I85 caption="What you're looking at: the frame 2, 7, 8 and the short frame 5, 7, 8 under two decoders. Under decodeTake both reach the payload 7, 8; under decodeFrame only the frame does." misread="round trip rejects garbage"

Canonicity is not "reject anything odd". A stream decoder hands back the bytes after the frame, whatever they are: the frame of `[7]` followed by 9 decodes with the rest `[9]`. What canonicity forbids is an answer that does not account for the bytes: the decoder must not invent, skip or reinterpret any of them.

ITU-T Recommendation X.690 defines encoding rules for ASN.1 data in which the basic rules leave the sender choices, and the distinguished rules select one encoding for each value and remove those choices. A canonical decoder is the reading side of that promise.

Variable-length integers meet the same question. LEB128, the variable-length integer of the DWARF debugging format and of Gate 24's twin (its README has a primer), writes 0 as the one byte `[0]`; a lax decoder also reads the **padded form** `[128, 0]`, whose second byte is a redundant zero group, as 0 ({{fact 24-round-trips/demos/Leb128Trunk#laxZero eval}} on `[0]`, {{fact 24-round-trips/demos/Leb128Trunk#laxPadded eval}} on `[128, 0]`), while the twin's `decodeVarint` refuses it: {{fact 24-round-trips/demos/Leb128Trunk#decPadded eval}}.

:::fold Write something before opening: is Lean's own decimal reader, `String.toNat?`, canonical?
No, and that is a choice. `toString 7000` writes {{fact 24-round-trips/demos/TwoNumerals#writeSevenThousand eval}}, and reading that string back gives {{fact 24-round-trips/demos/TwoNumerals#readSevenThousand eval}}; but `"7_000".toNat?` gives {{fact 24-round-trips/demos/TwoNumerals#readUnderscore eval}} too, and on the course's pinned Lean version `"007".toNat?` gives {{fact 24-round-trips/demos/TwoNumerals#readLeadingZeros eval}}, the same as `"7"`. For a number typed by a person that is a kindness; for data that a program compares, it is the hazard of two byte strings for one message.
:::

### Injectivity comes free

A function is **injective** when different inputs always give different outputs; read the other way, equal outputs come only from equal inputs. For an encoder this is the promise that no two messages share a byte string. Commit b said the stream round trip gives injectivity on its own. Here is the proof, from `examples/FrameInjective.lean`:

```lean src=chapters/24-round-trips/examples/FrameInjective.lean
theorem encodeFrame_append_inj (p q r s : List UInt8) (hp : p.length < 256)
    (hq : q.length < 256) (h : encodeFrame p ++ r = encodeFrame q ++ s) : p = q ∧ r = s := by
  have hd := congrArg decodeFrame h -- @at i1
  rw [decodeFrame_encodeFrame p r hp, decodeFrame_encodeFrame q s hq] at hd -- @at i2
  injection hd with hd -- @at i3
  injection hd with hpq hrs -- @at i4
  exact ⟨hpq, hrs⟩ -- @at i5
```

`congrArg decodeFrame h` applies `decodeFrame` to both sides of `h`: from `a = b` you get `f a = f b` for any `f`. The round trip, used once per side, turns each output into its pair:

:::state 24-round-trips/examples/FrameInjective@i2 after

Now `hd` is an equation between two `some`s, and `injection` takes it apart twice. The proof never used a fact about byte strings that no encoder wrote: that is why injectivity is a corollary, and why it cannot be the missing half.

:::fold Write something before opening: does injectivity need the length cap?
Two forms of the statement. The plain form, `encodeFrame p = encodeFrame q → p = q`, does not: equal frames are equal lists whose tails are the payloads, and `injection` on `::` gives `p = q` for payloads of any length (`demos/CapCollision.lean`). The append form, `encodeFrame p ++ r = encodeFrame q ++ s → p = q ∧ r = s`, does. A payload of 256 zero bytes gets the length byte 0, the length byte of the empty payload. So its frame with nothing after it, and the empty payload's frame followed by 256 zero bytes, are equal: comparing the two streams gives {{fact 24-round-trips/demos/CapCollision#collide eval}}, while comparing the two payloads gives {{fact 24-round-trips/demos/CapCollision#payloadsDiffer eval}}. On a stream, the length byte is the only thing that says where a payload ends.
:::

### Canonicity, the missing half

Here is canonicity for `decodeFrame`:

```lean src=chapters/24-round-trips/examples/FrameCanonical.lean
theorem decodeFrame_canonical (bytes payload rest : List UInt8)
    (h : decodeFrame bytes = some (payload, rest)) : bytes = encodeFrame payload ++ rest := by
```

It has no length cap, because the length byte in the input is already a byte. The proof takes the decoder apart and puts the bytes back together. `cases bytes` splits off the empty input, which the decoder refuses. In the other case the input is `len :: bytes`, `simp only [decodeFrame] at h` turns `h` into a fact about `takeExact`, and `takeExact_sound` from {{lesson 24-03}} says what that fact means:

:::state 24-round-trips/examples/FrameCanonical@c4 after

`hl` says the payload has as many bytes as the length byte says, and `ha` says the payload followed by the rest is all of `bytes`. Unfold `encodeFrame`, rewrite with `ha`, then with `hl`:

:::state 24-round-trips/examples/FrameCanonical@c7 after

One question is left: is a byte, read as a number and written back, the same byte? Finding that fact is the `search` skill. `demos/FindLengthByte.lean` asks `exact?`, and pins its answer:

```lean src=chapters/24-round-trips/demos/FindLengthByte.lean
/--
info: Try this:
  [apply] exact UInt8.ofNat_toNat
-/
#guard_msgs in
example (len : UInt8) : UInt8.ofNat len.toNat = len := by
  exact?
```

`rw [UInt8.ofNat_toNat]` makes both sides `len :: bytes`, and the proof is done.

### Where the take-based proof stops

`demos/CanonicalTakeStuck.lean` runs the same plan for `decodeTake`. Its last step uses {{name List.take_append_drop}} (taking `n` items and dropping `n` gives the list back) and {{name List.length_take}}, whose card says what `take` really returns:

```lean src=chapters/24-round-trips/demos/CheckCards.lean
/-- info: List.length_take.{u_1} {α : Type u_1} {i : Nat} {l : List α} : (List.take i l).length = min i l.length -/
#guard_msgs (whitespace := lax) in
#check List.length_take
```

```lean src=chapters/24-round-trips/demos/CanonicalTakeStuck.lean
  | cons len bytes =>
    simp only [decodeTake] at h
    injection h with hpair
    injection hpair with h1 h2
    subst h1 h2
    simp only [encodeFrame, List.cons_append, List.take_append_drop, List.length_take]
```

:::read-the-error 24-round-trips/demos/CanonicalTakeStuck
- Lean underlines the body of the `cons` case, which starts on line {{fact 24-round-trips/demos/CanonicalTakeStuck first_error_line}}: the proof of that case ended with a goal left.
- The message says that goals are left unsolved: the tactics ran without error, and the goal they leave is printed after `case cons`. Compare it with the goal `decodeFrame_canonical` reached before its last rewrite: there the length byte was rebuilt from `len.toNat`; here it is rebuilt from `min len.toNat bytes.length`, the length of what `take` returned.
- The real cause is the decoder, not the proof. `min` (read "the minimum of") differs from `len.toNat` exactly when fewer bytes arrive than the length byte promises, which is a short frame. On those inputs the goal is false, so no tactic can close it.
- The fix is to change the decoder so that it refuses a short frame, as `decodeFrame` does with `takeExact`. Then the canonicity proof goes through.
:::

A stuck proof of a true-looking theorem can be a good bug report: the leftover goal points at the inputs on which the decoder is wrong.

### Two halves

:::figure I2403 caption="What you're looking at: the round trip starts from a payload and canonicity from accepted bytes. The take-based decoder has only the first half, a decoder that refuses everything only the second." misread="either half gives the other"

Neither half implies the other. `decodeTake` has the round trip and fails canonicity. A **stub** (a placeholder written until the real code lands) that refuses every byte string is canonical, since it accepts nothing (`refuseAll_canonical` in `demos/RefuseAll.lean`), and on the frame of `[7, 8]` it returns {{fact 24-round-trips/demos/RefuseAll#refuse78 eval}}, so it has no round trip. The lab showed the same: only "both" rejected every wrong version.

:::fold Write something before opening: a format has a round trip and canonicity proved. Can two different byte strings decode to the same answer?
Not to the same answer, payload and rest together. If `b1` and `b2` both decode to `(p, rest)`, canonicity rewrites each as `encodeFrame p ++ rest`, so they are equal. That is the property I85 drew. Payloads alone can repeat: `decodeFrame [1, 7]` is {{fact 24-round-trips/demos/TakeDecoder#frameNoRest eval}} and `decodeFrame [1, 7, 9]` is {{fact 24-round-trips/demos/TakeDecoder#frameWithRest eval}}, one payload with two different rests. The round trip alone does not give even the first property, as `[2, 7, 8]` and `[5, 7, 8]` under `decodeTake` show.
:::

### A statement Lean can test

The Core asks you to write canonicity for a decoder so that the check can decide it on sample byte strings. Use the `∈` idiom of {{lesson 24-03}}: for any `o : Option α`, `∀ r ∈ o, P r` says that `P` holds of the answer if there is one, and holds with nothing to check when `o` is `none`. A proof of `r ∈ o` gives the equation `o = some r` directly:

```lean src=chapters/24-round-trips/demos/OptionMembership.lean
theorem mem_is_some (o : Option Nat) (a : Nat) (h : a ∈ o) : o = some a := h
```

Why not quantify over every possible answer `r` and assume `dec bytes = some r`? Then checking one byte string would mean checking every pair of byte strings, which `decide` cannot do: there are infinitely many. `∀ r ∈ dec bytes` ranges over the answers the decoder actually gave on that byte string, and an `Option` holds at most one. So the statement stays a finite check per input, which is what the mutation check of {{lesson 12-04}} needs.

### The same shape in arithmetic and in code

:::two-handed math name="the division bijection"
Split a number into a quotient and a remainder by 10, and rebuild it. `demos/DivisionBijection.lean` proves both directions:

```lean src=chapters/24-round-trips/demos/DivisionBijection.lean
theorem rebuild_split (n : Nat) : 10 * (n / 10) + n % 10 = n := by
  omega

theorem split_unique (n q r : Nat) (h : 10 * q + r = n) (hr : r < 10) :
    q = n / 10 ∧ r = n % 10 := by
  omega
```

Read `n ↦ (n / 10, n % 10)` as the decoder and `(q, r) ↦ 10 * q + r` as the encoder. `rebuild_split` is canonicity: encoding what the decoder returned gives back the input. `split_unique` is the round trip, under the side condition `r < 10`, which plays the part of the length cap. Without it, `(0, 12)` and `(1, 2)` both encode to 12.
:::

:::two-handed code name="the short frame"
For frames, canonicity is `decodeFrame_canonical`, and its counterexample for `decodeTake` is one short frame. `decodeTake [5, 7, 8]` returns {{fact 24-round-trips/demos/TakeDecoder#takeShort eval}}, and encoding that answer gives {{fact 24-round-trips/demos/TakeDecoder#encode78 eval}}, not the bytes that were read. One test with a short frame tells the two decoders apart; neither round-trip theorem does.
:::

### The decoders so far

| Decoder | Kind | On a short frame | Proved here |
|---|---|---|---|
| `decodeLoose` (24-01) | whole buffer | accepts it | weak round trip |
| `decodeExact` (24-01) | whole buffer | refuses it | weak round trip |
| `decodeFrame` (24-02) | stream | refuses it | stream round trip, canonicity |
| `decodeTake` (24-04) | stream | accepts it | stream round trip; not canonical |
| `decodeN` (24-02) | stream, `n` frames | refuses it | stream round trip of `encodeAll` |
| `decodeVarint` (twin) | stream, LEB128 | refuses it: {{fact 24-round-trips/demos/Leb128Trunk#decTruncated eval}} on `[128]`, a number cut short | nothing here; it also refuses the padded form `[128, 0]` |

:::paper
Claim: if `decodeFrame bytes = some (payload, rest)`, then `bytes` is the frame of `payload` followed by `rest`. The empty input is refused, so `bytes` has a first byte `len` and a tail. The decoder answered by reading exactly `len` (as a number) items from the tail, so by `takeExact_sound` the payload has that many items, and the payload followed by `rest` is the tail. The frame of `payload` is the byte for `payload.length`, which is the byte for `len` read as a number, which is `len` itself; then come the payload and `rest`, which make up the tail. So the frame followed by `rest` is `len` followed by the tail: `bytes`.
:::

:::not-proved
`decodeFrame_canonical` and `encodeFrame_append_inj` are about the Lean functions `decodeFrame` and `encodeFrame` on Lean lists. They say nothing about a decoder that runs outside Lean, on bytes that arrive in pieces; {{lesson 24-05}} measures that gap. The encoder side still needs the cap: for payloads of 256 bytes or more, a frame followed by bytes can equal another frame followed by other bytes. Nothing here is about time or memory. Canonicity uses the axioms {{fact 24-round-trips/examples/FrameCanonical axioms}}; injectivity uses {{fact 24-round-trips/examples/FrameInjective axioms}}.
:::

:::from-code
Property-based tests of codecs usually check one direction: generate a value, encode it, decode it, compare. Canonicity is the second property, whose generator produces arbitrary bytes: whenever the decoder succeeds, re-encode its answer and compare with the input. A fuzzer that finds a failure has found two byte strings for one message.
:::

:::from-math
The round trip says `decode ∘ encode = some` on pairs whose payload fits, so `encode` is injective there. Canonicity says `encode ∘ decode = id` on the domain of `decode`, so `decode` is injective on its domain and its domain lies inside the image of `encode`. With both halves, `encode` and `decode` are inverse bijections between fitting (payload, rest) pairs and accepted byte strings.
:::

## IN YOUR EDITOR

Open `chapters/24-round-trips/examples/FrameCanonical.lean` and put the cursor at the end of line {{fact 24-round-trips/examples/FrameCanonical#c4 line}}, the `obtain` line that applies `takeExact_sound`. The Infoview shows:

:::state 24-round-trips/examples/FrameCanonical@c4 after

`hl` and `ha` are the two facts the decoder's success gave you: the payload's length is the number in the length byte, and the payload followed by the rest is everything after the length byte. Before reading on, say which rewrite each one feeds. Then step down through the `rw` lines and watch the right side of the goal turn into `len :: bytes`, one piece at a time. At the line with `rw [hl]`, compare the goal with the one `demos/CanonicalTakeStuck.lean` stops at: the same shape, with `len.toNat` where the take-based decoder has a `min`.

Check the example, then this lesson's exercises, from the repository root:

```sh
./prove check chapters/24-round-trips/examples/FrameCanonical.lean
./prove check 24-04
```

:::expected 24-round-trips/examples/FrameCanonical

## PRACTICE

These items run on your machine: the Core item is graded by mutation, which only `./prove check` runs.

**Warm-up** (`24-04-ex1`, 6 minutes): a small protocol with two messages, a ping and a data message. Prove from the two supplied round trips that a ping, followed by any bytes, never writes the same stream as a data message followed by any bytes. The last step meets two different constructors.

**Core** (`24-04-ex2`, 9 minutes): write canonicity as a statement about any stream decoder for frames with the two-byte header of 24-02, using the `∈` idiom, and prove it for `decodeFrame16`. The check runs your statement on wrong versions of the decoder, including one built on `List.take`.

**Off the clock.** `24-04-ex3`, the chapter's Stretch: canonicity for reading `n` frames in a row, from canonicity of one frame. `24-04-st` asks you to read the goal where a canonicity proof for a decoder that skips one byte after each payload gets stuck.

:::exercises

## EXPLAIN IT

Open `chapters/24-round-trips/NOTES.md` (run `./prove notes 24` first if it does not exist yet) and answer the three prompts under 24-04, about the Core exercise. For the second prompt, name the part of your statement that the take-based decoder fails, and the byte string on which it fails. For the third, name a wrong decoder your statement accepts.

Compare your answers with "24-04 check your explanation" in `chapters/24-round-trips/HINTS.md`.

## CARDS

```card
id: 24-04-a
q: `decodeTake` passes the stream round trip. Is it canonical?
a: No. On the short frame `[5, 7, 8]` it returns `some ([7, 8], [])`, and encoding that answer gives `[2, 7, 8]`, not the bytes it read. The round trip never feeds it a short frame, so the round trip cannot catch it. Canonicity (whatever the decoder accepts is an encoding followed by the rest) does.
```

```card
id: 24-04-b
q: How do you get injectivity of the encoder from the stream round trip?
a: Apply the decoder to both sides of `encodeFrame p ++ r = encodeFrame q ++ s` (`congrArg decodeFrame h`), rewrite each side with the round trip to get `some (p, r) = some (q, s)`, and take it apart with `injection`. No canonicity is needed.
```
