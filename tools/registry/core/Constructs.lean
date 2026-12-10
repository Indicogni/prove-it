-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Std.Data.HashMap
import Lean
/-!
# Constructs
Registry demos for generated/constructs.core.json (AUTHORING 3.7 rule 4). Each `-- @entry <id>`
region uses one construct on the pinned toolchain; `./prove dev constructs` confirms the entry's
syntax kind inside its region and that each listed constant exists.
-/
namespace Constructs

-- @entry and
example (p q : Prop) : Prop := p ∧ q

-- @entry arrow
example (p q : Prop) : Prop := p → q

-- @entry forall
example : Prop := ∀ n : Nat, n = n

-- @entry exists
example : Prop := ∃ n : Nat, n = 0

-- @entry not
example (p : Prop) : Prop := ¬p

-- @entry eval
#eval 2 + 2

-- @entry namespace
namespace Demo
end Demo

-- @entry end
namespace Demo2
end Demo2

-- @entry Nat
#check (3 : Nat)

-- @entry Int
#check (-3 : Int)

-- @entry Bool
#check true

-- @entry String
#check "text"

-- @entry check
#check Nat.add

-- @entry type-ascription
#check (2 : Int)

-- @entry div
#eval 7 / 2

-- @entry sub
#eval 2 - 7

-- @entry def
def three : Nat := 3

-- @entry fun
#check fun (x : Nat) => x + 1

-- @entry app
#eval Nat.add 2 3

-- @entry ite
#eval if 2 < 3 then 1 else 0

-- @entry cdot-fun
#eval (· + 1) 2

-- @entry implicit-binder
def myId {α : Type} (a : α) : α := a

-- @entry explicit
#check @List.length

-- @entry named-arg
#check List.length (α := Nat)

-- @entry set-option
set_option pp.all false

-- @entry guard
#guard 2 + 2 == 4

-- @entry example
example : 2 + 2 = 4 := rfl

-- @entry theorem
theorem two_two : 2 + 2 = 4 := rfl

-- @entry by
example : True := by trivial

-- @entry anonymous-ctor
example (p q : Prop) (hp : p) (hq : q) : p ∧ q := ⟨hp, hq⟩

-- @entry proj-1
example (p q : Prop) (h : p ∧ q) : p := h.1

-- @entry proj-2
example (p q : Prop) (h : p ∧ q) : q := h.2

-- @entry h-proj-1
example (p q : Prop) (h : p ∧ q) : p := h.1

-- @entry h-proj-2
example (p q : Prop) (h : p ∧ q) : q := h.2

-- @entry prop
#check (True : Prop)

-- @entry eq
example : Prop := 1 = 1

-- @entry beq
#eval 1 == 1

-- @entry And
#check @And

-- @entry fun-proof
example (p : Prop) : p → p := fun h => h

-- @entry and-ctor
example (p q : Prop) (hp : p) (hq : q) : p ∧ q := ⟨hp, hq⟩

-- @entry sorry-term
example (p : Prop) : p := sorry

-- @entry hole
example : (1 : Nat) = 1 := @rfl _ 1

-- @entry print-axioms
#print axioms Nat.add_comm

-- @entry dvd
example : Prop := 3 ∣ 6

-- @entry Nat.dvd_refl
#check @Nat.dvd_refl

-- @entry Nat.dvd_trans
#check @Nat.dvd_trans

-- @entry print
#print Nat.add

-- @entry show-from
example (p : Prop) (hp : p) : p := show p from hp

-- @entry And.intro
#check @And.intro

-- @entry or
example (p q : Prop) : Prop := p ∨ q

-- @entry Or.inl
#check @Or.inl

-- @entry Or.inr
#check @Or.inr

-- @entry False
#check False

-- @entry absurd
#check @absurd

-- @entry nomatch
example (h : False) : 1 = 2 := nomatch h

-- @entry False.elim
#check @False.elim

-- @entry iff
example (p q : Prop) : Prop := p ↔ q

-- @entry Iff.mp
#check @Iff.mp

-- @entry Iff.mpr
#check @Iff.mpr

-- @entry Iff.intro
#check @Iff.intro

-- @entry Classical.em
#check @Classical.em

-- @entry Classical.byContradiction
#check @Classical.byContradiction

-- @entry mt
#check @mt

-- @entry match
example (n : Nat) : Nat := match n with
  | 0 => 1
  | _ => 2

-- @entry compose
example (f g : Nat → Nat) : Nat → Nat := f ∘ g

-- @entry pipe
example (f : Nat → Nat) : Nat := 3 |> f

-- @entry cdot-dot
example : Nat → Nat := (· + 1)

-- @entry open
open Nat in
example : Nat := succ 0

-- @entry protected
protected theorem protectedDemo : True := trivial

-- @entry section
section SectionDemo
end SectionDemo

-- @entry variable
section
variable (x : Nat)
example : x = x := rfl
end

-- @entry let-term
example : Nat := let x := 2; x + x

-- Registered for chapters 01, 02 and 06 to 12 (DECISIONS/open-01-construct-rows.md, open-02-registry.md)

-- @entry plus
namespace Rplus
#eval 1 + 2
end Rplus

-- @entry times
namespace Rtimes
#eval 2 * 3
end Rtimes

-- @entry neg
namespace Rneg
#eval (-3 : Int)
end Rneg

-- @entry mod
namespace Rmod
#eval 7 % 2
end Rmod

-- @entry lt
namespace Rlt
example : 1 < 2 := by decide
end Rlt

-- @entry le
namespace Rle
example : 1 ≤ 2 := by decide
end Rle

-- @entry gt
namespace Rgt
example : 2 > 1 := by decide
end Rgt

