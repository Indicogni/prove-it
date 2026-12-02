-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Authz
Policy-engine capstone, part 1: the engine. A small authorization language in the style of
Cedar: policies permit or forbid an action, the engine denies by default, and a forbid that
applies overrides every permit. You prove the engine's three rules for every pack and every
request, then show that each rule rejects an engine a team could plausibly ship. `~` is read "is
a permutation of" and needs `open List`; the file opens it for you, after the definitions.
-/
namespace Authz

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

/-- The same pack after a merge moved the freeze to the front. -/
def mergedPack : List Policy := [riskFreeze, engRead, ownerWrite, adminAll, keepProtected]

/-! ## Three engines that are wrong -/

/-- Permit wins: allow when some permit applies, whatever the forbids say. -/
def permitWins (ps : List Policy) (r : Request) : Decision :=
  if anyMatch Effect.permit r ps then Decision.allow else Decision.deny

/-- Open by default: deny when some forbid applies, and allow everything else. -/
def openByDefault (ps : List Policy) (r : Request) : Decision :=
  if anyMatch Effect.forbid r ps then Decision.deny else Decision.allow

/-- First match, as in a firewall's rule list: the effect of the first policy that applies, and
deny when none applies. -/
def firstMatch : List Policy → Request → Decision
  | [], _ => Decision.deny
  | p :: ps, r =>
    if p.applies r then
      (match p.effect with
       | Effect.permit => Decision.allow
       | Effect.forbid => Decision.deny)
    else firstMatch ps r

open List

-- >>> GAP helpers (optional): your own lemmas, if you want them
/-- When no policy with effect `e` applies, `anyMatch` answers `false`. -/
theorem anyMatch_false (e : Effect) (r : Request) (ps : List Policy)
    (h : ∀ p ∈ ps, p.effect = e → p.applies r = false) : anyMatch e r ps = false := by
  induction ps with
  | nil => rfl
  | cons q qs ih =>
    have hq : q.effect = e → q.applies r = false := h q (by simp)
    have ht : anyMatch e r qs = false := ih (fun p hp => h p (by simp [hp]))
    by_cases he : q.effect = e
    · simp [anyMatch, he, hq he, ht]
    · simp [anyMatch, he, ht]
-- <<< GAP helpers

/-! ## Part 1: what `anyMatch` computes -/

/-- `anyMatch` answers `true` exactly when the pack holds a policy with that effect that
applies. -/
theorem anyMatch_iff (e : Effect) (r : Request) (ps : List Policy) :
    anyMatch e r ps = true ↔ ∃ p ∈ ps, p.effect = e ∧ p.applies r = true := by
  -- >>> GAP g1 (capstone): induction on the pack
  induction ps with
  | nil => simp [anyMatch]
  | cons q qs ih => simp [anyMatch, ih]
  -- <<< GAP g1

/-! ## Part 2: the engine's three rules -/

/-- Default deny: when no permit in the pack applies, the request is denied. -/
theorem default_deny (ps : List Policy) (r : Request)
    (h : ∀ p ∈ ps, p.effect = Effect.permit → p.applies r = false) :
    authorize ps r = Decision.deny := by
  -- >>> GAP g2 (capstone): what does `anyMatch Effect.permit r ps` return here?
  cases hp : anyMatch Effect.permit r ps with
  | false => simp [authorize, hp]
  | true =>
    obtain ⟨p, hmem, he, ha⟩ := (anyMatch_iff Effect.permit r ps).mp hp
    rw [h p hmem he] at ha
    contradiction
  -- <<< GAP g2

/-- Forbid overrides permit: one forbid that applies denies the request, whatever else the pack
says. -/
theorem forbid_wins (ps : List Policy) (r : Request) (p : Policy)
    (hp : p ∈ ps) (he : p.effect = Effect.forbid) (ha : p.applies r = true) :
    authorize ps r = Decision.deny := by
  -- >>> GAP g3 (capstone): what does `anyMatch Effect.forbid r ps` return here?
  have hf : anyMatch Effect.forbid r ps = true :=
    (anyMatch_iff Effect.forbid r ps).mpr ⟨p, hp, he, ha⟩
  simp [authorize, hf]
  -- <<< GAP g3

