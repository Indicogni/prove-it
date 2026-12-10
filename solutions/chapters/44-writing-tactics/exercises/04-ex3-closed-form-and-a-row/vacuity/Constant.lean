-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Vacuity guard (`./prove dev vacuity 44-04-ex3`): with `Formula.falsifier n f := default`, every
-- formula gets `none`, so the hidden requirement `falsifier_refutes_imp` is false: `0 → 1` has a
-- refuting row with two atoms, and the constant finds none.
theorem DecidePropClosed.refute_falsifier_refutes_imp :
    ¬ (DecidePropClosed.Formula.falsifier 2
        (DecidePropClosed.Formula.imp (DecidePropClosed.Formula.atom 0) (DecidePropClosed.Formula.atom 1))).map
      (fun v => (DecidePropClosed.Formula.imp (DecidePropClosed.Formula.atom 0)
        (DecidePropClosed.Formula.atom 1)).evalB v) = some false := by
  decide
