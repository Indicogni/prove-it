-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BufferedEncoder
Lesson 24-05: the code that runs is often not the function a proof is about. `encodeAll` is the
model encoder of this chapter. `encodeAcc` is the version a service ships: it appends each frame
to an output buffer `acc` as it goes. Do the two write the same bytes, for every list of payloads
and every buffer? The file says nothing about the length cap, memory or time.
-/
namespace BufferedEncoder

/-- A frame: the payload's length as one byte, then the payload. -/
def encodeFrame (payload : List UInt8) : List UInt8 :=
  UInt8.ofNat payload.length :: payload

/-- Frames back to back. -/
def encodeAll : List (List UInt8) → List UInt8
  | [] => []
  | p :: ps => encodeFrame p ++ encodeAll ps

/-- The shipped encoder: append each frame to the output buffer `acc`, then go on with the rest. -/
def encodeAcc : List (List UInt8) → List UInt8 → List UInt8
  | [], acc => acc
  | p :: ps, acc => encodeAcc ps (acc ++ encodeFrame p)

/-- Started on any buffer `acc`, does the shipped encoder leave `acc` followed by the model's
bytes? -/
theorem encodeAcc_eq (ps : List (List UInt8)) (acc : List UInt8) :
    encodeAcc ps acc = acc ++ encodeAll ps := by
  induction ps generalizing acc with -- @at e1
  | nil =>
    rw [encodeAcc, encodeAll, List.append_nil] -- @at e2
  | cons p ps ih =>
    rw [encodeAcc] -- @at e3
    rw [ih] -- @at e4
    rw [encodeAll, List.append_assoc] -- @at e5

/-- What the service sends: the shipped encoder, started on an empty buffer. -/
def send (ps : List (List UInt8)) : List UInt8 :=
  encodeAcc ps []

/-- The service sends exactly the model's bytes. -/
theorem send_eq (ps : List (List UInt8)) : send ps = encodeAll ps := by
  rw [send, encodeAcc_eq]
  rfl

#eval send [[7, 8], [], [9]] -- @at sendThree

#eval encodeAll [[7, 8], [], [9]] -- @at modelThree

end BufferedEncoder
