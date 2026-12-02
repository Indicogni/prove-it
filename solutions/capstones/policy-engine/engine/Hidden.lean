-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace Authz.Hidden
open Authz List

/-- A session with a high risk score. -/
def riskySession : List (String × Val) := [("mfa", Val.flag true), ("risk", Val.num 95)]

/-- Alice reads her repository from a risky session. -/
def aliceReadsRisky : Request := { aliceReadsWeb with context := riskySession }

/-- Alice clones her repository from a session that sent no risk score. -/
def aliceClonesNoScore : Request :=
  { aliceReadsWeb with action := "repo:clone", context := [("mfa", Val.flag true)] }

/-- Alice deletes her own unprotected repository. -/
def aliceDeletesWeb : Request := { aliceReadsWeb with action := "repo:delete" }

-- @lesson 22-01
#guard authorize pack aliceReadsWeb == Decision.allow

-- @lesson 22-01
#guard authorize pack aliceReadsRisky == Decision.deny

-- @lesson 22-01
#guard authorize pack aliceClonesNoScore == Decision.deny

-- @lesson 22-01
#guard authorize pack aliceDeletesWeb == Decision.allow

-- @lesson 22-01
#guard authorize pack rootDeletesBilling == Decision.deny

-- @lesson 22-01
#guard firstMatch [adminAll, keepProtected] rootDeletesBilling == Decision.allow

/-- The freeze denies a risky session whatever the pack's other policies say, in the merged
order too. -/
-- @lesson 06-04
theorem freeze_wins_merged : authorize mergedPack aliceReadsRisky = Decision.deny :=
  forbid_wins mergedPack aliceReadsRisky riskFreeze (by decide) rfl (by decide)

/-- An empty pack denies every request. -/
-- @lesson 06-01
theorem empty_denies (r : Request) : authorize [] r = Decision.deny :=
  default_deny [] r (fun _ hp => nomatch hp)

/-- Alice may delete her own repository: the owner permit applies, and no forbid does. -/
-- @lesson 06-04
theorem owner_may_delete : authorize pack aliceDeletesWeb = Decision.allow :=
  permit_allows pack aliceDeletesWeb ⟨ownerWrite, by decide, rfl, by decide⟩ (by decide)

/-- Swapping two policies of a three-policy pack changes no decision. -/
-- @lesson 09-02
theorem swap_two (r : Request) :
    authorize [keepProtected, adminAll, engRead] r =
      authorize [adminAll, keepProtected, engRead] r :=
  authorize_perm _ _ r (Perm.swap adminAll keepProtected [engRead])

/-- `anyMatch` read back on a pack it was not shown with. -/
-- @lesson 06-03
theorem some_permit : anyMatch Effect.permit aliceReadsWeb [riskFreeze, engRead] = true :=
  (anyMatch_iff Effect.permit aliceReadsWeb [riskFreeze, engRead]).mpr
    ⟨engRead, by decide, rfl, by decide⟩

end Authz.Hidden
