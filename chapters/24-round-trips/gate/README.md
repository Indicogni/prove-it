---
id: 24-gate
tier: gate
minutes: 60
lesson: 24-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 24: a telemetry link, both halves of its codec

## Requirement

A telemetry link sends records back to back on one stream. Each record is TLV (type, length, value), the layout of lesson 24-01: a kind byte (1 for a reading, 2 for an alarm, 3 for an acknowledgement), a length byte, then that many value bytes. `encode` writes one record; `decode` reads one record from the front of a stream and hands back the bytes after it, or refuses with `none`.

You show two things about this codec.

**Part A, every record comes back.** For a record whose value is shorter than 256 bytes, followed by any bytes at all, `decode` returns the record and exactly those following bytes. The statement, `decode_encode`, is supplied and locked; you write its proof.

**Part B, nothing else gets in.** Write `Canonical dec`, the statement that every byte string the decoder `dec` accepts is the encoding of the record it returns, followed by the bytes it hands back. Then prove `Canonical decode`. Nobody grades your statement by reading it. The grader runs it against wrong versions of `decode`, some written by hand and some made by small systematic changes, and your statement must be false for each of them. Those versions accept bytes no encoder writes: a short value, a kind byte the format does not have, a length byte with a flag bit. Say what the input must be, not how to read it: `Canonical` may not mention `decode` or the helpers it calls.

Together, the two parts say that `decode` accepts exactly the encodings of records that fit, each followed by a rest, and reads each one back. Neither part does that alone (24-04).

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `TlvCodec.lean` | `TlvCodec` | `Kind` | `inductive`: `reading`, `alarm`, `ack` (supplied) | read |
| `TlvCodec.lean` | `TlvCodec` | `encodeKind`, `decodeKind` | `Kind → UInt8`, `UInt8 → Option Kind` (supplied) | read |
| `TlvCodec.lean` | `TlvCodec` | `Record` | `structure`: `kind : Kind`, `value : List UInt8` (supplied) | read |
| `TlvCodec.lean` | `TlvCodec` | `encode` | `Record → List UInt8` (supplied) | read |
| `TlvCodec.lean` | `TlvCodec` | `takeExact` | `{α : Type} → Nat → List α → Option (List α × List α)` (supplied) | read |
| `TlvCodec.lean` | `TlvCodec` | `decode` | `List UInt8 → Option (Record × List UInt8)` (supplied) | read |
| `TlvCodec.lean` | `TlvCodec` | `decode_encode` | `(r : Record) (rest : List UInt8) (h : r.value.length < 256) : decode (encode r ++ rest) = some (r, rest)` | prove |
| `TlvCodec.lean` | `TlvCodec` | `Canonical` | `(dec : List UInt8 → Option (Record × List UInt8)) : Prop`; you write this | write the body |
| `TlvCodec.lean` | `TlvCodec` | `canonical_decode` | `Canonical decode` | prove |

Lemmas you need go in the `helpers` region, after the supplied definitions.

Mutation: the grader holds a hidden list of byte strings (each a `List UInt8`); your statement is decided on one byte string at a time. For one byte string, `decide` must be able to evaluate it: quantify over byte strings first, then over the decoder's answers with `∀ r ∈ dec bytes` (lesson 24-04). Its body may name `Record`, `encode`, `++`, `some`, `.1`, `.2` and `∈`, and nothing else from the file.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy: the tactics and constructs of the chapters up to lesson 24-05, `injection` included (24-03), for example `intro`, `rcases`, `cases`, `induction … generalizing`, `split at h`, `rename_i`, `injection … with`, `subst`, `show`, `rw`, `simp only`, `unfold` and `omega`. `fun_induction`, `grind` and `simp_all` are refused: each picks or closes the induction for you, and choosing what to generalize is the skill this gate grades (24-03). This gate sets `search = true`: the library facts about bytes your proofs need (how `UInt8.ofNat` and `UInt8.toNat` undo each other, when two bytes are equal) are yours to find, with `exact?` or the `#check` cards of this chapter.

## What the grader checks

`./prove check --gate 24` grades `TlvCodec.lean`. A pass means your proofs were checked by the kernel against the locked statement, and in detail:

- `decode_encode` and `canonical_decode` are locked, and the supplied definitions stay unchanged. Your regions are the GAPs and the `helpers` region.
- No `sorry` remains, and both proofs stay within the standard axioms.
- Mutation: your `Canonical` is proved for `decode` by you, and is false for every wrong version the course wrote by hand and every systematic one the course's own statement rejects. A wrong version your statement still accepts is named by its author's one-line description, or, for a systematic one, by the definition it changed, with a lesson to revisit.
- A hidden witness applies `decode_encode` to a concrete record, so its hypothesis can hold; hidden checks run `decode` on concrete streams.
- A hidden theorem, `canonical_full`, derives from your `Canonical` that `bytes = encode r.1 ++ r.2` for every byte string `bytes` and every answer `r` the decoder gives on it, not only on the sampled byte strings. A statement restricted to some answers (an empty rest, a capped value) is refused there. The equation may be written either way round, alone or as one part of an `∧`.
- In a gate, `axiom`, `set_option`, `native_decide`, `decide +native` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a CI job; both are still being brought up, and until they land no sandboxed verdict is in force (lesson 12-05).

The paper item for this gate is `PAPER.md`; its rubric is "24-gate paper rubric" in `chapters/24-round-trips/HINTS.md`. If the gate fails, read which check the report names; for most it also names a lesson to revisit. Retake on the twin (`./prove check --gate 24 --twin`) after at least a day.

Done when: `./prove check --gate 24` prints "goal met: pass".
