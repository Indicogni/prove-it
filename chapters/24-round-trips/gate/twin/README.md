---
id: 24-gate-twin
tier: twin
minutes: 60
lesson: 24-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 24 twin: a varint log format, both halves of its codec

## Requirement

A log format writes every length and counter as a LEB128 varint: seven bits of the number per byte, lowest group first, and a byte of 128 or more says "another byte follows". If LEB128 is new to you, read "LEB128 in brief" at the end of this file first. `encodeVarint` writes one number; `decodeVarint` reads one number from the front of a stream and hands back the bytes after it, or refuses with `none`. It refuses a padded form, whose last group is a redundant zero.

**Part A, every number comes back.** For every natural number, followed by any bytes at all, `decodeVarint` returns the number and exactly those following bytes. The statement, `decodeVarint_encodeVarint`, is supplied and locked; you write its proof.

**Part B, nothing else gets in.** Write `Canonical dec`, the statement that every byte string the decoder `dec` accepts is the encoding of the number it returns, followed by the bytes it hands back. Then prove `Canonical decodeVarint`. The grader runs your statement against wrong versions of `decodeVarint`, some written by hand and some made by small systematic changes, and your statement must be false for each of them. Those versions accept bytes no encoder writes, such as a padded form or a lone continuation byte. `Canonical` may not mention `decodeVarint`.

## Supplied lemmas and the two inductions

`encodeVarint` carries a step budget, `fuel` (the primer says why). Three lemmas about it are supplied and proved, outside your regions: `go_fuel` (the budget does not matter once it is larger than the number), `encode_small` (a number below 128 is one byte) and `encode_step` (a larger number is its low group with the flag bit, then the encoding of the number divided by 128). With them, Part A is an induction on the number: `induction n using Nat.strongRecOn` (08-05) gives the round trip for every smaller number, and `encode_step` writes a number of 128 or more as one byte followed by the encoding of `n / 128`, a smaller one. Part B is an induction on the bytes, where choosing what to generalize is the skill, as with the gate's `takeExact_sound`; it also needs byte arithmetic, and one library fact you will have to find: a byte read as a number is below 256 (`UInt8.toNat_lt`).

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `VarintCodec.lean` | `VarintCodec` | `varintGo` | `Nat → Nat → List UInt8` (supplied) | read |
| `VarintCodec.lean` | `VarintCodec` | `encodeVarint` | `Nat → List UInt8` (supplied) | read |
| `VarintCodec.lean` | `VarintCodec` | `decodeVarint` | `List UInt8 → Option (Nat × List UInt8)` (supplied) | read |
| `VarintCodec.lean` | `VarintCodec` | `decodeVarint_encodeVarint` | `(n : Nat) (rest : List UInt8) : decodeVarint (encodeVarint n ++ rest) = some (n, rest)` | prove |
| `VarintCodec.lean` | `VarintCodec` | `Canonical` | `(dec : List UInt8 → Option (Nat × List UInt8)) : Prop`; you write this | write the body |
| `VarintCodec.lean` | `VarintCodec` | `canonical_decodeVarint` | `Canonical decodeVarint` | prove |

Lemmas you need go in the `helpers` region, after the supplied definitions.

Mutation: the grader holds a hidden list of byte strings (each a `List UInt8`); your statement is decided on one byte string at a time. For one byte string, `decide` must be able to evaluate it: quantify over byte strings first, then over the decoder's answers with `∀ r ∈ dec bytes` (lesson 24-04). Its body may name `encodeVarint`, `++`, `some`, `.1`, `.2` and `∈`, and nothing else from the file.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy: the tactics and constructs of the chapters up to lesson 24-05, `injection` included (24-03), for example `intro`, `rcases`, `cases`, `by_cases`, `induction … generalizing`, `split at h`, `rename_i`, `injection … with`, `subst`, `show`, `rw`, `simp only`, `unfold` and `omega`, with `ite_eq_left` and `ite_eq_right` (11-01) for an `if` whose condition you know. Strong induction, `induction n using Nat.strongRecOn` (08-05), is allowed. `fun_induction`, `grind` and `simp_all` are refused: each picks or closes the induction for you, and choosing what to induct on and what to generalize is the skill this twin grades. This twin sets `search = true`: the library facts about bytes your proofs need are yours to find, with `exact?` or the `#check` cards of this chapter.

## What the grader checks

`./prove check --gate 24 --twin` grades `VarintCodec.lean`. A pass means your proofs were checked by the kernel against the locked statement, and in detail:

