/*
 * OPORA – jádro logiky prototypu schránky důvěry.
 * Nezávislé na prohlížeči: běží v prohlížeči i v Node (testy).
 * Jde o návrhový prototyp, nikoli provozní systém.
 */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.OporaCore = factory();
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict';

  // ---------- Přístupový kód ----------
  // Bez snadno zaměnitelných znaků (0/O, 1/I/L). 31 znaků × 16 pozic ≈ 79 bitů.
  const CODE_ALPHABET = '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
  const CODE_LENGTH = 16;
  const CODE_GROUP = 4;
  const HASH_PREFIX = 'opora-demo-v1:';

  function getCrypto() {
    if (typeof globalThis !== 'undefined' && globalThis.crypto && globalThis.crypto.getRandomValues) return globalThis.crypto;
    throw new Error('Bezpečný generátor náhodných čísel není k dispozici.');
  }

  function generateAccessCode(randomBytes) {
    // randomBytes(n) -> Uint8Array; volitelné pro testy
    const rb = randomBytes || ((n) => getCrypto().getRandomValues(new Uint8Array(n)));
    const limit = 256 - (256 % CODE_ALPHABET.length); // odmítací vzorkování bez zkreslení
    let out = '';
    while (out.length < CODE_LENGTH) {
      const bytes = rb(CODE_LENGTH * 2);
      for (let i = 0; i < bytes.length && out.length < CODE_LENGTH; i++) {
        if (bytes[i] < limit) out += CODE_ALPHABET[bytes[i] % CODE_ALPHABET.length];
      }
    }
    return formatCode(out);
  }

  function formatCode(raw) {
    const parts = [];
    for (let i = 0; i < raw.length; i += CODE_GROUP) parts.push(raw.slice(i, i + CODE_GROUP));
    return parts.join('-');
  }

  // Přijme kód s mezerami, pomlčkami a malými písmeny. Vrací kanonický tvar nebo null.
  function normalizeCode(input) {
    if (typeof input !== 'string') return null;
    const raw = input.toUpperCase().replace(/[\s\-_.]/g, '');
    if (raw.length !== CODE_LENGTH) return null;
    for (const ch of raw) if (!CODE_ALPHABET.includes(ch)) return null;
    return formatCode(raw);
  }

  function toHex(buf) {
    return Array.from(new Uint8Array(buf), (b) => b.toString(16).padStart(2, '0')).join('');
  }

  // Úložiště zná jen otisk kódu, ne kód samotný.
  async function hashCode(code) {
    const canonical = normalizeCode(code);
    if (!canonical) throw new Error('Neplatný kód');
    const data = new TextEncoder().encode(HASH_PREFIX + canonical);
    const digest = await getCrypto().subtle.digest('SHA-256', data);
    return toHex(digest);
  }

  function randomId(prefix) {
    const b = getCrypto().getRandomValues(new Uint8Array(8));
    return (prefix || 'id') + '_' + toHex(b.buffer);
  }

  // ---------- Čas a dostupnost ----------
  const DAY_MS = 86400000;

  function dateKey(d) {
    const y = d.getFullYear(), m = String(d.getMonth() + 1).padStart(2, '0'), day = String(d.getDate()).padStart(2, '0');
    return `${y}-${m}-${day}`;
  }

  function parseHM(s) {
    const [h, m] = s.split(':').map(Number);
    return h * 60 + m;
  }

  function inClosure(closures, d) {
    const k = dateKey(d);
    return (closures || []).find((c) => k >= c.from && k <= c.to) || null;
  }

  function isWorkingDay(d, holidays, closures) {
    const wd = d.getDay();
    if (wd === 0 || wd === 6) return false;
    if ((holidays || []).includes(dateKey(d))) return false;
    if (inClosure(closures, d)) return false;
    return true;
  }

  // Termín první lidské reakce: konec n-tého pracovního dne PO dni přijetí.
  // Zpráva přijatá v pátek večer -> termín úterý 23:59 (při n=2).
  function responseDeadline(receivedAt, workingDays, holidays, closures) {
    const d = new Date(receivedAt.getFullYear(), receivedAt.getMonth(), receivedAt.getDate());
    let left = workingDays;
    while (left > 0) {
      d.setDate(d.getDate() + 1);
      if (isWorkingDay(d, holidays, closures)) left--;
    }
    d.setHours(23, 59, 59, 999);
    return d;
  }

  function slotsForDay(schedule, d) {
    return (schedule && schedule[d.getDay()]) || [];
  }

  function isWithinHours(recipient, now) {
    if (!isWorkingDay(now, recipient.holidays, recipient.closures)) return false;
    const mins = now.getHours() * 60 + now.getMinutes();
    return slotsForDay(recipient.schedule, now).some(([a, b]) => mins >= parseHM(a) && mins < parseHM(b));
  }

  function nextOpening(recipient, now) {
    const mins = now.getHours() * 60 + now.getMinutes();
    for (let i = 0; i < 400; i++) {
      const d = new Date(now.getFullYear(), now.getMonth(), now.getDate() + i);
      if (!isWorkingDay(d, recipient.holidays, recipient.closures)) continue;
      const slots = slotsForDay(recipient.schedule, d).map(([a]) => parseHM(a)).sort((x, y) => x - y);
      for (const start of slots) {
        if (i > 0 || start > mins) {
          return new Date(d.getFullYear(), d.getMonth(), d.getDate(), Math.floor(start / 60), start % 60);
        }
      }
    }
    return null;
  }

  // Stav dostupnosti ČLOVĚKA (web je dostupný vždy).
  function availability(recipient, now) {
    const closure = inClosure(recipient.closures, now);
    if (closure) {
      return { state: 'paused', closure, nextOpen: nextOpening(recipient, now) };
    }
    if (isWithinHours(recipient, now)) return { state: 'open', nextOpen: null };
    return { state: 'closed', nextOpen: nextOpening(recipient, now) };
  }

  // ---------- Katalog odborníků ----------
  const CAPACITY_MAX_AGE_DAYS = 14;

  // Oddělené údaje: přijímá nové klienty / nabízí termín / termín potvrzen.
  // Neaktualizovaná kapacita se nezobrazuje jako ověřená.
  function capacityStatus(profile, now, maxAgeDays) {
    const maxAge = maxAgeDays == null ? CAPACITY_MAX_AGE_DAYS : maxAgeDays;
    const confirmed = profile.capacity && profile.capacity.confirmedAt ? new Date(profile.capacity.confirmedAt) : null;
    const ageDays = confirmed ? Math.floor((now - confirmed) / DAY_MS) : null;
    const fresh = confirmed !== null && ageDays >= 0 && ageDays <= maxAge;
    const cap = profile.capacity || {};
    return {
      fresh,
      ageDays,
      confirmedAt: confirmed,
      acceptingNew: fresh ? (cap.acceptingNew ? 'yes' : 'no') : 'unverified',
      offeredSlot: fresh && cap.offeredSlot ? cap.offeredSlot : null,
    };
  }

  function matchesFilter(profile, f) {
    if (f.age != null && (f.age < profile.ages[0] || f.age > profile.ages[1])) return false;
    if (f.topic && !profile.topics.includes(f.topic)) return false;
    if (f.language && !profile.languages.includes(f.language)) return false;
    if (f.remote && !profile.remote) return false;
    if (f.region && f.region !== 'any' && profile.region !== f.region && !(f.remoteOk && profile.remote)) return false;
    if (f.freeOnly && profile.price.amount > 0 && !profile.price.covered) return false;
    return true;
  }

  // Ověřeně přijímající první, potom neověření, nakonec nepřijímající. Žádné placené pořadí.
  function searchProfessionals(list, filter, now) {
    const rank = { yes: 0, unverified: 1, no: 2 };
    return list
      .filter((p) => matchesFilter(p, filter || {}))
      .map((p) => ({ profile: p, capacity: capacityStatus(p, now) }))
      .sort((a, b) => rank[a.capacity.acceptingNew] - rank[b.capacity.acceptingNew] || a.profile.name.localeCompare(b.profile.name, 'cs'));
  }

  // ---------- Konverzace ----------
  const STATUS = {
    waiting_first: 'Čeká na první lidskou odpověď',
    answered: 'Pracovník odpověděl',
    waiting_worker: 'Čeká na reakci pracovníka',
    closed: 'Uzavřeno',
  };

  const SUPPORT_LEVELS = {
    write: { label: 'Pokračovat jen písemně', desc: 'Pokračování v konverzaci bez tlaku na osobní setkání.' },
    school: { label: 'Konzultace ve škole', desc: 'Domluvení konzultace s příslušným pracovníkem školy.' },
    external: { label: 'Nezávislý partner mimo školu', desc: 'Kontakt s nezávislým odborným partnerem.' },
    specialized: { label: 'Specializovaná péče', desc: 'Vyhledání vhodné služby a pomoc s objednáním.' },
    immediate: { label: 'Okamžitá pomoc', desc: 'Cesta k právě fungující krizové či tísňové pomoci.' },
  };

  // Stav předání. „Jen předaný kontakt“ není domluvená péče.
  const REFERRAL_STATUS = {
    offered: 'Nabídnuto – čeká na tvé rozhodnutí',
    declined: 'Odmítnuto studentem',
    accepted: 'Souhlasíš – pracovník kontaktuje službu',
    contact_shared: 'Předán kontakt (nejde o domluvenou péči)',
    receiving_confirmed: 'Navazující služba potvrdila přijetí',
    not_available: 'Služba kapacitu nepotvrdila – hledáme alternativu',
  };

  const REFERRAL_TRANSITIONS = {
    offered: ['accepted', 'declined', 'contact_shared'],
    accepted: ['receiving_confirmed', 'not_available', 'contact_shared'],
    contact_shared: ['receiving_confirmed'],
    not_available: ['offered'],
    declined: [],
    receiving_confirmed: [],
  };

  function createConversation({ codeHash, recipientId, text, topic, now, workingDays, recipient }) {
    if (!text || !text.trim()) throw new Error('Zpráva je prázdná');
    const conv = {
      id: randomId('c'),
      codeHash,
      recipientId,
      topic: topic || 'nevím',
      createdAt: now.toISOString(),
      deadline: responseDeadline(now, workingDays, recipient && recipient.holidays, recipient && recipient.closures).toISOString(),
      firstHumanResponseAt: null,
      status: 'waiting_first',
      closedAt: null,
      messages: [],
      referrals: [],
      audit: [],
    };
    addMessage(conv, { from: 'student', text, now });
    // Automatické potvrzení je odlišeno a nepočítá se jako lidská reakce.
    conv.messages.push({ from: 'system', text: 'Zpráva byla doručena do schránky. Toto je automatické potvrzení, nikoli odpověď člověka.', at: now.toISOString() });
    return conv;
  }

  function addMessage(conv, { from, text, now, author }) {
    if (!text || !text.trim()) throw new Error('Zpráva je prázdná');
    if (conv.status === 'closed' && from === 'student') throw new Error('Konverzace je uzavřená');
    const at = now.toISOString();
    conv.messages.push({ from, text: text.trim(), at, author: author || null });
    if (from === 'worker') {
      if (!conv.firstHumanResponseAt) conv.firstHumanResponseAt = at;
      conv.status = 'answered';
    } else if (from === 'student' && conv.messages.length > 1) {
      conv.status = 'waiting_worker';
    }
    return conv;
  }

  function closeConversation(conv, now, actor) {
    conv.status = 'closed';
    conv.closedAt = now.toISOString();
    logAccess(conv, actor, 'uzavření konverzace', now);
    return conv;
  }

  function offerReferral(conv, { level, target, shared, reason, now, actor }) {
    if (!SUPPORT_LEVELS[level]) throw new Error('Neznámá úroveň pomoci');
    if (level !== 'write' && (!shared || !reason)) throw new Error('Student musí vědět, co se předává a proč');
    const ref = {
      id: randomId('r'),
      level,
      target: target || null,
      shared: shared || '',
      reason: reason || '',
      status: 'offered',
      history: [{ status: 'offered', at: now.toISOString(), by: actor }],
    };
    conv.referrals.push(ref);
    logAccess(conv, actor, 'nabídka další pomoci: ' + SUPPORT_LEVELS[level].label, now);
    return ref;
  }

  function updateReferral(conv, refId, next, { now, by }) {
    const ref = conv.referrals.find((r) => r.id === refId);
    if (!ref) throw new Error('Předání nenalezeno');
    if (!(REFERRAL_TRANSITIONS[ref.status] || []).includes(next)) {
      throw new Error(`Nepovolený přechod ${ref.status} → ${next}`);
    }
    // Souhlas nebo odmítnutí smí dát jen student.
    if ((next === 'accepted' || next === 'declined') && by !== 'student') throw new Error('O předání rozhoduje student');
    // Potvrzení přijetí zaznamenává pracovník podle skutečné odpovědi služby.
    if ((next === 'receiving_confirmed' || next === 'not_available') && by === 'student') throw new Error('Potvrzení zaznamenává pracovník');
    ref.status = next;
    ref.history.push({ status: next, at: now.toISOString(), by });
    return ref;
  }

  // Záznam přístupů: kdo, kdy, co.
  function logAccess(conv, actor, action, now) {
    conv.audit.push({ actor: actor || 'neznámý', action, at: now.toISOString() });
  }

  // ---------- Krizový postup (návrh k odbornému a právnímu schválení) ----------
  // Systém nic neodesílá automaticky a zprávy nevyhodnocuje. Pracovník jen zaznamenává,
  // které kroky schváleného postupu provedl.
  const CRISIS_TYPES = {
    suicide: {
      label: 'Sebevražedné myšlenky nebo pokus',
      guide: [
        'Odpovězte jako první a zeptejte se přímo na bezpečí: „Jsi teď v bezpečí? Myslíš na to, že by sis ublížil(a)? Máš plán?“',
        'Akutní ohrožení: vyzvěte k okamžitému volání 155 nebo k oslovení blízkého člověka a poproste o místo nebo jméno. Když je znáte, volejte 155 / 112 sami.',
        'Bez akutního ohrožení: společný plán bezpečí, nabídka setkání nebo odborníka, domluva dalšího kontaktu a častější sledování.',
        'Proběhlý pokus: podpora, doporučení k lékaři a návazná péče.',
        'Rodiče u identifikovaného nezletilého obvykle informuje škola; pokud ohrožení přichází z rodiny, informujte OSPOD.',
      ],
      steps: [
        'Prioritní odpověď a přímý dotaz na bezpečí',
        'Výzva k okamžité pomoci a prosba o místo nebo jméno',
        'Místo nebo jméno známo – volána 155 / 112',
        'Plán bezpečí a domluva dalšího kontaktu',
        'Konzultace s garantem nebo zástupem',
        'Informování rodičů nebo OSPOD podle postupu',
      ],
    },
    victim: {
      label: 'Student je obětí vážného trestného činu',
      guide: [
        'Oceňte odvahu a řekněte, že za to student nemůže.',
        'Poctivě vysvětlete, že u takových činů musíte jednat, a co se stane dál.',
        'Nabídněte doprovod: policie, OSPOD, Linka bezpečí a pomoc s prvním krokem.',
        'Identita známa: oznámení podle postupu. Neznámá: předejte, co víte, studenta skrytě nepátrejte, povzbuzujte ho, aby se ozval.',
      ],
      steps: [
        'Oceněna odvaha a vysvětleno, co se stane dál',
        'Nabídnut doprovod (policie, OSPOD, Linka bezpečí)',
        'Oznámení OSPOD nebo policii podle postupu',
        'Konzultace s garantem nebo zástupem',
      ],
    },
    others: {
      label: 'Ohrožení jiných (plán ublížit, hrozba útoku)',
      guide: [
        'Nejvyšší priorita: okamžitě volejte policii 158 se vším, co víte (u školní schránky znáte školu).',
        'Současně uvědomte vedení školy.',
      ],
      steps: [
        'Volána policie 158',
        'Informováno vedení školy',
        'Konzultace s garantem nebo zástupem',
      ],
    },
    minor: {
      label: 'Méně závažná věc (kyberšikana, krádež, výhrůžky)',
      guide: [
        'Oznamovací povinnost tu obvykle není. Pomozte a poraďte, jak věc nahlásit.',
        'Se souhlasem studenta zapojte školní postup proti šikaně.',
      ],
      steps: [
        'Poradeno, jak věc nahlásit',
        'Se souhlasem studenta zapojen školní postup proti šikaně',
      ],
    },
  };

  function setPriority(conv, on, actor, now) {
    conv.priority = !!on;
    logAccess(conv, actor, on ? 'označeno jako prioritní' : 'zrušeno prioritní označení', now);
    return conv;
  }

  function recordCrisisStep(conv, type, step, actor, now) {
    const t = CRISIS_TYPES[type];
    if (!t) throw new Error('Neznámý typ krizové situace');
    if (!t.steps.includes(step)) throw new Error('Krok nepatří do tohoto postupu');
    if (!conv.crisis) conv.crisis = [];
    conv.crisis.push({ type, step, by: actor || 'neznámý', at: now.toISOString() });
    if (!conv.priority) setPriority(conv, true, actor, now);
    logAccess(conv, actor, `krizový postup – ${t.label}: ${step}`, now);
    return conv;
  }

  // Hodnocení dodržení cíle reakční doby (pro vyhodnocení pilotu).
  function responseMetrics(convs, now) {
    let met = 0, missed = 0, pending = 0, overdue = 0;
    const hours = [];
    for (const c of convs) {
      const dl = new Date(c.deadline);
      if (c.firstHumanResponseAt) {
        const r = new Date(c.firstHumanResponseAt);
        hours.push((r - new Date(c.createdAt)) / 3600000);
        if (r <= dl) met++; else missed++;
      } else if (now > dl) overdue++;
      else pending++;
    }
    hours.sort((a, b) => a - b);
    const median = hours.length ? (hours.length % 2 ? hours[(hours.length - 1) / 2] : (hours[hours.length / 2 - 1] + hours[hours.length / 2]) / 2) : null;
    return { met, missed, pending, overdue, medianHours: median };
  }

  // Uchovávání: uzavřené konverzace se po lhůtě mažou celé (včetně záznamu přístupů).
  function purgeExpired(convs, now, retentionDays) {
    const keep = [], removed = [];
    for (const c of convs) {
      if (c.closedAt && (now - new Date(c.closedAt)) / DAY_MS > retentionDays) removed.push(c.id);
      else keep.push(c);
    }
    return { keep, removed };
  }

  // Hrubé upozornění, že text může studenta identifikovat. Nejde o anonymizaci.
  // Cvičení samopomoci se studentům zobrazí, jen když má autora, odbornou kontrolu,
  // věkovou skupinu, schválení garantem a platný termín revize.
  function exerciseStatus(ex, now) {
    const missing = [];
    if (!ex.author) missing.push('autor');
    if (!ex.reviewer) missing.push('odborná kontrola');
    if (!ex.ages) missing.push('věková skupina');
    if (ex.status !== 'approved') missing.push('schválení garantem');
    if (!ex.nextReview || new Date(ex.nextReview) < now) missing.push('platná revize');
    return { publishable: missing.length === 0, missing };
  }

  function identifyingHints(text) {
    const hints = [];
    if (/[\w.+-]+@[\w-]+\.[\w.]+/.test(text)) hints.push('e-mailovou adresu');
    if (/(\+?420)?\s?\d{3}\s?\d{3}\s?\d{3}\b/.test(text)) hints.push('telefonní číslo');
    if (/(^|[^\w])[1-9]\.\s?[A-Z](?![\w])/.test(text)) hints.push('označení třídy');
    if (/\b([Jj]menuj(i|e)\s+se|jsem\s+[A-ZÁČĎÉĚÍŇÓŘŠŤÚŮÝŽ][a-záčďéěíňóřšťúůýž]+)/.test(text)) hints.push('jméno');
    return hints;
  }

  return {
    CODE_ALPHABET, CODE_LENGTH, CAPACITY_MAX_AGE_DAYS, STATUS, SUPPORT_LEVELS, REFERRAL_STATUS, REFERRAL_TRANSITIONS,
    generateAccessCode, normalizeCode, hashCode, randomId,
    dateKey, isWorkingDay, responseDeadline, isWithinHours, nextOpening, availability,
    capacityStatus, searchProfessionals,
    createConversation, addMessage, closeConversation, offerReferral, updateReferral, logAccess,
    CRISIS_TYPES, setPriority, recordCrisisStep, exerciseStatus,
    responseMetrics, purgeExpired, identifyingHints,
  };
});
