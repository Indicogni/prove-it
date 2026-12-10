// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Indicogni LLC
//
// Phase 5 site fixes (AUDIT-LOG/site.md, "Phase 5: the site findings"): the course map and the
// spine figure, accessible tables, summaries and answer lines, the Goal Tree's hypothesis lines,
// the Your computer page's terminal figure, and, on the built site, the gate in the lesson flow,
// Windows commands, the home page wording and counts, titles, the 404 and forwarding pages.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, mkdtempSync, rmSync, existsSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { tmpdir } from 'node:os';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { render, renderInline } from '../lib/md.mjs';
import { validateFigure, courseMapSvg, terminalSvg, goalTreeSvg } from '../lib/figgen.mjs';
import { parseStates } from '../lib/state-parse.mjs';
import { BROWSER, CHROME_ARGS, withChrome, serving } from './chrome.mjs';

const HERE = dirname(fileURLToPath(import.meta.url));
const REPO = join(HERE, '..', '..');

test('course map: the planned-lesson legend appears only while a lesson is unwritten', () => {
  const ch = (written) => ({ n: '05', title: 'Connectives', built: true, lessons: [{ id: '05-01', essentials: true, paths: [] }, { id: '05-02', essentials: false, paths: [], written }] });
  const planned = courseMapSvg({ paths: [], groups: [{ label: 'Part I', chapters: [ch(false)] }] }).svg;
  assert.match(planned, /planned lesson/);
  assert.match(planned, /fig-map-dot plan/);
  assert.match(planned, /a lesson not written yet/);
  const done = courseMapSvg({ paths: [], groups: [{ label: 'Part I', chapters: [ch(true)] }] }).svg;
  assert.doesNotMatch(done, /planned|not written yet|fig-map-dot plan/);
  assert.deepEqual(validateFigure(done), []);
});

test('course map: with links it is a group of named links; validateFigure refuses links inside role="img"', () => {
  const model = { paths: [], groups: [{ label: 'Part I', chapters: [{ n: '23', title: 'Bits, overflow and bv_decide', built: true, lessons: [{ id: '23-01', essentials: false, paths: [] }] }] }] };
  const linked = courseMapSvg(model, { links: true }).svg;
  assert.match(linked, /^<svg[^>]* role="group"/);
  assert.match(linked, /<a href="#ch-23" aria-label="Chapter 23: Bits, overflow and bv_decide">/);
  assert.deepEqual(validateFigure(linked), []);
  assert.match(validateFigure(linked.replace('role="group"', 'role="img"')).join('\n'), /needs role="group", not role="img"/);
  const plain = courseMapSvg(model).svg;
  assert.match(plain, /^<svg[^>]* role="img"/);
  assert.match(validateFigure(plain.replace('role="img"', 'role="group"')).join('\n'), /needs role="img"/);
});

test('terminal figure: a valid figure that draws the prompt muted and the command after it', () => {
  const svg = terminalSvg({ title: 'Windows PowerShell', desc: 'A PowerShell window.', lines: [{ prompt: 'PS C:\\Users\\you> ', text: 'cd prove-it' }, { prompt: 'PS C:\\Users\\you\\prove-it> ', text: '.\\prove.cmd doctor' }] }, { id: 'tw' });
  assert.deepEqual(validateFigure(svg), []);
  assert.match(svg, /<tspan class="fig-muted">PS C:\\Users\\you&gt; <\/tspan>cd prove-it<\/text>/);
  assert.match(svg, /\.\\prove\.cmd doctor/);
  assert.doesNotMatch(svg, /…/);
});

test('Goal Tree: a card lists every hypothesis its step added, wrapped, never cut (08-03 hid ihl and ihr)', () => {
  const r = parseStates(JSON.parse(readFileSync(join(REPO, 'generated/states/08-induction/examples/TreeMirror.json'), 'utf8')));
  const decl = r.decls.find((d) => d.decl.endsWith('size_mirror_case'));
  assert.ok(decl, 'size_mirror_case is in the generated states');
  for (const layout of ['layered', 'indented']) {
    const { svg } = goalTreeSvg(decl, { id: `gt-${layout}`, layout });
    const deltas = [...svg.matchAll(/<text class="fig-delta"[^>]*>([\s\S]*?)<\/text>/g)].map((m) => m[1].replace(/<[^>]+>/g, ' '));
    const all = deltas.join(' ');
    assert.match(all, /\+ ihl : /, layout);
    assert.match(all, /\+ ihr : /, layout);
    assert.doesNotMatch(all, /…/, layout);
    assert.deepEqual(validateFigure(svg).filter((x) => !/KB/.test(x)), [], layout);
  }
});

