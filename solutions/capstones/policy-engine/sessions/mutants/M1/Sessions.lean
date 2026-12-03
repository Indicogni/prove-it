-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Sessions
Policy-engine capstone, part 3: sessions and revocation. The engine of part 1 sits behind a
gateway that keeps track of sessions: a caller logs in and gets a session token, logs out, or
has the session revoked by an administrator. The gateway asks the engine only for calls on an
active session. The safety property is that a revoked session is never active, so a call on it
is denied whatever the pack says. It holds on every reachable state, and it is not inductive:
you find a counterexample to induction, write the invariant that is, and prove safety with it
(lesson 26-03). A gateway that lets an administrator revoke a token before it is issued is
unsafe, and you show the run that proves it. The file repeats the language of part 1.
-/
namespace Sessions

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

/-! ## The gateway -/

/-- What the gateway knows about sessions: every token it has handed out, the sessions that may
make calls now, and the sessions an administrator revoked. -/
structure Gate where
  issued : List String
  active : List String
  revoked : List String
  deriving Repr, DecidableEq

/-- The gateway when it starts: no session at all. -/
def Gate.start : Gate := { issued := [], active := [], revoked := [] }

/-- What can happen to a session. -/
inductive Event where
  | login (s : String)
  | logout (s : String)
  | revoke (s : String)
  deriving Repr, DecidableEq

/-- One step: in state `g`, the event can happen and leads to the third state. A login hands out
a token the gateway has never handed out before. A logout ends a session. An administrator
revokes a token the gateway has handed out: the session ends and the token goes on the revoked
list. -/
inductive Step : Gate → Event → Gate → Prop where
  | login (g : Gate) (s : String) (fresh : s ∉ g.issued) :
      Step g (Event.login s) { g with issued := s :: g.issued, active := s :: g.active }
  | logout (g : Gate) (s : String) :
      Step g (Event.logout s) { g with active := g.active.filter (fun t => t != s) }
  | revoke (g : Gate) (s : String) (known : s ∈ g.issued) :
      Step g (Event.revoke s)
        { g with active := g.active.filter (fun t => t != s), revoked := s :: g.revoked }

/-- The same steps, except that an administrator may revoke any token, issued or not: the
console of an older release, which let a team block a token before it was handed out. -/
inductive SloppyStep : Gate → Event → Gate → Prop where
  | login (g : Gate) (s : String) (fresh : s ∉ g.issued) :
      SloppyStep g (Event.login s) { g with issued := s :: g.issued, active := s :: g.active }
  | logout (g : Gate) (s : String) :
      SloppyStep g (Event.logout s) { g with active := g.active.filter (fun t => t != s) }
  | revoke (g : Gate) (s : String) :
      SloppyStep g (Event.revoke s)
        { g with active := g.active.filter (fun t => t != s), revoked := s :: g.revoked }

/-- The states some run of the steps `next` reaches from `Gate.start`. -/
inductive Reach (next : Gate → Event → Gate → Prop) : Gate → Prop where
  | start : Reach next Gate.start
  | step (g h : Gate) (e : Event) (hg : Reach next g) (he : next g e h) : Reach next h

/-- The states the gateway reaches. -/
def Reachable (g : Gate) : Prop := Reach Step g

/-- Safety: no revoked session is active. -/
def Safe (g : Gate) : Prop := ∀ s, s ∈ g.revoked → s ∉ g.active

/-- The gateway's answer to a call on the session `session`: deny when the session is not active,
otherwise what the engine decides. -/
def serve (g : Gate) (ps : List Policy) (session : String) (r : Request) : Decision :=
  if session ∈ g.active then authorize ps r else Decision.deny

/-! ## A pack, a request and a run -/

/-- Engineers may read and clone every repository. -/
def engRead : Policy :=
  { id := "eng-read", effect := Effect.permit, principal := Scope.hasRole "eng",
    action := ActionScope.oneOf ["repo:read", "repo:clone"], resource := Scope.any,
    cond := Cond.always }

