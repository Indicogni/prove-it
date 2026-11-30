# SPDX-License-Identifier: MIT
# Round-3 attempts (read by gen.py). Honest variants want "pass"; beginner mistakes want "fail".
H1 = '''theorem not_or_split (p q : Prop) (h : ¬(p ∨ q)) : ¬p ∧ ¬q := by'''
H2 = '''theorem not_or_join (p q : Prop) (h : ¬p ∧ ¬q) : ¬(p ∨ q) := by'''
H3 = '''theorem not_and_of_not_or_not (p q : Prop) (h : ¬p ∨ ¬q) : ¬(p ∧ q) := by'''
T1 = H1[:-3]; T2 = H2[:-3]; T3 = H3[:-3]
G1REF = '''
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)'''

# ---------------- honest variants ----------------
gate('01-ascii-statement-not-or', 'pass', 'statements spelled with Not / Or / And instead of the notation (same terms)',
  g1='theorem not_or_split (p q : Prop) (h : Not (Or p q)) : And (Not p) (Not q) := by' + G1REF,
  g2='theorem not_or_join (p q : Prop) (h : Not p /\\ Not q) : Not (p \\/ q) := by' + '''
  intro hpq
  rcases hpq with hp | hq
  · exact h.1 hp
  · exact h.2 hq''')

gate('02-split-binder-groups', 'pass', '(p : Prop) (q : Prop) and redundant parentheses in the statement',
  g1='theorem not_or_split (p : Prop) (q : Prop) (h : ¬ (p ∨ q)) : (¬p) ∧ (¬q) := by' + G1REF)

gate('03-statement-two-lines', 'pass', 'the statement broken over two lines (Mathlib style)',
  g1='''theorem not_or_split (p q : Prop) (h : ¬(p ∨ q)) :
    ¬p ∧ ¬q := by''' + G1REF,
  g3='''theorem not_and_of_not_or_not (p q : Prop)
    (h : ¬p ∨ ¬q) : ¬(p ∧ q) := by
  intro hpq
  rcases h with hnp | hnq
  · exact hnp hpq.1
  · exact hnq hpq.2''')

gate('04-lambda-unicode', 'pass', 'λ instead of fun (Unicode spelling of the same binder)',
  g1=T1 + '\n  ⟨λ hp => h (Or.inl hp), λ hq => h (Or.inr hq)⟩',
  g2=T2 + '\n  λ hpq => Or.elim hpq h.1 h.2')

gate('05-ascii-dot-bullets', 'pass', 'ASCII . bullets instead of ·',
  g1=H1 + '''
  constructor
  . intro hp
    exact h (Or.inl hp)
  . intro hq
    exact h (Or.inr hq)''')

gate('06-dot-elim-term', 'pass', 'Or.elim through dot notation on the hypothesis',
  g2=T2 + '\n  fun hpq => hpq.elim h.1 h.2',
  g3=T3 + '\n  fun hpq => h.elim (fun hnp => hnp hpq.1) (fun hnq => hnq hpq.2)')

gate('07-exfalso-apply', 'pass', 'exfalso then apply the refuting hypothesis',
  g3=H3 + '''
  intro hpq
  rcases h with hnp | hnq
  · exfalso
    apply hnp
    exact hpq.1
  · apply hnq
    exact hpq.2''')

gate('08-case-tags', 'pass', 'cases then case inl / case inr with names',
  g2=H2 + '''
  intro hpq
  cases hpq
  case inl hp => exact h.1 hp
  case inr hq => exact h.2 hq''')

gate('09-next-after-rcases', 'pass', 'rcases then next blocks',
  g3=H3 + '''
  intro hpq
  rcases h with hnp | hnq
  next => exact hnp hpq.1
  next => exact hnq hpq.2''')

gate('10-and-intro-apply', 'pass', 'apply And.intro, then left / right on the Or goal',
  g1=H1 + '''
  apply And.intro
  · intro hp
    apply h
    left
    exact hp
  · intro hq
    apply h
    right
    exact hq''')

