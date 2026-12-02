-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @lesson 44-05
import Audit.Command

namespace Fixture

@[audited] theorem t1 : True := trivial

theorem t2 : True := trivial

/-- info: Fixture.t1: audited -/
#guard_msgs in
#audited t1

/-- info: Fixture.t2: not audited -/
#guard_msgs in
#audited t2

end Fixture