test('answer lines: the answer is one text item beside the label (Phase 5: sentences broke across rows)', () => {
  const html = render('```commit\nid: a\nkind: choice\nprompt: p\nchoice: x | Wrong.\nchoice: y | Unknown identifier `n`: no line has introduced it. | correct\nfeedback: x | No.\nfeedback: y | Yes.\n```\n', {});
  assert.match(html, /<p class="answer-line"><span class="lbl">Answer<\/span> <span class="ck" aria-hidden="true">B<\/span> <span class="answer-text">Unknown identifier <code>n<\/code>: no line has introduced it\.<\/span><\/p>/);
  const num = render('```commit\nid: b\nkind: number\nprompt: p\nanswer: 4\nband: exact | Right.\n```\n', {});
  assert.match(num, /<span class="answer-text fact">4<\/span>/);
});

test('tables: the scrolling wrapper is a focusable named region; an empty header cell is a <td>', () => {
  const html = render('| | Code | Math |\n|---|---|---|\n| a | b | c |\n', {});
  assert.match(html, /<div class="table-wrap" tabindex="0" role="region" aria-label="Table: Code">/);
  assert.match(html, /<thead><tr><td><\/td><th>Code<\/th>/);
  assert.doesNotMatch(html, /<th><\/th>/);
});

test('fold summaries hold no links: a {{lesson}} reference there is plain text', () => {
  const ctx = { lesson: () => ({ href: '/learn/prove-it/12-x/05-y/', title: 'Choose' }) };
  const html = render(':::fold Write something before opening: what does {{lesson 12-05}} add?\nBody.\n:::\n', ctx);
  const sum = /<summary>([\s\S]*?)<\/summary>/.exec(html)[1];
  assert.doesNotMatch(sum, /<a\b/);
  assert.match(sum, /<span class="lesson-ref"><span class="lid">12-05<\/span> Choose<\/span>/);
  // Outside a summary the reference stays a link.
  assert.match(renderInline('see {{lesson 12-05}}', ctx), /<a class="lesson-ref" href=/);
});

test('input hints: no gloss repeats an input a sentence already names ("turns `\\forall` into `∀`")', () => {
  const said = renderInline('turns `\\forall` into `∀`, and more', {});
  assert.doesNotMatch(said, /class="ih"/);
  assert.match(said, /<span class="vh"> for all <\/span>/);
  assert.match(renderInline('the goal `∀ n, p n`', {}), /class="ih"[^>]*>\\forall</);
});

test('math-package items are linted like any other: no soft hint or Done-when path is left', () => {
  const src = readFileSync(join(REPO, 'site', 'build.mjs'), 'utf8');
  assert.doesNotMatch(src, /function hintLadder\([^)]*soft/);
  assert.doesNotMatch(src, /report\.warn\.bind\(report\) : report\.error\.bind\(report\);\s*\n\s*if \(!\/\(\^\|\\n\)Done when/);
  assert.match(readFileSync(join(REPO, 'DECISIONS', 'open-site-math-half-items.md'), 'utf8'), /^Status: resolved/m);
});

/* ---------------- the built site ---------------- */

let built = null;
function build() {
  if (built) return built;
  const out = mkdtempSync(join(tmpdir(), 'prove-it-p5-'));
  const r = spawnSync(process.execPath, [join(REPO, 'site', 'build.mjs'), '--out', out], { encoding: 'utf8' });
  built = { out, status: r.status, log: r.stdout + r.stderr };
  process.on('exit', () => rmSync(out, { recursive: true, force: true }));
  return built;
}
const site = (out, p) => readFileSync(join(out, 'learn/prove-it', p, p.endsWith('.html') ? '' : 'index.html'), 'utf8');
const dirOf = (out, parent, prefix) => readdirSync(join(out, 'learn/prove-it', parent)).find((d) => d.startsWith(prefix));

test('built site: I39 reads every branch chapter; the stats and the map agree on the lesson count; no "written so far"', () => {
  const { out, status, log } = build();
  assert.equal(status, 0, log);
  const home = site(out, '');
  const i39 = /<desc id="i39-[^"]*">([^<]*)<\/desc>/.exec(home)[1];
  assert.match(i39, /Software, chapters 20 to 26/);
  assert.match(i39, /Mathematics, chapters 30 to 36/);
  assert.match(i39, /Mastery, chapters 40 to 46/);
  const stats = /<dt>Lessons[^<]*<\/dt><dd>(\d+)/.exec(home)[1];
  const map = /<desc id="i38-[^"]*">\d+ chapters and (\d+) /.exec(home)[1];
  assert.equal(stats, map, 'the stats and the course map count the same lessons');
  for (const p of ['', 'paths/essentials', 'paths/software', 'paths/mastery-math']) assert.doesNotMatch(site(out, p), /[Ww]ritten so far|still being written|not written yet|planned lesson/, p || 'home');
});

