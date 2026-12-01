-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Alerts.Hidden
open Alerts

/-- The logs every statement is decided on: empty; one reading at, just above and far above the
limit; a mixed log; repeats; a log with no alert; alerts at both ends; readings of 1000 and more
(a filter that drops large readings is wrong); a log of seven readings. -/
def inputs : List (List Nat) :=
  [[], [100], [101], [250], [5, 250], [100, 101, 5, 250], [101, 101], [7, 8, 9], [300, 50, 200, 100],
   [1500, 99, 2000], [99, 1000, 101, 100, 5000, 250, 7]]

-- @lesson 09-01
#guard alerts [] == []

-- @lesson 09-01
#guard alerts [100, 101, 5, 250] == [101, 250]

-- @lesson 12-03
#guard alerts [100] == []

-- @lesson 09-02
#guard alerts [300, 50, 200, 101, 101] == [300, 200, 101, 101]

-- @lesson 09-01
#guard alerts [1500, 99, 2000] == [1500, 2000]

-- @lesson 09-02
#guard alerts [99, 1000, 101, 100, 5000, 250, 7] == [1000, 101, 5000, 250]

/-- Witness: the hypothesis of `alerts_quiet` holds for a real log, so the theorem is about
something. -/
-- @lesson 12-02
theorem alerts_quiet_witness : alerts [20, 100, 99] = [] :=
  alerts_quiet [20, 100, 99] (by decide)

end Alerts.Hidden
