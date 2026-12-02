-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Optimizer
Policy-engine capstone, part 2: the optimizer. Before a pack is loaded, a compiler pass rewrites
it: it folds constants in every condition, drops policies that can never apply, and drops
repeated policies. You prove that the pass changes no decision, then write the statement a
condition simplifier must meet and prove it for this one. The file repeats the language of
part 1; your lemmas from part 1 are not visible here, so copy the ones you need into the
`helpers` region.
-/
namespace Optimizer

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

/-! ## The optimizer -/

/-- Is the term a literal? -/
def Term.isLit : Term → Bool
  | Term.lit _ => true
  | _ => false

/-- Is the condition one of the two constants? -/
def Cond.isConst : Cond → Bool
  | Cond.always => true
  | Cond.never => true
  | _ => false

/-- Is the condition a negation? -/
def Cond.isNot : Cond → Bool
  | Cond.not _ => true
  | _ => false

/-- The size of a condition: one for each constant, comparison and `has`, one for each
connective. -/
def Cond.size : Cond → Nat
  | Cond.not c => c.size + 1
  | Cond.and c d => c.size + d.size + 1
  | Cond.or c d => c.size + d.size + 1
  | _ => 1

/-- A condition is folded when no constant sits under a connective, no negation sits directly
on a negation, and no comparison has a literal on both sides. A constant alone, at the top, is
folded. -/
def Cond.folded : Cond → Bool
  | Cond.eq a b => !(a.isLit && b.isLit)
  | Cond.le a b => !(a.isLit && b.isLit)
  | Cond.not c => !c.isConst && !c.isNot && c.folded
  | Cond.and c d => !c.isConst && !d.isConst && c.folded && d.folded
  | Cond.or c d => !c.isConst && !d.isConst && c.folded && d.folded
  | _ => true

/-- Negation that folds constants and removes a double negation. -/
def mkNot : Cond → Cond
  | Cond.always => Cond.never
  | Cond.never => Cond.always
  | Cond.not c => c
  | c => Cond.not c

/-- Conjunction that folds constants. -/
def mkAnd : Cond → Cond → Cond
  | Cond.never, _ => Cond.never
  | _, Cond.never => Cond.never
  | Cond.always, d => d
  | c, Cond.always => c
  | c, d => Cond.and c d

/-- Disjunction that folds constants. -/
def mkOr : Cond → Cond → Cond
  | Cond.always, _ => Cond.always
  | _, Cond.always => Cond.always
  | Cond.never, d => d
  | c, Cond.never => c
  | c, d => Cond.or c d

/-- An equality between two literals is decided now; any other equality is kept. -/
def foldEq : Term → Term → Cond
  | Term.lit x, Term.lit y => if x = y then Cond.always else Cond.never
  | a, b => Cond.eq a b

/-- A comparison between two number literals is decided now, and one between two literals that
are not both numbers is `never`; any other comparison is kept. -/
def foldLe : Term → Term → Cond
  | Term.lit (Val.num m), Term.lit (Val.num n) => if m ≤ n then Cond.always else Cond.never
  | Term.lit _, Term.lit _ => Cond.never
  | a, b => Cond.le a b

/-- The condition simplifier: fold the comparisons, then rebuild every connective with the
folding constructors, from the leaves up. -/
def simplify : Cond → Cond
  | Cond.eq a b => foldEq a b
  | Cond.le a b =>
    match a, b with
    | Term.lit (Val.num m), Term.lit (Val.num n) => if m < n then Cond.always else Cond.never
    | _, _ => foldLe a b
  | Cond.not c => mkNot (simplify c)
  | Cond.and c d => mkAnd (simplify c) (simplify d)
  | Cond.or c d => mkOr (simplify c) (simplify d)
  | c => c

/-- Simplify one policy's condition. -/
def simplifyPolicy (p : Policy) : Policy := { p with cond := simplify p.cond }

/-- Drop every policy whose condition is `never`: it can never apply. -/
def prune : List Policy → List Policy
  | [] => []
  | p :: ps => if p.cond = Cond.never then prune ps else p :: prune ps

/-- Drop a policy when the same policy appears later in the pack. -/
def dedup : List Policy → List Policy
  | [] => []
  | p :: ps => if p ∈ ps then dedup ps else p :: dedup ps

/-- The compiler pass: simplify every condition, prune, then drop repeats. -/
def optimize (ps : List Policy) : List Policy := dedup (prune (ps.map simplifyPolicy))

/-! ## The statement a simplifier must meet -/

