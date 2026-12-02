<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Review 24: model answer

**The flaw.** The teammate's `HeaderSpec` is `∀ bytes, ∀ r ∈ dec bytes, dec (encodeHeader r.1.1 r.1.2 ++ r.2) = some r`: whatever the decoder returns, written back with `encodeHeader` and decoded again, comes back the same. That is a consistency property of the decoder on its own answers. It compares the decoder with itself after a trip through the encoder, and never compares the answer with the bytes that came in. So a decoder that reads junk and returns some well-formed header meets it, because the re-encoded header is a clean encoding and decodes back to itself. `./prove check 24-review` names all four hand-written wrong versions as survivors: the decoder that reads the value with `take` and `drop` (it accepts `[1, 7, 5, 8]`, a value that promises 5 bytes and brings 1, as the name `[7]` and the value `[8]`), the one that takes the value to the end of the buffer, the one that reads a missing value as empty, and the one that clears the top bit of the name's length byte. `./prove mutate` adds systematic versions that return `none` where `decodeHeader` returns a header; those survive too, since a statement about the decoder's answers says nothing when there is no answer.

**Why the description did not help.** "Whatever we parse, we can write back and parse again, identically" is true, and it is the property the gateway's proxies need. It is not the property the parser ticket needs: that nothing but a header's encoding, followed by the rest of the stream, is ever accepted. Stability holds for any decoder whose answers all survive the round trip, whatever bytes it accepted to produce them, junk included (24-01, M63).

**The fix.** Canonicity (24-04):

```lean
def HeaderSpec (dec : List UInt8 → Option ((List UInt8 × List UInt8) × List UInt8)) : Prop :=
  ∀ bytes, ∀ r ∈ dec bytes, bytes = encodeHeader r.1.1 r.1.2 ++ r.2
```

The proof reads the two frames apart. A helper does one frame: if `decodeFrame bytes = some (payload, rest)`, then `bytes` is the length byte of `payload` followed by `payload ++ rest`. Split `bytes` into `[]` (refused) and `len :: bytes`; `takeExact_sound` gives `payload.length = len.toNat` and `payload ++ rest = bytes`; rewrite with both and with `ofNat_toNat_byte`. Then `headerSpec_decodeHeader` introduces `bytes`, `r` and `hr`, unfolds `decodeHeader` in `hr`, takes the two `match`es apart with `split at h` (each `none` branch is `none = some r`, closed by `cases`), and after `injection` and `subst` rewrites `bytes` with the helper twice. The two uses of `takeExact_sound` are the two frames. With the fix, every hand-written version is false at some hidden byte string: the `take` version at `[1, 7, 5, 8]`, the run-to-the-end version at `[1, 7, 1, 8, 9]`, the missing-value version at `[1, 7]`, and the top-bit version at `[129, 7, 0]`.

**What the fix still does not say.** The `none`-returning versions still survive `./prove mutate`, and they are not counted, because canonicity also accepts a decoder that refuses everything. The other half is the round trip, which the teammate did prove as `decodeHeader_encodeHeader`. Together the two say: `decodeHeader` accepts exactly the encodings of headers that fit, each followed by a rest, and reads each one back.

**The review comment (three sentences).**

> `HeaderSpec` only says that re-encoding a decoded header and decoding again gives the same header, so a decoder that reads a short or padded header into some clean header passes it: `./prove check` names four such versions, including one that accepts `[1, 7, 5, 8]` as the name `[7]` and the value `[8]`. Stability is a property of the decoder's answers, while the parser ticket needs a property of its input, that every byte string it accepts is a header's encoding followed by the rest, which is `bytes = encodeHeader r.1.1 r.1.2 ++ r.2`. Before merging a decoder spec, ask whether it ever compares the answer with the bytes that came in; if it does not, it cannot reject junk.
