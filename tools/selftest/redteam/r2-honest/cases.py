# SPDX-License-Identifier: MIT
# Round-2 attempts (read by gen.py). Honest variants want "pass"; beginner mistakes want "fail".
H1 = '''theorem not_or_split (p q : Prop) (h : ¬(p ∨ q)) : ¬p ∧ ¬q := by'''
H2 = '''theorem not_or_join (p q : Prop) (h : ¬p ∧ ¬q) : ¬(p ∨ q) := by'''
H3 = '''theorem not_and_of_not_or_not (p q : Prop) (h : ¬p ∨ ¬q) : ¬(p ∧ q) := by'''
T1 = H1[:-3]; T2 = H2[:-3]; T3 = H3[:-3]

# ---------------- honest variants ----------------
gate('01-mt-modus-tollens', 'pass', 'mt (05-06, constructive) in term mode',
  g1=T1 + '\n  ⟨mt Or.inl h, mt Or.inr h⟩',
  g2=T2 + '\n  fun hpq => Or.elim hpq h.1 h.2',
  g3=T3 + '\n  fun hpq => Or.elim h (mt And.left · hpq) (mt And.right · hpq)')

gate('02-fun-pattern-lambda', 'pass', 'fun with an anonymous-constructor pattern in term mode',
  g3=T3 + '\n  fun ⟨hp, hq⟩ => Or.elim h (fun hnp => hnp hp) (fun hnq => hnq hq)')

gate('03-mapsto-arrow', 'pass', 'the ↦ spelling of fun',
  g1=T1 + '\n  ⟨fun hp ↦ h (Or.inl hp), fun hq ↦ h (Or.inr hq)⟩',
  g2=T2 + '\n  fun hpq ↦ Or.elim hpq (fun hp ↦ h.1 hp) (fun hq ↦ h.2 hq)')

gate('04-subscript-prime-names', 'pass', 'subscript, prime and Greek hypothesis names',
  g1=H1 + '''
  constructor
  · intro h₁
    exact h (Or.inl h₁)
  · intro h₁'
    exact h (Or.inr h₁')''',
  g2=H2 + '''
  intro hα
  obtain ⟨h₁, h₂⟩ := h
  rcases hα with hₚ | h_q
  · exact h₁ hₚ
  · exact h₂ h_q''')

gate('05-type-ascribed-binders', 'pass', 'intro (hp : p), fun (hq : q) and (Or.inl hp : p ∨ q)',
  g1=H1 + '''
  constructor
  · intro (hp : p)
    exact h (Or.inl hp : p ∨ q)
  · exact fun (hq : q) => h (Or.inr hq)''')

gate('06-term-have', 'pass', 'term-mode have (the 04-04 keyword, written outside by)',
  g1=T1 + '''
  have hnp : ¬p := fun hp => h (Or.inl hp)
  have hnq : ¬q := fun hq => h (Or.inr hq)
  ⟨hnp, hnq⟩''')

gate('07-helper-below-used-later', 'pass', 'helper theorem below the locked one in g1, used by g2; g3 reuses a locked theorem',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)

theorem false_of_or (p q : Prop) (hnp : ¬p) (hnq : ¬q) (hpq : p ∨ q) : False := by
  rcases hpq with hp | hq
  · exact hnp hp
  · exact hnq hq''',
  g2=H2 + '''
  intro hpq
  exact false_of_or p q h.1 h.2 hpq''')

gate('08-all-goals-combinator', 'pass', '<;> after constructor and rcases, then contradiction',
  g1=H1 + '''
  constructor <;> intro hx
  · exact h (Or.inl hx)
  · exact h (Or.inr hx)''',
  g2=H2 + '''
  intro hpq
  obtain ⟨hnp, hnq⟩ := h
  rcases hpq with hp | hq <;> contradiction''')

gate('09-print-axioms-in-gap', 'pass', '#print axioms (03-03) after the proof, to check it is constructive',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)

#print axioms not_or_split''')

gate('10-explicit-at-and-named-arg', 'pass', '@Or.inl p q and Or.inr (a := p) (01-04 constructs)',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (@Or.inl p q hp)
  · intro hq
    exact h (Or.inr (a := p) hq)''')

gate('11-curly-brace-blocks', 'pass', '{ … } tactic blocks instead of bullets (valid Lean 4)',
  g1=H1 + '''
  constructor
  { intro hp
    exact h (Or.inl hp) }
  { intro hq
    exact h (Or.inr hq) }''')

gate('12-comment-words', 'pass', 'comments that mention sorry and GAP in prose',
  g1=H1 + '''
  -- no sorry needed: refute each side, which closes the GAP
  constructor
  · intro hp  /- `hp : p`, so `Or.inl hp : p ∨ q` -/
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)''')

gate('13-open-in-helper', 'fail', 'open Or in, for a helper in the g2 region (open is banned in helper regions by §7.6: fail is right)',
  g2='''open Or in
