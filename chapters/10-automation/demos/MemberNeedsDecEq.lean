-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MemberNeedsDecEq
Lesson 10-02's code example, broken. A retry policy keeps a list of statuses worth retrying and
asks `if s ∈ retryable`. Membership in a list is decidable only when equality of its elements
is: Lean must compare `s` with each entry. `Status` derives no equality test, so the `if`
cannot be compiled. The lesson's worked example adds `deriving DecidableEq`. The sidecar
expects the failed search.
-/
namespace MemberNeedsDecEq

/-- An HTTP status code, wrapped in a structure. -/
structure Status where
  code : Nat

/-- The statuses a client should retry: too many requests, and the server errors. -/
def retryable : List Status := [⟨429⟩, ⟨500⟩, ⟨502⟩, ⟨503⟩, ⟨504⟩]

def shouldRetry (s : Status) : Bool := if s ∈ retryable then true else false

end MemberNeedsDecEq