-- >>> GAP s1 (capstone): what a simplifier must do, for each condition and request as one pair
def spec (opt : Cond → Cond) : Prop :=
  ∀ x : Cond × Request,
    (opt x.1).eval x.2 = x.1.eval x.2 ∧ (opt x.1).folded = true ∧ (opt x.1).size ≤ x.1.size
-- <<< GAP s1

-- >>> GAP helpers (optional): your own lemmas, if you want them
theorem anyMatch_iff (e : Effect) (r : Request) (ps : List Policy) :
    anyMatch e r ps = true ↔ ∃ p ∈ ps, p.effect = e ∧ p.applies r = true := by
  induction ps with
  | nil => simp [anyMatch]
  | cons q qs ih => simp [anyMatch, ih]

theorem mkNot_eval (c : Cond) (r : Request) : (mkNot c).eval r = !(c.eval r) := by
  cases c <;> simp [mkNot, Cond.eval]

theorem mkAnd_eval (c d : Cond) (r : Request) :
    (mkAnd c d).eval r = (c.eval r && d.eval r) := by
  cases c <;> cases d <;> simp [mkAnd, Cond.eval]

theorem mkOr_eval (c d : Cond) (r : Request) :
    (mkOr c d).eval r = (c.eval r || d.eval r) := by
  cases c <;> cases d <;> simp [mkOr, Cond.eval]

theorem foldEq_eval (a b : Term) (r : Request) :
    (foldEq a b).eval r = (Cond.eq a b).eval r := by
  cases a <;> cases b <;> simp [foldEq, Cond.eval, Term.eval]
  rename_i x y
  by_cases h : x = y <;> simp [h, Cond.eval]

theorem foldLe_eval (a b : Term) (r : Request) :
    (foldLe a b).eval r = (Cond.le a b).eval r := by
  cases a <;> cases b <;> simp [foldLe, Cond.eval, Term.eval]
  rename_i x y
  cases x <;> cases y <;> simp [Cond.eval]
  rename_i m n
  by_cases h : m ≤ n <;> simp [h, Cond.eval]

theorem simplify_eval (c : Cond) (r : Request) : (simplify c).eval r = c.eval r := by
  induction c with
  | eq a b => exact foldEq_eval a b r
  | le a b => exact foldLe_eval a b r
  | not c ih => simp [simplify, mkNot_eval, Cond.eval, ih]
  | and c d ih1 ih2 => simp [simplify, mkAnd_eval, Cond.eval, ih1, ih2]
  | or c d ih1 ih2 => simp [simplify, mkOr_eval, Cond.eval, ih1, ih2]
  | _ => rfl

theorem anyMatch_map (e : Effect) (r : Request) (ps : List Policy) :
    anyMatch e r (ps.map simplifyPolicy) = anyMatch e r ps := by
  induction ps with
  | nil => rfl
  | cons q qs ih =>
    simp [anyMatch, ih, simplifyPolicy, Policy.applies, simplify_eval]

theorem anyMatch_prune (e : Effect) (r : Request) (ps : List Policy) :
    anyMatch e r (prune ps) = anyMatch e r ps := by
  induction ps with
  | nil => rfl
  | cons q qs ih =>
    by_cases h : q.cond = Cond.never
    · simp [prune, h, anyMatch, ih, Policy.applies, Cond.eval]
    · simp [prune, h, anyMatch, ih]

theorem mem_dedup (p : Policy) (ps : List Policy) : p ∈ dedup ps ↔ p ∈ ps := by
  induction ps with
  | nil => simp [dedup]
  | cons q qs ih =>
    by_cases h : q ∈ qs
    · simp [dedup, h, ih]
      intro hpq
      rw [hpq]
      exact h
    · simp [dedup, h, ih]
theorem anyMatch_congr (e : Effect) (r : Request) (ps qs : List Policy)
    (h : ∀ p, p ∈ ps ↔ p ∈ qs) : anyMatch e r ps = anyMatch e r qs := by
  by_cases h1 : anyMatch e r ps = true
  · obtain ⟨p, hp, he, ha⟩ := (anyMatch_iff e r ps).mp h1
    rw [h1, (anyMatch_iff e r qs).mpr ⟨p, (h p).mp hp, he, ha⟩]
  · by_cases h2 : anyMatch e r qs = true
    · obtain ⟨p, hp, he, ha⟩ := (anyMatch_iff e r qs).mp h2
      have hm := (anyMatch_iff e r ps).mpr ⟨p, (h p).mpr hp, he, ha⟩
      contradiction
    · simp at h1 h2
      rw [h1, h2]

theorem mkNot_folded (c : Cond) (h : c.folded = true) : (mkNot c).folded = true := by
  cases c <;> simp_all [mkNot, Cond.folded, Cond.isConst, Cond.isNot]

