-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace ClientErrors.Hidden

-- An empty log has no client error.
-- @lesson 20-01
#guard lastClientError #[] == none

-- A log with no 4xx code has no client error.
-- @lesson 20-01
#guard lastClientError #[200, 301, 503] == none

-- Two client errors: the last one is returned, not the first.
-- @lesson 20-01
#guard lastClientError #[200, 404, 503, 429] == some 429

-- The last client error comes before other codes: they do not replace it.
-- @lesson 20-01
#guard lastClientError #[401, 403, 200, 500] == some 403

-- 400 and 499 are client errors; 500 is not.
-- @lesson 20-01
#guard lastClientError #[499, 500] == some 499

-- 400 is the smallest client error.
-- @lesson 20-01
#guard lastClientError #[400, 399] == some 400

end ClientErrors.Hidden