/-- A pack with that one policy. -/
def pack : List Policy := [engRead]

/-- Alice, an engineer, reads a repository. -/
def aliceReads : Request :=
  { principal := { id := "alice", roles := ["eng"], attrs := [] }, action := "repo:read",
    resource := { id := "acme/web", roles := [], attrs := [] }, context := [] }

/-- After Alice logs in with the token `"t1"`. -/
def afterLogin : Gate := { issued := ["t1"], active := ["t1"], revoked := [] }

/-- After an administrator then revokes `"t1"`. -/
def afterRevoke : Gate := { issued := ["t1"], active := [], revoked := ["t1"] }

-- >>> GAP s1 (capstone): a statement about the gateway's three lists that every step keeps and that gives `Safe`
def Inv (g : Gate) : Prop :=
  Reachable g
-- <<< GAP s1

-- >>> GAP helpers (optional): your own lemmas, if you want them
theorem strong (g : Gate) (hg : Reachable g) : Safe g ∧ ∀ s, s ∈ g.revoked → s ∈ g.issued := by
  induction hg with
  | start =>
    constructor
    · intro s hs
      simp [Gate.start] at hs
    · intro s hs
      simp [Gate.start] at hs
  | step g h e _ he ih =>
    obtain ⟨hsafe, hknown⟩ := ih
    cases he with
    | login s fresh =>
      constructor
      · intro t ht hact
        simp at ht hact
        rcases hact with rfl | hact
        · exact fresh (hknown t ht)
        · exact hsafe t ht hact
      · intro t ht
        simp at ht ⊢
        exact Or.inr (hknown t ht)
    | logout s =>
      constructor
      · intro t ht hact
        simp at ht hact
        exact hsafe t ht hact.1
      · intro t ht
        exact hknown t ht
    | revoke s known =>
      constructor
      · intro t ht hact
        simp at ht hact
        rcases ht with rfl | ht
        · exact hact.2 rfl
        · exact hsafe t ht hact.1
      · intro t ht
        simp at ht
        rcases ht with rfl | ht
        · exact known
        · exact hknown t ht
-- <<< GAP helpers

/-! ## Part 1: safety is not inductive -/

/-- Some state is safe, and one step from it is not: `Safe` alone is not kept by every step. -/
theorem safe_not_inductive :
    ¬ ∀ (g h : Gate) (e : Event), Safe g → Step g e h → Safe h := by
  -- >>> GAP g1 (capstone): a counterexample to induction, a safe state no run reaches
  intro hind
  have hs : Safe { issued := [], active := [], revoked := ["t"] } := by
    intro s _ hs
    simp at hs
  have h1 := hind { issued := [], active := [], revoked := ["t"] }
    { issued := ["t"], active := ["t"], revoked := ["t"] } (Event.login "t") hs
    (Step.login { issued := [], active := [], revoked := ["t"] } "t" (by simp))
  exact h1 "t" (by simp) (by simp)
  -- <<< GAP g1

/-! ## Part 2: the inductive invariant -/

/-- The gateway starts in a state that satisfies the invariant. -/
theorem inv_start : Inv Gate.start := by
  -- >>> GAP g2 (capstone): every list is empty
  exact Reach.start
  -- <<< GAP g2

/-- Every step keeps the invariant. -/
theorem inv_step (g h : Gate) (e : Event) (hi : Inv g) (he : Step g e h) : Inv h := by
  -- >>> GAP g3 (capstone): one case per step
  exact Reach.step g h e hi he
  -- <<< GAP g3

/-- Witness for `inv_step`: the login of `"t1"` from the start. -/
theorem inv_step_witness : Inv afterLogin := by
  apply inv_step Gate.start afterLogin (Event.login "t1")
  · -- hi: the start satisfies the invariant
    -- >>> GAP g4 (capstone): one theorem of this file
    exact inv_start
    -- <<< GAP g4
  · -- he: the login is a step
    -- >>> GAP g5 (capstone): the step, with the proof that `"t1"` is fresh
    exact Step.login Gate.start "t1" (by simp [Gate.start])
    -- <<< GAP g5

