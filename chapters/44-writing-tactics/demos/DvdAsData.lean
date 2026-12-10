-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# DvdAsData
The transitivity of divisibility, `Nat.dvd_trans`, as Lean's own programs see its statement: a
value of type `Expr`. The file prints that value as Lean displays it, constructor by constructor,
and as a tree. How many arguments does `∣` take once it is a tree, and what kind of node holds
the implicit binders `{a b c : Nat}`?
-/
namespace DvdAsData
open Lean Meta Elab Tactic

-- The statement, as `#check` shows it.
/-- info: Nat.dvd_trans {a b c : Nat} (h₁ : a ∣ b) (h₂ : b ∣ c) : a ∣ c -/
#guard_msgs in
#check Nat.dvd_trans

-- The type of the theorem, fetched by name and displayed, in one line of `do`.
/-- info: ∀ {a b c : Nat}, a ∣ b → b ∣ c → a ∣ c -/
#guard_msgs in
#eval show MetaM Unit from do
  logInfo m!"{(← getConstInfo ``Nat.dvd_trans).type}"

-- The same value, constructor by constructor.
set_option format.width 100 in
/--
info: Lean.Expr.forallE
  `a
  (Lean.Expr.const `Nat [])
  (Lean.Expr.forallE
    `b
    (Lean.Expr.const `Nat [])
    (Lean.Expr.forallE
      `c
      (Lean.Expr.const `Nat [])
      (Lean.Expr.forallE
        `h₁
        (Lean.Expr.app
          (Lean.Expr.app
            (Lean.Expr.app
              (Lean.Expr.app (Lean.Expr.const `Dvd.dvd [Lean.Level.zero]) (Lean.Expr.const `Nat []))
              (Lean.Expr.const `Nat.instDvd []))
            (Lean.Expr.bvar 2))
          (Lean.Expr.bvar 1))
        (Lean.Expr.forallE
          `h₂
          (Lean.Expr.app
            (Lean.Expr.app
              (Lean.Expr.app
                (Lean.Expr.app (Lean.Expr.const `Dvd.dvd [Lean.Level.zero]) (Lean.Expr.const `Nat []))
                (Lean.Expr.const `Nat.instDvd []))
              (Lean.Expr.bvar 2))
            (Lean.Expr.bvar 1))
          (Lean.Expr.app
            (Lean.Expr.app
              (Lean.Expr.app
                (Lean.Expr.app (Lean.Expr.const `Dvd.dvd [Lean.Level.zero]) (Lean.Expr.const `Nat []))
                (Lean.Expr.const `Nat.instDvd []))
              (Lean.Expr.bvar 4))
            (Lean.Expr.bvar 2))
          (Lean.BinderInfo.default))
        (Lean.BinderInfo.default))
      (Lean.BinderInfo.implicit))
    (Lean.BinderInfo.implicit))
  (Lean.BinderInfo.implicit)
-/
#guard_msgs in
#eval show MetaM Unit from do
  let info ← getConstInfo ``Nat.dvd_trans
  logInfo m!"{repr info.type}"

/-- One line per node: the constructor and its data, children indented below it. -/
def showTree : Expr → String → String
  | Expr.forallE n t b _, pad =>
    pad ++ "forallE " ++ toString n ++ "\n" ++ showTree t (pad ++ "  ") ++ showTree b (pad ++ "  ")
  | Expr.app f a, pad => pad ++ "app\n" ++ showTree f (pad ++ "  ") ++ showTree a (pad ++ "  ")
  | Expr.const n _, pad => pad ++ "const " ++ toString n ++ "\n"
  | Expr.bvar i, pad => pad ++ "bvar " ++ toString i ++ "\n"
  | Expr.sort _, pad => pad ++ "sort\n"
  | _, pad => pad ++ "other\n"

-- The tree.
/--
info: forallE a
  const Nat
  forallE b
    const Nat
    forallE c
      const Nat
      forallE h₁
        app
          app
            app
              app
                const Dvd.dvd
                const Nat
              const Nat.instDvd
            bvar 2
          bvar 1
        forallE h₂
          app
            app
              app
                app
                  const Dvd.dvd
                  const Nat
                const Nat.instDvd
              bvar 2
            bvar 1
          app
            app
              app
                app
                  const Dvd.dvd
                  const Nat
                const Nat.instDvd
              bvar 4
            bvar 2
-/
#guard_msgs in
#eval show MetaM Unit from do
  let info ← getConstInfo ``Nat.dvd_trans
  logInfo (showTree info.type "")

end DvdAsData