gate('11-have-this', 'pass', 'anonymous have (this) in tactic mode',
  g1=H1 + '''
  have : ¬p := fun hp => h (Or.inl hp)
  exact ⟨this, fun hq => h (Or.inr hq)⟩''')

gate('12-suffices-tactic', 'pass', 'suffices … by in tactic mode',
  g1=H1 + '''
  suffices hnp : ¬p by
    exact ⟨hnp, fun hq => h (Or.inr hq)⟩
  exact fun hp => h (Or.inl hp)''')

gate('13-obtain-typed-and-rcases-and', 'pass', 'obtain with a type and rcases on a conjunction',
  g2=H2 + '''
  obtain ⟨hnp, hnq⟩ : ¬p ∧ ¬q := h
  intro hpq
  rcases hpq with hp | hq
  · exact hnp hp
  · exact hnq hq''',
  g3=H3 + '''
  intro hpq
  rcases hpq with ⟨hp, hq⟩
  rcases h with hnp | hnq
  · exact hnp hp
  · exact hnq hq''')

gate('14-helper-def-in-gap', 'pass', 'an intermediate definition and a helper theorem above the locked theorem, in the gap',
  g1='''/-- Neither proposition holds. -/
def Neither (p q : Prop) : Prop := ¬p ∧ ¬q

theorem neither_of_not_or (p q : Prop) (h : ¬(p ∨ q)) : Neither p q :=
  ⟨fun hp => h (Or.inl hp), fun hq => h (Or.inr hq)⟩

''' + H1 + '''
  exact neither_of_not_or p q h''')

gate('15-helper-different-binders', 'pass', 'helper lemma with its own binder names a b, applied with explicit arguments',
  g3='''theorem nand_of_left (a b : Prop) (na : ¬a) : ¬(a ∧ b) :=
  fun hab => na hab.1

theorem nand_of_right (a b : Prop) (nb : ¬b) : ¬(a ∧ b) :=
  fun hab => nb hab.2

''' + H3 + '''
  rcases h with hnp | hnq
  · exact nand_of_left p q hnp
  · exact nand_of_right p q hnq''')

gate('16-absurd-and-contradiction', 'pass', 'absurd in tactic mode and contradiction',
  g2=H2 + '''
  intro hpq
  rcases hpq with hp | hq
  · exact absurd hp h.1
  · have hnq := h.2
    contradiction''')

gate('17-and-left-right-names', 'pass', 'And.left / And.right / h.left / h.right instead of .1 / .2',
  g2=T2 + '\n  fun hpq => Or.elim hpq (And.left h) h.right',
  g3=T3 + '\n  fun hpq => Or.elim h (fun hnp => hnp hpq.left) (fun hnq => hnq (And.right hpq))')

gate('18-ascii-arrow-in-have', 'pass', 'ASCII -> and Not in a have type, => in fun',
  g1=H1 + '''
  have hnp : p -> False := fun hp => h (Or.inl hp)
  have hnq : Not q := fun hq => h (Or.inr hq)
  exact ⟨hnp, hnq⟩''')

gate('19-intro-anon-pattern-g3', 'pass', 'intro ⟨hp, hq⟩ then <;> with first-free style',
  g3=H3 + '''
  intro ⟨hp, hq⟩
  rcases h with hn | hn <;> contradiction''')

gate('20-binder-after-colon', 'pass', 'the hypothesis moved after the colon (same type), then intro h',
  g1='theorem not_or_split (p q : Prop) : ¬(p ∨ q) → ¬p ∧ ¬q := by\n  intro h' + G1REF)

gate('21-docstrings-and-comments', 'pass', 'doc comment on a helper and block comment lines inside the proof',
  g2='''/-- From both refutations, no disjunction. -/
theorem no_or (p q : Prop) (hnp : ¬p) (hnq : ¬q) : ¬(p ∨ q) := by
  /- split the disjunction
     and refute each case -/
  intro hpq
  rcases hpq with hp | hq
  · exact hnp hp -- left case
  · exact hnq hq -- right case

''' + H2 + '''
  exact no_or p q h.1 h.2''')

