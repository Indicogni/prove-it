-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RetryList
Lesson 10-02's code example, "the retry list". A retry policy keeps a list of HTTP statuses that
are worth retrying, and `shouldRetry` asks whether a status is on it. What does the `if` need
in order to compile, and which facts about the list can `decide` check? It leaves out the
client that sends the requests and the delays between retries.
-/
namespace RetryList

/-- An HTTP status code, wrapped in a structure. -/
structure Status where
  code : Nat
  deriving DecidableEq

/-- The statuses a client should retry: too many requests, and the server errors. -/
def retryable : List Status := [⟨429⟩, ⟨500⟩, ⟨502⟩, ⟨503⟩, ⟨504⟩]

/-- Retry a request exactly when its status is on the list. -/
def shouldRetry (s : Status) : Bool := if s ∈ retryable then true else false

#eval shouldRetry ⟨503⟩ -- @at e503

#eval shouldRetry ⟨404⟩ -- @at e404

/-- One closed question: is 503 retried? -/
theorem shouldRetry_503 : shouldRetry ⟨503⟩ = true := by
  decide

/-- Another closed question: is 404 left alone? -/
theorem not_retry_404 : shouldRetry ⟨404⟩ = false := by
  decide

/-- A question about every entry of the list. The list is fixed, so no variable is free. -/
theorem too_many_or_server : ∀ s ∈ retryable, s.code = 429 ∨ 500 ≤ s.code := by
  decide

end RetryList