test('built site: a chapter\'s last lesson leads to its gate; PRACTICE names it; the chapter page carries the gate\'s pager', () => {
  const { out } = build();
  const ch = dirOf(out, '', '07-');
  const last = site(out, `${ch}/${dirOf(out, ch, '05-')}`);
  assert.match(last, /<a class="next" href="\/learn\/prove-it\/07-[^"#]*\/#07-gate"><span class="lbl">Next<\/span>Gate 07: /);
  assert.match(last, /class="ex gate-next"[\s\S]*?<code>\.\/prove check 07-gate<\/code>/);
  // The pager's per-path data puts the gate after the chapter's last lesson on the route.
  const pn = JSON.parse(/<nav class="pn"[^>]*data-pn="([^"]*)"/.exec(last)[1].replace(/&quot;/g, '"').replace(/&amp;/g, '&'));
  assert.equal(pn['software both'].n[3], 'gate');
  // A lesson in the middle of a chapter has no gate card.
  assert.doesNotMatch(site(out, `${ch}/${dirOf(out, ch, '02-')}`), /class="ex gate-next"/);
  const chapter = site(out, ch);
  assert.match(chapter, /<p class="label">After the gate<\/p>[\s\S]*<nav class="pn"[^>]*data-what="gate"/);
  // Essentials lists CP1 as optional.
  assert.match(site(out, 'paths/essentials'), /<span class="lbl">Checkpoint, optional<\/span> <a href="\/learn\/prove-it\/checkpoints\/CP1\/">CP1<\/a>/);
});

