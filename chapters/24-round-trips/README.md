---
chapter: 24
title: Parsers, encoders and round trips
part: ""
branch: software
package: core
skills: [acceptance, adversarial-inputs, search]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 24 · Parsers, encoders and round trips

Programs talk to each other in bytes: records in a log file, messages on a socket. One side encodes, the other decodes, and many bugs live in between. Here is the smallest format there is, a frame: one byte that says how long the payload is, then the payload.

```lean
/-- Write a frame: the payload's length as one byte, then the payload. -/
def encode (p : List UInt8) : List UInt8 :=
  UInt8.ofNat p.length :: p

/-- Read a frame: the length byte, then that many payload bytes. -/
def decode : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat)

theorem roundtrip (p : List UInt8) (h : p.length < 256) :
    decode (encode p) = some p := by
  simp [encode, decode, Nat.mod_eq_of_lt h]
```

The theorem is proved: decoding what `encode` wrote gives `p` back. Can a byte string other than `encode p` still decode to `p`? Lesson 24-01 asks you to predict, with `encode` and `decode` under their lesson names, `encodeFrame` and `decodeLoose`.

The chapter states what a codec must do as theorems: a round trip that survives frames back to back, an injective encoder, and canonicity, the half that says what the decoder accepts. It ends with what those theorems leave out.

## Before you start

**Assumed knowledge:** the spine, in particular `induction … generalizing` (08-04), `split` (09-01), `simp` and `omega` (chapter 10), and statements judged by the mutants they reject (12-04); from chapter 21, `subst` (21-02) and, for the Mixed item, subtypes (21-02); from chapter 23, `decide +kernel` (23-05), which the Mixed item offers. Bytes, frames and TLV records are defined from zero (24-01); LEB128, for the gate's twin, in the twin's README.

**Time:** about {{time 24 code}} on the Code lens, {{time 24 math}} on the Math lens and {{time 24 both}} on Both, generated from the lessons' estimates.

## Who finds this chapter hard, and why

- **Software engineers:** a proved round trip feels like a finished spec, yet it says nothing about bytes no encoder wrote.
- **Mathematicians:** a codec is a pair of maps and the round trip a left inverse; the work is in the side conditions.
- **Students:** induction where the step changes more than one variable.
- **Curious self-learners:** bytes, frames and varints arrive together; every idea is shown on concrete bytes first.
- **Main misconception (M63):** a round trip means the decoder rejects garbage.

## Lessons

| ID | Lesson | What it covers |
|---|---|---|
| 24-01 | Round trip, the weak form | bytes, frames and TLV records from zero; `decode (encode p) = some p` and its length cap; two decoders that pass it and disagree on junk |
| 24-02 | The stream form | handing back the bytes after a frame; `takeExact` against `List.take`; why the stream form composes |
| 24-03 | Proving codec lemmas | induction on payloads and counts; what to generalize; `injection`; the cap as an adversarial input |
| 24-04 | Injectivity and canonicity | injectivity as a corollary of the round trip; canonicity; a varint's padded form |
| 24-05 | What the proof does not model | the gaps between the model and the code that runs; proving the shipped decoder equals the model |

Also: the review (`24-review`), the AI item (`24-ai1`), the Mixed item (`24-mx`), a Stretch in 24-04, and Gate 24, a TLV codec, with its twin, a LEB128 codec.

## Run it

```sh
./prove check 24-01
./prove check --gate 24
```

## Skills

`acceptance`, `adversarial-inputs` and `search`.

## Elsewhere

- Web version: https://indicogni.com/learn/prove-it/24-round-trips/
- `CONCEPTS.md` (recap), `HINTS.md` (hints and rubrics), `PREDICT.md` (predictions without answers); `./prove notes 24` writes your `NOTES.md`.
- Solutions: `solutions/chapters/24-round-trips/`.
- Further reading: [ITU-T Recommendation X.690](https://www.itu.int/rec/T-REC-X.690) (Distinguished Encoding Rules); the [DWARF](https://dwarfstd.org/) standard, which defines LEB128.
