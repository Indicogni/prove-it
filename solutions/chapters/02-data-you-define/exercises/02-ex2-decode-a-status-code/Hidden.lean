-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DecodePhase.Hidden

-- Code 0 decodes to some Phase.signedOut.
-- @lesson 02-02
example : decode 0 = some Phase.signedOut := rfl

-- Code 1 decodes to some Phase.active.
-- @lesson 02-02
example : decode 1 = some Phase.active := rfl

-- Code 2 decodes to some Phase.expired.
-- @lesson 02-02
example : decode 2 = some Phase.expired := rfl

-- Code 3 decodes to some Phase.revoked.
-- @lesson 02-02
example : decode 3 = some Phase.revoked := rfl

-- 4 is not a status code, so it decodes to none.
-- @lesson 02-02
example : decode 4 = none := rfl

-- 100 is not a status code either, so it decodes to none.
-- @lesson 02-02
example : decode 100 = none := rfl

end DecodePhase.Hidden