-- @entry ge
namespace Rge
example : 2 ≥ 1 := by decide
end Rge

-- @entry str-lit
namespace Rstr_lit
#eval "hello"
end Rstr_lit

-- @entry Bool.true
namespace RBool_true
#check @Bool.true
end RBool_true

-- @entry Bool.false
namespace RBool_false
#check @Bool.false
end RBool_false

-- @entry band
namespace Rband
#eval true && false
end Rband

-- @entry bor
namespace Rbor
#eval true || false
end Rbor

-- @entry bnot
namespace Rbnot
#eval !true
end Rbnot

-- @entry bne
namespace Rbne
#eval 1 != 2
end Rbne

-- @entry rfl-term
namespace Rrfl_term
example : 2 + 2 = 4 := rfl
end Rrfl_term

-- @entry open-in
namespace Ropen_in
open Nat in
#check succ
end Ropen_in

-- @entry export
namespace Rexport
namespace ExportDemo
def one : Nat := 1
end ExportDemo
export ExportDemo (one)
end Rexport

-- @entry structure
namespace Rstructure
structure Pt where
  x : Nat
  y : Nat
end Rstructure

-- @entry structure-tk
namespace Rstructure_tk
structure Pt where
  x : Nat
  y : Nat
end Rstructure_tk

-- @entry struct-fields
namespace Rstruct_fields
structure Pt where
  x : Nat
  y : Nat
end Rstruct_fields

-- @entry struct-field
namespace Rstruct_field
structure Pt where
  x : Nat
  y : Nat
end Rstruct_field

-- @entry struct-inst
namespace Rstruct_inst
structure Pt2 where
  x : Nat
  y : Nat
def pt2 : Pt2 := { x := 1, y := 2 }
end Rstruct_inst

-- @entry struct-inst-field
namespace Rstruct_inst_field
structure Pt2 where
  x : Nat
  y : Nat
def pt2 : Pt2 := { x := 1, y := 2 }
end Rstruct_inst_field

-- @entry struct-inst-field-def
namespace Rstruct_inst_field_def
structure Pt2 where
  x : Nat
  y : Nat
def pt2 : Pt2 := { x := 1, y := 2 }
end Rstruct_inst_field_def

-- @entry struct-inst-fields
namespace Rstruct_inst_fields
structure Pt2 where
  x : Nat
  y : Nat
def pt2 : Pt2 := { x := 1, y := 2 }
end Rstruct_inst_fields

-- @entry struct-inst-lval
namespace Rstruct_inst_lval
structure Pt2 where
  x : Nat
  y : Nat
def pt2 : Pt2 := { x := 1, y := 2 }
end Rstruct_inst_lval

-- @entry struct-inst-ellipsis
namespace Rstruct_inst_ellipsis
structure Pt2 where
  x : Nat
  y : Nat
def pt2 : Pt2 := { x := 1, y := 2 }
end Rstruct_inst_ellipsis

-- @entry prod
namespace Rprod
def PairT : Type := Nat × Nat
end Rprod

-- @entry tuple
namespace Rtuple
#eval (1, 2)
end Rtuple

-- @entry inductive
namespace Rinductive
inductive Light where
  | red
  | green
end Rinductive

-- @entry Option
namespace ROption
#check @Option
end ROption

-- @entry Option.none
namespace ROption_none
#check @Option.none
end ROption_none

-- @entry Option.some
namespace ROption_some
#check @Option.some
end ROption_some

-- @entry List
namespace RList
#check @List
end RList

-- @entry List.nil
namespace RList_nil
#check @List.nil
end RList_nil

-- @entry List.cons
namespace RList_cons
#check @List.cons
end RList_cons

-- @entry Nat.zero
namespace RNat_zero
#check @Nat.zero
end RNat_zero

-- @entry Nat.succ
namespace RNat_succ
#check @Nat.succ
end RNat_succ

-- @entry list-lit
namespace Rlist_lit
#eval [1, 2, 3]
end Rlist_lit

-- @entry cons
namespace Rcons
#eval 1 :: [2, 3]
end Rcons

-- @entry append
namespace Rappend
#eval [1] ++ [2]
end Rappend

-- @entry mutual
namespace Rmutual
mutual
  def isEven : Nat → Bool
    | 0 => true
    | n + 1 => isOdd n
  def isOdd : Nat → Bool
    | 0 => false
    | n + 1 => isEven n
end
end Rmutual

-- @entry List.length
namespace RList_length
#check @List.length
end RList_length

-- @entry List.map
namespace RList_map
#check @List.map
end RList_map

-- @entry dot-ctor
namespace Rdot_ctor
inductive Dir where
  | up
  | down
def flip : Dir → Dir
  | .up => .down
  | .down => .up
end Rdot_ctor

-- @entry class-tk
namespace Rclass_tk
class Size (α : Type) where
  size : α → Nat
end Rclass_tk

-- @entry instance
namespace Rinstance
class Size (α : Type) where
  size : α → Nat
instance : Size Nat where
  size n := n
end Rinstance

-- @entry instance-where
namespace Rinstance_where
class Size (α : Type) where
  size : α → Nat
instance : Size Nat where
  size n := n
end Rinstance_where

-- @entry deriving
namespace Rderiving
structure Dv where
  a : Nat
  deriving Repr, BEq, DecidableEq, Hashable
end Rderiving

-- @entry deriving-class
namespace Rderiving_class
structure Dv where
  a : Nat
  deriving Repr, BEq, DecidableEq, Hashable
end Rderiving_class

-- @entry inst-binder
namespace Rinst_binder
def twice {α : Type} [Add α] (x : α) : α := x + x
end Rinst_binder

-- @entry synth
namespace Rsynth
#synth Add Nat
end Rsynth

