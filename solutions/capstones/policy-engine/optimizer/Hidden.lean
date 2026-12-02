-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Optimizer.Hidden
open Optimizer

/-- A calm session. -/
def calm : Request :=
  { principal := { id := "alice", roles := ["eng"], attrs := [("team", Val.str "web")] },
    action := "repo:read",
    resource := { id := "acme/web", roles := [], attrs := [("owner", Val.str "alice")] },
    context := [("mfa", Val.flag true), ("risk", Val.num 12)] }

/-- The same call with an empty context: no second factor, no risk score. -/
def bare : Request := { calm with context := [] }

/-- The same call from a risky session. -/
def risky : Request := { calm with context := [("mfa", Val.flag true), ("risk", Val.num 90)] }

/-- The risk freeze's condition. -/
def freeze : Cond := Cond.not (Cond.le (Term.context "risk") (Term.lit (Val.num 70)))

/-- The conditions and requests every statement is decided on. -/
def inputs : List (Cond × Request) :=
  [(Cond.eq (Term.context "mfa") (Term.context "mfa"), bare),
   (Cond.eq (Term.context "mfa") (Term.context "mfa"), calm),
   (Cond.and Cond.always (Cond.has "mfa"), bare),
   (Cond.and (Cond.has "mfa") Cond.always, calm),
   (Cond.or Cond.never (Cond.has "mfa"), calm),
   (Cond.or (Cond.has "mfa") Cond.never, bare),
   (Cond.or (Cond.has "mfa") (Cond.has "risk"), calm),
   (Cond.not (Cond.and Cond.always (Cond.has "mfa")), bare),
   (Cond.not (Cond.not (Cond.has "mfa")), calm),
   (Cond.le (Term.lit (Val.num 70)) (Term.lit (Val.num 70)), calm),
   (Cond.le (Term.lit (Val.num 71)) (Term.lit (Val.num 70)), calm),
   (Cond.eq (Term.lit (Val.str "a")) (Term.lit (Val.num 1)), calm),
   (Cond.le (Term.lit (Val.flag true)) (Term.lit (Val.num 1)), calm),
   (freeze, calm),
   (freeze, bare),
   (freeze, risky),
   (Cond.eq Term.principalId (Term.resourceAttr "owner"), calm),
   (Cond.and (Cond.or Cond.never (Cond.has "mfa")) (Cond.not Cond.never), bare)]

-- @lesson 22-01
#guard simplify (Cond.and Cond.always (Cond.has "mfa")) == Cond.has "mfa"

-- @lesson 22-01
#guard simplify (Cond.not (Cond.not (Cond.has "mfa"))) == Cond.has "mfa"

-- @lesson 22-01
#guard simplify (Cond.eq (Term.context "mfa") (Term.context "mfa")) ==
  Cond.eq (Term.context "mfa") (Term.context "mfa")

/-- A pack as teams write it: a template's `always`, a hand-filled literal comparison that is
false, and a policy shipped twice. -/
def messyPack : List Policy :=
  [{ id := "eng-read", effect := Effect.permit, principal := Scope.hasRole "eng",
     action := ActionScope.oneOf ["repo:read"], resource := Scope.any,
     cond := Cond.and Cond.always (Cond.has "mfa") },
   { id := "legacy", effect := Effect.forbid, principal := Scope.any,
     action := ActionScope.any, resource := Scope.any,
     cond := Cond.eq (Term.lit (Val.str "on")) (Term.lit (Val.str "off")) },
   { id := "freeze", effect := Effect.forbid, principal := Scope.any,
     action := ActionScope.any, resource := Scope.any, cond := freeze },
   { id := "freeze", effect := Effect.forbid, principal := Scope.any,
     action := ActionScope.any, resource := Scope.any, cond := freeze }]

-- @lesson 25-04
#guard (optimize messyPack).length == 2

-- @lesson 22-01
#guard authorize messyPack calm == Decision.allow && authorize messyPack risky == Decision.deny

/-- The pass keeps every decision on the messy pack, for every request. -/
-- @lesson 25-04
theorem messy_equiv (r : Request) : authorize (optimize messyPack) r = authorize messyPack r :=
  optimize_equiv messyPack r

/-- The simplifier keeps the freeze's value on a request with no risk score. -/
-- @lesson 22-01
theorem freeze_kept : (simplify freeze).eval bare = freeze.eval bare :=
  simplify_sound freeze bare

end Optimizer.Hidden
