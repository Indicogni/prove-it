<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 36-01-ex3 · Model answer

The inverse law has the shape `?a⁻¹ * ?a`, and `a * a⁻¹` is not of that shape, so it cannot be rewritten directly. `apply mul_left_cancel (a := a⁻¹)` replaces the goal by `a⁻¹ * (a * a⁻¹) = a⁻¹ * 1`; regrouping, the inverse law, the left identity and the right identity turn both sides into `a⁻¹`. For `mul_inv_rev`, cancelling `a * b` on the left gives `a * b * (a * b)⁻¹ = a * b * (b⁻¹ * a⁻¹)`; the new law turns the left side into `1`, and regrouping the right side to `a * (b * b⁻¹ * a⁻¹)` lets it collapse to `a * a⁻¹`, then to `1`. The reversed order is forced: `b⁻¹` must meet `b` first. Both results follow from the four laws, so every `MyGroup` has a two-sided inverse.