gate('22-calc-style-chain', 'pass', 'show … from inside have (term) style, all scheduled',
  g1=H1 + '''
  constructor
  · intro hp
    have hpq : p ∨ q := Or.inl hp
    exact h hpq
  · intro hq
    have hpq : p ∨ q := Or.inr hq
    exact h hpq''')

ex('23-ex-term-anon', 'pass', 'term-mode anonymous constructor with projections',
  g1='theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p :=\n  ⟨h.2, h.1⟩')

ex('24-ex-and-intro-term', 'pass', 'And.intro with And.right / And.left',
  g1='theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p :=\n  And.intro (And.right h) (And.left h)')

ex('25-ex-renamed-binders', 'pass', 'statement binders renamed: (a b : Prop) (hab : a ∧ b)',
  g1='theorem and_swap (a b : Prop) (hab : a ∧ b) : b ∧ a := by\n  obtain ⟨ha, hb⟩ := hab\n  exact ⟨hb, ha⟩')

ex('26-ex-ascii-and', 'pass', 'ASCII /\\ in the statement',
  g1='theorem and_swap (p q : Prop) (h : p /\\ q) : q /\\ p := by\n  obtain ⟨hp, hq⟩ := h\n  exact ⟨hq, hp⟩')

ex('27-ex-constructor-obtain', 'pass', 'obtain then constructor with bullets',
  g1='''theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  obtain ⟨hp, hq⟩ := h
  constructor
  · exact hq
  · exact hp''')

# ---------------- beginner mistakes ----------------
gate('50-mistake-self-recursion', 'fail', 'the theorem used in its own proof',
  g1=H1 + '''
  exact not_or_split p q h''')

gate('51-mistake-later-theorem', 'fail', 'g1 uses not_or_join, declared further down',
  g1=H1 + '''
  have := not_or_join p q
  constructor
  · intro hp
    exact h (Or.inl hp)
  · intro hq
    exact h (Or.inr hq)''')

gate('52-mistake-admit', 'fail', 'admit instead of sorry (Lean 3 habit)',
  g1=H1 + '''
  admit''')

gate('53-mistake-fun-arrow', 'fail', 'fun hp -> … (ASCII arrow instead of =>)',
  g1=T1 + '\n  ⟨fun hp -> h (Or.inl hp), fun hq -> h (Or.inr hq)⟩')

gate('54-mistake-begin-end', 'fail', 'Lean 3 begin … end block',
  g1=T1 + '''
begin
  split,
  { intro hp, exact h (or.inl hp) },
  { intro hq, exact h (or.inr hq) }
end''')

gate('55-mistake-forgot-or-inl', 'fail', 'exact h hp (forgot Or.inl)',
  g1=H1 + '''
  constructor
  · intro hp
    exact h hp
  · intro hq
    exact h (Or.inr hq)''')

gate('56-mistake-missing-parens', 'fail', 'exact h Or.inl hp (missing parentheses)',
  g1=H1 + '''
  constructor
  · intro hp
    exact h Or.inl hp
  · intro hq
    exact h (Or.inr hq)''')

gate('57-mistake-constructor-on-not', 'fail', 'constructor on a ¬(p ∨ q) goal',
  g2=H2 + '''
  constructor
  · exact h.1
  · exact h.2''')

gate('58-mistake-anon-constructor-on-not', 'fail', '⟨…⟩ for a negation goal',
  g2=T2 + '''
  ⟨h.1, h.2⟩''')

gate('59-mistake-backslash-input', 'fail', 'the editor input sequence \\not typed literally (no editor support)',
  g1=H1 + '''
  have hnp : \\not p := fun hp => h (Or.inl hp)
  have hnq : \\not q := fun hq => h (Or.inr hq)
  exact ⟨hnp, hnq⟩''')

gate('60-mistake-have-eq', 'fail', 'have hnp : ¬p = … (= instead of :=)',
  g1=H1 + '''
  have hnp : ¬p = fun hp => h (Or.inl hp)
  exact ⟨hnp, fun hq => h (Or.inr hq)⟩''')

gate('61-mistake-unnamed-cases', 'fail', 'cases without names, then guessed names h_1 / h_2',
  g2=H2 + '''
  intro hpq
  cases hpq
  · exact h.1 h_1
  · exact h.2 h_2''')

