---
id: 24-05
title: What the proof does not model
minutes: 39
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
lab: plausible-proof
lab_model: 24-round-trips/FrameService
figures: [I86]
recall: [12-05-a, 24-04-a, 09-03-b]
skills: [evidence, acceptance]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: the trust ladder of {{lesson 12-05}} and the question above its top rung; what canonicity says about the byte strings a decoder accepts ({{lesson 24-04}}); and why `#guard` runs the compiled program while a proof works with the definition ({{lesson 09-03}}).

## COMMIT

This lesson introduces no new tactic. It is about what the chapter's theorems cover once a service runs. `demos/ModelGap.lean` holds the model decoder `decodeFrame` of {{lesson 24-02}}, proves it canonical as in {{lesson 24-04}}, and adds a service of two definitions:

```lean src=chapters/24-round-trips/demos/ModelGap.lean
/-- The decoder the service runs, written for speed. -/
def decodeFast : List UInt8 → Option (List UInt8 × List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat, bytes.drop len.toNat)

/-- The service: read one frame and answer with the payload's length. -/
def handle (bytes : List UInt8) : Option Nat :=
  (decodeFast bytes).map (fun r => r.1.length)
```

`decodeFast` is the take-and-drop decoder of {{lesson 24-04}} under a service name. `.map` on an `Option` applies the function to the value inside `some` and leaves `none` as it is; `r.1` is the payload ({{lesson 24-02}}). The same file proves:

```lean src=chapters/24-round-trips/demos/ModelGap.lean
theorem decodeFrame_canonical (bytes payload rest : List UInt8)
    (h : decodeFrame bytes = some (payload, rest)) : bytes = encodeFrame payload ++ rest := by
```

```commit
id: a
kind: choice
prompt: The file builds and `decodeFrame_canonical` is proved. A client sends `[5, 7, 8]`: the length byte promises five payload bytes, and two arrive. What does `handle` answer?
choice: x | `none`: the decoder is proved canonical, so the service refuses the short frame. | misc=proof-covers-the-caller
choice: y | A payload length, for the bytes that did arrive. | correct
choice: z | `none`: once compiled, the service runs the function the theorem is about. | misc=M79
choice: w | The question cannot arise: the build would have failed if `handle` could accept a short frame. | misc=lean-flags-junk-acceptance
feedback: x | The theorem is about `decodeFrame`. Read the body of `handle`: it calls `decodeFast`, and no line of the file connects the two. A proof covers the function its statement names, and only that one.
feedback: y | Right. `handle` calls `decodeFast`, which the theorem never mentions, and `decodeFast` is built on `List.take`, which returns the bytes there are when fewer arrive ({{lesson 24-04}}). The reveal runs both decoders on the same bytes.
feedback: z | The compiler runs what `handle` calls, and `handle` calls `decodeFast`. Nothing about compiling makes a call go to a different function, unless an attribute says so, and REASON shows that case too.
feedback: w | Lean checks that each proof proves its statement. `handle` has no statement at all, so nothing about it is checked, and the build has nothing to fail on.
```

```commit
id: b
kind: choice
prompt: On a network connection bytes arrive in pieces, and so far `[5, 7, 8]` has arrived. The model decoder `decodeFrame` answers `none` on these bytes. Are they invalid?
choice: x | Yes: `none` means the decoder refuses them. | misc=model-none-means-invalid
choice: y | No: in this format, `none` only means too few bytes so far. | correct
choice: z | Yes: the length byte is larger than the number of bytes after it, so the frame is wrong. | misc=model-none-means-invalid
feedback: x | `none` is the model's only way to say "no frame here". The model was written for a list that already holds the whole stream, so it never had to tell "wait for more" from "this can never be a frame".
feedback: y | Right. The reveal appends three more bytes and runs the model again.
feedback: z | A length byte larger than what has arrived is what every frame looks like halfway through its arrival. Whether the frame is wrong depends on bytes that are not here yet.
```

## LAB

:::lab plausible-proof model=24-round-trips/FrameService caption="What you're looking at: a teammate's pull request for the frame service, with its claim. Mark every line you doubt, pick the tag for the flaw, then read each tool's verdict."
A **pull request** is a proposed change, sent for review before it is merged. Two lines of this one carry the problem. Before you open the verdicts, decide which tool could show it: the build, the axiom list, or one run of the service.
:::

