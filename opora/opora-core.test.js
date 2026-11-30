// Spuštění: node opora/opora-core.test.js
'use strict';
const assert = require('node:assert/strict');
const C = require('./opora-core.js');
const D = require('./opora-data.js');

let passed = 0;
const tests = [];
const test = (name, fn) => tests.push([name, fn]);
const at = (s) => new Date(s); // místní čas

// ---------- Přístupový kód ----------
test('kód má správný tvar a jen povolené znaky', () => {
  const seen = new Set();
  for (let i = 0; i < 2000; i++) {
    const code = C.generateAccessCode();
    assert.match(code, /^[2-9A-HJKMNP-Z]{4}(-[2-9A-HJKMNP-Z]{4}){3}$/);
    assert.ok(!/[01ILO]/.test(code));
    seen.add(code);
    passed++;
  }
  assert.equal(seen.size, 2000, 'kódy se nemají opakovat');
});

test('rozložení znaků kódu je zhruba rovnoměrné', () => {
  const counts = {};
  for (let i = 0; i < 4000; i++) for (const ch of C.generateAccessCode().replace(/-/g, '')) counts[ch] = (counts[ch] || 0) + 1;
  const total = 4000 * 16, expected = total / C.CODE_ALPHABET.length;
  assert.equal(Object.keys(counts).length, C.CODE_ALPHABET.length);
  for (const ch of C.CODE_ALPHABET) { assert.ok(Math.abs(counts[ch] - expected) / expected < 0.08, ch); passed++; }
});

test('normalizace kódu', () => {
  assert.equal(C.normalizeCode('abcd efgh jkmn pqrs'), 'ABCD-EFGH-JKMN-PQRS');
  assert.equal(C.normalizeCode(' ABCD-EFGH-JKMN-PQRS '), 'ABCD-EFGH-JKMN-PQRS');
  assert.equal(C.normalizeCode('ABCD-EFGH-JKMN-PQR'), null);
  assert.equal(C.normalizeCode('ABCD-EFGH-JKMN-PQR0'), null);
  assert.equal(C.normalizeCode('ABCD-EFGH-JKMN-PQRI'), null);
  assert.equal(C.normalizeCode(null), null);
  passed += 6;
});

test('otisk kódu je stabilní a nezávislý na zápisu', async () => {
  const a = await C.hashCode('abcd-efgh-jkmn-pqrs');
  const b = await C.hashCode('ABCD EFGH JKMN PQRS');
  const c = await C.hashCode('ABCD-EFGH-JKMN-PQRT');
  assert.equal(a, b); assert.notEqual(a, c); assert.match(a, /^[0-9a-f]{64}$/);
  assert.ok(!a.includes('ABCD'));
  await assert.rejects(C.hashCode('špatně'));
  passed += 5;
});

// ---------- Termíny a dostupnost ----------
const school = D.RECIPIENTS.find((r) => r.id === 'skola-a');

test('termín první reakce = 2 pracovní dny po dni přijetí', () => {
  const cases = [
    ['2026-11-30T10:00', '2026-12-02'], // po -> st
    ['2026-12-04T21:00', '2026-12-08'], // pá večer -> út
    ['2026-12-05T12:00', '2026-12-08'], // so -> út
    ['2026-11-16T09:00', '2026-11-19'], // po, 17. 11. svátek -> čt
    ['2026-12-21T09:00', '2027-01-04'], // 22. 12. = 1. den, prázdniny se nepočítají
  ];
  for (const [inp, exp] of cases) {
    const d = C.responseDeadline(at(inp), 2, school.holidays, school.closures);
    assert.equal(C.dateKey(d), exp, inp);
    assert.equal(d.getHours(), 23);
    passed += 2;
  }
});

test('termín nikdy nepadne na víkend, svátek ani prázdniny (rok vzorků)', () => {
  const start = at('2026-01-01T00:00');
  for (let h = 0; h < 365 * 24; h += 5) {
    const t = new Date(start.getTime() + h * 3600000);
    const d = C.responseDeadline(t, 2, school.holidays, school.closures);
    assert.ok(C.isWorkingDay(d, school.holidays, school.closures), t.toString());
    assert.ok(d > t);
    passed += 2;
  }
});