gate('62-mistake-missing-second-bullet', 'fail', 'second goal of constructor left unproved',
  g1=H1 + '''
  constructor
  · intro hp
    exact h (Or.inl hp)''')

gate('63-mistake-left-on-and', 'fail', 'left on a ∧ goal',
  g1=H1 + '''
  left
  intro hp
  exact h (Or.inl hp)''')

gate('64-mistake-assume', 'fail', 'Lean 3 assume',
  g2=H2 + '''
  assume hpq,
  cases hpq''')

gate('65-mistake-missing-colon-eq', 'fail', 'by without := on the theorem line',
  g1=H1.replace(':= by', 'by') + G1REF)

gate('66-mistake-caret-for-and', 'fail', '^ typed for ∧ in a have',
  g1=H1 + '''
  have hboth : ¬p ^ ¬q := ⟨fun hp => h (Or.inl hp), fun hq => h (Or.inr hq)⟩
  exact hboth''')

ex('67-ex-mistake-wrong-order', 'fail', '⟨h.1, h.2⟩: the sides not swapped',
  g1='theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p :=\n  ⟨h.1, h.2⟩')

ex('68-ex-mistake-exact-h', 'fail', 'exact h',
  g1='theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by\n  exact h')

# ---------------- batch 2 ----------------
gate('28-all-binders-after-colon', 'pass', 'every binder after the colon: ∀ p q : Prop, … → …',
  g2='theorem not_or_join : ∀ p q : Prop, ¬p ∧ ¬q → ¬(p ∨ q) := by' + '''
  intro p q h hpq
  rcases hpq with hp | hq
  · exact h.1 hp
  · exact h.2 hq''')

gate('29-check-in-gap', 'pass', '#check (01-02) after the proof to look at the statement',
  g1=H1 + G1REF + '''

#check not_or_split''')

gate('30-no-space-application', 'fail', 'h(Or.inl hp) with no space before the parenthesis (Lean 4 rejects it: fail is right; judge the message)',
  g1=H1 + '''
  constructor
  · intro hp
    exact h(Or.inl hp)
  · intro hq
    exact h(Or.inr hq)''')

gate('31-blank-lines-in-gap', 'pass', 'blank lines and a comment line at the top and bottom of a gap',
  g1='''
-- my answer
''' + H1 + G1REF + '''

''')

gate('32-comment-on-theorem-line', 'pass', 'an end-of-line comment after := by',
  g1=H1 + ' -- refute each side' + G1REF)

gate('33-unfolded-not-in-statement', 'fail', 'statement hypothesis written as (p ∨ q) → False (strict lock: fail is right; judge the message)',
  g1='theorem not_or_split (p q : Prop) (h : (p ∨ q) → False) : ¬p ∧ ¬q := by' + G1REF)

gate('34-pipe-left', 'fail', 'h <| Or.inl hp (not scheduled; judge the message)',
  g1=H1 + '''
  constructor
  · intro hp
    exact h <| Or.inl hp
  · intro hq
    exact h <| Or.inr hq''')

gate('35-not-elim-dot', 'pass', 'Not.elim through dot notation: (h.1 hp).elim and hnp.elim',
  g2=T2 + '\n  fun hpq => Or.elim hpq (fun hp => (h.1 hp).elim) (fun hq => h.2.elim hq)')

gate('69-mistake-bullet-lookalike', 'fail', '• (U+2022) typed for the bullet ·',
  g1=H1 + '''
  constructor
  • intro hp
    exact h (Or.inl hp)
  • intro hq
    exact h (Or.inr hq)''')

gate('70-mistake-duplicate-theorem', 'fail', 'a first draft of the theorem kept above the final one',
  g1=H1 + '''
  sorry

''' + H1 + G1REF)

gate('71-mistake-helper-steals-later-name', 'fail', 'a helper in g1 named not_or_join, then g2 declares it again',
  g1=H1 + G1REF + '''

theorem not_or_join (p q : Prop) (hnp : ¬p) (hnq : ¬q) : ¬(p ∨ q) :=
  fun hpq => Or.elim hpq hnp hnq''')