:::reveal a
A payload length. `handle [5, 7, 8]` evaluates to {{fact 24-round-trips/demos/ModelGap#handleShort eval}}: the service accepted the short frame and answered with the bytes that did arrive. The model refuses the same bytes: `decodeFrame [5, 7, 8]` evaluates to {{fact 24-round-trips/demos/ModelGap#modelShort eval}}. The file built with {{fact 24-round-trips/demos/ModelGap errors}} errors and {{fact 24-round-trips/demos/ModelGap warnings}} warnings.
:::

:::reveal b
No. Append three more bytes and the model reads a frame: `decodeFrame ([5, 7, 8] ++ [9, 10, 11])` evaluates to {{fact 24-round-trips/demos/ModelGap#modelLater eval}}. The bytes that had arrived were the start of a good frame.
:::

## REASON

If you picked "the decoder is proved canonical", you let a theorem about one function stand for a service built on another. If you picked "once compiled, the service runs the function the theorem is about", the compiler runs what the code calls. If you picked "the build would have failed", you expected Lean to check code that no statement mentions. All three hope that a proof reaches past its statement.

### A theorem names its function

A theorem covers the function it names: before you say "the service rejects short frames", check that the code that runs calls the proved function, or a function proved equal to it, on the inputs the theorem assumes. A teammate tries the shortest repair: state canonicity for `decodeFast` and cite the model's theorem as its proof. From `demos/WrongDecoderProof.lean`:

```lean src=chapters/24-round-trips/demos/WrongDecoderProof.lean
theorem decodeFast_canonical (bytes payload rest : List UInt8)
    (h : decodeFast bytes = some (payload, rest)) : bytes = encodeFrame payload ++ rest := by
  exact decodeFrame_canonical bytes payload rest h
```

:::read-the-error 24-round-trips/demos/WrongDecoderProof
- Lean underlines the last argument, `h`, on line {{fact 24-round-trips/demos/WrongDecoderProof first_error_line}}, the `exact` line.
- "Application type mismatch": a function was given an argument of the wrong type. "has type" is what `h` says, a fact about `decodeFast`; "is expected to have type" is what `decodeFrame_canonical` asks for, the same fact about `decodeFrame`. The two differ in one name, and the name is the whole point.
- The real cause is the statement, not the proof. `decodeFast_canonical` is false: `decodeFast` turns `[5, 7, 8]` into {{fact 24-round-trips/demos/TakeDecoder#takeShort eval}}, and canonicity would then need `[5, 7, 8]` to equal `encodeFrame [7, 8] ++ []`, which is {{fact 24-round-trips/demos/TakeDecoder#encode78 eval}}. No proof exists to find.
- The fix is in the code: make the service call `decodeFrame`, or ship a decoder that gives the model's answer on every input and prove that it does, as in this lesson's Core. Then every theorem about the model holds for it too.
:::

### The same gap inside one name

In the frame service you can see the swap: two names, `decodeFrame` and `decodeFast`. Lean also has a way to put two functions under one name.

:::preview one name, two functions
From `demos/ImplementedBySwap.lean`, a faster whole-buffer decoder built on {{name List.take}}, and a model decoder in the style of {{lesson 24-01}}:

```lean src=chapters/24-round-trips/demos/ImplementedBySwap.lean
/-- A faster whole-buffer decoder, built on `List.take`. -/
def decodeBufferFast : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat)

/-- The model: accept a buffer that holds exactly one frame. -/
@[implemented_by decodeBufferFast]
def decodeModel : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => if bytes.length = len.toNat then some bytes else none

theorem decodeModel_short : decodeModel [5, 7, 8] = none := by
  decide
```

`decide` evaluates the definition inside Lean and proves that the model refuses the short frame. `#eval decodeModel [5, 7, 8]` prints {{fact 24-round-trips/demos/ImplementedBySwap#evalShort eval}}.
:::

:::built-but 24-round-trips/demos/ImplementedBySwap prompt="The file built green, decodeModel_short proves that decodeModel refuses [5, 7, 8], and #eval decodeModel [5, 7, 8] prints some. One name, two answers. How?"
Lean evaluates a definition in two places. The kernel reduces the definition when it checks a proof: that is what `decide` and `rfl` run on. The compiler turns the definition into machine code: that is what `#eval` and the shipped program run. `@[implemented_by]` changes only the second, so the proof is about one function and the program runs another, under the same name. A green build checks the proofs; it says nothing about which code the compiler was told to run.
:::

Here the attribute told the compiler to run `decodeBufferFast` wherever `decodeModel` is called. The course's checks flag the attribute in your answers; {{lesson 25-04}} teaches where it is legitimate and what it costs.

:::misconception M79 src=chapters/24-round-trips/demos/ImplementedBySwap.lean
A theorem about a Lean function covers that function, as Lean defines it. The program that runs is another object. In the frame service it calls a different function; under `@[implemented_by]` it runs other code under the same name, and `@[extern]` links code written in another language the same way. Chapter 25 ({{lesson 25-04}}) teaches both.
:::

Four decoders in this lesson, and which one each theorem reaches:

| Decoder | File | What it is |
|---|---|---|
| `decodeFrame` | `demos/ModelGap.lean` | the model of {{lesson 24-02}}; the chapter's theorems are about it |
| `decodeFast` | `demos/ModelGap.lean` | the service's take-and-drop decoder; no theorem mentions it, and it is not canonical |
| `decodeBufferFast` | `demos/ImplementedBySwap.lean` | a whole-buffer decoder that the compiler runs in place of `decodeModel` |
| `decodeAcc` | the Core, `24-05-ex2` | a second service decoder; in the Core you prove it gives the model's answer on every byte string |

### Gaps between the model and what runs

The chapter's theorems are about a **model**: a definition in Lean, simple enough to prove things about. A service runs the **deployed decoder**: compiled code, often in another language, reading from a buffer that fills as bytes arrive.

:::figure I86 caption="What you're looking at: the proved model on top, where a list ends at a wall; below, the code that runs, where a copy can pass its buffer and bytes arrive in pieces; between, five kinds of evidence." misread="proving the model proves the binary"

**Different code runs.** The theorem is about `decodeFrame`; the service calls `decodeFast`. Elsewhere the deployed decoder is a compiled replacement, as in the preview, or code in another language that no Lean statement mentions.

**Memory.** A list has nothing after its end: `takeExact` answers `none` when the bytes run out. A deployed decoder reads from a fixed block of memory. If it trusts the length byte and copies that many bytes from a buffer that holds fewer, it reads into whatever memory follows, an **over-read**, and a reply built from the copy can send that memory to the client. The model cannot even state this bug.

**Bytes arrive in pieces.** The model receives the whole stream as one list. A decoder on a network connection sees a prefix of it, then more:

| Bytes so far | `decodeFrame` answers |
|---|---|
| `[5, 7, 8]` | {{fact 24-round-trips/demos/ModelGap#modelShort eval}} |
| `[5, 7, 8] ++ [9, 10, 11]` | {{fact 24-round-trips/demos/ModelGap#modelLater eval}} |

This lesson's Warm-up shows what the model's `none` means: `takeExact n xs` is `none` exactly when `xs` holds fewer than `n` bytes. `decodeFrame` answers `none` in two places only: on `[]`, where no length byte has arrived yet, and otherwise when `takeExact` does. A decoder on a connection needs two answers where the model has one, "wait for more bytes" and "reject". Telling them apart is the **transport**'s job, the layer that moves bytes between machines and knows whether more are coming. A service that rejects on the model's `none` drops every frame that arrives in two pieces.

**The cap is a hypothesis.** Every frame theorem assumes `payload.length < 256`. Something at each place the encoder is called has to make that true. This chapter's Mixed item moves the cap into the payload's type.

:::fold Write something before opening: the teammate changes `handle` to call `decodeFrame`. Name two things about the running service that the canonicity theorem still does not cover.
The compiled program and the machine it runs on: the theorem is about the definition. The bytes the service actually receives, and how they arrive: if the service hands `decodeFrame` a partial buffer, its `none` is ambiguous. Memory, time and **allocation** (the memory the program asks for as it runs): a list model says nothing about any of them. The callers on the other side, who must keep payloads under the cap. And whether canonicity was the property the service needed in the first place.
:::

### What closes each gap

Each gap needs evidence of its own kind, and {{lesson 12-05}}'s evidence table says what each kind covers. Gap 1 comes in three forms.

| Gap | What closes it | What it still leaves |
|---|---|---|
| 1a. Different code runs: another function | a proof that the shipped decoder equals the model on every input (the Core); review that the **entry point** (the function the service calls first) calls it | the compiled program |
| 1b. Different code runs: another language | **differential tests**, which run both versions on the same inputs and compare ({{lesson 25-05}}) | every input not sampled |
| 1c. Different code runs: a compiled replacement | {{lesson 25-04}} | the replacement's own code |
| 2. Memory | the deployed language's bounds checks and tools | everything a list model cannot state |
| 3. Bytes in pieces | a model with a "need more bytes" answer | the transport itself |
| 4. The cap | a size check where the encoder is called, or the cap in a type | the code that builds the values |

Gap 1a can be closed entirely in Lean. Here it is on the encoder side, from `examples/BufferedEncoder.lean`: the service runs `encodeAcc`, not the model `encodeAll` of {{lesson 24-02}}.

```lean src=chapters/24-round-trips/examples/BufferedEncoder.lean
/-- The shipped encoder: append each frame to the output buffer `acc`, then go on with the rest. -/
def encodeAcc : List (List UInt8) → List UInt8 → List UInt8
  | [], acc => acc
  | p :: ps, acc => encodeAcc ps (acc ++ encodeFrame p)
```

`acc` is an **accumulator** ({{lesson 08-04}}): it holds the output built so far. Started on any buffer, the shipped encoder leaves that buffer followed by the model's bytes:

```lean src=chapters/24-round-trips/examples/BufferedEncoder.lean
theorem encodeAcc_eq (ps : List (List UInt8)) (acc : List UInt8) :
    encodeAcc ps acc = acc ++ encodeAll ps := by
```

On the payloads `[7, 8]`, `[]` and `[9]`, the service's `send`, which starts `encodeAcc` on an empty buffer, writes {{fact 24-round-trips/examples/BufferedEncoder#sendThree eval}}, and the model writes {{fact 24-round-trips/examples/BufferedEncoder#modelThree eval}}. That is one input. The proof inducts on the payloads and generalizes the buffer, because each step calls `encodeAcc` with a longer one:

:::state 24-round-trips/examples/BufferedEncoder@e4 both

The goal's buffer is `acc ++ encodeFrame p`, and `ih` holds for every buffer, so `rw [ih]` applies at that one. With `acc` empty, every theorem about `encodeAll` holds for what the service sends.

### Two gaps, in code and in mathematics

:::two-handed code name="the frame service"
`demos/ModelGap.lean` proves canonicity for `decodeFrame`; the service answers through `decodeFast`. They disagree on the short frame, and no build message can show it, because nobody stated how the two relate.
:::

:::two-handed math name="the tenths"
A theorem about a model is a theorem about a structure; applying it to the world is a separate claim, that the structure is a faithful picture. A pricing rule proved over exact fractions says nothing about a shop that computes with {{name Float}}, the binary floating-point numbers most programs use: one tenth has no finite expansion in base 2, so the program works with a nearby number. The fold below runs the sum.
:::

:::fold Write something before opening: a pricing rule is proved correct over exact fractions, and the shop computes it with Float. What would you check before you trust the shop's totals?
That the proved statement and the running code compute with the same numbers. From `demos/FloatGap.lean`:

```lean src=chapters/24-round-trips/demos/FloatGap.lean
#eval (1 / 10 : Rat) + 2 / 10 == 3 / 10 -- @at ratSum

#eval (0.1 : Float) + 0.2 == 0.3 -- @at floatSum
```

The first prints {{fact 24-round-trips/demos/FloatGap#ratSum eval}}, the second {{fact 24-round-trips/demos/FloatGap#floatSum eval}}, and the printed sum shows {{fact 24-round-trips/demos/FloatGap#floatShown eval}}, so the printed value hid the difference here. Either prove the rule about the `Float` operations themselves, which is a different and harder statement, or compute with exact numbers in the shop (integers of cents, or fractions), or bound the rounding error and show the bound is small enough for the use.
:::

:::paper
Claim: for every list of payloads `ps` and every buffer `acc`, the shipped encoder started on `acc` gives `acc` followed by the frames of `ps`. By induction on `ps`, for every `acc` at once. For the empty list, the encoder returns `acc`, and `acc` followed by nothing is `acc`. For `p` in front of `ps`, the encoder appends the frame of `p` to `acc` and continues with `ps` on that longer buffer. The induction hypothesis holds for every buffer, so it applies to this one: the result is `acc`, then the frame of `p`, then the frames of `ps`, which is `acc` followed by the frames of `p` in front of `ps`. The Core's reader is the same argument with one twist: its accumulator holds bytes newest first, so the claim reverses it.
:::

:::not-proved scope=system
The chapter's theorems are about `decodeFrame`, `encodeFrame` and their friends as Lean defines them, on lists that hold the whole stream. They do not buy the frame service: the decoder that is deployed, whether it calls another function, runs a compiled replacement or is written in another language; the bytes on the wire and their arrival in pieces; reads past the end of a buffer; time and memory; or the callers keeping payloads under the cap. Each of those needs its own evidence. The canonicity proof itself rests on {{fact 24-round-trips/demos/ModelGap axioms}} and the kernel.
:::

:::from-code
This is the gap between a reference implementation and production. A team that keeps a slow, simple reference beside the fast code, and checks the fast code against it, is closing gap 1 with tests. Proving the two equal closes it for every input, and rerunning the proof after the next optimisation checks that one too.
:::

:::from-math
A proof that the shipped decoder equals the model identifies two pictures with each other; it says nothing about either picture and the thing it pictures, a buffer that fills over time.
:::

### The chapter, looking back

You proved a codec's properties: the weak round trip and the junk it misses, the stream round trip that composes, injectivity, and canonicity. Round trip and canonicity together make encoding a **bijection**, a one-to-one correspondence, between (payload, rest) pairs whose payload fits and the byte strings the decoder accepts. The last row of the one-card table in `CONCEPTS.md` is this lesson's: none of those theorems is about the decoder that runs. Chapter 25 makes "the fast code agrees with the model" a statement, and ends by testing deployed code against a model.

## IN YOUR EDITOR

Open `chapters/24-round-trips/demos/ModelGap.lean`, put the cursor on the body of `handle`, and hover over `decodeFast`: that is the function the service runs, and nothing in the file relates it to `decodeFrame`. Then open `chapters/24-round-trips/examples/BufferedEncoder.lean` and put the cursor at the end of line {{fact 24-round-trips/examples/BufferedEncoder#e3 line}}, `rw [encodeAcc]`. The Infoview shows:

:::state 24-round-trips/examples/BufferedEncoder@e3 after

Read the buffer in the goal's `encodeAcc ps` call, and the `∀` at the front of `ih`. Then check this lesson's exercises:

```sh
./prove check 24-05
```

Before you fill any GAP, the warm-up reports its starter state:

:::expected 24-round-trips/exercises/05-ex1-what-none-means/TakeExactNone

## PRACTICE

**Warm-up** (`24-05-ex1`, 6 minutes): one direction is supplied, "too few bytes gives `none`", which you proved in 24-03's Warm-up. Prove the other, "`none` means too few bytes", and the file assembles the "if and only if": in the model, `none` means that and nothing else.

**Core** (`24-05-ex2`, 9 minutes): the teammate's second service decoder, `decodeAcc`, drops `List.take` for a **tail-recursive** reader (each call does a fixed amount of work and calls itself last) with an accumulator. `takeAcc 2 [] [7, 8, 9]` calls `takeAcc 1 [7] [8, 9]`, then `takeAcc 0 [8, 7] [9]`: the bytes pile up newest first, and the last call reverses them, so the answer is {{fact 24-round-trips/demos/TakeAccTrace#start eval}} (`demos/TakeAccTrace.lean`). What the reader returns is supplied and proved; write the statement that lets every theorem about the model carry over, and prove it for `decodeAcc`.

**Off the clock.** `24-05-st` asks you to read the steps of `examples/BufferedEncoder.lean`: which function the service runs, what the induction hypothesis is about, and which buffer the step needs. The chapter's mixed item, `24-mx`, asks you to prove the stream round trip for a payload whose type carries the length cap.

:::exercises

## EXPLAIN IT

Open `chapters/24-round-trips/NOTES.md` (run `./prove notes 24` first if it does not exist yet) and answer the three prompts under 24-05, about the Core exercise. For the first prompt, say what `Agrees` claims and why it is the statement that lets the model's theorems carry over. For the second, name what in `takeAcc` would break the proof if changed. For the third, name two parts of the running service that `agrees_decodeAcc` does not reach.

Compare your answers with "24-05 check your explanation" in `chapters/24-round-trips/HINTS.md`.

## CARDS

```card
id: 24-05-a
q: A canonicity theorem about `decodeFrame` is proved. What do you check before you say the service rejects short frames?
a: That the code that runs calls `decodeFrame`, or a function proved equal to it on every input, and that it runs on the bytes the theorem assumes: the whole frame present, not a partial buffer.
```

```card
id: 24-05-b
q: The model decoder answers `none` on `[5, 7, 8]`. Does the model say these bytes are invalid?
a: No. In the frame format `none` only means too few bytes so far: append `[9, 10, 11]` and the model reads a frame. The model assumes the whole stream is present; a decoder on a network connection must tell "wait for more" from "reject".
```
