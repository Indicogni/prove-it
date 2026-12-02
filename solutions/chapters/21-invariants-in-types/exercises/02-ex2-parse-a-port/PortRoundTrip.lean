-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PortRoundTrip
Core 21-02-ex2. The edge service parses its listening port from a number in its config with
`Port.parse?`. You prove three facts that make the parser safe to rely on: parsing a port's own
number gives the port back, two numbers that parse to the same port are equal, and two ports with
the same number are the same port. Nothing here models how the config text became a number.
-/
namespace PortRoundTrip

/-- A TCP port: a natural number below 65536, stored together with a proof of that bound. It models
the number only, not what listens on it. -/
abbrev Port := {n : Nat // n < 65536}

/-- The smart constructor for `Port`: check the bound once; when it holds, return the number with
the proof `h` of the check, otherwise `none`. -/
def Port.parse? (n : Nat) : Option Port :=
  if h : n < 65536 then some ⟨n, h⟩ else none

-- >>> GAP helpers (core): lemmas of your own, if you want them.
/-- If parsing `n` gave the port `p`, then `p` carries the number `n`. -/
theorem parse_val (n : Nat) (p : Port) (hp : Port.parse? n = some p) : p.val = n := by
  unfold Port.parse? at hp
  split at hp
  · simp at hp
    subst hp
    rfl
  · contradiction
-- <<< GAP helpers

/-- Two ports with the same number are the same port. -/
theorem port_eq (p q : Port) (h : p.val = q.val) : p = q := by
  -- >>> GAP g1 (core): turn the goal about ports into a goal about their numbers.
  ext
  exact h
  -- <<< GAP g1

/-- Parsing a port's own number gives the port back. -/
theorem parse_roundtrip (p : Port) : Port.parse? p.val = some p := by
  -- >>> GAP g2 (core): open the parser; the port already carries the proof its check needs.
  unfold Port.parse?
  simp [p.property]
  -- <<< GAP g2

/-- Two numbers that parse to the same port are equal: the parser never merges two numbers. -/
theorem parse_injective (m n : Nat) (p : Port) (hm : Port.parse? m = some p)
    (hn : Port.parse? n = some p) : m = n := by
  -- >>> GAP g3 (core): learn from each hypothesis which number `p` carries.
  have hm' := parse_val m p hm
  have hn' := parse_val n p hn
  omega
  -- <<< GAP g3

/-- Witness: `port_eq` applied to two ports with the number 80, whose proofs were built by
different tactics. -/
theorem port_eq_witness : (⟨80, by decide⟩ : Port) = ⟨80, by omega⟩ :=
  port_eq ⟨80, by decide⟩ ⟨80, by omega⟩ rfl

/-- Witness: `parse_injective` applied to two parses of the HTTPS port. -/
theorem parse_injective_witness : 443 = 443 :=
  parse_injective 443 443 ⟨443, by decide⟩ rfl rfl

end PortRoundTrip
