---
id: 24-01
title: Round trip, the weak form
minutes: 40
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: [UInt8.ofNat, UInt8.toNat_ofNat', List.take, List.take_length]
requires: []
lens: both
lab: proof-theater
lab_model: 24-round-trips/examples/WeakRoundTrip
figures: [I136, I2404]
recall: [12-01-b, 02-02-b, 12-04-a]
skills: [intent, adversarial-inputs]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 12-01}}: how you test whether a statement says what you meant. From {{lesson 02-02}}: what a constructor does with its arguments, which is why a list of bytes or an `Option` is data you can compare with `=`. From {{lesson 12-04}}: what a kill is. This lesson needs the first card most: a theorem about a decoder is a statement, and you will test it on a decoder that is wrong in a way the theorem cannot see.

## COMMIT

This lesson introduces no new tactic. It is about what a proved round trip says, and what it leaves out. The stakes are concrete: a parser that accepts bytes its own encoder never writes is how a server ends up acting on a message nobody sent. Programs that talk to each other turn values into bytes and back: an **encoder** writes a message as bytes, a **decoder** reads bytes back into a message. The smallest format in this chapter is the **frame**: one byte that says how long the message is, then the message, which is called the **payload**. Here is the encoder and a first decoder, from `demos/WeakAccepts.lean`:

```lean src=chapters/24-round-trips/demos/WeakAccepts.lean
/-- A frame: the payload's length as one byte, then the payload. -/
def encodeFrame (payload : List UInt8) : List UInt8 :=
  UInt8.ofNat payload.length :: payload

/-- Read the length byte, then the payload bytes. -/
def decodeLoose : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat)
```

`UInt8` is the type of bytes, and `List UInt8` a byte string. `::` is read "cons": `x :: xs` is the list with `x` in front of `xs`. Read the encoder's line in words: the length, written as a byte, in front of the payload. A function applied to its argument binds tighter than `::`, so `UInt8.ofNat payload.length :: payload` is `(UInt8.ofNat payload.length) :: payload`. The decoder returns an `Option`: `some p` when it found a payload `p`, `none` when it did not. A second decoder in the same file checks the count before it answers:

```lean src=chapters/24-round-trips/demos/WeakAccepts.lean
/-- Read the length byte, and accept only a buffer that holds exactly that many bytes after it. -/
def decodeExact : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => if bytes.length = len.toNat then some bytes else none
```

A **buffer** here is the whole byte string handed to a decoder at once. The proofs about both decoders read the length byte back with one bridge fact: {{name UInt8.ofNat}} keeps `n` modulo 256, and `toNat` reads it back, so a number below 256 survives the trip (`demos/ByteBasics.lean`):

```lean src=chapters/24-round-trips/demos/ByteBasics.lean
theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n := by
```

The file proves the round trip for each decoder; for `decodeLoose`:

```lean src=chapters/24-round-trips/demos/WeakAccepts.lean
theorem decodeLoose_encodeFrame (payload : List UInt8) (h : payload.length < 256) :
    decodeLoose (encodeFrame payload) = some payload := by
```

```commit
id: a
kind: choice
prompt: `decodeLoose_encodeFrame` is proved. Is there a byte string other than `encodeFrame [7, 8]` that `decodeLoose` turns into `some [7, 8]`?
choice: x | No: the round trip says decodeLoose undoes encodeFrame, so only the encoding of [7, 8] decodes to [7, 8]. | misc=M63
choice: y | Yes, and the theorem cannot rule it out: it speaks only about byte strings that encodeFrame wrote. | correct
choice: z | Yes, but Lean would have warned about it when it checked the round-trip proof. | misc=lean-flags-junk-acceptance
choice: w | No: decodeLoose reads the length byte, so the bytes that follow must match it. | misc=weak-roundtrip-rejects-junk-short
feedback: x | "Undoes" is true in one direction only. The theorem starts from a payload, encodes it, and decodes the result; every byte string it mentions is an output of `encodeFrame`. A byte string that `encodeFrame` never writes never appears in it, so the theorem cannot forbid the decoder from turning that string into `[7, 8]` too.
feedback: y | Right. The theorem is about `decodeLoose (encodeFrame payload)` and nothing else. The reveal runs both decoders on byte strings that `encodeFrame` never writes.
feedback: z | Lean checks that the proof proves the statement as written. The statement mentions only encoder outputs, so no other byte string is part of what Lean checked, and there is nothing to warn about.
feedback: w | The decoder reads the length byte and then asks `take` for that many bytes. `take` returns the bytes that are there, even when fewer remain, and nothing in the decoder compares the two counts. The reveal shows a frame that promises more than it delivers.
```

