-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Subgroup.Ker

/-!
# KernelCards
Lesson 36-03: the `#check` cards for the library facts the lesson uses. What does a `MonoidHom`
promise? What does membership in the kernel mean? Which two statements say "injective" for a
homomorphism?
-/
namespace KernelCards

/--
info: @MonoidHom.map_mul : ∀ {M : Type u_1} {N : Type u_2} [inst : MulOne M] [inst_1 : MulOne N]
  (f : M →* N) (a b : M), f (a * b) = f a * f b
-/
#guard_msgs (whitespace := lax) in
#check @MonoidHom.map_mul

/--
info: @MonoidHom.mem_ker : ∀ {G : Type u_1} [inst : Group G] {M : Type u_2} [inst_1 : MulOneClass M]
  {f : G →* M} {x : G}, x ∈ f.ker ↔ f x = 1
-/
#guard_msgs (whitespace := lax) in
#check @MonoidHom.mem_ker

/--
info: @MonoidHom.ker_eq_bot_iff : ∀ {G : Type u_1} [inst : Group G] {M : Type u_2}
  [inst_1 : MulOneClass M] (f : G →* M), f.ker = ⊥ ↔ Function.Injective ⇑f
-/
#guard_msgs (whitespace := lax) in
#check @MonoidHom.ker_eq_bot_iff

/--
info: @injective_iff_map_eq_one : ∀ {F : Type u_1} {G : Type u_2} {H : Type u_3} [inst : Group G]
  [inst_1 : MulOneClass H] [inst_2 : FunLike F G H] [MonoidHomClass F G H] (f : F),
  Function.Injective ⇑f ↔ ∀ (a : G), f a = 1 → a = 1
-/
#guard_msgs (whitespace := lax) in
#check @injective_iff_map_eq_one

-- Is the kernel of a homomorphism an ordinary subgroup, or more?
/--
info: @MonoidHom.normal_ker : ∀ {G : Type u_1} [inst : Group G] {M : Type u_2} [inst_1 : MulOneClass M] (f : G →* M),
  f.ker.Normal
-/
#guard_msgs (whitespace := lax) in
#check @MonoidHom.normal_ker

end KernelCards