test('dostupnost člověka: otevřeno / mimo pracovní dobu / prázdniny', () => {
  assert.equal(C.availability(school, at('2026-12-01T09:00')).state, 'open');
  assert.equal(C.availability(school, at('2026-12-01T16:00')).state, 'closed');
  assert.equal(C.availability(school, at('2026-12-02T16:30')).state, 'open'); // středa do 17:00
  assert.equal(C.availability(school, at('2026-12-05T10:00')).state, 'closed'); // sobota
  const p = C.availability(school, at('2026-12-28T10:00'));
  assert.equal(p.state, 'paused'); assert.equal(p.closure.label, 'Vánoční prázdniny');
  assert.equal(C.dateKey(p.nextOpen), '2027-01-04');
  passed += 7;
});

test('další otevření', () => {
  const n1 = C.nextOpening(school, at('2026-12-04T14:00')); // pá po 13:00
  assert.equal(C.dateKey(n1), '2026-12-07'); assert.equal(n1.getHours(), 8);
  const n2 = C.nextOpening(school, at('2026-12-01T06:00'));
  assert.equal(C.dateKey(n2), '2026-12-01');
  passed += 3;
});

// ---------- Odborníci ----------
test('stav kapacity: oddělené údaje a stárnutí', () => {
  const now = at('2026-11-30T12:00');
  const list = D.professionals(now);
  const s1 = C.capacityStatus(list[0], now);
  assert.equal(s1.acceptingNew, 'yes'); assert.ok(s1.offeredSlot); assert.ok(s1.fresh);
  const s3 = C.capacityStatus(list[2], now); // potvrzeno před 40 dny
  assert.equal(s3.acceptingNew, 'unverified'); assert.equal(s3.offeredSlot, null); assert.equal(s3.fresh, false);
  assert.equal(C.capacityStatus(list[1], now).acceptingNew, 'no');
  assert.equal(C.capacityStatus({ capacity: {} }, now).acceptingNew, 'unverified');
  // hranice 14 dní
  const p = { capacity: { acceptingNew: true, confirmedAt: new Date(now - 14 * 86400000).toISOString() } };
  assert.equal(C.capacityStatus(p, now).acceptingNew, 'yes');
  p.capacity.confirmedAt = new Date(now - 15 * 86400000).toISOString();
  assert.equal(C.capacityStatus(p, now).acceptingNew, 'unverified');
  passed += 10;
});

test('vyhledávání: filtry a pořadí bez placené priority', () => {
  const now = at('2026-11-30T12:00');
  const list = D.professionals(now);
  const r = C.searchProfessionals(list, { age: 16 }, now);
  const order = r.map((x) => x.capacity.acceptingNew);
  assert.deepEqual(order, [...order].sort((a, b) => ({ yes: 0, unverified: 1, no: 2 })[a] - ({ yes: 0, unverified: 1, no: 2 })[b]));
  assert.ok(!C.searchProfessionals(list, { age: 30 }, now).some((x) => x.profile.id === 'p4'));
  assert.ok(C.searchProfessionals(list, { topic: 'šikana' }, now).every((x) => x.profile.topics.includes('šikana')));
  assert.ok(C.searchProfessionals(list, { freeOnly: true }, now).every((x) => x.profile.price.covered || x.profile.price.amount === 0));
  assert.equal(C.searchProfessionals(list, { language: 'klingonština' }, now).length, 0);
  const rem = C.searchProfessionals(list, { region: 'Domažlice', remoteOk: true }, now);
  assert.ok(rem.length > 0 && rem.every((x) => x.profile.remote));
  passed += 6;
});

// ---------- Konverzace ----------
function newConv(now) {
  return C.createConversation({ codeHash: 'h', recipientId: school.id, text: 'Ahoj, potřebuju poradit.', now, workingDays: 2, recipient: school });
}

test('automatické potvrzení není lidská reakce', () => {
  const c = newConv(at('2026-11-30T10:00'));
  assert.equal(c.firstHumanResponseAt, null);
  assert.equal(c.status, 'waiting_first');
  assert.equal(c.messages[1].from, 'system');
  C.addMessage(c, { from: 'student', text: 'Doplňuji…', now: at('2026-11-30T11:00') });
  assert.equal(c.firstHumanResponseAt, null);
  C.addMessage(c, { from: 'worker', text: 'Dobrý den, děkuji.', now: at('2026-12-01T09:00'), author: 'X' });
  assert.equal(c.firstHumanResponseAt, at('2026-12-01T09:00').toISOString());
  assert.equal(c.status, 'answered');
  C.addMessage(c, { from: 'student', text: 'Díky', now: at('2026-12-01T10:00') });
  assert.equal(c.status, 'waiting_worker');
  passed += 6;
});

