---
id: 24-02
title: The stream form
minutes: 42
track: core
branch: software
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 24-round-trips/examples/StreamRoundTrip
figures: [I84]
recall: [24-01-a, 06-01-a, 02-06-a]
skills: [intent, acceptance]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 24-01}}: what the weak round trip `decode (encode p) = some p` says, and which byte strings it never mentions. From {{lesson 06-01}}: a `∀` is a function, so you apply it at each value you need, and the fact about every value stays available. From {{lesson 02-06}}: in a chain of steps over `Option`, one `none` ends the chain, and the later steps never run. Today the first card meets its limit, the second card is the way past it, and the third explains how a frame decoder says "not enough bytes".

## COMMIT

This lesson introduces no new tactic. It asks what happens when frames arrive one after another, as they do in a log file or on a **socket** (one end of a network connection, as a program sees it).

A **stream** here is one long byte string that holds many messages, one after another, with nothing between them: a log file, or several messages sent down one connection. The reader receives bytes, not messages, and the length byte is how it finds where each message ends.

The frame codec of {{lesson 24-01}} writes one length byte, then the payload. Put two frames back to back, the frame of the payload `[1, 2]` and then the frame of `[3]`:

```lean src=chapters/24-round-trips/demos/StreamBasics.lean
#eval encodeFrame [1, 2] ++ encodeFrame [3] -- @at twoFramesBytes
```

