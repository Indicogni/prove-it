-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace CachedStore.Hidden
open CachedStore

-- @lesson 25-01
#guard (CachedStore.empty.put "a" "1").get "a" == some "1"

-- @lesson 25-01
#guard (((CachedStore.empty.put "a" "1").warm "a").put "b" "2").get "a" == some "1"

end CachedStore.Hidden
