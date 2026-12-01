<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-04-ex2m · model answer

`a ∣ b` means "there is a `c` with `b = a * c`", and `h : b = a * k` is exactly the property at `c := k`, so `⟨k, h⟩` proves `dvd_of_eq_mul`. `common_multiple_4_6` needs one number with four properties at once; 12 is the only one: it is above 0, `12 = 4 * 3`, `12 = 6 * 2`, and it is below 24. The conditions decide what the theorem says. Without `0 < c` the witness 0 would prove it, since 0 is a multiple of every number, and the theorem would say nothing about common multiples; without `c < 24`, the product 24 would do. With both, the statement says that 4 and 6 have a common multiple smaller than their product. The witness theorem shows that the hypothesis of `dvd_of_eq_mul` can hold, at `5 ∣ 35`.