/-- A permit decides when nothing forbids: if some permit applies and no forbid applies, the
request is allowed. -/
theorem permit_allows (ps : List Policy) (r : Request)
    (hp : ∃ p ∈ ps, p.effect = Effect.permit ∧ p.applies r = true)
    (hf : ∀ p ∈ ps, p.effect = Effect.forbid → p.applies r = false) :
    authorize ps r = Decision.allow := by
  -- >>> GAP g4 (capstone): what does `anyMatch` return for each effect here?
  have h1 : anyMatch Effect.permit r ps = true := (anyMatch_iff Effect.permit r ps).mpr hp
  simp [authorize, h1, anyMatch_false Effect.forbid r ps hf]
  -- <<< GAP g4

/-- Only the policies in the pack matter, not their order or how often each appears: two packs
with the same members give the same decision on every request. -/
theorem authorize_congr (ps qs : List Policy) (r : Request) (h : ∀ p, p ∈ ps ↔ p ∈ qs) :
    authorize ps r = authorize qs r := by
  -- >>> GAP g5 (capstone): `anyMatch` gives the same answer on both packs, for each effect
  have key : ∀ e, anyMatch e r ps = anyMatch e r qs := by
    intro e
    by_cases h1 : anyMatch e r ps = true
    · obtain ⟨p, hp, he, ha⟩ := (anyMatch_iff e r ps).mp h1
      rw [h1, (anyMatch_iff e r qs).mpr ⟨p, (h p).mp hp, he, ha⟩]
    · by_cases h2 : anyMatch e r qs = true
      · obtain ⟨p, hp, he, ha⟩ := (anyMatch_iff e r qs).mp h2
        have hm := (anyMatch_iff e r ps).mpr ⟨p, (h p).mpr hp, he, ha⟩
        contradiction
      · simp at h1 h2
        rw [h1, h2]
  simp [authorize, key]
  -- <<< GAP g5

/-- Order independence: reordering the pack never changes a decision. -/
theorem authorize_perm (ps qs : List Policy) (r : Request) (h : ps ~ qs) :
    authorize ps r = authorize qs r := by
  -- >>> GAP g6 (capstone): reduce to `authorize_congr`, then induction on the proof `h`
  apply authorize_congr
  intro p
  induction h with
  | nil => exact Iff.intro (fun hm => hm) (fun hm => hm)
  | cons x _ ih => simp [ih]
  | swap x y l => grind
  | trans _ _ ih1 ih2 =>
    exact Iff.intro (fun hm => ih2.mp (ih1.mp hm)) (fun hm => ih1.mpr (ih2.mpr hm))
  -- <<< GAP g6

/-! ## Part 3: the rules on the team's pack -/

/-- Witness for `permit_allows`: the engine is not "deny everything". Alice may read her
repository. -/
theorem allow_witness : authorize pack aliceReadsWeb = Decision.allow := by
  apply permit_allows pack aliceReadsWeb
  · -- hp: a permit of the pack applies
    -- >>> GAP g7 (capstone): name a permit of the pack that applies to this request
    exact ⟨engRead, by decide, rfl, by decide⟩
    -- <<< GAP g7
  · -- hf: no forbid of the pack applies
    -- >>> GAP g8 (capstone): check every forbid of the pack
    decide
    -- <<< GAP g8

/-- Witness for `default_deny`: a caller with no role reads Alice's repository. -/
theorem deny_witness : authorize pack guestReadsWeb = Decision.deny := by
  apply default_deny pack guestReadsWeb
  -- >>> GAP g9 (capstone): no permit of the pack applies to this request
  decide
  -- <<< GAP g9