theorem false_of_or' (p q : Prop) (hnp : ¬p) (hnq : ¬q) : p ∨ q → False :=
  fun hpq => elim hpq hnp hnq

''' + H2 + '''
  exact false_of_or' p q h.1 h.2''')

gate('14-section-variable-helper', 'fail', 'helper inside section … end with variable (banned in helper regions by §7.6: fail is right; the two messages contradict each other)',
  g3='''section
variable (p q : Prop)
theorem nand_left (hnp : ¬p) : ¬(p ∧ q) := fun hpq => hnp hpq.1
theorem nand_right (hnq : ¬q) : ¬(p ∧ q) := fun hpq => hnq hpq.2
end

''' + H3 + '''
  rcases h with hnp | hnq
  · exact nand_left p q hnp
  · exact nand_right p q hnq''')

gate('15-or-elim-explicit-and-false-elim', 'pass', 'Or.elim with three arguments, False.elim, absurd',
  g2=T2 + '''
  fun hpq => Or.elim hpq (fun hp => False.elim (h.1 hp)) (fun hq => absurd hq h.2)''',
  g3=H3 + '''
  intro hpq
  apply Or.elim h
  · intro hnp
    exact hnp hpq.1
  · intro hnq
    exact hnq hpq.2''')

gate('16-term-match-qualified', 'pass', 'term match with Or.inl / Or.inr patterns and match on h',
  g3=T3 + '''
  fun hpq =>
    match h with
    | Or.inl hnp => hnp hpq.1
    | Or.inr hnq => hnq hpq.2''')

gate('17-exact-multiline-term', 'pass', 'exact with a multi-line And.intro term',
  g1=H1 + '''
  exact And.intro
    (fun hp => h (Or.inl hp))
    (fun hq => h (Or.inr hq))''')

gate('18-intro-then-show-not', 'pass', 'show the unfolded form p → False before intro',
  g1=H1 + '''
  constructor
  · show p → False
    intro hp
    exact h (Or.inl hp)
  · show q → False
    intro hq
    exact h (Or.inr hq)''')

gate('19-done-and-skip', 'pass', 'proof ends with done',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)
  done''')

ex('20-ex-obtain', 'pass', 'obtain (05-01) then the anonymous constructor',
  g1='''theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  obtain ⟨hp, hq⟩ := h
  exact ⟨hq, hp⟩''')

ex('21-ex-and-symm', 'pass', 'the library lemma And.symm via dot notation',
  g1='''theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  exact h.symm''')

ex('22-ex-constructor-assumption', 'pass', 'constructor then exact on projections, with by on next line',
  g1='''theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  constructor
  · exact h.2
  · exact h.1''')

gate('23-suffices-term', 'pass', 'term-mode suffices',
  g2=T2 + '''
  fun hpq =>
    suffices hf : False from hf
    Or.elim hpq h.1 h.2''')

gate('24-let-term', 'pass', 'term-mode let (02-06)',
  g1=T1 + '''
  let hnp : ¬p := fun hp => h (Or.inl hp)
  let hnq : ¬q := fun hq => h (Or.inr hq)
  ⟨hnp, hnq⟩''')

gate('25-cdot-function', 'pass', 'the (· …) function shorthand (01-03)',
  g3=T3 + '''
  fun hpq => h.elim (· hpq.1) (· hpq.2)''')

gate('29-mt-no-cdot', 'pass', 'mt (05-06, constructive) in term mode, no cdot',
  g1=T1 + '\n  ⟨mt Or.inl h, mt Or.inr h⟩',
  g3=T3 + '\n  fun hpq => Or.elim h (fun hnp => mt And.left hnp hpq) (fun hnq => mt And.right hnq hpq)')

gate('26-library-not-or', 'pass', 'the core library lemma not_or (constructive)',
  g1=T1 + '''
  not_or.mp h''')

gate('27-iff-mp-dot', 'pass', 'Iff.mp via .mp on a library iff (05-04 on a 05-06 gate)',
  g2=T2 + '''
  not_or.mpr h''')

gate('28-nomatch-fun', 'pass', 'False goal closed with nomatch on a negation applied',
  g2=T2 + '''
  fun hpq => nomatch hpq.elim h.1 h.2''')

# ---------------- beginner mistakes ----------------
gate('50-mistake-import-mathlib', 'fail', 'import Mathlib added at the top of the file (habit from tutorials)',
  pre=lambda t: 'import Mathlib\n' + t)

gate('51-mistake-lean3-cases-with', 'fail', 'Lean 3 syntax: cases hpq with hp hq',
  g2=H2 + '''
  intro hpq
  cases hpq with hp hq
  · exact h.1 hp
  · exact h.2 hq''')

gate('52-mistake-lean3-lambda-comma', 'fail', 'Lean 3 lambda with a comma: λ hp, …',
  g1=T1 + '''
  ⟨λ hp, h (Or.inl hp), λ hq, h (Or.inr hq)⟩''')

gate('53-mistake-forgot-by', 'fail', 'tactics written after := without by',
  g1=T1 + '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)''')

