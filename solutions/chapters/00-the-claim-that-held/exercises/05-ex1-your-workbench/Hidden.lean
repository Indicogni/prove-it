-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Workbench.Hidden

-- Your answer equals the value of the #eval line in the file.
-- @lesson 00-05
#guard infoviewAnswer == ((List.range 200).filter (fun n => isPrime (euler n))).length

end Workbench.Hidden
