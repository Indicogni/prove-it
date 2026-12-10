-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The learner states `minute_not_respected` in region s2. The check
-- below pins its meaning. Accepted: the negated obligation itself (with the relation written out
-- or as `sameHour`), the same with the hypothesis an equation of buckets, and the forms "two
-- timestamps in one hour (or one bucket) with different minutes". Anything else fails with a
-- readable message.
namespace HourBuckets.Hidden
open HourBuckets

/-- Your `minute_not_respected` says that "minute within the hour" is not a function of the hour
bucket: the obligation of a lift fails for `t / 60 % 60`. -/
-- @lesson 41-00
theorem minute_not_respected_meaning :
    ¬ ∀ a b : Nat, a / 3600 = b / 3600 → a / 60 % 60 = b / 60 % 60 := by
  first
  | exact minute_not_respected
  | intro h
    exact minute_not_respected (fun a b hab => h a b (Quotient.exact hab))
  | intro h
    obtain ⟨a, b, hab, hne⟩ := minute_not_respected
    exact hne (h a b hab)
  | intro h
    obtain ⟨a, b, hab, hne⟩ := minute_not_respected
    exact hne (h a b (Quotient.exact hab))
  | exfalso
    fail "your `minute_not_respected` does not say that the minute within the hour, `t / 60 % 60`, is not a function of the hour bucket: state the negation of the obligation `Quotient.lift` would need for it, about every two timestamps in the same hour"

end HourBuckets.Hidden