-- @entry OfNat
namespace ROfNat
#check @OfNat
end ROfNat

-- @entry do
namespace Rdo
def stepD : Id Nat := do
  let x ← pure 1
  let y := x + 1
  if y > 1 then
    return y
  return 0
end Rdo

-- @entry do-seq-indent
namespace Rdo_seq_indent
def stepD : Id Nat := do
  let x ← pure 1
  let y := x + 1
  if y > 1 then
    return y
  return 0
end Rdo_seq_indent

-- @entry do-seq-item
namespace Rdo_seq_item
def stepD : Id Nat := do
  let x ← pure 1
  let y := x + 1
  if y > 1 then
    return y
  return 0
end Rdo_seq_item

-- @entry do-expr
namespace Rdo_expr
def stepD : Id Nat := do
  let x ← pure 1
  let y := x + 1
  if y > 1 then
    return y
  return 0
end Rdo_expr

-- @entry do-let
namespace Rdo_let
def stepD : Id Nat := do
  let x ← pure 1
  let y := x + 1
  if y > 1 then
    return y
  return 0
end Rdo_let

-- @entry do-if
namespace Rdo_if
def stepD : Id Nat := do
  let x ← pure 1
  let y := x + 1
  if y > 1 then
    return y
  return 0
end Rdo_if

-- @entry do-if-prop
namespace Rdo_if_prop
def stepD : Id Nat := do
  let x ← pure 1
  let y := x + 1
  if y > 1 then
    return y
  return 0
end Rdo_if_prop

-- @entry do-let-arrow
namespace Rdo_let_arrow
def stepD : Id Nat := do
  let x ← pure 1
  let y := x + 1
  if y > 1 then
    return y
  return 0
end Rdo_let_arrow

-- @entry do-id-decl
namespace Rdo_id_decl
def stepD : Id Nat := do
  let x ← pure 1
  let y := x + 1
  if y > 1 then
    return y
  return 0
end Rdo_id_decl

-- @entry do-return
namespace Rdo_return
def stepD : Id Nat := do
  let x ← pure 1
  let y := x + 1
  if y > 1 then
    return y
  return 0
end Rdo_return

-- @entry Id.run
namespace RId_run
#check @Id.run
end RId_run

-- @entry Pure.pure
namespace RPure_pure
#check @Pure.pure
end RPure_pure

-- @entry Except
namespace RExcept
#check @Except
end RExcept

-- @entry Except.ok
namespace RExcept_ok
#check @Except.ok
end RExcept_ok

-- @entry Except.error
namespace RExcept_error
#check @Except.error
end RExcept_error

-- @entry StateM
namespace RStateM
#check @StateM
end RStateM

-- @entry StateT
namespace RStateT
#check @StateT
end RStateT

-- @entry MonadState.get
namespace RMonadState_get
#check @MonadState.get
end RMonadState_get

-- @entry MonadStateOf.set
namespace RMonadStateOf_set
#check @MonadStateOf.set
end RMonadStateOf_set

-- @entry modify
namespace Rmodify
#check @modify
end Rmodify

-- @entry MonadExcept.throw
namespace RMonadExcept_throw
#check @MonadExcept.throw
end RMonadExcept_throw

-- @entry bind-op
namespace Rbind_op
def chain : Option Nat := some 1 >>= fun x => some (x + 1)
end Rbind_op

-- @entry Decidable.decide
namespace RDecidable_decide
#check @Decidable.decide
end RDecidable_decide

-- @entry Decidable
namespace RDecidable
#check @Decidable
end RDecidable

-- @entry forall-binder-pred
namespace Rforall_binder_pred
example : ∀ n ≥ 3, n ≠ 0 := by intro n hn; omega
end Rforall_binder_pred

-- @entry binder-pred-ge
namespace Rbinder_pred_ge
example : ∀ n ≥ 3, n ≠ 0 := by intro n hn; omega
end Rbinder_pred_ge

-- @entry binder-pred-gt
namespace Rbinder_pred_gt
example : ∀ n > 0, n ≠ 0 := by intro n hn; omega
end Rbinder_pred_gt

-- @entry binder-pred-le
namespace Rbinder_pred_le
example : ∀ n ≤ 3, n < 4 := by intro n hn; omega
end Rbinder_pred_le

-- @entry binder-pred-lt
namespace Rbinder_pred_lt
example : ∀ n < 3, n < 4 := by intro n hn; omega
end Rbinder_pred_lt

-- @entry binder-pred-ne
namespace Rbinder_pred_ne
example : ∀ n ≠ 0, n > 0 := by intro n hn; omega
end Rbinder_pred_ne

-- @entry binder-pred-mem
namespace Rbinder_pred_mem
example : ∀ x ∈ [1, 2], x > 0 := by decide
end Rbinder_pred_mem

-- @entry exists-binder-pred
namespace Rexists_binder_pred
example : ∃ x > 0, x = 1 := ⟨1, by decide, rfl⟩
end Rexists_binder_pred

-- @entry synthetic-hole
namespace Rsynthetic_hole
example : ∃ n : Nat, n = 4 := by
  refine ⟨4, ?_⟩
  rfl
end Rsynthetic_hole

-- @entry Classical.not_forall
namespace RClassical_not_forall
#check @Classical.not_forall
end RClassical_not_forall

-- @entry not_exists
namespace Rnot_exists
#check @not_exists
end Rnot_exists

-- @entry reduce
namespace Rreduce
#reduce 2 + 2
end Rreduce

-- @entry subst
namespace Rsubst
example (a b : Nat) (h : a = b) (h2 : a > 0) : b > 0 := h ▸ h2
end Rsubst

-- @entry congrArg
namespace RcongrArg
#check @congrArg
end RcongrArg