/-- Witness for `forbid_wins`: the administrator, whom `adminAll` permits everything, deletes a
protected repository. -/
theorem forbid_wins_witness : authorize pack rootDeletesBilling = Decision.deny := by
  apply forbid_wins pack rootDeletesBilling keepProtected
  · -- hp: the forbid is in the pack
    -- >>> GAP g10 (capstone): `keepProtected` is one of the pack's policies
    decide
    -- <<< GAP g10
  · -- he: it is a forbid
    -- >>> GAP g11 (capstone): the effect of `keepProtected`
    rfl
    -- <<< GAP g11
  · -- ha: it applies
    -- >>> GAP g12 (capstone): `keepProtected` applies to this request
    decide
    -- <<< GAP g12

/-- Witness for `authorize_perm`: the merge that moved the freeze to the front changed no
decision. -/
theorem perm_witness (r : Request) : authorize pack r = authorize mergedPack r := by
  apply authorize_perm
  -- >>> GAP g13 (capstone): `pack` and `mergedPack` hold the same policies in another order
  decide
  -- <<< GAP g13

/-- Witness for `authorize_congr`: a second team shipped the freeze again, and nothing
changed. -/
theorem dup_witness (r : Request) : authorize (pack ++ [riskFreeze]) r = authorize pack r := by
  apply authorize_congr
  -- >>> GAP g14 (capstone): the two packs have the same members
  intro p
  simp [pack]
  -- <<< GAP g14

/-! ## Part 4: what each rule rejects -/

/-- The permit-wins engine still denies by default. -/
theorem permitWins_default_deny (ps : List Policy) (r : Request)
    (h : ∀ p ∈ ps, p.effect = Effect.permit → p.applies r = false) :
    permitWins ps r = Decision.deny := by
  -- >>> GAP g15 (capstone): the same idea as `default_deny`
  simp [permitWins, anyMatch_false Effect.permit r ps h]
  -- <<< GAP g15

/-- "Forbid overrides permit" rejects the permit-wins engine. -/
theorem permitWins_killed :
    ¬ ∀ (ps : List Policy) (r : Request) (p : Policy),
      p ∈ ps → p.effect = Effect.forbid → p.applies r = true → permitWins ps r = Decision.deny := by
  -- >>> GAP g16 (capstone): one pack, one request and one forbid where permit-wins allows
  intro h
  have h1 := h pack rootDeletesBilling keepProtected (by decide) rfl (by decide)
  revert h1
  decide
  -- <<< GAP g16

/-- "Default deny" rejects the open-by-default engine. -/
theorem openByDefault_killed :
    ¬ ∀ (ps : List Policy) (r : Request),
      (∀ p ∈ ps, p.effect = Effect.permit → p.applies r = false) →
        openByDefault ps r = Decision.deny := by
  -- >>> GAP g17 (capstone): the smallest pack you can think of
  intro h
  have h1 := h [] aliceReadsWeb (by simp)
  simp [openByDefault, anyMatch] at h1
  -- <<< GAP g17

/-- The first-match engine still denies by default. -/
theorem firstMatch_default_deny (ps : List Policy) (r : Request)
    (h : ∀ p ∈ ps, p.effect = Effect.permit → p.applies r = false) :
    firstMatch ps r = Decision.deny := by
  -- >>> GAP g18 (capstone): induction on the pack; in the step, take the first policy apart
  induction ps with
  | nil => rfl
  | cons q qs ih =>
    have hq := h q (by simp)
    have ht : ∀ p ∈ qs, p.effect = Effect.permit → p.applies r = false := by
      intro p hp
      exact h p (by simp [hp])
    rcases q with ⟨id, _ | _, pr, ac, rs, c⟩
    · simp at hq
      simp [firstMatch, hq, ih ht]
    · simp [firstMatch, ih ht]
  -- <<< GAP g18

/-- "Order independence" rejects the first-match engine. -/
theorem firstMatch_killed :
    ¬ ∀ (ps qs : List Policy) (r : Request), ps ~ qs → firstMatch ps r = firstMatch qs r := by
  -- >>> GAP g19 (capstone): two orders of the same two policies, and one request
  intro h
  have h1 := h [adminAll, keepProtected] [keepProtected, adminAll] rootDeletesBilling
    (Perm.swap keepProtected adminAll [])
  revert h1
  decide
  -- <<< GAP g19

end Authz
