<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09 For the chapter 08 owner: "increasing" versus "non-decreasing" for `Sorted`

Status: no action needed (checked by the chapter 09 fixer, round 1, 2026-12-01). Filed because a 09-02 review asked for it; kept so the question is not raised again.

## Evidence

The review asked to tell the chapter 08 owner that 08-06 calls `Sorted` "increasing". `grep -rn increasing chapters/08-induction/` finds no occurrence. `chapters/08-induction/lessons/06-*.md` line 188 already says: "`Sorted` says a list of numbers is in non-decreasing order (each element at most the next), with three rules."

## What the chapter does now

09-02 uses the same wording ("non-decreasing", "at most", not "less than") and shows a derivation with a repeated element, `Sorted [1, 3, 3, 7]`.

## Request

None. The two chapters agree.