test('built site: Windows commands, the repository link, the Your computer page and its links', () => {
  const { out } = build();
  const ch = dirOf(out, '', '05-');
  const lesson = site(out, `${ch}/${dirOf(out, ch, '02-')}`);
  assert.match(lesson, /<p class="win-note muted small"><span class="lbl">Windows<\/span> On a local install, type <code>\.\\prove\.cmd<\/code>/);
  assert.match(lesson, /data-os-set="win"/);
  assert.match(lesson, /<p class="ex-path"><span class="lbl">Repo<\/span> <a href="https:\/\/github\.com\/Indicogni\/prove-it\/tree\/main\/chapters\/05-/);
  assert.match(lesson, /<p class="foot-line">[\s\S]*<a href="https:\/\/github\.com\/Indicogni\/prove-it">Source on GitHub<\/a>/);
  const home = site(out, '');
  assert.match(home, /New to both\? Take Essentials on the Both lens: chapters 01 and 02 teach programming from zero\./);
  assert.match(home, /<a href="\/learn\/prove-it\/computer\/">Your computer<\/a>/);
  const pc = site(out, 'computer');
  assert.match(pc, /<svg class="fig fig-term"[^>]*role="img"/);
  assert.match(pc, /<code class="path">prove\.cmd<\/code>/);
  assert.doesNotMatch(pc, /FIGURE:/);
  // The workbench card (on 00-05 and the reference page) links to it.
  assert.match(site(out, 'reference'), /<a href="\/learn\/prove-it\/computer\/">Your computer<\/a>/);
});

test('built site: titles are plain text, the 404 is not indexed, forwarding pages theme and carry the icon', () => {
  const { out } = build();
  const cap = site(out, 'capstones/audit-tool');
  assert.doesNotMatch(/<title>[^<]*<\/title>/.exec(cap)[0], /`/);
  assert.doesNotMatch(/og:title" content="[^"]*"/.exec(cap)[0], /`/);
  assert.match(cap, /<h1>[^<]*<code>#audit<\/code>/);
  assert.doesNotMatch(site(out, ''), /<title>Chapter 23:[^<]*`/);
  const nf = readFileSync(join(out, '404.html'), 'utf8');
  assert.match(nf, /<meta name="robots" content="noindex">/);
  assert.doesNotMatch(nf, /rel="canonical"|og:url/);
  const fwd = readFileSync(join(out, 'learn/prove-it/x/07-gate/index.html'), 'utf8');
  assert.match(fwd, /<meta name="color-scheme" content="light dark">/);
  assert.match(fwd, /<link rel="icon" href="\/learn\/prove-it\/assets\/favicon\.svg"/);
  assert.doesNotMatch(site(out, 'start'), /turns <code>\\forall<\/code> into <code>[^]*?class="ih"[^]*?<\/code>, and gives/);
});

test('built site: accessibility details (tables, summaries, lab fallbacks) and the 05-01 lint waiver', () => {
  const { out, log } = build();
  const bad = [];
  const walk = (d) => { for (const e of readdirSync(d, { withFileTypes: true })) { const p = join(d, e.name); if (e.isDirectory()) walk(p); else if (e.name === 'index.html') {
    const html = readFileSync(p, 'utf8');
    if (/<div class="table-wrap">/.test(html)) bad.push(`${p.slice(out.length)}: a table wrapper without tabindex`);
    if (/<th[^>]*><\/th>/.test(html)) bad.push(`${p.slice(out.length)}: an empty header cell`);
    if (/<summary>(?:(?!<\/summary>)[\s\S])*<a\b/.test(html)) bad.push(`${p.slice(out.length)}: a link inside a summary`);
    if (/<div class="lab-static">/.test(html)) bad.push(`${p.slice(out.length)}: a lab fallback that is not a focusable region`);
  } } };
  walk(join(out, 'learn/prove-it'));
  assert.deepEqual(bad, [], bad.join('\n'));
  assert.doesNotMatch(log, /ArrowIsNotHence has no Proof Theater/);
  // The lab fallback is hidden while JavaScript runs, until its lab mounts, and returns on failure.
  const css = readFileSync(join(out, 'learn/prove-it/assets/labs/labs.css'), 'utf8');
  assert.match(css, /html\.js \.lab\[data-module\]:not\(\.mounted\):not\(\.lab-failed\) \.lab-static\s*\{\s*display:\s*none/);
  assert.match(readFileSync(join(out, 'learn/prove-it/assets/theme.js'), 'utf8'), /classList\.add\('js'\)/);
  // The footer stacks on a phone.
  assert.match(readFileSync(join(out, 'learn/prove-it/assets/course.css'), 'utf8'), /@media \(max-width:\s*760px\)\s*\{\s*\.foot-grid\s*\{\s*grid-template-columns:\s*1fr/);
  assert.ok(existsSync(join(out, 'learn/prove-it/computer/index.html')));
});

test('browser tests: Chrome never waits on the OS keyring', () => {
  const args = CHROME_ARGS('/x');
  assert.ok(args.includes('--password-store=basic') && args.includes('--use-mock-keychain'), args.join(' '));
  assert.equal(BROWSER.timeout, 300_000);
});

/* ---------------- in the browser (PROVE_IT_BROWSER=1) ---------------- */

test('browser: labs (Proof Theater declaration switch in Predict mode, Goal Tree, Truth Table, Quantifier Game replays)', BROWSER, async () => {
  const { out, status, log } = build();
  assert.equal(status, 0, log);
  const course = JSON.parse(readFileSync(join(out, 'learn/prove-it/assets/data/course.json'), 'utf8'));
  const href = (id) => course.lessons.find((l) => l.id === id).href;
  await serving(out, async (origin) => withChrome(async (send) => {
    const ev = async (expression) => {
      const r = (await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true })).result;
      if (r?.exceptionDetails) throw new Error(`in the page: ${r.exceptionDetails.exception?.description || r.exceptionDetails.text}`);
      return r?.result?.value;
    };
    const wait = (ms) => new Promise((r) => setTimeout(r, ms));
    const open = async (id, lab, live) => {
      await send('Page.navigate', { url: `${origin}${href(id)}` });
      await wait(1200);
      await ev(`window.__errs = []; addEventListener('error', (e) => window.__errs.push(e.message)); true`);
      await ev(`document.querySelector('figure[data-lab="${lab}"]').scrollIntoView()`);
      for (let k = 0; k < 30 && !(await ev(`!!document.querySelector('${live}')`)); k++) await wait(200);
    };
    // Proof Theater (Phase 5): Predict mode, Next, then another declaration: no error, the start state.
    await open('22-02', 'proof-theater', '.pt-live');
    const pt = await ev(`(async () => {
      const live = document.querySelector('.pt-live');
      const cb = [...live.querySelectorAll('label')].find((l) => /Predict/.test(l.textContent)).querySelector('input');
      cb.click();
      [...live.querySelectorAll('.lab-ctl .btn')].find((b) => /Next/.test(b.textContent)).click();
      const asked = !!live.querySelector('.pt-ask');
      const sel = live.querySelector('select.pt-decl');
      sel.value = String((Number(sel.value) + 1) % sel.options.length);
      sel.dispatchEvent(new Event('change'));
      await new Promise((r) => setTimeout(r, 100));
      return { asked, errs: window.__errs, ask: !!live.querySelector('.pt-ask'), goals: live.querySelectorAll('.pt-iv .iv-goal').length };
    })()`);
    assert.deepEqual(pt.errs, []);
    assert.equal(pt.asked, true);
    assert.equal(pt.ask, false);
    assert.ok(pt.goals >= 1, JSON.stringify(pt));
    // Goal Tree on 08-03: Predict mode starts on; `case leaf => rfl` is one step, and no step is "rfl" alone.
    await open('08-03', 'goal-tree', '.gt-live');
    const gt = await ev(`(() => {
      const live = document.querySelector('.gt-live');
      const predict = live.querySelector('input[type=checkbox]').checked;
      live.querySelector('input[type=checkbox]').click();
      const next = [...live.querySelectorAll('.btn')].find((b) => /Next/.test(b.textContent));
      const seen = [];
      while (!next.disabled) { next.click(); seen.push(live.querySelector('.gt-tac code')?.textContent || ''); }
      return { predict, seen, counter: live.querySelector('.lab-ctl .lbl').textContent, errs: window.__errs };
    })()`);
    assert.equal(gt.predict, true);
    assert.deepEqual(gt.errs, []);
    assert.ok(gt.seen.includes('case leaf => rfl') && !gt.seen.includes('rfl'), JSON.stringify(gt.seen));
    assert.match(gt.counter, new RegExp(`Tactic ${gt.seen.length} of ${gt.seen.length}`));
    // Truth Table on 05-05: after Show the table, the learner marks the false rows and checks them.
    await open('05-05', 'truth-table', '.tt-live');
    const tt = await ev(`(() => {
      const live = document.querySelector('.tt-live');
      const sel = live.querySelector('select.tt-sel');
      const k = [...sel.options].findIndex((o) => o.text === 'p → q');
      if (k >= 0) { sel.value = String(k); sel.dispatchEvent(new Event('change')); }
      live.querySelector('input[value="some"]').click();
      live.querySelector('form').requestSubmit();
      const picks = [...live.querySelectorAll('.tt-pick')];
      const rows = [...live.querySelectorAll('.tt-table tbody tr')];
      const atoms = rows.map((r) => [...r.querySelectorAll('td')].slice(1, -1).map((td) => td.textContent.trim().slice(0, 1)));
      atoms.forEach((a, i) => { if (a[0] === 'T' && a[1] === 'F') picks[i].click(); });
      [...live.querySelectorAll('.btn')].find((b) => /Check my rows/.test(b.textContent)).click();
      return { k, picks: picks.length, result: live.querySelector('.tt-out .result:nth-of-type(2)')?.textContent || '', breaks: live.querySelectorAll('tr.row-break').length, errs: window.__errs };
    })()`);
    assert.ok(tt.k >= 0, 'p → q is one of the formulas');
    assert.equal(tt.picks, 4);
    assert.match(tt.result, /Right: it is false in row \d/);
    assert.equal(tt.breaks, 1);
    assert.deepEqual(tt.errs, []);
    // Quantifier Game on 06-05: a replay of a true ∀∃ statement varies ∀'s pick, to break the last answer.
    await open('06-05', 'quantifier-game', '.qg-live');
    const qg = await ev(`(() => {
      const live = document.querySelector('.qg-live');
      const play = () => {
        live.querySelector('input[value="true"]').click();
        live.querySelector('form').requestSubmit();
        const n = /n = ([0-9])/.exec(live.querySelector('.qg-moves').textContent)[1];
        const m = n === '1' ? 2 : 1;
        [...live.querySelectorAll('.qg-val')].find((b) => b.textContent === String(m)).click();
        const said = live.querySelector('.qg-end').textContent;
        live.querySelector('.again').click();
        return { n, m, said };
      };
      return [play(), play()];
    })()`);
    assert.notEqual(qg[1].n, qg[0].n, JSON.stringify(qg));
    assert.equal(qg[1].n, String(qg[0].m), 'the replay picks the value that breaks the last answer');
    assert.match(qg[0].said, /Lean’s verdict for the statement true \(decide\)/);
  }));
});

test('browser: phone width (390 px): two header rows, a one-column footer, lab fallbacks hidden until mount, the 22-02 Reason chip', BROWSER, async () => {
  const { out, status, log } = build();
  assert.equal(status, 0, log);
  const course = JSON.parse(readFileSync(join(out, 'learn/prove-it/assets/data/course.json'), 'utf8'));
  const href = (id) => course.lessons.find((l) => l.id === id).href;
  await serving(out, async (origin) => withChrome(async (send) => {
    const ev = async (expression) => {
      const r = (await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true })).result;
      if (r?.exceptionDetails) throw new Error(`in the page: ${r.exceptionDetails.exception?.description || r.exceptionDetails.text}`);
      return r?.result?.value;
    };
    const wait = (ms) => new Promise((r) => setTimeout(r, ms));
    await send('Emulation.setDeviceMetricsOverride', { width: 390, height: 800, deviceScaleFactor: 2, mobile: true });
    await send('Page.navigate', { url: `${origin}${href('26-04')}` });
    await wait(1500);
    const ph = await ev(`(() => {
      const tops = [...document.querySelectorAll('.nav a')].map((a) => Math.round(a.getBoundingClientRect().top));
      const top = document.querySelector('header.top').getBoundingClientRect();
      const ft = document.querySelector('.foot-text').getBoundingClientRect().width;
      const fw = document.querySelector('.foot-grid').getBoundingClientRect().width;
      const labs = [...document.querySelectorAll('figure.lab')];
      const far = labs.filter((f) => f.getBoundingClientRect().top > 3 * innerHeight);
      return { navRows: new Set(tops).size, header: Math.round(top.height), ft, fw, far: far.length, hidden: far.every((f) => getComputedStyle(f.querySelector('.lab-static')).display === 'none'), map: Math.round(document.querySelector('.nav a').getBoundingClientRect().width), over: document.documentElement.scrollWidth - innerWidth };
    })()`);
    assert.equal(ph.navRows, 1, JSON.stringify(ph));
    assert.ok(ph.header < 130, `header is ${ph.header}px tall`);
    assert.ok(ph.ft > ph.fw - 2, `footer text ${ph.ft}px of ${ph.fw}px`);
    assert.ok(ph.map >= 24, `the Map link is ${ph.map}px wide`);
    assert.ok(ph.over <= 0, `page overflows by ${ph.over}px`);
    if (ph.far) assert.ok(ph.hidden, 'a lab far below the fold shows its fallback before it mounts');
    // The 22-02 Reason chip lands on REASON, not in the footer.
    await send('Page.navigate', { url: `${origin}${href('22-02')}#reason` });
    await wait(2500);
    const top = await ev(`Math.round(document.getElementById('reason').getBoundingClientRect().top)`);
    assert.ok(top >= -5 && top <= 160, `#reason top ${top}`);
  }));
});
