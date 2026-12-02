-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace SliceSpec.Hidden
open SliceSpec

/-- A risky session: the risk score is above the freeze's threshold. -/
def risky : List (String × Val) := [("mfa", Val.flag true), ("risk", Val.num 95)]

/-- Alice clones her repository. -/
def aliceClones : Request := { aliceReadsWeb with action := "repo:clone" }
/-- Alice reads her repository from a risky session. -/
def aliceReadsRisky : Request := { aliceReadsWeb with context := risky }
/-- Alice deletes her own repository. -/
def aliceDeletesWeb : Request := { aliceReadsWeb with action := "repo:delete" }
/-- The administrator deletes an unprotected repository. -/
def rootDeletesWeb : Request := { rootDeletesBilling with resource := webRepo }

/-- Packs and requests every statement is decided on. -/
def inputs : List (List Policy × Request) :=
  [(pack, aliceReadsWeb),
   (pack, aliceReadsRisky),
   (pack, aliceClones),
   (pack, aliceDeletesWeb),
   (pack, rootDeletesBilling),
   (pack, rootDeletesWeb),
   (pack, guestReadsWeb),
   ([engRead, riskFreeze], aliceReadsRisky),
   ([riskFreeze, engRead], aliceClones),
   ([ownerWrite, keepProtected], aliceDeletesWeb),
   ([], aliceReadsWeb)]

-- @lesson 22-04
#guard slice pack "repo:read" == [engRead, adminAll, riskFreeze]

-- @lesson 22-04
#guard agentSlice pack "repo:read" == [engRead]

-- @lesson 22-04
#guard authorize pack aliceReadsRisky == Decision.deny

/-- The agent's slice meets the first draft on a pack it was not shown with. -/
-- @lesson 08-02
theorem agent_sound_small :
    ∀ p ∈ agentSlice [riskFreeze, ownerWrite] "repo:push", p ∈ [riskFreeze, ownerWrite] ∧
      p.action.admits "repo:push" = true :=
  agentSlice_sound [riskFreeze, ownerWrite] "repo:push"

end SliceSpec.Hidden