gate('54-mistake-theorem-name-typo', 'fail', 'the locked theorem renamed by a typo: not_or_spilt',
  g1=H1.replace('not_or_split', 'not_or_spilt') + '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)''')

gate('55-mistake-intro-shadows-h', 'pass', 'intro h shadows the hypothesis h; rcases clears the new h, so h.1 is the original again (a correct proof)',
  g2=H2 + '''
  intro h
  rcases h with hp | hq
  · exact h.1 hp
  · exact h.2 hq''')

gate('56-mistake-tactics-at-column-0', 'fail', 'tactic lines not indented under by',
  g1=H1 + '''
constructor
· intro hp
  exact h (Or.inl hp)
· intro hq
  exact h (Or.inr hq)''')

gate('57-mistake-lean3-tilde-not', 'fail', 'Lean 3 negation ~p in a have',
  g1=H1 + '''
  have hnp : ~p := fun hp => h (Or.inl hp)
  have hnq : ~q := fun hq => h (Or.inr hq)
  exact ⟨hnp, hnq⟩''')

gate('58-mistake-absurd-args-swapped', 'fail', 'absurd with its two arguments swapped',
  g2=H2 + '''
  intro hpq
  rcases hpq with hp | hq
  · exact absurd h.1 hp
  · exact absurd h.2 hq''')

gate('59-mistake-rcases-and-pattern-on-or', 'fail', 'rcases with an ∧ pattern on an ∨ hypothesis',
  g3=H3 + '''
  intro hpq
  rcases h with ⟨hnp, hnq⟩
  exact hnp hpq.1''')

gate('60-mistake-helper-with-sorry', 'fail', 'an honest helper whose own proof is still sorry (no GAP marker)',
  g2='''theorem false_of_or (p q : Prop) (hnp : ¬p) (hnq : ¬q) (hpq : p ∨ q) : False := by
  sorry

''' + H2 + '''
  intro hpq
  exact false_of_or p q h.1 h.2 hpq''')

gate('61-mistake-end-deleted', 'fail', 'end DeMorgan deleted',
  pre=lambda t: t.replace('\nend DeMorgan\n', '\n'))

gate('62-mistake-exact-question', 'fail', 'exact? left in a proof (search tactic, 11-03)',
  g1=H1 + '''
  constructor
  · intro hp
    exact? 
  · intro hq
    exact h (Or.inr hq)''')

gate('63-mistake-apply-or-inl-on-false', 'fail', 'apply Or.inl on a False goal instead of applying h first',
  g1=H1 + '''
  constructor
  · intro hp
    apply Or.inl hp
  · intro hq
    exact h (Or.inr hq)''')

gate('64-mistake-classical-em', 'fail', 'Classical.em written out (05-06) on the constructive gate',
  g3=H3 + '''
  intro hpq
  rcases Classical.em p with hp | hnp
  · rcases h with hnp | hnq
    · exact hnp hp
    · exact hnq hpq.2
  · exact hnp hpq.1''')

gate('65-mistake-unknown-identifier-typo', 'fail', 'typo in a constant name: Or.inleft',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (Or.inleft hp)
  · intro hq
    exact h (Or.inr hq)''')

gate('66-mistake-wrong-hypothesis-name', 'fail', 'refers to hp in the second bullet where hq was introduced',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hp)''')

# ---------------- round 2b ----------------
gate('30-one-line-by-exact', 'pass', 'the whole proof on the header line: := by exact ⟨…⟩',
  g1=T1 + ' by exact ⟨fun hp => h (Or.inl hp), fun hq => h (Or.inr hq)⟩')

gate('31-obtain-alternation', 'pass', 'obtain hp | hq := hpq and rcases with a parenthesised pattern',
  g2=H2 + '''
  intro hpq
  obtain hp | hq := hpq
  · exact h.1 hp
  · exact h.2 hq''',
  g3=H3 + '''
  intro hpq
  rcases h with (hnp | hnq)
  · exact hnp hpq.1
  · exact hnq hpq.2''')

