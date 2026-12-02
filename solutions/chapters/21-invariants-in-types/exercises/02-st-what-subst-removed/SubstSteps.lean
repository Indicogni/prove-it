-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SubstSteps
Read-the-state item 21-02-st. The port parser of the edge service, read the other way: a port's
number parses back to that port. The proof is supplied except for one case, and every supplied step
carries an anchor. Read the states, answer the questions in `ANSWERS.toml`, then close the last
case. Nothing here models how the config text became a number.
-/
namespace SubstSteps

/-- A TCP port: a natural number below 65536, stored together with a proof of that bound. It models
the number only, not what listens on it. -/
abbrev Port := {n : Nat // n < 65536}

/-- The smart constructor for `Port`: check the bound once; when it holds, return the number with
the proof `h` of the check, otherwise `none`. -/
def Port.parse? (n : Nat) : Option Port :=
  if h : n < 65536 then some ⟨n, h⟩ else none

/-- If `n` is the number of the port `p`, parsing `n` gives `p` back. Which variable does `subst h`
remove here, and what is left for the `isFalse` case to refute? -/
theorem parse_of_val (n : Nat) (p : Port) (h : p.val = n) : Port.parse? n = some p := by
  subst h -- @at q1
  unfold Port.parse? -- @at q2
  split -- @at q3
  · rfl -- @at q4
  -- >>> GAP g1 (read-state): name the hypothesis of this case, then refute it with what `p` carries.
  next hBig =>
    exact absurd p.property hBig
  -- <<< GAP g1

/-- Witness: `parse_of_val` for the HTTPS port and its own number. -/
theorem parse_of_val_witness : Port.parse? 443 = some ⟨443, by decide⟩ :=
  parse_of_val 443 ⟨443, by decide⟩ rfl

end SubstSteps