-- @entry Eq.symm
namespace REq_symm
#check @Eq.symm
end REq_symm

-- @entry Eq.trans
namespace REq_trans
#check @Eq.trans
end REq_trans

-- @entry Nat.add_zero
namespace RNat_add_zero
#check @Nat.add_zero
end RNat_add_zero

-- @entry Nat.zero_add
namespace RNat_zero_add
#check @Nat.zero_add
end RNat_zero_add

-- @entry Nat.add_comm
namespace RNat_add_comm
#check @Nat.add_comm
end RNat_add_comm

-- @entry Nat.succ_eq_add_one
namespace RNat_succ_eq_add_one
#check @Nat.succ_eq_add_one
end RNat_succ_eq_add_one

-- @entry List.Perm
namespace RList_Perm
#check @List.Perm
end RList_Perm

-- @entry perm
namespace Rperm
open List in
example : [1, 2] ~ [2, 1] := List.Perm.swap 2 1 []
end Rperm

-- @entry termination-by
namespace Rtermination_by
def halve (n : Nat) : Nat := if n < 2 then 0 else halve (n - 2) + 1
termination_by n
decreasing_by omega
end Rtermination_by

-- @entry decreasing-by
namespace Rdecreasing_by
def halve2 (n : Nat) : Nat := if n < 2 then 0 else halve2 (n - 2) + 1
termination_by n
decreasing_by omega
end Rdecreasing_by

-- @entry partial
namespace Rpartial
partial def spin (n : Nat) : Nat := spin n
end Rpartial

-- @entry partial-fixpoint
namespace Rpartial_fixpoint
def up (n : Nat) : Option Nat := up (n + 1)
partial_fixpoint
end Rpartial_fixpoint

-- @entry IO
namespace RIO
#check @IO
end RIO

-- @entry IO.println
namespace RIO_println
#check @IO.println
end RIO_println

-- @entry Array
namespace RArray
#check @Array
end RArray

-- @entry array-lit
namespace Rarray_lit
#eval #[1, 2, 3]
end Rarray_lit

-- @entry get-opt
namespace Rget_opt
#eval #[1, 2][0]?
end Rget_opt

-- @entry get-bang
namespace Rget_bang
#eval #[1, 2][0]!
end Rget_bang

-- @entry List.Pairwise
namespace RList_Pairwise
#check @List.Pairwise
end RList_Pairwise

-- @entry Option.bind
#check @Option.bind

-- @entry Int.ofNat
#check @Int.ofNat

-- @entry Int.negSucc
#check @Int.negSucc

-- @entry Add
#check @Add

-- @entry Mul
#check @Mul

-- @entry BEq
#check @BEq

-- @entry Repr
#check @Repr

-- @entry ToString
#check @ToString

-- @entry Hashable
#check @Hashable

-- @entry Nat.lt_add_one
#check @Nat.lt_add_one

-- @entry Nat.zero_le
#check @Nat.zero_le

-- @entry Nat.le_refl
#check @Nat.le_refl

-- @entry Nat.le_trans
#check @Nat.le_trans

-- @entry Nat.lt_irrefl
#check @Nat.lt_irrefl

-- @entry Nat.not_lt_zero
#check @Nat.not_lt_zero

-- @entry Exists.intro
#check @Exists.intro

-- @entry Nat.lt_trans
#check @Nat.lt_trans

-- @entry List.max?
#check @List.max?

-- @entry List.max?_eq_none_iff
#check @List.max?_eq_none_iff

-- @entry List.max?_eq_some_iff
#check @List.max?_eq_some_iff

-- @entry Option.eq_none_or_eq_some
#check @Option.eq_none_or_eq_some

-- @entry Nat.add
#check @Nat.add

-- @entry Nat.add_assoc
#check @Nat.add_assoc

-- @entry Nat.mul_comm
#check @Nat.mul_comm

-- @entry Nat.mul_assoc
#check @Nat.mul_assoc

-- @entry Nat.mul_one
#check @Nat.mul_one

-- @entry Nat.one_mul
#check @Nat.one_mul

-- @entry Nat.mul_zero
#check @Nat.mul_zero

-- @entry Nat.zero_mul
#check @Nat.zero_mul

-- @entry Nat.mul_add
#check @Nat.mul_add

-- @entry Nat.two_mul
#check @Nat.two_mul

-- @entry Eq.subst
#check @Eq.subst

-- @entry Nat.add_mul
#check @Nat.add_mul

-- @entry List.append_nil
#check @List.append_nil

-- @entry List.append_assoc
#check @List.append_assoc

-- @entry List.length_append
#check @List.length_append

-- @entry Nat.gcd
#check @Nat.gcd

-- @entry Nat.gcd_dvd_left
#check @Nat.gcd_dvd_left

-- @entry Nat.gcd_dvd_right
#check @Nat.gcd_dvd_right

-- @entry Nat.dvd_gcd
#check @Nat.dvd_gcd

-- @entry Nat.dvd_zero
#check @Nat.dvd_zero

-- @entry List.mem_cons
#check @List.mem_cons

-- @entry Nat.mod_lt
#check @Nat.mod_lt

-- @entry Nat.dvd_mod_iff
#check @Nat.dvd_mod_iff

-- @entry IO.getStdin
#check @IO.getStdin

-- @entry IO.FS.Stream.lines
#check @IO.FS.Stream.lines

-- @entry String.toNat?
#check @String.toNat?

-- @entry List.filterMap
#check @List.filterMap

-- @entry Array.toList
#check @Array.toList

-- @entry List.toArray
#check @List.toArray

-- @entry Array.push
#check @Array.push

-- @entry Array.size
#check @Array.size

-- @entry List.length_cons
#check @List.length_cons