theorem mkAnd_folded (c d : Cond) (hc : c.folded = true) (hd : d.folded = true) :
    (mkAnd c d).folded = true := by
  cases c <;> cases d <;> simp_all [mkAnd, Cond.folded, Cond.isConst]

theorem mkOr_folded (c d : Cond) (hc : c.folded = true) (hd : d.folded = true) :
    (mkOr c d).folded = true := by
  cases c <;> cases d <;> simp_all [mkOr, Cond.folded, Cond.isConst]

theorem foldEq_folded (a b : Term) : (foldEq a b).folded = true := by
  cases a <;> cases b <;> simp [foldEq, Cond.folded, Term.isLit]
  rename_i x y
  by_cases h : x = y <;> simp [h, Cond.folded]

theorem foldLe_folded (a b : Term) : (foldLe a b).folded = true := by
  cases a <;> cases b <;> simp [foldLe, Cond.folded, Term.isLit]
  rename_i x y
  cases x <;> cases y <;> simp [Cond.folded]
  rename_i m n
  by_cases h : m ≤ n <;> simp [h, Cond.folded]

theorem simplify_folded (c : Cond) : (simplify c).folded = true := by
  induction c with
  | eq a b => exact foldEq_folded a b
  | le a b => exact foldLe_folded a b
  | not c ih => exact mkNot_folded _ ih
  | and c d ih1 ih2 => exact mkAnd_folded _ _ ih1 ih2
  | or c d ih1 ih2 => exact mkOr_folded _ _ ih1 ih2
  | _ => rfl

theorem mkNot_size (c : Cond) : (mkNot c).size ≤ c.size + 1 := by
  cases c <;> simp [mkNot, Cond.size] <;> omega

theorem mkAnd_size (c d : Cond) : (mkAnd c d).size ≤ c.size + d.size + 1 := by
  cases c <;> cases d <;> simp [mkAnd, Cond.size] <;> omega

theorem mkOr_size (c d : Cond) : (mkOr c d).size ≤ c.size + d.size + 1 := by
  cases c <;> cases d <;> simp [mkOr, Cond.size] <;> omega

theorem foldEq_size (a b : Term) : (foldEq a b).size ≤ 1 := by
  cases a <;> cases b <;> simp [foldEq, Cond.size]
  rename_i x y
  by_cases h : x = y <;> simp [h, Cond.size]

theorem foldLe_size (a b : Term) : (foldLe a b).size ≤ 1 := by
  cases a <;> cases b <;> simp [foldLe, Cond.size]
  rename_i x y
  cases x <;> cases y <;> simp [Cond.size]
  rename_i m n
  by_cases h : m ≤ n <;> simp [h, Cond.size]

theorem simplify_size (c : Cond) : (simplify c).size ≤ c.size := by
  induction c with
  | eq a b => exact foldEq_size a b
  | le a b => exact foldLe_size a b
  | not c ih =>
    have := mkNot_size (simplify c)
    simp only [simplify, Cond.size]
    omega
  | and c d ih1 ih2 =>
    have := mkAnd_size (simplify c) (simplify d)
    simp only [simplify, Cond.size]
    omega
  | or c d ih1 ih2 =>
    have := mkOr_size (simplify c) (simplify d)
    simp only [simplify, Cond.size]
    omega
  | _ => simp [simplify]
-- <<< GAP helpers

/-! ## Locked theorems -/

/-- The simplifier changes no condition's value, on any request. -/
theorem simplify_sound (c : Cond) (r : Request) : (simplify c).eval r = c.eval r := by
  -- >>> GAP g1 (capstone): induction on the condition
  exact simplify_eval c r
  -- <<< GAP g1

/-- The compiler pass changes no decision, for every pack and every request. -/
theorem optimize_equiv (ps : List Policy) (r : Request) :
    authorize (optimize ps) r = authorize ps r := by
  -- >>> GAP g2 (capstone): one step of the pass at a time
  have key : ∀ e, anyMatch e r (optimize ps) = anyMatch e r ps := by
    intro e
    rw [optimize, anyMatch_congr e r _ _ (fun p => mem_dedup p _), anyMatch_prune, anyMatch_map]
  simp [authorize, key]
  -- <<< GAP g2

/-- The simplifier meets your statement. -/
theorem spec_ref : spec simplify := by
  -- >>> GAP g3 (capstone): prove your statement for `simplify`
  intro x
  exact ⟨simplify_eval x.1 x.2, simplify_folded x.1, simplify_size x.1⟩
  -- <<< GAP g3

end Optimizer
