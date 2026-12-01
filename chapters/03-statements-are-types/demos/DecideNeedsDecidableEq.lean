-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideNeedsDecidableEq
Lesson 03-01. Two copies of chapter 02's `Session`, one with `deriving DecidableEq` and one
without. `decide` is asked the same question about each: are two sessions with the same fields
equal? Check the file and read the message.
-/
namespace DecideNeedsDecidableEq

/-- A login session, as in chapter 02, with an equality test derived. -/
structure Session where
  loggedIn : Bool
  expired : Bool
  revoked : Bool
  deriving DecidableEq

/-- The same structure, with nothing derived. -/
structure PlainSession where
  loggedIn : Bool
  expired : Bool
  revoked : Bool

theorem same_session : Session.mk true false false = Session.mk true false false := by
  decide

theorem same_plain_session :
    PlainSession.mk true false false = PlainSession.mk true false false := by
  decide

end DecideNeedsDecidableEq