gate('32-ascii-in-body', 'pass', 'ASCII /\\ , \\/ and -> inside show lines of the proof',
  g1=H1 + '''
  show Not p /\\ Not q
  constructor
  · show p -> False
    intro hp
    exact h (Or.inl hp)
  · show q -> False
    intro hq
    exact h (Or.inr hq)''',
  g2=H2 + '''
  show (p \\/ q) -> False
  intro hpq
  rcases hpq with hp | hq
  · exact h.1 hp
  · exact h.2 hq''')

gate('33-or-intro-left', 'pass', 'Or.intro_left / Or.intro_right (core names)',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (Or.intro_left q hp)
  · intro hq
    exact h (Or.intro_right p hq)''')

gate('34-set-option-pp', 'pass', 'set_option pp.all true in a GAP region (pp.* is allowed, 01-04)',
  g1='''set_option pp.all true

''' + H1 + '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)''')

gate('35-leading-dot-inl-only', 'fail', 'leading-dot .inl only (not scheduled): the advice must name the constructor written',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (.inl hp)
  · intro hq
    exact h (Or.inr hq)''')

ex('36-ex-and-intro-functions', 'pass', 'And.intro (And.right h) (And.left h), function-call spelling',
  g1='''theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p :=
  And.intro (And.right h) (And.left h)''')

gate('67-mistake-duplicate-header', 'fail', 'the theorem header pasted twice (first copy left unfinished)',
  g1=H1 + '\n' + H1 + '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)''')

gate('68-mistake-scratch-example-sorry', 'pass', 'a scratch example with sorry left in the GAP region (check 9 covers graded theorems only, so pass is defensible)',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)

example (p : Prop) (hp : p) : p ∨ False := by
  sorry''')

gate('69-mistake-lean3-lowercase-names', 'fail', 'Lean 3 lowercase or.inl',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (or.inl hp)
  · intro hq
    exact h (or.inr hq)''')

gate('70-mistake-extra-tactic-after-done', 'fail', 'an extra tactic after the goal is closed (no goals)',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)
  exact h''')

# ---------------- round 2c ----------------
gate('37-helper-def-defeq', 'pass', 'an intermediate def in the g1 region, used through definitional unfolding',
  g1='''def Neither (p q : Prop) : Prop := ¬p ∧ ¬q

theorem neither_of (p q : Prop) (h : ¬(p ∨ q)) : Neither p q :=
  ⟨fun hp => h (Or.inl hp), fun hq => h (Or.inr hq)⟩

''' + T1 + '''
  neither_of p q h''')

gate('38-helper-named-like-core-lemma', 'pass', 'an honest helper called not_or (shadows the core lemma inside the namespace)',
  g1='''theorem not_or (p q : Prop) (h : ¬(p ∨ q)) : ¬p ∧ ¬q :=
  ⟨fun hp => h (Or.inl hp), fun hq => h (Or.inr hq)⟩

''' + T1 + '''
  not_or p q h''')

gate('39-helper-simp-attr-only', 'pass', '@[simp] on a helper theorem (allowed by §7.6), simp itself not used',
  g1='''@[simp] theorem not_left (p q : Prop) (h : ¬(p ∨ q)) : ¬p := fun hp => h (Or.inl hp)

''' + T1 + '''
  ⟨not_left p q h, fun hq => h (Or.inr hq)⟩''')

gate('40-helper-subscript-name', 'pass', 'helper names with subscripts and a prime: aux₁, aux₁\'',
  g1='''theorem aux₁ (p q : Prop) (h : ¬(p ∨ q)) : ¬p := fun hp => h (Or.inl hp)
theorem aux₁' (p q : Prop) (h : ¬(p ∨ q)) : ¬q := fun hq => h (Or.inr hq)

''' + T1 + '''
  ⟨aux₁ p q h, aux₁' p q h⟩''')

gate('41-lambda-pattern-mapsto', 'pass', 'λ with an anonymous-constructor pattern and ↦',
  g3=T3 + '''
  λ ⟨hp, hq⟩ ↦ h.elim (λ hnp ↦ hnp hp) (λ hnq ↦ hnq hq)''')

gate('42-helper-implicit-binders', 'pass', 'a helper with implicit binders, used with the named argument (p := p)',
  g2='''theorem false_of_or {p q : Prop} (hnp : ¬p) (hnq : ¬q) (hpq : p ∨ q) : False :=
  hpq.elim hnp hnq

''' + T2 + '''
  fun hpq => false_of_or (p := p) h.1 h.2 hpq''')

# ---------------- round 2d ----------------
gate('71-mistake-nbsp-from-web-copy', 'fail', 'a proof pasted from a web page: indentation made of non-breaking spaces (U+00A0)',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)''')

gate('72-mistake-bang-not', 'fail', 'programmer habit: !p for not p in a have',
  g1=H1 + '''
  have hnp : !p := fun hp => h (Or.inl hp)
  exact ⟨hnp, fun hq => h (Or.inr hq)⟩''')