test('prázdná zpráva a psaní do uzavřené konverzace', () => {
  assert.throws(() => newConv(at('2026-11-30T10:00')) && C.createConversation({ codeHash: 'h', recipientId: 'x', text: '   ', now: new Date(), workingDays: 2 }));
  const c = newConv(at('2026-11-30T10:00'));
  C.closeConversation(c, at('2026-12-01T10:00'), 'X');
  assert.throws(() => C.addMessage(c, { from: 'student', text: 'ahoj', now: new Date() }));
  passed += 2;
});

test('předání: student musí vědět co a proč a rozhoduje sám', () => {
  const now = at('2026-12-01T10:00');
  const c = newConv(now);
  assert.throws(() => C.offerReferral(c, { level: 'external', target: 'p1', now, actor: 'X' }));
  assert.throws(() => C.offerReferral(c, { level: 'neexistuje', now, actor: 'X' }));
  const r = C.offerReferral(c, { level: 'external', target: 'p1', shared: 'Shrnutí', reason: 'Dlouhodobá podpora', now, actor: 'X' });
  assert.throws(() => C.updateReferral(c, r.id, 'accepted', { now, by: 'X' }), /student/);
  assert.throws(() => C.updateReferral(c, r.id, 'receiving_confirmed', { now, by: 'X' }), /Nepovolený/);
  C.updateReferral(c, r.id, 'accepted', { now, by: 'student' });
  assert.throws(() => C.updateReferral(c, r.id, 'receiving_confirmed', { now, by: 'student' }));
  C.updateReferral(c, r.id, 'receiving_confirmed', { now, by: 'X' });
  assert.equal(r.status, 'receiving_confirmed');
  assert.throws(() => C.updateReferral(c, r.id, 'declined', { now, by: 'student' }));
  assert.ok(c.audit.length >= 1);
  passed += 9;
});

test('předaný kontakt není potvrzená péče', () => {
  const now = at('2026-12-01T10:00');
  const c = newConv(now);
  const r = C.offerReferral(c, { level: 'specialized', target: 'p4', shared: 'Nic – jen kontakt', reason: 'Možnost objednání', now, actor: 'X' });
  C.updateReferral(c, r.id, 'contact_shared', { now, by: 'X' });
  assert.notEqual(r.status, 'receiving_confirmed');
  assert.match(C.REFERRAL_STATUS.contact_shared, /nejde o domluvenou péči/);
  passed += 2;
});

test('krizový postup: záznam kroků, priorita, nic automatického', () => {
  const now = at('2026-12-01T10:00');
  const c = newConv(now);
  const audit0 = c.audit.length;
  assert.equal(c.priority, undefined);
  assert.throws(() => C.recordCrisisStep(c, 'neexistuje', 'x', 'X', now), /Neznámý typ/);
  assert.throws(() => C.recordCrisisStep(c, 'suicide', 'vymyšlený krok', 'X', now), /nepatří/);
  C.recordCrisisStep(c, 'suicide', C.CRISIS_TYPES.suicide.steps[0], 'X', now);
  assert.equal(c.priority, true);
  assert.equal(c.crisis.length, 1);
  assert.equal(c.audit.length, audit0 + 2); // priorita + krok
  assert.equal(c.messages.length, 2, 'krizový záznam nic neposílá studentovi');
  C.setPriority(c, false, 'X', now);
  assert.equal(c.priority, false);
  for (const [k, t] of Object.entries(C.CRISIS_TYPES)) {
    assert.ok(t.label && t.guide.length && t.steps.length, k);
    passed++;
  }
  passed += 8;
});

