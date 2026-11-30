-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Access.Hidden
open Access

-- @lesson 05-06
/-- info: 'Access.guest_cannot' does not depend on any axioms -/
#guard_msgs in
#print axioms guest_cannot

/-- Witness: a guest's edit right is not granted. -/
-- @lesson 05-03
theorem hyps_sat : ¬mayEdit Role.guest := fun h => h

end Access.Hidden