```commit
id: b
kind: choice
prompt: The lab proves `decodeExact_encodeFrame`: it unfolds the encoder, then the decoder, then closes the `if`. Where does the proof need the cap `h : payload.length < 256`?
choice: x | To unfold the encoder: `encodeFrame` cannot write a payload of 256 bytes or more. | misc=cap-guards-the-encoder
choice: y | To read the length byte back as `payload.length`, so that the `if` compares a number with itself. | correct
choice: z | Nowhere: the cap documents what callers should do, and the proof goes through without it. | misc=cap-only-documents
feedback: x | `encodeFrame` writes any payload: `UInt8.ofNat` keeps the remainder of the length modulo 256 and never refuses. Unfolding a definition needs no hypothesis.
feedback: y | Right. One step of the lab rewrites with `toNat_lenByte payload.length h`, and that step is the only one that names `h`.
feedback: z | Without `h` the decoder's `if` would compare `payload.length` with the length modulo 256, and for a payload of 256 bytes those differ. The reveal names the step.
```

## LAB

:::lab proof-theater model=24-round-trips/examples/WeakRoundTrip caption="What you're looking at: the weak round trip for the exact decoder, one tactic at a time. Watch the length byte turn back into payload.length: the only step that needs the cap h."
Before each step, predict the goal after it. Settle the second prediction: at which step does `h` appear, and what does the `if` compare right after it? The theater shows Lean's own goals; nothing in it is drawn by hand.
:::

