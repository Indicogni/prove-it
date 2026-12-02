<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 32-04-ex2 · Model answer

`choose g hg using hf` turns surjectivity into a function `g` and the proof `hg : ∀ b, f (g b) = b`; `refine ⟨g, hg, ?_⟩` supplies both and leaves injectivity. For injectivity, `intro b₁ b₂ h` gives `h : g b₁ = g b₂`, and `rw [← hg b₁, ← hg b₂, h]` writes the goal `b₁ = b₂` as `f (g b₁) = f (g b₂)`, then uses `h`; the goal closes by `rfl`. The hypothesis `hf` is what makes the proof work: without surjectivity there is no `g` with `f (g b) = b`. The proof rests on `Classical.choice`, so it says that such a `g` exists and nothing about how to compute it; the injectivity part holds for every right inverse, chosen or computed.
