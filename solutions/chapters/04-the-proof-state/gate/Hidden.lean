-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ReleasePipeline.Hidden
open ReleasePipeline

/-! Witnesses: each locked theorem applied to concrete conditions, with one `decide` per
hypothesis, so no theorem is true only because its hypotheses can never hold together. In the two
read-the-state items the conditions of the tempting route are false (`onCall`, `emergency`): the
theorem must hold without them. -/

-- @lesson 04-02
theorem merge_and_sign_witness : True ∧ True ∧ True :=
  merge_and_sign True True True True (by decide) (by decide) (by decide) (by decide)

-- @lesson 04-03
theorem deploy_backward_witness : True → True → True → True :=
  deploy_backward True True True True True (by decide) (by decide)

-- @lesson 04-04
theorem announce_forward_witness : True :=
  announce_forward True True True True True True (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide)

-- @lesson 04-05
theorem merge_term_witness : True ∧ True :=
  merge_term True True True True (by decide) (by decide) (by decide) (by decide)

-- @lesson 04-03
theorem deploy_now_witness : True :=
  deploy_now True True True True False True True (by decide) (by decide) (by decide)
    (by decide) (by decide) (by decide) (by decide)

-- @lesson 04-04
theorem announce_now_witness : True :=
  announce_now True False True True True (by decide) (by decide) (by decide) (by decide)
    (by decide)

/-! No further hidden checks. Every locked theorem quantifies over all its propositions (or all
natural numbers), so the statement lock already implies the theorem at any concrete instance;
a check of that kind could never fail. The witnesses above are what the lock does not give. -/

end ReleasePipeline.Hidden
