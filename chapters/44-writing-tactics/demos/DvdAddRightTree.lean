-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# DvdAddRightTree
Read-the-state material for 44-01-st. A divisibility fact from Lean's core library, printed as
Lean displays it and as the tree of its `Expr`. Read the tree, then answer the questions in the
item's README: which constant sits at the root of the conclusion, and which variable does each
`bvar` stand for where it occurs?
-/
namespace DvdAddRightTree
open Lean Meta Elab Tactic

-- The statement, as `#check` shows it.
/-- info: Nat.dvd_add_right {a b c : Nat} (h : a ∣ b) : a ∣ b + c ↔ a ∣ c -/
#guard_msgs in
#check Nat.dvd_add_right

/-- One line per node: the constructor and its data, children indented below it. -/
def showTree : Expr → String → String
  | Expr.forallE n t b _, pad =>
    pad ++ "forallE " ++ toString n ++ "\n" ++ showTree t (pad ++ "  ") ++ showTree b (pad ++ "  ")
  | Expr.app f a, pad => pad ++ "app\n" ++ showTree f (pad ++ "  ") ++ showTree a (pad ++ "  ")
  | Expr.const n _, pad => pad ++ "const " ++ toString n ++ "\n"
  | Expr.bvar i, pad => pad ++ "bvar " ++ toString i ++ "\n"
  | Expr.sort _, pad => pad ++ "sort\n"
  | _, pad => pad ++ "other\n"

-- The tree of the theorem's type.
/--
info: forallE a
  const Nat
  forallE b
    const Nat
    forallE c
      const Nat
      forallE h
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
            const Iff
            app
              app
                app
                  app
                    const Dvd.dvd
                    const Nat
                  const Nat.instDvd
                bvar 3
              app
                app
                  app
                    app
                      app
                        app
                          const HAdd.hAdd
                          const Nat
                        const Nat
                      const Nat
                    app
                      app
                        const instHAdd
                        const Nat
                      const instAddNat
                  bvar 2
                bvar 1
          app
            app
              app
                app
                  const Dvd.dvd
                  const Nat
                const Nat.instDvd
              bvar 3
            bvar 1
-/
#guard_msgs in
#eval show MetaM Unit from do
  let info ← getConstInfo ``Nat.dvd_add_right
  logInfo (showTree info.type "")

end DvdAddRightTree
