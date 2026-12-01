-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PhasePrinter
Core exercise for lesson 02-05 (code): give the four phases of a login session a printer, so that
`toString` turns each phase into the words a person would write. You write the body of one
instance; there is no proof to write here.
-/
namespace PhasePrinter

/-- The four situations a login session can be in, with no `deriving` clause. -/
inductive Phase where
  | signedOut
  | active
  | expired
  | revoked

/-- How to turn a phase into text. The class `ToString Phase` is a structure with one field,
`toString`, a function from `Phase` to `String`; `where` gives that field its value. -/
instance : ToString Phase where
  toString p :=
    -- >>> GAP g1 (core): one string per phase: "signed out", "active", "expired", "revoked"
    match p with
    | Phase.signedOut => "signed out"
    | Phase.active => "active"
    | Phase.expired => "expired"
    | Phase.revoked => "revoked"
    -- <<< GAP g1

-- To try your answer, add a line such as
--   #eval toString Phase.signedOut
-- in the playground or in a scratch copy of this file, and read Lean's answer beside it. Delete every
-- line you added outside the GAPs before you run `./prove check`: it refuses edits outside them.

end PhasePrinter
