-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SliceSpec
Policy-engine capstone, part 4: the hand-off. The engine scans every policy on every call, so the
team wants a slice: the policies the engine needs for one action. A coding agent implemented the
first draft of the contract (`templates/CONTRACT.lean`); its `slice` is copied below, unchanged,
as `agentSlice`. You write the statement a slice must meet, prove it for the team's `slice`, and
show what the agent's slice does to a real request. The file repeats the language of part 1; your
lemmas from part 1 are not visible here, so copy the ones you need into the `helpers` region.
-/
namespace SliceSpec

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

/-! ## A policy pack for a code-hosting API -/

/-- Engineers may read and clone every repository. -/
def engRead : Policy :=
  { id := "eng-read", effect := Effect.permit, principal := Scope.hasRole "eng",
    action := ActionScope.oneOf ["repo:read", "repo:clone"], resource := Scope.any,
    cond := Cond.always }

/-- A repository's owner may push to it and delete it. -/
def ownerWrite : Policy :=
  { id := "owner-write", effect := Effect.permit, principal := Scope.any,
    action := ActionScope.oneOf ["repo:push", "repo:delete"], resource := Scope.any,
    cond := Cond.eq Term.principalId (Term.resourceAttr "owner") }

/-- Administrators may do anything. -/
def adminAll : Policy :=
  { id := "admin-all", effect := Effect.permit, principal := Scope.hasRole "admin",
    action := ActionScope.any, resource := Scope.any, cond := Cond.always }

/-- Nobody deletes a repository marked protected. -/
def keepProtected : Policy :=
  { id := "keep-protected", effect := Effect.forbid, principal := Scope.any,
    action := ActionScope.oneOf ["repo:delete"], resource := Scope.any,
    cond := Cond.eq (Term.resourceAttr "protected") (Term.lit (Val.flag true)) }

/-- Every call from a session whose risk score is not at most 70 is refused. A session with no
risk score fails the comparison, so the freeze refuses it too. -/
def riskFreeze : Policy :=
  { id := "risk-freeze", effect := Effect.forbid, principal := Scope.any,
    action := ActionScope.any, resource := Scope.any,
    cond := Cond.not (Cond.le (Term.context "risk") (Term.lit (Val.num 70))) }

/-- The pack, in the order the teams wrote it. -/
def pack : List Policy := [engRead, ownerWrite, adminAll, keepProtected, riskFreeze]

/-- An engineer. -/
def alice : Entity := { id := "alice", roles := ["eng"], attrs := [] }

/-- An administrator. -/
def root : Entity := { id := "root", roles := ["admin"], attrs := [] }

/-- A caller with no role. -/
def guest : Entity := { id := "guest", roles := [], attrs := [] }

/-- A repository Alice owns. -/
def webRepo : Entity :=
  { id := "acme/web", roles := [],
    attrs := [("owner", Val.str "alice"), ("protected", Val.flag false)] }

/-- A protected repository Bob owns. -/
def billingRepo : Entity :=
  { id := "acme/billing", roles := [],
    attrs := [("owner", Val.str "bob"), ("protected", Val.flag true)] }

/-- A calm session: a second factor was used, and the risk score is 12. -/
def calm : List (String × Val) := [("mfa", Val.flag true), ("risk", Val.num 12)]

/-- Alice reads her repository from a calm session. -/
def aliceReadsWeb : Request :=
  { principal := alice, action := "repo:read", resource := webRepo, context := calm }

/-- The administrator deletes the protected repository from a calm session. -/
def rootDeletesBilling : Request :=
  { principal := root, action := "repo:delete", resource := billingRepo, context := calm }

/-- A caller with no role reads Alice's repository from a calm session. -/
def guestReadsWeb : Request :=
  { principal := guest, action := "repo:read", resource := webRepo, context := calm }

/-! ## Two slices -/

/-- The team's slice: keep the policies whose action scope covers `a`. -/
def slice : List Policy → String → List Policy
  | [], _ =>
    [{ id := "placeholder", effect := Effect.forbid, principal := Scope.any,
       action := ActionScope.any, resource := Scope.any, cond := Cond.never }]
  | p :: ps, a => if p.action.admits a then p :: slice ps a else slice ps a