/-- The invariant gives safety. -/
theorem inv_safe (g : Gate) (hi : Inv g) : Safe g := by
  -- >>> GAP g6 (capstone): one half of the invariant
  exact (strong g hi).1
  -- <<< GAP g6

/-- Witness for `inv_safe`: the state after the login. -/
theorem inv_safe_witness : Safe afterLogin := by
  apply inv_safe afterLogin
  -- >>> GAP g7 (capstone): a witness above
  exact inv_step_witness
  -- <<< GAP g7

/-! ## Part 3: safety, and what it means for a call -/

/-- Every state the gateway reaches is safe. -/
theorem safety (g : Gate) (hg : Reachable g) : Safe g := by
  -- >>> GAP g8 (capstone): the invariant holds on every reachable state, by induction on `hg`
  apply inv_safe
  induction hg with
  | start => exact inv_start
  | step g h e _ he ih => exact inv_step g h e ih he
  -- <<< GAP g8

/-- Witness for `safety`: the state after the login and the revocation. -/
theorem safety_witness : Safe afterRevoke := by
  apply safety afterRevoke
  -- >>> GAP g9 (capstone): the run from the start: a login, then a revocation
  exact Reach.step afterLogin afterRevoke (Event.revoke "t1")
    (Reach.step Gate.start afterLogin (Event.login "t1") Reach.start
      (Step.login Gate.start "t1" (by simp [Gate.start])))
    (Step.revoke afterLogin "t1" (by simp [afterLogin]))
  -- <<< GAP g9

/-- In every state the gateway reaches, a call on a revoked session is denied, whatever the pack
and the request. -/
theorem revoked_denied (g : Gate) (ps : List Policy) (s : String) (r : Request)
    (hg : Reachable g) (hs : s ∈ g.revoked) : serve g ps s r = Decision.deny := by
  -- >>> GAP g10 (capstone): `safety`, then the definition of `serve`
  have hnot := safety g hg s hs
  simp [serve, hnot]
  -- <<< GAP g10

/-- Witness for `revoked_denied`: Alice's read on her revoked session. The pack allows it. -/
theorem revoked_denied_witness : serve afterRevoke pack "t1" aliceReads = Decision.deny := by
  apply revoked_denied afterRevoke pack "t1" aliceReads
  · -- hg: the state is reachable
    -- >>> GAP g11 (capstone): the same run as in `safety_witness`
    exact Reach.step afterLogin afterRevoke (Event.revoke "t1")
      (Reach.step Gate.start afterLogin (Event.login "t1") Reach.start
        (Step.login Gate.start "t1" (by simp [Gate.start])))
      (Step.revoke afterLogin "t1" (by simp [afterLogin]))
    -- <<< GAP g11
  · -- hs: the session is revoked
    -- >>> GAP g12 (capstone): look at the list
    simp [afterRevoke]
    -- <<< GAP g12

/-! ## Part 4: the console that revoked too early -/

/-- With the older console, some reachable state is not safe. -/
theorem sloppy_unsafe : ¬ ∀ g, Reach SloppyStep g → Safe g := by
  -- >>> GAP g13 (capstone): a run of two events, then the session that is both revoked and active
  intro h
  have hr : Reach SloppyStep { issued := ["t"], active := ["t"], revoked := ["t"] } :=
    Reach.step { issued := [], active := [], revoked := ["t"] }
      { issued := ["t"], active := ["t"], revoked := ["t"] } (Event.login "t")
      (Reach.step Gate.start { issued := [], active := [], revoked := ["t"] } (Event.revoke "t")
        Reach.start (SloppyStep.revoke Gate.start "t"))
      (SloppyStep.login { issued := [], active := [], revoked := ["t"] } "t" (by simp))
  exact h _ hr "t" (by simp) (by simp)
  -- <<< GAP g13

end Sessions