-- @entry List.length_nil
#check @List.length_nil

-- @entry List.length_singleton
#check @List.length_singleton

-- @entry Nat.gcd_zero_left
#check @Nat.gcd_zero_left

-- @entry Nat.gcd_zero_right
#check @Nat.gcd_zero_right

-- @entry Nat.gcd_mul_right_right
#check @Nat.gcd_mul_right_right

-- @entry Nat.dvd_mul_right
#check @Nat.dvd_mul_right

-- @entry DecidableEq
#check @DecidableEq

-- @entry DecidablePred
#check @DecidablePred

-- @entry Nat.decEq
#check @Nat.decEq

-- @entry List.Perm.refl
#check @List.Perm.refl

-- @entry List.Perm.cons
#check @List.Perm.cons

-- @entry List.Perm.trans
#check @List.Perm.trans

-- @entry List.Perm.swap
#check @List.Perm.swap

-- @entry ite_eq_left
#check @ite_eq_left

-- @entry ite_eq_right
#check @ite_eq_right

-- @entry Nat.dvd_mul_left
#check @Nat.dvd_mul_left

-- @entry Nat.dvd_add
#check @Nat.dvd_add

-- @entry Nat.dvd_mul_right_of_dvd
#check @Nat.dvd_mul_right_of_dvd

-- @entry Nat.dvd_mul_left_of_dvd
#check @Nat.dvd_mul_left_of_dvd

-- @entry Nat.le_of_dvd
#check @Nat.le_of_dvd

-- @entry Nat.pos_of_dvd_of_pos
#check @Nat.pos_of_dvd_of_pos

-- @entry Nat.dvd_antisymm
#check @Nat.dvd_antisymm

-- @entry Nat.dvd_add_right
#check @Nat.dvd_add_right

-- @entry do-doMatch
def demo_do_doMatch (n : Nat) : Id Nat := do
    match n with
    | 0 => pure 0
    | k + 1 => pure k

-- @entry do-doNested
def demo_do_doNested (n : Nat) : Id Nat := do
    let x ← pure 1
    do
      pure (x + 1)

-- @entry do-doPatDecl
def demo_do_doPatDecl (n : Nat) : Id Nat := do
    let (a, b) ← pure (1, 2)
    pure (a + b)

-- @entry mem
example : Prop := 2 ∈ [1, 2, 3]

-- @entry trivial
#check @trivial

-- @entry True.intro
#check @True.intro

-- @entry Nat.instDvd
#check @Nat.instDvd

-- @entry Int.lt_trichotomy
#check @Int.lt_trichotomy

-- @entry Classical.propDecidable
#check @Classical.propDecidable

-- @entry Nat.strongRecOn
#check @Nat.strongRecOn

-- @entry Nat.mul_dvd_mul
#check @Nat.mul_dvd_mul

-- @entry List.count
#check @List.count

-- @entry propext
#check @propext

-- @entry Quot.sound
#check @Quot.sound

-- @entry Classical.choice
#check @Classical.choice

-- @entry type
#check (Nat : Type)

-- @entry ne
example : Prop := 1 ≠ 2

-- @entry pow
#eval 2 ^ 10

-- @entry Nat.toDigits
#eval Nat.toDigits 2 10

-- @entry UInt8
#check (200 : UInt8)

-- @entry UInt64
#check (5 : UInt64)

-- @entry BitVec
#check (BitVec 8)

-- @entry bitvec-literal
#check 5#8

-- @entry UInt8.toNat
#check @UInt8.toNat

-- @entry UInt64.toNat
#check @UInt64.toNat

-- @entry BitVec.toNat
#check @BitVec.toNat

-- @entry UInt8.size
#check UInt8.size

-- @entry UInt64.size
#check UInt64.size

-- @entry UInt64.toNat_add
#check @UInt64.toNat_add

-- @entry UInt64.toNat_sub_of_le
#check @UInt64.toNat_sub_of_le

-- @entry UInt64.le_iff_toNat_le
#check @UInt64.le_iff_toNat_le

-- @entry UInt64.lt_iff_toNat_lt
#check @UInt64.lt_iff_toNat_lt

-- @entry UInt64.toNat_lt
#check @UInt64.toNat_lt

-- @entry UInt64.toNat_div
#check @UInt64.toNat_div

-- @entry UInt8.toNat_add
#check @UInt8.toNat_add

-- @entry and-bits
#eval (12 : UInt8) &&& 10

-- @entry or-bits
#eval (12 : UInt8) ||| 10

-- @entry xor-bits
#eval (12 : UInt8) ^^^ 10

-- @entry bool-xor
#eval true ^^ false

-- @entry Bool.toNat
#check @Bool.toNat

-- @entry shift-right
#eval (16 : UInt64) >>> 2

-- @entry Bool.and_eq_true
#check @Bool.and_eq_true

-- @entry decide_eq_true_eq
#check @decide_eq_true_eq

