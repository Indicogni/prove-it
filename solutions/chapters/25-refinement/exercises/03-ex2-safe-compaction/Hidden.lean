-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace SafeCompaction.Hidden

/-- The (store, key) pairs every statement is decided on: an empty log, one write, a write shadowed
by a newer one, a tombstone over an older write, a write over an older tombstone, and a mixed log
read at both of its keys. -/
def inputs : List (LogStore × String) :=
  [ (LogStore.empty, "a"),
    (LogStore.empty.put "a" "1", "a"),
    ((LogStore.empty.put "a" "1").put "a" "3", "a"),
    ((LogStore.empty.put "b" "2").delete "b", "b"),
    ((LogStore.empty.delete "b").put "b" "4", "b"),
    ((((LogStore.empty.put "a" "1").put "b" "2").put "a" "3").delete "b", "a"),
    ((((LogStore.empty.put "a" "1").put "b" "2").put "a" "3").delete "b", "b") ]

end SafeCompaction.Hidden