- `decodeVarint_encodeVarint` and `canonical_decodeVarint` are locked, and the supplied definitions stay unchanged. Your regions are the GAPs and the `helpers` region.
- No `sorry` remains, and both proofs stay within the standard axioms.
- Mutation: your `Canonical` is proved for `decodeVarint` by you, and is false for every wrong version the course wrote by hand and every systematic one the course's own statement rejects. A survivor is named by its author's one-line description, or by the definition it changed, with a lesson to revisit.
- Hidden checks run `encodeVarint` and `decodeVarint` on concrete numbers and streams. `decodeVarint_encodeVarint` has no hypothesis, so it needs no witness.
- A hidden theorem, `canonical_full`, derives from your `Canonical` that `bytes = encodeVarint r.1 ++ r.2` for every byte string `bytes` and every answer `r` the decoder gives on it, not only on the sampled byte strings. A statement restricted to some answers (an empty rest, a capped value) is refused there. The equation may be written either way round, alone or as one part of an `∧`.
- In a gate, `axiom`, `set_option`, `native_decide`, `decide +native` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a CI job; both are still being brought up, and until they land no sandboxed verdict is in force (lesson 12-05).

The paper item for this twin is `PAPER.md`; its rubric is "24-gate-twin paper rubric" in `chapters/24-round-trips/HINTS.md`. If the twin fails too, do the lessons the report names and retake the gate after at least a week.

## LEB128 in brief

A length byte caps a payload at 255 bytes. Real formats need longer lengths without spending many bytes on every small one: a **variable-length integer** writes small numbers in one byte and larger ones in more. The DWARF debugging format defines one and names it LEB128, "Little-Endian Base 128" ([DWARF 5, section 7.6](https://dwarfstd.org/doc/DWARF5.pdf)). The rules: cut the number into groups of seven bits, starting from the low end, and write the lowest group first. In every byte except the last, set the top bit, which is the same as adding 128: a byte of 128 or more says "another byte follows". The figure `chapters/24-round-trips/figures/I2405-leb128-seven-bits-low-group-first.svg` draws one number cut into two groups.

The encoder of `VarintCodec.lean`:

```lean
/-- Write `n` in LEB128 using at most `fuel` bytes. -/
def varintGo : Nat → Nat → List UInt8
  | 0, _ => []
  | fuel + 1, n =>
    if n < 128 then [UInt8.ofNat n]
    else UInt8.ofNat (n % 128 + 128) :: varintGo fuel (n / 128)

/-- Write `n` in LEB128. The budget `n + 1` is more than `n` ever needs. -/
def encodeVarint (n : Nat) : List UInt8 := varintGo (n + 1) n
```

In decimal, for 300: the remainder by 128 is the low group, adding the flag gives the first byte, and the quotient is below 128, so it is the last byte. `demos/Leb128Trunk.lean` holds the same definitions and checks each step:

```lean
example : 300 % 128 = 44 ∧ 300 % 128 + 128 = 172 ∧ 300 / 128 = 2 := by decide

example : encodeVarint 300 = [172, 2] := by decide

example : encodeVarint 300 = [172, 2] := by rfl
```

**Why `fuel`.** `varintGo` recurses on its budget, one less at each call. That is structural recursion, so plain `decide` and `rfl` evaluate it, as the two examples show. Recursing on `n / 128` instead also terminates, since `n / 128 < n` once `n` is 128 or more, but a definition by that well-founded recursion does not unfold for the elaborator's `decide` and `rfl`: `demos/WfNoCompute.lean` pins both failures, and `decide +kernel` (23-05) is what evaluates it. **Why `n + 1` is enough.** Each call either stops (the number is below 128) or replaces `n` by `n / 128`, which is smaller than `n`, with one less fuel. The number falls by at least one at each call and the fuel by exactly one, so a budget larger than the number never runs out first. `go_fuel` is that argument as a theorem: once the budget is larger than the number, its value does not change the bytes.

**Canonicity.** LEB128 writes 0 as `[0]`. A lax decoder also reads `[128, 0]`, a **padded form** whose last group is a redundant zero, as 0: two byte strings for one number. `decodeVarint` refuses the padded form, and also a lone continuation byte, a number cut short:

```lean
example : decodeVarintLax [0] = some (0, []) := by decide

example : decodeVarintLax [128, 0] = some (0, []) := by decide

example : decodeVarint [128, 0] = none := by decide

example : decodeVarint [128] = none := by decide
```

Done when: `./prove check --gate 24 --twin` prints "goal met: pass".