:::reveal a
Yes. `encodeFrame [7, 8]` is {{fact 24-round-trips/demos/WeakAccepts#encode78 eval}}. Here is what each decoder returns on it and on two byte strings `encodeFrame` never writes, a frame with a trailing byte and a short frame (its length byte promises more bytes than arrive), with two more for good measure:

| Byte string | `decodeLoose` | `decodeExact` |
|---|---|---|
| `[2, 7, 8]`, the encoding | {{fact 24-round-trips/demos/WeakAccepts#looseExact eval}} | {{fact 24-round-trips/demos/WeakSamples#exactEncoding eval}} |
| `[2, 7, 8, 9]`, a trailing byte | {{fact 24-round-trips/demos/WeakAccepts#looseTrailing eval}} | {{fact 24-round-trips/demos/WeakAccepts#exactTrailing eval}} |
| `[5, 7, 8]`, a short frame | {{fact 24-round-trips/demos/WeakAccepts#looseShort eval}} | {{fact 24-round-trips/demos/WeakAccepts#exactShort eval}} |
| `[]`, empty | {{fact 24-round-trips/demos/WeakSamples#looseEmpty eval}} | {{fact 24-round-trips/demos/WeakSamples#exactEmpty eval}} |
| `[0]`, the empty payload's frame | {{fact 24-round-trips/demos/WeakSamples#looseZero eval}} | {{fact 24-round-trips/demos/WeakSamples#exactZero eval}} |

`decodeLoose` turns the encoding, the trailing byte and the short frame all into `[7, 8]`, and its round trip is still proved. `decodeExact` refuses the two strings no encoder wrote, and its round trip is proved too. The round-trip statement cannot tell the two decoders apart.
:::

:::misconception M63 src=chapters/24-round-trips/demos/WeakAccepts.lean
A round trip is a promise about encoder outputs only: decode what the encoder wrote and you get the message back. It says nothing about **junk**, the byte strings no encoder writes. Rejecting junk is a separate statement, **canonicity**, and {{lesson 24-04}} states and proves it. A decoder can pass the round trip and accept every byte string you send it.
:::

:::reveal b
At the step `rw [toNat_lenByte payload.length h]`, line {{fact 24-round-trips/examples/WeakRoundTrip#w3 line}} of `examples/WeakRoundTrip.lean`. Before it, the `if` compares `payload.length` with the length byte read back; after it, both sides are `payload.length`, and the last step takes the first branch of the `if`. IN YOUR EDITOR shows that step's two goals.
:::

## REASON

If you picked "No: the round trip says decodeLoose undoes encodeFrame", you read the theorem as "decode undoes encode, everywhere"; its only variable is `payload`, so the only byte strings it mentions are encoder outputs. If you expected Lean to warn, Lean checks the statement as written and nothing else. If you expected the decoder to check the bytes against the length byte, `take` never compares them. This section builds the pieces from zero, then puts the theorem back together.

### Bytes from zero

:::familiar code
A **byte** is a whole number from 0 to 255: eight bits, eight binary digits, give 2 to the power 8, which is 256 values. Lean's type of bytes is `UInt8` ("unsigned integer, 8 bits"). `b.toNat` reads a byte `b` as an ordinary natural number: `(200 : UInt8).toNat` is {{fact 24-round-trips/demos/ByteBasics#toNat200 eval}}. In the other direction, `UInt8.ofNat n` writes a natural number into one byte, and a number that does not fit does not stay whole. Byte values are often written in **hexadecimal**, base 16, with the prefix `0x`: `[0x2A, 0xFF]` is the byte string {{fact 24-round-trips/demos/ByteBasics#hexList eval}}.
:::

:::lean src=chapters/24-round-trips/demos/ByteBasics.lean
`UInt8.ofNat n` keeps the remainder of `n` divided by 256 (`%` is "mod", from chapter 01). Reading the byte back: `UInt8.ofNat 255` gives {{fact 24-round-trips/demos/ByteBasics#ofNat255 eval}}, `UInt8.ofNat 256` gives {{fact 24-round-trips/demos/ByteBasics#ofNat256 eval}}, and `UInt8.ofNat 300` gives {{fact 24-round-trips/demos/ByteBasics#ofNat300 eval}}. Arithmetic on bytes wraps the same way: `(255 : UInt8) + 1` is {{fact 24-round-trips/demos/ByteBasics#wrapAdd eval}}. Nothing fails and nothing warns.
:::

The library names the decoders and the proofs use, with the types Lean prints for them (`demos/CheckCards.lean`). Read past the parts that look odd: `.{u}` and `{α : Type u}` say that a function works for lists of any type, and the prime in {{name UInt8.toNat_ofNat'}} is part of the name.

```lean src=chapters/24-round-trips/demos/CheckCards.lean
/-- info: UInt8.ofNat (n : Nat) : UInt8 -/
#guard_msgs in
#check UInt8.ofNat

/-- info: UInt8.toNat (n : UInt8) : Nat -/
#guard_msgs in
#check UInt8.toNat

/-- info: UInt8.toNat_ofNat' {n : Nat} : (UInt8.ofNat n).toNat = n % 2 ^ 8 -/
#guard_msgs in
#check UInt8.toNat_ofNat'

/-- info: List.take.{u} {α : Type u} (n : Nat) (xs : List α) : List α -/
#guard_msgs in
#check List.take

/-- info: List.take_length.{u_1} {α : Type u_1} {l : List α} : List.take l.length l = l -/
#guard_msgs in
#check List.take_length

/--
info: ite_eq_left.{u} {c : Prop} {h : Decidable c} (hc : c) {α : Sort u} {t e : α} :
  (if c then t else e) = t
-/
#guard_msgs (whitespace := lax) in
#check ite_eq_left
```

`List.take n xs` is the first `n` items of `xs`, and its result is a plain `List`, not an `Option`: when `xs` holds fewer than `n` items, it returns all of them. It has no way to say "not enough". `UInt8.toNat_ofNat'` is the remainder rule as a theorem (`2 ^ 8` is read "two to the power eight"). {{name List.take_length}} says that taking as many items as a list has gives the list back. `ite_eq_left` says that an `if` whose condition holds equals its first branch; give it a proof of the condition.

`toNat_lenByte` takes two explicit arguments, a number `n` and a proof `h` that it is below 256, and gives back that the byte read back is `n`. Its proof applies the remainder rule, then `omega`:

:::state 24-round-trips/demos/ByteBasics@s1 both

The target `n % 2 ^ 8 = n` says that dividing `n` by 256 leaves `n` itself as the remainder, which holds because `h` puts `n` below 256.

### Frames, TLV records and short frames

A program that reads messages from a stream of bytes has to know where each message ends. The common answer is to put the length first, as the frame does. A **TLV record** (tag, length, value) adds one byte in front, the **tag**, which says what kind of value follows. The demo `demos/TlvLayout.lean` writes a record with tag 3 and value `[7, 8]` as {{fact 24-round-trips/demos/TlvLayout#tlv378 eval}}, and two records back to back as {{fact 24-round-trips/demos/TlvLayout#tlvTwo eval}}. The options inside an IPv6 packet use this layout ([RFC 8200, §4.2](https://www.rfc-editor.org/rfc/rfc8200#section-4.2)). The chapter's proofs use frames; its gate puts the tag back.

:::figure I2404 caption="What you're looking at: a frame and a TLV record as rows of bytes. In both, the length byte counts the bytes after the header, and never the tag or itself." misread="the length counts its own header bytes"

A **short frame**, such as `[5, 7, 8]`, is one whose length byte promises more bytes than the buffer holds. It is either truncated or still arriving; either way, returning a payload for it is wrong. Whether to refuse it or wait for more bytes is a transport question that {{lesson 24-05}} returns to. For a whole-buffer decoder like these two, which sees the entire message at once, a short frame is **malformed**.

### The weak round trip, read slowly

In words: for every payload shorter than 256 bytes, decoding the encoding of the payload gives `some payload`. This chapter calls it the **weak round trip**, for a reason the next lesson makes clear. The hypothesis `h` is the **length cap**: one byte keeps a length only modulo 256, so a payload of 256 bytes would get the length byte 0. {{lesson 24-03}} shows that frame going wrong. In the lab, the rewrite with `toNat_lenByte payload.length h` is the bridge fact at work, and `exact ite_eq_left rfl` closes the `if`, whose condition now holds by `rfl`.

The weak round trip rules out a decoder that loses, changes or refuses a payload the encoder wrote: dropping a byte, reversing the bytes, answering `none`. On byte strings outside the encoder's outputs it says nothing, and the decoder is free.

:::figure I136 caption="What you're looking at: the encoder's outputs as a small region of all byte strings. The proved loop runs inside it; dotted arrows from outside may reach the payload or none, and the theorem says nothing about them." misread="decode accepts only encoder output"

The file proves the weak round trip for both decoders, yet they disagree on the trailing byte and the short frame. A statement that cannot tell them apart is not the whole specification of a decoder. The same file proves a counterexample to the reading "only the encoding decodes to `[7, 8]`":

```lean src=chapters/24-round-trips/demos/WeakAccepts.lean
/-- A byte string that is not the encoding of `[7, 8]` and still decodes to it. -/
theorem decodeLoose_accepts_other :
    ∃ bytes, bytes ≠ encodeFrame [7, 8] ∧ decodeLoose bytes = some [7, 8] :=
  ⟨[5, 7, 8], by decide, by decide⟩
```

A teammate who believed that reading tried to confirm it on the short frame, in `demos/ShortFrameDecide.lean`:

```lean src=chapters/24-round-trips/demos/ShortFrameDecide.lean
theorem decodeLoose_rejects_short : decodeLoose [5, 7, 8] = none := by
  decide
```

:::read-the-error 24-round-trips/demos/ShortFrameDecide
- Lean underlines the `decide` on line {{fact 24-round-trips/demos/ShortFrameDecide first_error_line}}, the only tactic of `decodeLoose_rejects_short`.
- "proved that the proposition … is false" means that `decide` ran to the end: it evaluated `decodeLoose [5, 7, 8]`, compared the result with `none`, and got false. The tactic did not fail to find a proof; it found that none exists.
- The real cause is in the decoder: `take` returns the two bytes that are there, so the result is `some [7, 8]`, not `none`.
- The fix is to state what you mean or to change the decoder. If short frames must be refused, use a decoder that compares the counts: `decodeExact [5, 7, 8]` evaluates to {{fact 24-round-trips/demos/WeakAccepts#exactShort eval}}.
:::

### Same shape, two worlds

A one-sided inverse says nothing about points it never meets.

:::two-handed code name="the loose decoder"
`decodeLoose` undoes `encodeFrame`: `decodeLoose_encodeFrame` holds for every payload that fits the length byte. It also sends the trailing-byte frame and the short frame to `[7, 8]`, and `decodeLoose_accepts_other` proves one of them is not the encoding. A server that reads "the round trip is proved" as "malformed frames are refused" accepts both.
:::

:::two-handed math name="the halving inverse"
Halving undoes doubling on the natural numbers, with `/` rounding down. From `demos/HalvingInverse.lean`:

```lean src=chapters/24-round-trips/demos/HalvingInverse.lean
theorem half_double (n : Nat) : half (double n) = n := by
  unfold half double
  omega
```

`half 6` is {{fact 24-round-trips/demos/HalvingInverse#halfSix eval}} and `half 7` is {{fact 24-round-trips/demos/HalvingInverse#halfSeven eval}}: 7 is not a double, and `half` sends it to the same place as 6. The theorem about every `n` says nothing about odd numbers.
:::

:::familiar math
In the language of maps, with `∘` read "after": `half ∘ double` is the identity, so `half` is a **left inverse** of `double`, and the weak round trip says `decode ∘ encode = some` on payloads under the cap. An injective map from a nonempty set has a left inverse, but it need not be unique: it is determined only on the image, and any value at the odd numbers gives another one. Junk is the complement of the image.
:::

:::fold Write something before opening: a teammate says "our round-trip theorem is proved, so the parser rejects malformed input." Which input would you try first, and what would you expect?
A short frame: a length byte larger than the number of bytes after it, such as `[5, 7, 8]`. The round trip never feeds the decoder one, so it says nothing about the answer, and a decoder built on `take` returns `some` of whatever bytes are there. Next try a frame with trailing bytes. If both come back `none`, you have two data points, not a theorem; {{lesson 24-04}} states the theorem that would settle it.
:::

:::paper
Claim: for every payload `p` of fewer than 256 bytes, `decodeExact (encodeFrame p) = some p`. The encoding of `p` is the byte `UInt8.ofNat (length of p)` followed by `p`. It is not empty, so the decoder takes its second case, with that byte as the length byte and `p` as the bytes after it. Reading the length byte back gives the length of `p` modulo 256, and since the length is below 256, that is the length itself. So the decoder's test compares the length of `p` with itself, which holds, and the decoder returns `some p`.
:::

:::not-proved
`decodeExact_encodeFrame` says nothing about byte strings no encoder writes: a decoder that accepts junk satisfies the same statement, as `decodeLoose` does. It says nothing for payloads of 256 bytes or more, which the hypothesis excludes. It is about Lean lists, not about the bytes a real **socket** (a network connection's end in a program) delivers, in pieces and with delays ({{lesson 24-05}}). Its proof depends on the axioms {{fact 24-round-trips/examples/WeakRoundTrip axioms}}. Open question for {{lesson 24-02}}: what happens when two frames arrive back to back?
:::

:::from-code
If you have written parser tests, this is the classic gap of a property test that only generates valid input: `decode(encode(x)) == x` over random `x` never produces a malformed buffer. Add a second property whose input is arbitrary bytes, which is what canonicity does as a theorem in {{lesson 24-04}}.
:::

:::from-math
The other composition, `encode` after `decode` on the byte strings the decoder accepts, is the second half that {{lesson 24-04}} calls canonicity. With both, and with every payload the decoder returns fitting under the cap, the encoder is a bijection (a one-to-one correspondence) between the payloads under the cap and the byte strings the decoder accepts; either half alone is not enough.
:::

## IN YOUR EDITOR

Open `chapters/24-round-trips/examples/WeakRoundTrip.lean` and put the cursor at the end of line {{fact 24-round-trips/examples/WeakRoundTrip#w3 line}}, the line `rw [toNat_lenByte payload.length h]`. The Infoview shows the goal before and after the rewrite:

:::state 24-round-trips/examples/WeakRoundTrip@w3 both

Before the step, the `if` compares `payload.length` with the length byte read back; after it, both sides are `payload.length`. This is the only line that mentions `h`: `toNat_lenByte` asks for a proof that the number is below 256, and `h` is that proof.

Check the example from the repository root:

```sh
./prove check chapters/24-round-trips/examples/WeakRoundTrip.lean
```

:::expected 24-round-trips/examples/WeakRoundTrip

Then check this lesson's exercises with `./prove check 24-01`.

## PRACTICE

**Warm-up** (`24-01-ex1`, 5 minutes): find two byte strings that `decodeLoose` turns into `[7, 8]` although `encodeFrame` never writes them, and let `decide` confirm each claim.

**Core** (`24-01-ex2`, 9 minutes): write the weak round trip as a statement about any whole-buffer decoder, and prove it for `decodeExact`. The check runs your statement on wrong decoders that a teammate might write; each must make it false. `decodeLoose` satisfies your statement too, which is the point of this lesson.

**Off the clock.** `24-01-st` asks you to read the steps of `examples/WeakRoundTrip.lean` and say where the `if` appears, which step removes the length byte, and which hypothesis that step uses.

:::exercises

## EXPLAIN IT

Open `chapters/24-round-trips/NOTES.md` (run `./prove notes 24` first if it does not exist yet) and answer the three prompts under 24-01, about the Core exercise. For the first prompt, say in words what `RoundTrip` claims and which decoders it is about. For the second, name the hypothesis that breaks the proof when removed, and the step where it breaks. For the third, name one byte string the statement says nothing about.

Compare your answers with "24-01 check your explanation" in `chapters/24-round-trips/HINTS.md`.

## CARDS

```card
id: 24-01-a
q: `decode (encode p) = some p` is proved for every `p`. Does `decode` reject byte strings no encoder wrote?
a: Not as far as the theorem says. It speaks only about encoder outputs. `decodeLoose` satisfies it and still turns the short frame `[5, 7, 8]` and the frame with a trailing byte into `[7, 8]`. Rejecting junk is a separate statement, canonicity (24-04).
```

```card
id: 24-01-b
q: Why do the frame theorems assume `payload.length < 256`?
a: The length is written into one byte, and `UInt8.ofNat` keeps only the remainder modulo 256. A longer payload's length is not stored: a 256-byte payload gets the length byte 0. Below the cap, `toNat_lenByte` reads the byte back as the length, and that is the step every frame proof needs.
```
