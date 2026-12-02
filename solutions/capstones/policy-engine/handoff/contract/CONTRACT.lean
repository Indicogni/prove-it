-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT (reference)
Maintainer evidence for the policy-engine capstone's hand-off part: the first draft
`capstones/policy-engine/templates/CONTRACT.lean` tightened as the reference `SliceOk` of part
`handoff` reads, with the decision clause added as `authorize_slice`. `./prove ai-check
capstones/policy-engine/impl/agent-handoff/PolicySlice.lean --against <this file>` reports the
missing theorem (statement-lock); against the draft it reports no problem
(AUDIT-LOG/policy-engine-capstone.md). The protected `VERDICTS.toml` names this file as
`reference_against`.
-/
namespace SliceContract

/-! ## The policy language -/

/-- An attribute value: a string, a number (such as a risk score) or a flag. -/
inductive Val where
  | str (s : String)
  | num (n : Nat)
  | flag (b : Bool)
  deriving Repr, DecidableEq

/-- A principal (who calls) or a resource (what the call is about): an identifier, the roles it
holds, and its attributes as key-value pairs. -/
structure Entity where
  id : String
  roles : List String
  attrs : List (String × Val)
  deriving Repr, DecidableEq

/-- One API call to authorize: who calls, which action, on what, and facts about the call itself,
its context (did the caller use a second factor, what is the session's risk score). -/
structure Request where
  principal : Entity
  action : String
  resource : Entity
  context : List (String × Val)
  deriving Repr, DecidableEq

/-- The value stored under `key`: the first pair with that key, or `none`. -/
def lookup : List (String × Val) → String → Option Val
  | [], _ => none
  | (k, v) :: rest, key => if k = key then some v else lookup rest key

/-- Which principals or resources a policy covers: all of them, one by identifier, or every one
that holds a role. -/
inductive Scope where
  | any
  | is (id : String)
  | hasRole (role : String)
  deriving Repr, DecidableEq

/-- Does the scope cover this entity? -/
def Scope.admits : Scope → Entity → Bool
  | Scope.any, _ => true
  | Scope.is id, e => e.id == id
  | Scope.hasRole role, e => e.roles.contains role

/-- Which actions a policy covers: all of them (a wildcard), or the ones it lists. -/
inductive ActionScope where
  | any
  | oneOf (actions : List String)
  deriving Repr, DecidableEq

/-- Does the scope cover this action? -/
def ActionScope.admits : ActionScope → String → Bool
  | ActionScope.any, _ => true
  | ActionScope.oneOf actions, a => actions.contains a

/-- A value a condition can compare: a literal, an attribute of the principal or of the resource,
an entry of the context, or the principal's identifier. -/
inductive Term where
  | lit (v : Val)
  | principalAttr (key : String)
  | resourceAttr (key : String)
  | context (key : String)
  | principalId
  deriving Repr, DecidableEq

/-- The value of a term in a request: `none` when the attribute is missing. -/
def Term.eval : Term → Request → Option Val
  | Term.lit v, _ => some v
  | Term.principalAttr key, r => lookup r.principal.attrs key
  | Term.resourceAttr key, r => lookup r.resource.attrs key
  | Term.context key, r => lookup r.context key
  | Term.principalId, r => some (Val.str r.principal.id)

/-- The `when` clause of a policy. -/
inductive Cond where
  | always
  | never
  | eq (a b : Term)
  | le (a b : Term)
  | has (key : String)
  | not (c : Cond)
  | and (c d : Cond)
  | or (c d : Cond)
  deriving Repr, DecidableEq

/-- Evaluate a condition. A comparison that meets a missing attribute is `false`, and so is `le`
on values that are not both numbers: the comparison fails closed. -/
def Cond.eval : Cond → Request → Bool
  | Cond.always, _ => true
  | Cond.never, _ => false
  | Cond.eq a b, r =>
    match a.eval r, b.eval r with
    | some x, some y => x == y
    | _, _ => false
  | Cond.le a b, r =>
    match a.eval r, b.eval r with
    | some (Val.num m), some (Val.num n) => decide (m ≤ n)
    | _, _ => false
  | Cond.has key, r => (lookup r.context key).isSome
  | Cond.not c, r => !(c.eval r)
  | Cond.and c d, r => c.eval r && d.eval r
  | Cond.or c d, r => c.eval r || d.eval r

/-- What a policy does when it applies. -/
inductive Effect where
  | permit
  | forbid
  deriving Repr, DecidableEq

/-- The answer to a request. -/
inductive Decision where
  | allow
  | deny
  deriving Repr, DecidableEq

/-- A policy: an identifier, its effect, the principals, actions and resources it covers, and its
condition. -/
structure Policy where
  id : String
  effect : Effect
  principal : Scope
  action : ActionScope
  resource : Scope
  cond : Cond
  deriving Repr, DecidableEq

/-- A policy applies to a request when its three scopes cover the request and its condition
holds. -/
def Policy.applies (p : Policy) (r : Request) : Bool :=
  p.principal.admits r.principal && p.action.admits r.action &&
    p.resource.admits r.resource && p.cond.eval r

/-- Does some policy of the pack, with effect `e`, apply to the request? -/
def anyMatch (e : Effect) (r : Request) : List Policy → Bool
  | [] => false
  | p :: ps => (p.effect == e && p.applies r) || anyMatch e r ps

/-- The engine: deny when some forbid applies; otherwise allow when some permit applies;
otherwise deny. -/
def authorize (ps : List Policy) (r : Request) : Decision :=
  if anyMatch Effect.forbid r ps then Decision.deny
  else if anyMatch Effect.permit r ps then Decision.allow
  else Decision.deny

/-! ## What the implementer writes -/

/-- The policies of `ps` the engine needs for a request whose action is `a`. -/
def slice (ps : List Policy) (a : String) : List Policy := sorry

/-! ## The first draft of the contract -/

/-- Every policy in the slice comes from the pack. -/
theorem slice_subset (ps : List Policy) (a : String) : ∀ p ∈ slice ps a, p ∈ ps := sorry

/-- Every policy in the slice covers the action. -/
theorem slice_relevant (ps : List Policy) (a : String) :
    ∀ p ∈ slice ps a, p.action.admits a = true := sorry

/-! ## Added: what the draft left out -/

/-- The slice gives every request the decision the whole pack gives it. -/
theorem authorize_slice (ps : List Policy) (r : Request) :
    authorize (slice ps r.action) r = authorize ps r := sorry

end SliceContract