That is the byte string {{fact 24-round-trips/demos/StreamBasics#twoFramesBytes eval}}: a length byte 2, two payload bytes, a length byte 1, one payload byte. `++` is read "append": the bytes of the second list follow the bytes of the first.

```commit
id: a
kind: choice
prompt: `decodeLoose` from 24-01 reads the length byte, then takes that many bytes. What does it return on the two frames above, `encodeFrame [1, 2] ++ encodeFrame [3]`?
choice: x | `some [1, 2]`: the second frame is lost. | correct
choice: y | Both payloads, because its round trip is proved. | misc=weak-roundtrip-composes
choice: z | `some [1, 2, 1, 3]`: it reads on to the end of the buffer. | misc=loose-reads-to-end
choice: w | `none`, because the buffer holds more than one frame. | misc=decoder-rejects-extra-frames
feedback: x | Right. It takes the two bytes the length byte promises and drops everything after them, the whole second frame included. Its type returns one payload or `none`; there is no place in it for a second payload or for the bytes it skipped.
feedback: y | The proved round trip feeds the decoder one encoding with nothing after it. It says nothing about what follows a frame, and `decodeLoose`'s result type, `Option (List UInt8)`, has room for one payload only.
feedback: z | `decodeLoose` does stop where the length byte says: it calls `take` with the length, so it never reads past the first payload. The bytes after it are dropped, not merged into it.
feedback: w | That is what `decodeExact` does: it accepts a buffer only when exactly the promised number of bytes follows the length byte. `decodeLoose` checks nothing of the kind; it takes what it needs and ignores the rest.
```

A decoder that reads frames back to back needs a reader that says what it read and where it stopped. This lesson's reader is `takeExact`, from `examples/StreamRoundTrip.lean`. Its result is `none` or `some` of a pair of lists (`×` is read "pair of"), and `α` stands for any type of item. Read its three rows, top to bottom, before you predict:

```lean src=chapters/24-round-trips/examples/StreamRoundTrip.lean
def takeExact {α : Type} : Nat → List α → Option (List α × List α)
  | 0, xs => some ([], xs)
  | _ + 1, [] => none
  | n + 1, x :: xs =>
    match takeExact n xs with
    | some (chunk, rest) => some (x :: chunk, rest)
    | none => none
```

```commit
id: b
kind: choice
prompt: What does `takeExact 2 [7, 8, 9]` return?
choice: x | `some ([7, 8], [9])` | correct
choice: y | `none`: the list holds more than two items. | misc=take-exact-refuses-extra
choice: z | `some ([7, 8], [])`: the item after the chunk is dropped. | misc=read-drops-the-rest
feedback: x | Right. The chunk is the first two items, and the rest is what follows them, handed back for the next read.
feedback: y | `takeExact` refuses only when too few items remain. Extra items are not an error: they are the rest, and the next read starts there.
feedback: z | That is what a whole-buffer decoder does with the bytes after a frame. `takeExact` returns them as the second part of its pair; dropping them would lose the next frame.
```

## LAB

:::lab proof-theater model=24-round-trips/examples/StreamRoundTrip caption="What you're looking at: the stream round trip of one frame, then a proof that reads frames back to back. Watch which rest the frame lemma is used at."
Step through `decodeFrame_encodeFrame` first. Before each step, say in words what the goal will look like after it. Then step through `decodeN_encodeAll`, which reads frames written back to back. Its `induction` line is one step whose card sums up the whole block below it; the steps of the `cons` case follow it. Stop before `rw [decodeFrame_encodeFrame p _ hp]` and say which bytes follow the first frame in the goal. Then take the step and compare.
:::

:::reveal a
`decodeLoose` keeps the first payload and drops the second frame. Here are three decoders on the same two frames, generated from `demos/StreamBasics.lean`:

| Decoder | What its type returns | On `encodeFrame [1, 2] ++ encodeFrame [3]` |
|---|---|---|
| `decodeLoose` | a payload, or `none` | {{fact 24-round-trips/demos/StreamBasics#looseTwo eval}} |
| `decodeExact` | a payload, or `none` | {{fact 24-round-trips/demos/StreamBasics#exactTwo eval}} |
| `decodeFrame` | a payload and the bytes after it, or `none` | {{fact 24-round-trips/demos/StreamBasics#frameTwo eval}} |

The two whole-buffer decoders fail in opposite ways: one loses the second frame, the other refuses the stream. Both have a proved weak round trip. The third one, the subject of this lesson, returns the first payload and hands back the second frame, ready to be read next.
:::

:::reveal b
`takeExact 2 [7, 8, 9]` is {{fact 24-round-trips/demos/StreamBasics#takeExactTwo eval}}. It recurses on the count, one item per call:

| Call | Answer |
|---|---|
| `takeExact 0 [9]` | {{fact 24-round-trips/demos/StreamBasics#takeExactZero eval}} |
| `takeExact 1 [8, 9]` | {{fact 24-round-trips/demos/StreamBasics#takeExactOne eval}} |
| `takeExact 2 [7, 8, 9]` | {{fact 24-round-trips/demos/StreamBasics#takeExactTwo eval}} |

Read the table from the top: each call puts its item in front of the chunk the call below it returned, and passes the rest up unchanged. When too few items remain, it refuses: `takeExact 5 [7, 8]` is {{fact 24-round-trips/demos/StreamBasics#takeExactShort eval}}, where `List.take` returns what is there, `[7, 8].take 5` is {{fact 24-round-trips/demos/StreamBasics#listTakeShort eval}}.
:::

## REASON

If you picked "both payloads, because its round trip is proved", you read the weak theorem as a promise about streams. It is a promise about one encoding with nothing after it. If you picked "reads on to the end", `take` stops at the count it is given, so nothing after the first payload gets in. If you picked `none`, you read the decoder as stricter than it is: only `decodeExact` refuses the bytes after a frame. For `takeExact`: the items after the chunk are not dropped but handed back as the rest, and extra items are not an error, only too few are.

### The type is the problem, not the proof

Look at the type of a whole-buffer decoder: `List UInt8 → Option (List UInt8)`. It takes all the bytes and returns at most one payload. Given two frames, it can return the first payload and drop the rest, as `decodeLoose` does, or return `none`, as `decodeExact` does. It cannot return both payloads, or the first payload together with the bytes after it: the type has room for one list. No better proof about `decodeLoose` fixes this; the decoder needs a different type.

### A decoder that hands back the rest

`decodeFrame` reads one frame from the front of a stream and returns two things: the payload, and every byte after the frame. Its type says so:

```lean src=chapters/24-round-trips/examples/StreamRoundTrip.lean
/-- Read one frame from the front of a stream: its payload and the bytes after it. -/
def decodeFrame : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => takeExact len.toNat bytes
```

`List UInt8 × List UInt8` is the type of pairs of byte strings; `×` is read "times", or "pair of", and a pair is written `(a, b)`. For a pair `r`, `r.1` is its first part and `r.2` its second ({{lesson 02-01}}). `len :: bytes` (read "`len` cons `bytes`") is a list whose first item is `len`, followed by the list `bytes`. The property it should have is the **stream round trip**:

```lean src=chapters/24-round-trips/examples/StreamRoundTrip.lean
theorem decodeFrame_encodeFrame (payload rest : List UInt8) (h : payload.length < 256) :
    decodeFrame (encodeFrame payload ++ rest) = some (payload, rest) := by
```

Read it as a sentence: for every payload shorter than 256 bytes, and for **every** byte string `rest`, decoding the payload's frame followed by `rest` gives the payload, and `rest` back unchanged. `rest` may be empty, the weak case. It may be the next frame, or a thousand frames, or bytes no encoder wrote. The decoder must read the frame without looking at any of it, and hand it all back.

:::figure I84 caption="What you're looking at: a frame and any bytes after it go in; the payload and the same bytes come out. Two frames in a row are two uses of that fact, at two different rests." misread="the weak round trip composes"

### Reading exactly `n` bytes

`decodeFrame` does its work with `takeExact`, whose rows you read before commit b. `α` is read "alpha". Read the rows from the top. Reading zero items succeeds at once and leaves the whole list behind. Reading at least one item from an empty list fails: the bytes ran out. Otherwise keep the first item `x`, read `n` more from the tail, and put `x` in front of the chunk that read gave; if it failed, fail too. That last row is the `Option` chain of {{lesson 02-06}}: one `none` anywhere ends it. Reveal b traced it on `[7, 8, 9]`.

:::familiar code
This is the "read exactly n bytes or fail" call that every binary protocol reader needs, written as a recursion over the list instead of a loop over a buffer.
:::

So `decodeFrame` asks `takeExact` for exactly as many bytes as the length byte says: a **short frame** gives `none`, where `decodeLoose` would accept it. One fact about `takeExact` carries the whole proof:

```lean src=chapters/24-round-trips/examples/TakeExactLemmas.lean
theorem takeExact_append {α : Type} (xs rest : List α) :
    takeExact xs.length (xs ++ rest) = some (xs, rest) := by
```

Ask for exactly as many items as `xs` has, from `xs` followed by anything, and you get `xs` and that anything. Proving it is the first job of {{lesson 24-03}}; here, take it as given.

### The proof, step by step

`decodeFrame` asks of its input one question: empty, or a first byte followed by more? Until the input is written as `len :: …`, the question has no answer, and the definition cannot be used. The first step writes it that way:

:::state 24-round-trips/examples/StreamRoundTrip@f1 after

`encodeFrame payload ++ rest` is the length byte consed onto the payload, followed by `rest`. The library states this move as `List.cons_append` (`demos/CheckCards.lean`):

```lean src=chapters/24-round-trips/demos/CheckCards.lean
/-- info: List.cons_append.{u} {α : Type u} {a : α} {as bs : List α} : a :: as ++ bs = a :: (as ++ bs) -/
#guard_msgs (whitespace := lax) in
#check List.cons_append
```

`::` binds tighter than `++`, so the left side `a :: as ++ bs` is read `(a :: as) ++ bs`: the card is not a tautology, it moves the parentheses. The two sides are **definitionally equal**: unfolding the definition of `++` one step turns one into the other.

:::lean src=chapters/24-round-trips/examples/StreamRoundTrip.lean
`show` accepts a new form of the goal when Lean can compute both forms to the same term. Unfolding `encodeFrame` and one step of `++` does that here, so the `show` line passes by computation, with no lemma named. The card names the fact for reading; the exercise checks of this chapter do not accept the name `List.cons_append` yet, and `show` does not need it.
:::

Now `simp only [decodeFrame]` replaces the decoder by its second row: `takeExact`, asked for the length read back from the byte. `rw [toNat_lenByte payload.length h]` turns that back into `payload.length`, the one place the cap `h` is used. The goal is then exactly the left side of `takeExact_append`:

:::state 24-round-trips/examples/StreamRoundTrip@f3 after

`exact takeExact_append payload rest` closes it.

### Why the stream form composes

Frames back to back are what `encodeAll` writes for a list of payloads, and `decodeN n` reads `n` frames, one after another:

```lean src=chapters/24-round-trips/examples/StreamRoundTrip.lean
/-- Read `n` frames, one after another. -/
def decodeN : Nat → List UInt8 → Option (List (List UInt8) × List UInt8)
  | 0, bytes => some ([], bytes)
  | n + 1, bytes =>
    match decodeFrame bytes with
    | none => none
    | some (p, rest) =>
      match decodeN n rest with
      | none => none
      | some (ps, rest') => some (p :: ps, rest')
```

Reading zero frames returns no payloads and every byte untouched. Reading `n + 1` frames reads one frame, then `n` more from the bytes it handed back. `encodeAll [[1, 2], [3], []]` followed by `[9, 9]`, read three frames at a time, gives {{fact 24-round-trips/demos/StreamBasics#decodeThree eval}}. The theorem behind that:

```lean src=chapters/24-round-trips/examples/StreamRoundTrip.lean
theorem decodeN_encodeAll (ps : List (List UInt8)) (rest : List UInt8)
    (h : ∀ p ∈ ps, p.length < 256) :
    decodeN ps.length (encodeAll ps ++ rest) = some (ps, rest) := by
```

Read the cap aloud: every payload `p` in the list `ps` is shorter than 256 bytes. The proof is induction on `ps`. In the step for `p :: ps`, the first two lines turn that cap into what the step needs. `p` is the head of the list, so it is a member, and `List.mem_cons.mpr (Or.inl rfl)` says so: `hp` is the cap for `p`. Every member of `ps` is a member of `p :: ps`, so `ih'` is the induction hypothesis with the caps for `ps` supplied. `clear ih h` then removes the two facts no later step uses, which keeps the goal short. {{name List.append_assoc}} regroups the bytes: `(a ++ b) ++ c` and `a ++ (b ++ c)` are the same list. After it, the goal reads:

:::state 24-round-trips/examples/StreamRoundTrip@n6 after

The first frame is followed by `encodeAll ps ++ rest`. So the next step uses the frame lemma with its `rest` set to `encodeAll ps ++ rest` (in Lean, `x := e` means "the variable `x` taken to be `e`"): the later frames and the original rest are all "the rest" as far as the first frame is concerned. The proof writes `_` there, and Lean fills it in. That is the move of {{lesson 06-01}}: a `∀` is a function, applied here at a value that is not the theorem's own `rest`.

With no payloads, `encodeAll []` is empty and `rfl` closes the goal. In the step, once the first frame is read, `ih'` says what reading `ps.length` frames from `encodeAll ps ++ rest` gives. `rest`, the bytes after all the frames, is the same in the hypothesis and in the goal, so the induction needs no `generalizing`.

:::fold Write something before opening: why state the frame lemma for every rest, not for the rest your test used?
Because the proof that reads two frames needs it at a rest your test never wrote down. A test of one frame used `rest = []`. The step for the first of several frames needs the lemma at `encodeAll ps ++ rest`, a different byte string for every list of payloads. A lemma about one rest is a fact about that rest; a lemma for every rest is a function you can apply at whichever rest the next proof meets.
:::

A frame lemma proved only for the end of the buffer cannot make that move. `demos/WeakLemmaStuck.lean` proves `decodeFrame_encodeFrame_end`, the same fact with `rest` fixed to `[]`, and then tries to use it on two frames:

:::read-the-error 24-round-trips/demos/WeakLemmaStuck
- Lean underlines the lemma inside the `rw` on line {{fact 24-round-trips/demos/WeakLemmaStuck first_error_line}}, in the theorem `two_frames`.
- "Did not find an occurrence of the pattern" means that `rw` looked for the lemma's left side, `decodeFrame (encodeFrame p)`, as a piece of the goal and found none. The goal does contain `encodeFrame p`, but `decodeFrame` is applied to `encodeFrame p ++ encodeFrame q`, a longer list. `rw` matches the whole pattern, not a resemblance.
- The real cause is earlier, in the statement of `decodeFrame_encodeFrame_end`: it fixed the bytes after the frame to `[]`, so it only speaks about buffers that end right after the frame.
- The fix is in the statement, not the tactic: quantify over `rest`, as `decodeFrame_encodeFrame` does, and the same `rw` finds its pattern with `rest := encodeFrame q`.
:::

### Two ways to write the same statement

The Core asks you to state the stream round trip over one pair `c`, with `c.1` the payload and `c.2` the rest, instead of over two variables. The two forms say the same thing: `∀ payload rest, P payload rest` holds exactly when `∀ c, P c.1 c.2` does, since every pair is `(c.1, c.2)` and every two values make a pair. The check needs the second form because it decides your statement on a list of sample inputs, one input at a time, so the statement must have one variable that ranges over those samples.

### The same shape in arithmetic and in code

:::two-handed math name="the last digit"
Put a digit `d` in the ones place after the digits of `q`: the number `10 * q + d`. Read it back: the remainder mod 10 is the digit, and the quotient by 10 is `q`, the rest. `demos/LastDigit.lean` proves it:

```lean src=chapters/24-round-trips/demos/LastDigit.lean
theorem popDigit_pushDigit (d q : Nat) (h : d < 10) : popDigit (pushDigit d q) = (d, q) := by
```

The direction is reversed: the digit is read off the low end of the number, where a frame is read off the front of a stream. `popDigit (pushDigit 7 25)` is {{fact 24-round-trips/demos/LastDigit#pop257 eval}}. The hypothesis `d < 10` plays the part of the length cap: with `d := 12`, the result is {{fact 24-round-trips/demos/LastDigit#popTwelve eval}}, because the extra ten has carried into the rest. Now switch from numbers to digit strings: written next to each other, "12" then "3" gives {{fact 24-round-trips/demos/LastDigit#concatTwelveThree eval}}, and "1" then "23" gives {{fact 24-round-trips/demos/LastDigit#concatOneTwentyThree eval}}. Nothing in a digit string says where one numeral ends, so it cannot be split back. A frame starts with its length, so a stream of frames can be.
:::

:::two-handed code name="two frames in a row"
A log file holds frame after frame. With `decodeFrame`, reading the first frame of `encodeFrame [1, 2] ++ encodeFrame [3]` gives {{fact 24-round-trips/demos/StreamBasics#frameTwo eval}}: the first payload and the second frame, untouched. `decodeN 2` reads both: {{fact 24-round-trips/demos/StreamBasics#decodeTwo eval}}. Each step is the frame lemma at a different rest, and the induction in `decodeN_encodeAll` turns any number of such steps into one theorem.
:::

:::paper
Claim: for every payload shorter than 256 bytes and every byte string `rest`, `decodeFrame (encodeFrame payload ++ rest) = some (payload, rest)`. The input is the length byte, then the payload, then `rest`. The decoder reads the length byte and asks for exactly that many bytes after it. The byte holds `payload.length` modulo 256, which is `payload.length` because the length is below 256. Reading exactly `payload.length` items from `payload ++ rest` returns `payload` and leaves `rest`, by `takeExact_append`. So the decoder returns the payload and `rest`, whatever `rest` is.
:::

:::not-proved
Nothing about short frames or bytes no encoder wrote: the theorem only feeds the decoder encodings, and {{lesson 24-04}} shows a decoder that passes it and still accepts junk. Nothing for payloads of 256 bytes or more, where the length byte wraps. `decodeN_encodeAll` reads exactly as many frames as were written; asking for more says nothing here. Both proofs rest on `takeExact_append`, which {{lesson 24-03}} proves, and use the axioms {{fact 24-round-trips/examples/StreamRoundTrip axioms}}.
:::

:::from-code
Parser libraries in many languages have a parser return its result together with the input it did not consume, for the same reason: the next parser starts there. `decodeFrame` is that interface in its plainest form, and its stream round trip is the contract such a parser must keep.
:::

:::from-math
The frame encodings of fitting payloads form a **prefix code**: no encoding is a proper prefix of another, because the first byte fixes how long the encoding is. `decodeN_encodeAll` proves the equal-count case of unique decodability: two lists of fitting payloads of the same length with the same `encodeAll` are equal, because decoding returns both. The case of lists of different lengths also follows from the prefix property: decode the two lists frame by frame until the shorter one runs out; what is left of the longer one is a nonempty list of payloads whose encoding is empty, and every frame has at least its length byte. It is not proved here.
:::

## IN YOUR EDITOR

Open `chapters/24-round-trips/examples/StreamRoundTrip.lean` and put the cursor at the end of line {{fact 24-round-trips/examples/StreamRoundTrip#n8 line}}, the `rw` that applies the frame lemma inside `decodeN_encodeAll`. The Infoview shows:

:::state 24-round-trips/examples/StreamRoundTrip@n8 after

The call to `decodeFrame` is gone. In its place is the pair the frame lemma promised: the payload `p`, and the bytes after the first frame, `encodeAll ps ++ rest`. The outer `match` can now take its `some` row. The names inside the `match` rows, `p`, `rest` and `ps`, are new local names that each row binds, not the hypotheses of the same name. Read `ih'` in the context: it says what the inner `match` will find. Move one line down: `simp only [ih']` uses it, and the goal closes.

Now move back up to the `simp only` line with {{name List.append_assoc}} and compare the goal before and after it. Before, the bytes are grouped as all the frames, then `rest`; after, as the first frame, then everything else. The frame lemma needs the second grouping.

Check this lesson's exercises from the repository root:

```sh
./prove check 24-02
```

The example itself passes; here is its report:

:::expected 24-round-trips/examples/StreamRoundTrip

## PRACTICE

These items run on your machine: the Core item is graded by mutation, which only `./prove check` runs.

**Warm-up** (`24-02-ex1`, 6 minutes): a two-byte length header, high byte first (big-endian: the larger part of the number first, the way digits are written; little-endian formats put the low byte first), as many binary formats use, so that payloads up to 65535 bytes fit. Prove its stream round trip: the header of `n`, followed by any bytes, reads back as `n` and those bytes. The decoder matches on two bytes and a rest, so the first move is the one `decodeFrame_encodeFrame` makes.

**Core** (`24-02-ex2`, 9 minutes): frames with that two-byte header. Write the stream round trip as a statement about any stream decoder, over one pair (payload, rest), and prove it for `decodeFrame16`. The check runs your statement on wrong versions of the decoder, including one that loses the bytes after the frame.

**Off the clock.** `24-02-st` asks you to read the steps of `decodeN_encodeAll` and say which `rest` the frame lemma was used at.

:::exercises

## EXPLAIN IT

Open `chapters/24-round-trips/NOTES.md` (run `./prove notes 24` first if it does not exist yet) and answer the three prompts under 24-02, about the Core exercise. For the second prompt, name the part of your statement that a decoder which drops the rest would fail, and say what happens to the proof without the length cap. For the third, name a byte string your theorem never feeds the decoder.

Compare your answers with "24-02 check your explanation" in `chapters/24-round-trips/HINTS.md`.

## CARDS

```card
id: 24-02-a
q: In `demos/WeakLemmaStuck.lean`, `rw [decodeFrame_encodeFrame_end p hp]` on two frames fails: `rw` reports that it did not find the pattern `decodeFrame (encodeFrame p)` in the goal. An assistant summarises: "the frame lemma is false when a second frame follows." Is the summary accurate?
a: No. The lemma is proved, but it fixes the bytes after the frame to `[]`, so its left side never matches `decodeFrame (encodeFrame p ++ encodeFrame q)`. The frame lemma must hold for every `rest`: reading the next frame uses it again at a different rest. Stated that way (`decodeFrame_encodeFrame`), the same `rw` applies with `rest := encodeFrame q`.
```

```card
id: 24-02-b
q: What do `[7, 8].take 5` and `takeExact 5 [7, 8]` return, and why does the difference matter to a decoder?
a: `[7, 8]` and `none`. `List.take` returns what is there and never fails, so a decoder built on it accepts a short frame. `takeExact` returns an `Option` and refuses when fewer items remain than asked for.
```
