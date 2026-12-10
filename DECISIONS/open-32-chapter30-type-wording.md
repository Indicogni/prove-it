<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-32 For the chapter 30 owner: "`Type*` is let G be a set"

Status: resolved 2026-12-02 ("Request"; chapter 30 applied the wording, chapter 30 fixer, round 1). Recorded 2026-12-02 by the chapter 32 fixer (round 1).

## Evidence

`math/chapters/30-meeting-mathlib/lessons/01-setting-up-the-math-package-and.md`, line 364: "`variable {G : Type*} [Group G]` is "let G be a group" at the top of a section. `Type*` is "let G be a set", with the universe Lean works in left implicit, …". Chapter 32's main misconception is M54, "a set is a type", and 32-01 spends its first section separating the two: a type is checked by Lean, a set is a value of type `Set α` whose memberships are proved. Reviewers of chapter 32 (mathematician and beginner readers) flagged that a learner arrives from chapter 30 having been told the opposite in so many words.

## What chapter 32 does now

32-01, section "A type is not a set", acknowledges the earlier reading in one sentence: in chapter 30, `variable {G : Type*}` was read "let G be a set"; that reading is about roles (a type plays the part a carrier set plays on paper), and Lean keeps the two apart because a typing is checked and a membership is proved.

## Request

Reword the 30-01 sentence to the role reading, for example: "`Type*` plays the part of 'let G be a set' on paper: `G` is a type, the collection every element is drawn from, with the universe left implicit. Lean keeps types and sets apart (lesson 32-01)." When it changes, chapter 32 can drop "In chapter 30, … was read …" or keep it as a pointer.

**Chapter applied (chapter 30 fixer, round 1, 2026-12-02).** The sentence is gone from 30-01: the binder line moved to 30-04, whose `:::from-math` now reads "`variable {G : Type*} [Group G]` is 'let G be a group'", and `Type*` is explained in the trunk as "a type, at a size level that Lean picks", with no claim that a type is a set. Chapter 32 can drop "In chapter 30, … was read …" or keep it as a pointer to the role reading.