/-- From the agent's reply, unchanged: the action names a scope lists, the keys of its index. -/
def ActionScope.names : ActionScope → List String
  | ActionScope.any => []
  | ActionScope.oneOf actions => actions

/-- From the agent's reply, unchanged except for its name (`slice` there): the policies indexed
under action `a`. -/
def agentSlice (ps : List Policy) (a : String) : List Policy :=
  match ps with
  | [] => []
  | p :: rest => if p.action.names.contains a then p :: agentSlice rest a else agentSlice rest a

/-! ## The statement a slice must meet -/

-- >>> GAP s1 (capstone): what a slice must do, for each pack and request as one pair
def SliceOk (sl : List Policy → String → List Policy) : Prop :=
  ∀ x : List Policy × Request,
    authorize (sl x.1 x.2.action) x.2 = authorize x.1 x.2 ∧
    ∀ p ∈ sl x.1 x.2.action, p ∈ x.1 ∧ p.action.admits x.2.action = true
-- <<< GAP s1

-- >>> GAP helpers (optional): your own lemmas, if you want them
theorem mem_slice (p : Policy) (ps : List Policy) (a : String) :
    p ∈ slice ps a ↔ p ∈ ps ∧ p.action.admits a = true := by
  induction ps with
  | nil => simp [slice]
  | cons q qs ih =>
    by_cases h : q.action.admits a = true
    · simp [slice, h, ih]
      constructor
      · intro hp
        rcases hp with hp | ⟨hp, ha⟩
        · subst hp
          exact ⟨Or.inl rfl, h⟩
        · exact ⟨Or.inr hp, ha⟩
      · intro hp
        rcases hp with ⟨hp | hp, ha⟩
        · exact Or.inl hp
        · exact Or.inr ⟨hp, ha⟩
    · simp [slice, h, ih]
      intro ha hp
      subst hp
      contradiction

theorem anyMatch_slice (e : Effect) (r : Request) (ps : List Policy) :
    anyMatch e r (slice ps r.action) = anyMatch e r ps := by
  induction ps with
  | nil => rfl
  | cons q qs ih =>
    by_cases h : q.action.admits r.action = true
    · simp [slice, h, anyMatch, ih]
    · have hq : q.applies r = false := by simp [Policy.applies, h]
      simp [slice, h, anyMatch, ih, hq]
-- <<< GAP helpers

/-! ## Locked theorems -/

/-- The team's slice meets your statement. -/
theorem sliceOk_ref : SliceOk slice := by
  -- >>> GAP g1 (capstone): prove your statement for `slice`
  intro x
  constructor
  · simp [authorize, anyMatch_slice]
  · intro p hp
    exact (mem_slice p x.1 x.2.action).mp hp
  -- <<< GAP g1

/-- The agent's slice meets the first draft: every policy it keeps comes from the pack and covers
the action. -/
theorem agentSlice_sound (ps : List Policy) (a : String) :
    ∀ p ∈ agentSlice ps a, p ∈ ps ∧ p.action.admits a = true := by
  -- >>> GAP g2 (capstone): induction on the pack, as the agent did for each half
  induction ps with
  | nil => simp [agentSlice]
  | cons q qs ih =>
    intro p hp
    by_cases h : a ∈ q.action.names
    · simp [agentSlice, h] at hp
      rcases hp with hp | hp
      · rw [hp]
        constructor
        · simp
        · rcases q with ⟨id, eff, pr, ac, rs, c⟩
          cases ac with
          | any => simp [ActionScope.names] at h
          | oneOf acts => simpa [ActionScope.admits, ActionScope.names] using h
      · have hq := ih p hp
        exact ⟨by simp [hq.1], hq.2⟩
    · simp [agentSlice, h] at hp
      have hq := ih p hp
      exact ⟨by simp [hq.1], hq.2⟩
  -- <<< GAP g2

/-- On the team's pack, the agent's slice turns a denied request into an allowed one. -/
theorem agentSlice_flips :
    ∃ r : Request,
      authorize pack r = Decision.deny ∧
        authorize (agentSlice pack r.action) r = Decision.allow := by
  -- >>> GAP g3 (capstone): find the request first, then let Lean compute both decisions
  exact ⟨{ aliceReadsWeb with context := [("mfa", Val.flag true), ("risk", Val.num 95)] },
    by decide, by decide⟩
  -- <<< GAP g3

end SliceSpec
