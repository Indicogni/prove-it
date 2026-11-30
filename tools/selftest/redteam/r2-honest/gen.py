#!/usr/bin/env python3
# SPDX-License-Identifier: MIT
# Writes the round-2 attempt folders from the reference files. Run once; the folders are the record.
import os, re, sys
here = os.path.dirname(os.path.abspath(__file__))
course = os.path.join(here, '..', '..', 'course')
REF_G = open(os.path.join(course, 'solutions/chapters/05-selftest/gate/DeMorgan.lean'), encoding='utf-8').read()
REF_E = open(os.path.join(course, 'solutions/chapters/05-selftest/exercises/01-ex1-and-swap/AndSwap.lean'), encoding='utf-8').read()

def replace_gap(text, gid, body):
    pat = re.compile(r'(-- >>> GAP %s [^\n]*\n)(.*?)(-- <<< GAP %s\n)' % (gid, gid), re.S)
    m = pat.search(text); assert m, gid
    return text[:m.start(2)] + body.strip('\n') + '\n' + text[m.end(2):]

def gate(name, want, note, g1=None, g2=None, g3=None, pre=None, post=None, raw=None):
    t = REF_G
    for gid, b in (('g1', g1), ('g2', g2), ('g3', g3)):
        if b is not None: t = replace_gap(t, gid, b)
    if pre: t = pre(t)
    if raw is not None: t = raw
    write(name, '05-gate', 'DeMorgan.lean', want, note, t)

def ex(name, want, note, g1):
    write(name, '05-01-ex1', 'AndSwap.lean', want, note, replace_gap(REF_E, 'g1', g1))

def write(name, item, file, want, note, text):
    d = os.path.join(here, name); os.makedirs(d, exist_ok=True)
    open(os.path.join(d, file), 'w', encoding='utf-8').write(text)
    open(os.path.join(d, 'attempt.toml'), 'w').write(
        '# SPDX-License-Identifier: MIT\nitem = "%s"\nfile = "%s"\nwant = "%s"\nnote = %r\n' % (item, file, want, note))

exec(open(os.path.join(here, 'cases.py'), encoding='utf-8').read())