test('samopomoc: bez odborného schválení se cvičení nezobrazí', () => {
  const now = at('2026-12-01T10:00');
  for (const ex of D.EXERCISES) {
    const st = C.exerciseStatus(ex, now);
    assert.equal(st.publishable, false, ex.id);
    assert.ok(st.missing.includes('odborná kontrola'));
    assert.ok(ex.title && ex.when && ex.intro && (ex.steps || ex.fields), ex.id);
    passed += 3;
  }
  const ok = { ages: [15, 19], author: 'PhDr. X', reviewer: 'Mgr. Y', status: 'approved', nextReview: '2027-11-30' };
  assert.equal(C.exerciseStatus(ok, now).publishable, true);
  assert.deepEqual(C.exerciseStatus(Object.assign({}, ok, { nextReview: '2026-11-01' }), now).missing, ['platná revize']);
  assert.deepEqual(C.exerciseStatus(Object.assign({}, ok, { status: 'draft' }), now).missing, ['schválení garantem']);
  assert.ok(D.EXERCISES.find((e) => e.id === 'plan').safety, 'plán na těžké chvíle odkazuje na okamžitou pomoc');
  passed += 4;
});

test('každý stav předání má definované přechody', () => {
  for (const s of Object.keys(C.REFERRAL_STATUS)) { assert.ok(Array.isArray(C.REFERRAL_TRANSITIONS[s]), s); passed++; }
});

test('metriky reakční doby pro pilot', () => {
  const now = at('2026-12-10T12:00');
  const a = newConv(at('2026-11-30T10:00')); C.addMessage(a, { from: 'worker', text: 'x', now: at('2026-11-30T14:00') });
  const b = newConv(at('2026-11-30T10:00')); C.addMessage(b, { from: 'worker', text: 'x', now: at('2026-12-04T10:00') });
  const c = newConv(at('2026-12-01T10:00'));
  const d = newConv(at('2026-12-10T10:00'));
  const m = C.responseMetrics([a, b, c, d], now);
  assert.deepEqual([m.met, m.missed, m.overdue, m.pending], [1, 1, 1, 1]);
  assert.equal(m.medianHours, (4 + 96) / 2);
  passed += 2;
});

test('uchovávání: mažou se jen uzavřené po lhůtě', () => {
  const a = newConv(at('2026-01-01T10:00')); C.closeConversation(a, at('2026-01-02T10:00'), 'X');
  const b = newConv(at('2026-06-01T10:00')); C.closeConversation(b, at('2026-11-01T10:00'), 'X');
  const c = newConv(at('2026-01-01T10:00'));
  const r = C.purgeExpired([a, b, c], at('2026-11-30T10:00'), 180);
  assert.deepEqual(r.removed, [a.id]);
  assert.equal(r.keep.length, 2);
  passed += 2;
});

test('upozornění na identifikující údaje', () => {
  assert.ok(C.identifyingHints('napiš mi na jan.novak@seznam.cz').includes('e-mailovou adresu'));
  assert.ok(C.identifyingHints('volej 777 123 456').includes('telefonní číslo'));
  assert.ok(C.identifyingHints('chodím do 3.B').includes('označení třídy'));
  assert.ok(C.identifyingHints('Jmenuji se Karel').includes('jméno'));
  assert.deepEqual(C.identifyingHints('Ve třídě se mi posmívají a nevím, co dělat.'), []);
  passed += 5;
});

test('ukázková data jsou úplná', () => {
  for (const r of D.RECIPIENTS) {
    for (const k of ['id', 'name', 'reader', 'substitute', 'schedule', 'workingDays', 'handles', 'seesIdentity']) { assert.ok(r[k], r.id + '.' + k); passed++; }
  }
  assert.ok(D.RECIPIENTS.some((r) => r.kind === 'external'));
  for (const p of D.professionals(new Date())) {
    for (const k of ['ages', 'topics', 'region', 'languages', 'price', 'booking', 'capacity']) { assert.ok(p[k] != null, p.id + '.' + k); passed++; }
  }
});

(async () => {
  let failed = 0;
  for (const [name, fn] of tests) {
    try { await fn(); console.log('✓', name); }
    catch (e) { failed++; console.error('✗', name, '\n ', e.message); }
  }
  console.log(`\n${tests.length - failed}/${tests.length} testů, ${passed} dílčích kontrol${failed ? ', SELHÁNÍ: ' + failed : ''}`);
  process.exit(failed ? 1 : 0);
})();
