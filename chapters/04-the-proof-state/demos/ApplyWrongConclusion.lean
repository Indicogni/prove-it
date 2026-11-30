-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ApplyWrongConclusion
Lesson 04-03, the share service. The goal is `canView`. The proof applies the download rule, whose
conclusion is something else. What does Lean report, and what does it print after the message?
-/
namespace ApplyWrongConclusion

theorem may_view (member canView canDownload : Prop) (viewRule : member → canView)
    (downloadRule : member → canDownload) (hMember : member) : canView := by
  apply downloadRule

end ApplyWrongConclusion
