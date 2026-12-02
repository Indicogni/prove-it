<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 24-01-st · Model answer

`rw [encodeFrame]` (`w1`) writes the frame out as the length byte in front of the payload, and `rw [decodeExact]` (`w2`) replaces the decoder by the branch for a non-empty buffer, so the `if` appears there, comparing `payload.length` with the length byte read back as a number. `rw [toNat_lenByte payload.length h]` (`w3`) turns that read-back length into `payload.length`, and it needs `h : payload.length < 256`, because one byte keeps a number only below 256. After it both sides of the comparison are the same, and `ite_eq_left rfl` (`w4`) takes the first branch. Only `w3` uses `h`: drop the hypothesis and the proof stops there, with the length byte still in the goal.
