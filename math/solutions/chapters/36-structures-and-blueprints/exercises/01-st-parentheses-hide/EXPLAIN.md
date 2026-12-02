<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 36-01-st · Model answer

`*` groups to the left, so `b * a⁻¹ * a` is the term `(b * a⁻¹) * a`: its two factors are `b * a⁻¹` and `a`, and `a⁻¹` and `a` never sit inside one product. The inverse law's pattern is `?a⁻¹ * ?a`, and Lean reports that it did not find an occurrence of it in the target. Rewriting first with `MyGroup.mul_assoc` turns the term into `b * (a⁻¹ * a)`, where the pattern is a subterm; the inverse law then gives `b * 1`, and `MyGroup.mul_one` gives `b`. The goal looked one step from done because the printed text puts `a⁻¹` next to `a`; the term Lean rewrites has parentheses the printer leaves out.
