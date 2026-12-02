-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FloatInstances
`Float` has an `==` and a decidable `=`. Which instance does `==` use? Does `LawfulBEq Float`
hold, so that the `contains` lemmas apply to a list of latencies?
-/
namespace FloatInstances

/-- info: instBEqFloat -/
#guard_msgs in
#synth BEq Float

/-- info: instDecidableEqFloat -/
#guard_msgs in
#synth DecidableEq Float

/--
error: failed to synthesize
  LawfulBEq Float

Hint: Additional diagnostic information may be available using the
`set_option diagnostics true` command.
-/
#guard_msgs (whitespace := lax) in
#synth LawfulBEq Float

end FloatInstances