gate('72-mistake-have-sorry', 'fail', 'one have left as sorry inside an otherwise finished proof',
  g1=H1 + '''
  have hnp : ¬p := sorry
  exact ⟨hnp, fun hq => h (Or.inr hq)⟩''')

gate('73-mistake-intro-too-many', 'fail', 'intro hpq hp on ¬(p ∨ q): one name too many',
  g2=H2 + '''
  intro hpq hp
  rcases hpq with hp | hq
  · exact h.1 hp
  · exact h.2 hq''')

gate('74-mistake-exact-and-on-or-hyp', 'fail', 'obtain ⟨hnp, hnq⟩ := h on the ∨ hypothesis of g3',
  g3=H3 + '''
  intro hpq
  obtain ⟨hnp, hnq⟩ := h
  exact hnp hpq.1''')

gate('75-mistake-cdot-shorthand-for-bullet-typo', 'fail', 'bullet written as - (Markdown habit)',
  g1=H1 + '''
  constructor
  - intro hp
    exact h (Or.inl hp)
  - intro hq
    exact h (Or.inr hq)''')

gate('76-mistake-dollar', 'fail', 'Lean 3 $ application',
  g1=H1 + '''
  constructor
  · intro hp
    exact h $ Or.inl hp
  · intro hq
    exact h $ Or.inr hq''')

# ---------------- batch 3 ----------------
gate('36-intro-shadows-prop-name', 'pass', 'intro p reuses the name of the proposition p (hygienic, valid)',
  g1=H1 + '''
  constructor
  · intro p
    exact h (Or.inl p)
  · intro q
    exact h (Or.inr q)''')

gate('77-mistake-empty-proof', 'fail', 'sorry deleted, nothing written yet after := by',
  g1=H1 + '\n')

gate('78-mistake-marker-alone', 'fail', 'sorry deleted, the -- GAP comment kept alone on its line',
  g1=H1 + '\n  -- GAP')

gate('79-mistake-grind', 'fail', 'grind from a web answer (core tactic, later chapter)',
  g1=H1 + '\n  grind', g2=H2 + '\n  grind', g3=H3 + '\n  grind')

gate('80-mistake-simp', 'fail', 'simp from a web answer',
  g1=H1 + '\n  simp_all', g2=H2 + '\n  simp_all', g3=H3 + '\n  intro hpq\n  simp_all')

ex('81-ex-mistake-cases-early', 'fail', 'cases (05-02) in a 05-01 exercise',
  g1='''theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p := by
  cases h with
  | intro hp hq => exact ⟨hq, hp⟩''')

# ---------------- batch 4 ----------------
gate('37-h-used-only-by-contradiction', 'pass', 'h never named: contradiction and assumption find it',
  g1=H1 + '''
  constructor
  · intro hp
    have hpq : p ∨ q := Or.inl hp
    contradiction
  · intro hq
    have hpq : p ∨ q := Or.inr hq
    contradiction''')

gate('38-h-used-only-by-assumption', 'pass', 'h never named: assumption closes the goal with it',
  g2=H2 + '''
  intro hpq
  have hnp : ¬p := by
    apply And.left
    assumption
  have hnq : ¬q := by
    apply And.right
    assumption
  rcases hpq with hp | hq
  · exact hnp hp
  · exact hnq hq''')

# ---------------- batch 5 ----------------
gate('39-reorder-theorems', 'pass', 'not_or_join moved up into g1 (both regions belong to the learner) and used by not_or_split; g2 left with a comment',
  g1=H2 + '''
  intro hpq
  rcases hpq with hp | hq
  · exact h.1 hp
  · exact h.2 hq

''' + H1 + G1REF,
  g2='-- moved up: not_or_join is proved in g1')

gate('40-ascii-forall-arrow', 'pass', 'forall and -> spelled in ASCII in the statement',
  g2='theorem not_or_join : forall p q : Prop, Not p /\\ Not q -> Not (p \\/ q) := by' + '''
  intro p q h hpq
  rcases hpq with hp | hq
  · exact h.1 hp
  · exact h.2 hq''')