-- @entry doFor
namespace RdoFor
def total (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do
    s := s + x
  return s
end RdoFor

-- @entry doForDecl
namespace RdoForDecl
def total (a : Array Nat) : Nat := Id.run do
  let mut s := 0
  for x in a do
    s := s + x
  return s
end RdoForDecl

-- @entry doReassign
namespace RdoReassign
def bump : Nat := Id.run do
  let mut s := 0
  s := s + 1
  return s
end RdoReassign

-- @entry letIdDeclNoBinders
namespace RletIdDeclNoBinders
def bump : Nat := Id.run do
  let mut s := 0
  s := s + 1
  return s
end RletIdDeclNoBinders

-- @entry get-proof
example (xs : Array Nat) (i : Nat) (h : i < xs.size) : Nat := xs[i]

-- @entry get-proof-explicit
example (xs : Array Nat) (i : Nat) (h : i < xs.size) : Nat := xs[i]'h

-- @entry dite
example (xs : Array Nat) (i : Nat) : Nat := if h : i < xs.size then xs[i] else 0

-- @entry subtype
#check {x : Nat // x > 0}

-- @entry Subtype
#check @Subtype

-- @entry Subtype.val
#check @Subtype.val

-- @entry Subtype.property
#check @Subtype.property

-- @entry Fin
#check (3 : Fin 5)

-- @entry Fin.val
#check @Fin.val

-- @entry Fin.isLt
#check @Fin.isLt

-- @entry coe
example (i : Fin 5) : Nat := ↑i

-- @entry Coe
#check @Coe

-- @entry Fin.ext
#check @Fin.ext

-- @entry Fin.val_inj
#check @Fin.val_inj

-- @entry Nat.gcd_comm
#check @Nat.gcd_comm

-- @entry Setoid
#check @Setoid

-- @entry Quotient
#check @Quotient

-- @entry Quotient.mk
#check @Quotient.mk

-- @entry Quotient.lift
#check @Quotient.lift

-- @entry Quotient.sound
#check @Quotient.sound

-- @entry not-mem
example (xs : List Nat) (h : ¬ (3 ∈ xs)) : 3 ∉ xs := h

-- @entry forIn
#check @ForIn.forIn

-- @entry ForIn
#check @ForIn

-- @entry ForInStep
#check @ForInStep

-- @entry ForInStep.yield
#check @ForInStep.yield

-- @entry ForInStep.done
#check @ForInStep.done

-- @entry List.forM
#check @List.forM

-- @entry string-interp
example (n : Nat) : String := s!"n = {n}"

-- @entry LawfulBEq
#check @LawfulBEq

-- @entry LawfulBEq.eq_of_beq
#check @LawfulBEq.eq_of_beq

-- @entry ReflBEq
#check @ReflBEq

-- @entry ReflBEq.rfl
#check @ReflBEq.rfl

-- @entry List.contains
#check @List.contains

-- @entry List.elem
#check @List.elem

-- @entry List.mem_of_elem_eq_true
#check @List.mem_of_elem_eq_true

-- @entry List.contains_iff_mem
#check @List.contains_iff_mem

-- @entry List.contains_iff_exists_mem_beq
#check @List.contains_iff_exists_mem_beq

-- @entry instBEqOfDecidableEq
#check @instBEqOfDecidableEq

-- @entry instLawfulBEq
#check @instLawfulBEq

-- @entry Float
#check @Float

-- @entry beq_iff_eq
#check @beq_iff_eq

-- @entry List.mem_cons_self
#check @List.mem_cons_self

-- @entry List.mem_cons_of_mem
#check @List.mem_cons_of_mem

-- @entry Std.HashMap
#check @Std.HashMap

-- @entry Std.HashMap.insert
#check @Std.HashMap.insert

-- @entry Std.HashMap.getD
#check @Std.HashMap.getD

-- @entry Std.HashMap.getD_insert_self
#check @Std.HashMap.getD_insert_self

-- @entry Std.HashMap.getD_insert
#check @Std.HashMap.getD_insert

-- @entry EquivBEq
#check @EquivBEq

-- @entry LawfulHashable
#check @LawfulHashable

-- @entry Array.modify
#check @Array.modify

-- @entry Array.size_modify
#check @Array.size_modify

-- @entry Array.size_push
#check @Array.size_push

-- @entry Array.set
#check @Array.set

-- @entry Array.replicate
#check @Array.replicate

-- @entry dbgTraceIfShared
#check @dbgTraceIfShared

-- @entry Array.toList_modify
#check @Array.toList_modify

-- @entry instEquivBEqOfLawfulBEq
#check @instEquivBEqOfLawfulBEq

-- @entry instLawfulHashableOfLawfulBEq
#check @instLawfulHashableOfLawfulBEq

-- @entry PartialEquivBEq
#check @PartialEquivBEq

-- @entry List.nil_append
#check @List.nil_append

-- @entry List.cons_append
#check @List.cons_append

-- @entry Nat.zero_max
#check @Nat.zero_max

-- @entry Nat.max_assoc
#check @Nat.max_assoc

-- @entry String.splitOn
#check @String.splitOn

-- @entry ToString.toString
#check @ToString.toString

-- @entry IO.print
#check @IO.print

-- @entry IO.getStdout
#check @IO.getStdout

-- @entry IO.RealWorld
#check @IO.RealWorld

-- @entry IO.eprintln
#check @IO.eprintln

-- @entry IO.getStderr
#check @IO.getStderr

-- @entry List.foldl
#check @List.foldl

-- @entry List.foldl_cons
#check @List.foldl_cons

-- @entry List.foldl_nil
#check @List.foldl_nil

-- @entry List.foldl_append
#check @List.foldl_append

-- @entry List.range
#check @List.range

-- @entry List.range_succ
#check @List.range_succ

-- @entry List.sum
#check @List.sum

-- @entry List.sum_cons
#check @List.sum_cons

-- @entry apply_ite
#check @apply_ite

-- @entry Array.forIn_pure_yield_eq_foldl
#check @Array.forIn_pure_yield_eq_foldl

-- @entry Array.foldl_toList
#check @Array.foldl_toList

-- @entry List.exists_mem_of_ne_nil
#check @List.exists_mem_of_ne_nil

-- @entry Array.forIn_toList
#check @Array.forIn_toList

-- @entry List.forIn_cons
#check @List.forIn_cons

-- @entry List.forIn_nil
#check @List.forIn_nil

-- @entry abbrev
abbrev Small := {n : Nat // n < 10}

-- @entry UInt64.ofNat
#check @UInt64.ofNat

-- @entry UInt64.toNat_mul
#check @UInt64.toNat_mul

-- @entry UInt64.toNat_mod
#check @UInt64.toNat_mod

-- @entry UInt64.toNat_ofNat
#check @UInt64.toNat_ofNat

-- @entry UInt64.toNat_inj
#check @UInt64.toNat_inj

-- @entry UInt64.toNat.inj
#check @UInt64.toNat.inj

-- @entry UInt8.ofNat
#check @UInt8.ofNat

-- @entry UInt8.toNat_ofNat'
#check @UInt8.toNat_ofNat'

-- @entry List.take
#check @List.take

-- @entry List.take_length
#check @List.take_length

-- @entry List.append_inj
#check @List.append_inj

-- @entry UInt8.ofNat_toNat
#check @UInt8.ofNat_toNat

-- @entry UInt8.toNat_lt
#check @UInt8.toNat_lt

-- @entry List.drop
#check @List.drop

-- @entry List.take_append_drop
#check @List.take_append_drop

-- @entry List.length_take
#check @List.length_take

-- @entry Array.set!
#check @Array.set!

-- @entry List.range_succ_eq_map
#check @List.range_succ_eq_map

-- @entry Option.map
#check @Option.map

-- @entry Nat.mod_eq_of_lt
#check @Nat.mod_eq_of_lt

-- @entry Nat.mod_eq_sub_mod
#check @Nat.mod_eq_sub_mod

-- @entry inferInstance
#check @inferInstance

-- @entry List.dropLast
#check @List.dropLast

-- @entry List.length_eq_lengthTR
#check @List.length_eq_lengthTR

-- @entry List.map_eq_mapTR
#check @List.map_eq_mapTR

-- @entry max
#check @Max.max

-- @entry List.head?
#check @List.head?

-- @entry List.filter
#check @List.filter

-- @entry Option.or
#check @Option.or

-- @entry show-by
example (n : Nat) : n + 0 = n := show n + 0 = n by simp

-- Metaprogramming (chapters 43 and 44, the `reflect` and `audit-tool` capstones): registered
-- ahead of their schedule rows, so the policy refuses them until a row introduces them.

-- @entry cmd-macro
macro "demo_both" : tactic => `(tactic| (constructor <;> assumption))

-- @entry cmd-macro-rules
syntax "demo_refl" : tactic
macro_rules | `(tactic| demo_refl) => `(tactic| rfl)

-- @entry cmd-syntax
syntax "demo_triv" : tactic

-- @entry cmd-syntax-cat
declare_syntax_cat demoProp

-- @entry cmd-notation
notation:65 a " +++ " b => a ++ b

-- @entry cmd-infix
infixl:65 " <+> " => HAppend.hAppend

-- @entry cmd-elab
open Lean Elab Tactic in
elab "demo_close" : tactic => do
  let g ← getMainGoal
  g.assign (mkConst ``True.intro)

-- @entry cmd-elab-rules
open Lean Elab Tactic in
elab_rules : tactic | `(tactic| demo_triv) => do evalTactic (← `(tactic| trivial))

-- @entry cmd-initialize
initialize demoCounter : IO.Ref Nat ← IO.mkRef 0

-- @entry quot-tactic
example : Lean.MacroM Lean.Syntax := `(tactic| rfl)

-- @entry quot-term
example : Lean.MacroM Lean.Syntax := `(1 + 2)

-- @entry nested-action
example : IO Nat := do return (← pure 1) + 1

-- @entry double-quoted-name
example : Lean.Name := ``Nat.succ

-- @entry m-bang
example (n : Nat) : Lean.MessageData := m!"n = {n}"

-- Mastery rows (integrator, 2026-12-09): chapters 41, 42 and 44.

-- @entry Quotient.exact
#check @Quotient.exact

-- @entry Quotient.ind
#check @Quotient.ind

-- @entry Quotient.lift₂
#check @Quotient.lift₂

-- @entry Equivalence
#check @Equivalence

-- @entry Equivalence.refl
#check @Equivalence.refl

-- @entry Equivalence.symm
#check @Equivalence.symm

-- @entry Equivalence.trans
#check @Equivalence.trans

-- @entry equiv-rel
example (s : Setoid Nat) (a b : Nat) : Prop := @HasEquiv.Equiv Nat _ a b ∧ (letI := s; a ≈ b)

-- @entry cmd-universe
universe uDemo

-- @entry sort
example : Type := Sort 0

-- @entry Nat.rec
#check @Nat.rec

-- @entry noncomputable
noncomputable def demoPick : Nat := Classical.choose (⟨0, rfl⟩ : ∃ n : Nat, n = n)

-- @entry Quot
#check @Quot

-- @entry Quot.mk
#check @Quot.mk

-- @entry Quot.lift
#check @Quot.lift

-- @entry Quot.ind
#check @Quot.ind

-- @entry Nonempty
#check @Nonempty

-- @entry Classical.choose
#check @Classical.choose

-- @entry Classical.choose_spec
#check @Classical.choose_spec

-- @entry proof_irrel
#check @proof_irrel

-- @entry isTrue
#check @Decidable.isTrue

-- @entry isFalse
#check @Decidable.isFalse

-- @entry Bool.Reflects
#check @Bool.Reflects

-- @entry Lean.Expr
#check @Lean.Expr

-- @entry Lean.Expr.bvar
#check @Lean.Expr.bvar

-- @entry Lean.Expr.fvar
#check @Lean.Expr.fvar

-- @entry Lean.Expr.sort
#check @Lean.Expr.sort

-- @entry Lean.Expr.const
#check @Lean.Expr.const

-- @entry Lean.Expr.app
#check @Lean.Expr.app

-- @entry Lean.Expr.lam
#check @Lean.Expr.lam

-- @entry Lean.Expr.forallE
#check @Lean.Expr.forallE

-- @entry Lean.Expr.isAppOfArity
#check @Lean.Expr.isAppOfArity

-- @entry Lean.Name
#check @Lean.Name

-- @entry Lean.mkConst
#check @Lean.mkConst

-- @entry Lean.mkApp2
#check @Lean.mkApp2

-- @entry Lean.Meta.MetaM
#check @Lean.Meta.MetaM

-- @entry Lean.Core.CoreM
#check @Lean.Core.CoreM

-- @entry Lean.Elab.Term.TermElabM
#check @Lean.Elab.Term.TermElabM

-- @entry Lean.Elab.Tactic.TacticM
#check @Lean.Elab.Tactic.TacticM

-- @entry Lean.getConstInfo
#check @Lean.getConstInfo

-- @entry Lean.ConstantInfo.type
#check @Lean.ConstantInfo.type

-- @entry Lean.ConstantInfo.value!
#check @Lean.ConstantInfo.value!

-- @entry Lean.logInfo
#check @Lean.logInfo

-- @entry Dvd.dvd
#check @Dvd.dvd

-- @entry Eq
#check @Eq

-- @entry Lean.Meta.whnf
#check @Lean.Meta.whnf

-- @entry Lean.Meta.inferType
#check @Lean.Meta.inferType

-- @entry Lean.Meta.isDefEq
#check @Lean.Meta.isDefEq

-- @entry Lean.Meta.mkAppM
#check @Lean.Meta.mkAppM

-- @entry Lean.Elab.Term.elabTerm
#check @Lean.Elab.Term.elabTerm

-- @entry Lean.throwError
#check @Lean.throwError

-- @entry throw-error
example : Lean.MetaM Unit := throwError m!"no"

-- @entry Lean.indentExpr
#check @Lean.indentExpr

-- @entry Lean.Syntax
#check @Lean.Syntax

-- @entry Lean.mkNatLit
#check @Lean.mkNatLit

-- @entry Lean.mkApp
#check @Lean.mkApp

-- @entry Lean.Expr.getArg!
#check @Lean.Expr.getArg!

-- @entry And.left
#check @And.left

-- @entry And.right
#check @And.right

-- @entry Lean.MVarId
#check @Lean.MVarId

-- @entry Lean.Elab.Tactic.getMainGoal
#check @Lean.Elab.Tactic.getMainGoal

-- @entry Lean.MVarId.getType
#check @Lean.MVarId.getType

-- @entry Lean.MVarId.assign
#check @Lean.MVarId.assign

-- @entry Lean.Elab.Tactic.replaceMainGoal
#check @Lean.Elab.Tactic.replaceMainGoal

-- @entry Lean.Elab.Tactic.withMainContext
#check @Lean.Elab.Tactic.withMainContext

-- @entry Lean.Meta.mkFreshExprMVar
#check @Lean.Meta.mkFreshExprMVar

-- @entry Lean.Expr.mvarId!
#check @Lean.Expr.mvarId!

-- @entry Lean.MonadLCtx.getLCtx
#check @Lean.MonadLCtx.getLCtx

-- @entry Lean.LocalContext.findDeclM?
#check @Lean.LocalContext.findDeclM?

-- @entry Lean.LocalDecl.type
#check @Lean.LocalDecl.type

-- @entry Lean.LocalDecl.toExpr
#check @Lean.LocalDecl.toExpr

-- @entry Lean.mkArrow
#check @Lean.mkArrow

-- @entry Lean.LocalDecl.isImplementationDetail
#check @Lean.LocalDecl.isImplementationDetail

-- @entry quoted-name
example : Lean.Name := `demoName

-- @entry Unit
#check @Unit

-- @entry Iff
#check @Iff

-- @entry Lean.ToExpr
#check @Lean.ToExpr

-- @entry Lean.ToExpr.toExpr
#check @Lean.ToExpr.toExpr

-- @entry Lean.Meta.mkEqRefl
#check @Lean.Meta.mkEqRefl

-- @entry Lean.Meta.mkListLit
#check @Lean.Meta.mkListLit

-- @entry Lean.Expr.hasLooseBVars
#check @Lean.Expr.hasLooseBVars

-- @entry Array.findIdxM?
#check @Array.findIdxM?

-- @entry StateT.run
#check @StateT.run

-- @entry Lean.Level.zero
#check @Lean.Level.zero

-- @entry Lean.mkApp3
#check @Lean.mkApp3

-- @entry List.getD
#check @List.getD

-- @entry Lean.Meta.check
#check @Lean.Meta.check

-- @entry Lean.MVarId.intro
#check @Lean.MVarId.intro

-- @entry Lean.MVarId.withContext
#check @Lean.MVarId.withContext

-- @entry cmd-simproc
open Lean Meta in
simproc demoReduce (Nat.succ _) := fun _ => return .continue

-- @entry cmd-grind-pattern
theorem demo_len_le (x : Nat) (xs : List Nat) : xs.length ≤ (x :: xs).length := by simp
grind_pattern demo_len_le => (x :: xs).length

-- @entry Lean.Meta.Simp.Step
#check @Lean.Meta.Simp.Step

-- @entry Lean.Meta.Simp.Step.done
#check @Lean.Meta.Simp.Step.done

-- @entry Lean.Meta.Simp.Step.continue
#check @Lean.Meta.Simp.Step.continue

-- @entry Lean.Expr.appArg!
#check @Lean.Expr.appArg!

-- @entry Lean.Expr.nat?
#check @Lean.Expr.nat?

-- @entry Lean.MVarId.admit
#check @Lean.MVarId.admit

end Constructs
