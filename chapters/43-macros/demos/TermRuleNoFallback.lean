-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TermRuleNoFallback
Lesson 43-03: a term form `num!` with two rules. The older rule writes a `Nat`; the newer one
writes a string. A definition asks for a `Nat`. Does Lean fall back to the older rule when the
newer expansion does not have the type it needs? Output pinned with `#guard_msgs`.
-/
namespace TermRuleNoFallback

syntax "num!" : term

macro_rules
  | `(num!) => `((7 : Nat))

macro_rules
  | `(num!) => `("seven")

/--
error: Type mismatch
  "seven"
has type
  String
but is expected to have type
  Nat
-/
#guard_msgs in
#check (num! : Nat)

end TermRuleNoFallback
