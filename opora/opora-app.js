/* OPORA – uživatelské rozhraní prototypu. Vše běží lokálně v prohlížeči. */
(function () {
  'use strict';
  const C = window.OporaCore, D = window.OporaData;
  const app = document.getElementById('app');
  const STORE_KEY = 'opora-demo-v1';

  // ---------- Pomocníci ----------
  // Bezpečné vytváření DOM: veškerý text jde přes textContent (žádné innerHTML s obsahem zpráv).
  function h(tag, attrs, ...kids) {
    const el = document.createElement(tag);
    for (const [k, v] of Object.entries(attrs || {})) {
      if (v == null || v === false) continue;
      if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
      else if (k === 'class') el.className = v;
      else if (v === true) el.setAttribute(k, '');
      else el.setAttribute(k, v);
    }
    for (const kid of kids.flat(Infinity)) {
      if (kid == null || kid === false) continue;
      el.append(kid instanceof Node ? kid : document.createTextNode(String(kid)));
    }
    return el;
  }
  const isAttrs = (x) => x && typeof x === 'object' && !(x instanceof Node) && !Array.isArray(x);
  const P = (first, ...k) => (isAttrs(first) ? h('p', first, ...k) : h('p', null, first, ...k));
  const badge = (text, kind) => h('span', { class: 'badge' + (kind ? ' ' + kind : '') }, text);
  const note = (kind, ...k) => h('div', { class: 'note' + (kind ? ' ' + kind : ''), role: kind === 'danger' ? 'alert' : null }, ...k);
  const kv = (pairs) => h('dl', { class: 'kv' }, pairs.filter(Boolean).map(([a, b]) => [h('dt', null, a), h('dd', null, b)]));

  let demoOffsetMs = 0;
  const now = () => new Date(Date.now() + demoOffsetMs);
  const fmtDate = (d) => new Date(d).toLocaleDateString('cs-CZ', { weekday: 'short', day: 'numeric', month: 'numeric', year: 'numeric' });
  const fmtDT = (d) => new Date(d).toLocaleString('cs-CZ', { weekday: 'short', day: 'numeric', month: 'numeric', hour: '2-digit', minute: '2-digit' });
  const DAYS = ['neděle', 'pondělí', 'úterý', 'středa', 'čtvrtek', 'pátek', 'sobota'];

  function toast(text) {
    document.querySelectorAll('.toast').forEach((x) => x.remove());
    const t = h('div', { class: 'toast', role: 'status' }, text);
    document.body.append(t);
    setTimeout(() => t.remove(), 2600);
  }

  // ---------- Úložiště (jen tento prohlížeč) ----------
  let memory = { conversations: [] };
  function load() {
    try { const raw = localStorage.getItem(STORE_KEY); if (raw) memory = JSON.parse(raw); } catch (e) { /* soukromé okno apod. */ }
    if (!memory || !Array.isArray(memory.conversations)) memory = { conversations: [] };
    try { demoOffsetMs = Number(localStorage.getItem(STORE_KEY + ':offset')) || 0; } catch (e) { demoOffsetMs = 0; }
    const r = C.purgeExpired(memory.conversations, now(), D.RETENTION_DAYS);
    memory.conversations = r.keep;
  }
  function save() { try { localStorage.setItem(STORE_KEY, JSON.stringify(memory)); } catch (e) { /* zůstane v paměti */ } }
  const convs = () => memory.conversations;
  const recipient = (id) => D.RECIPIENTS.find((r) => r.id === id);

  // Relace studenta: kód je jen v paměti stránky, po zavření nebo obnovení se zapomene.
  const session = { codeHash: null, freshCode: null, worker: null, mailbox: null };

  // ---------- Komponenty ----------
  function availabilityBadge(r) {
    const a = C.availability(r, now());
    if (a.state === 'open') return badge('Pracovník je teď v pracovní době', 'ok');
    if (a.state === 'paused') return badge(`${a.closure.label} – schránka nečtena do ${fmtDate(a.nextOpen)}`, 'bad');
    return badge(`Mimo pracovní dobu – další ${a.nextOpen ? fmtDT(a.nextOpen) : '–'}`, 'warn');
  }

  function scheduleTable(r) {
    const rows = [1, 2, 3, 4, 5, 6, 0].map((d) => {
      const s = r.schedule[d];
      return h('tr', null, h('th', { scope: 'row' }, DAYS[d]), h('td', null, s && s.length ? s.map(([a, b]) => `${a}–${b}`).join(', ') : 'nikdo neodpovídá'));
    });
    return h('div', { class: 'tablewrap' }, h('table', null, h('caption', { class: 'sr' }, 'Pracovní doba'), h('tbody', null, rows)));
  }

  function crisisList() {
    return h('div', { class: 'grid' }, D.CRISIS.map((c) => h('div', { class: 'card' },
      h('h3', null, c.name),
      h('p', null, h('a', { class: 'btn primary', href: 'tel:' + c.phone.replace(/\s/g, '') }, 'Volat ' + c.phone)),
      h('p', { class: 'small muted' }, c.note),
      c.web ? h('p', { class: 'small' }, h('a', { href: c.web, rel: 'noopener noreferrer', target: '_blank' }, 'Web a chat služby')) : null,
    )));
  }

  // ---------- Stránky ----------
  const routes = {};

  routes[''] = () => [
    h('h1', null, 'Napiš, co se děje. Bez jména.'),
    h('p', { class: 'lead' }, 'Schránka důvěry OPORA je místo pro věci, které se těžko říkají nahlas: šikana, vztahy, problémy doma, školní stres, psychické potíže nebo obavy o spolužáka. Nemusíš vědět, jak to pojmenovat. Odpoví ti člověk a společně najdete další krok.'),
    h('div', { class: 'row' },
      h('a', { class: 'btn primary', href: '#/vyber' }, 'Napsat zprávu'),
      h('a', { class: 'btn', href: '#/navrat' }, 'Vrátit se ke konverzaci'),
      h('a', { class: 'btn', href: '#/samopomoc' }, 'Samopomoc'),
      h('a', { class: 'btn', href: '#/odbornici' }, 'Najít odborníka')),
    h('h2', null, 'Jak to funguje'),
    h('ol', { class: 'steps' },
      h('li', null, 'Vybereš svou školu, nebo nezávislou pomoc mimo školu.'),
      h('li', null, 'Před psaním uvidíš, kdo zprávu čte, kdy pracuje a kdy můžeš čekat odpověď.'),
      h('li', null, 'Napíšeš zprávu. Jméno, e-mail ani školní přihlášení nejsou potřeba.'),
      h('li', null, 'Dostaneš přístupový kód. S ním se ke konverzaci vrátíš a můžeš odpovídat.'),
      h('li', null, 'Pracovník odpoví, může se doptat a společně hledáte řešení.'),
      h('li', null, 'Když budeš chtít, pomůže ti domluvit další pomoc – vždy víš komu, co a proč se předává.')),
    h('div', { class: 'grid' },
      h('div', { class: 'card' }, h('h3', null, 'Web běží vždy, lidé ne'), P('Zprávu můžeš poslat kdykoli. Odpovídá se ale v pracovní době, kterou u každé schránky uvidíš. Automatické potvrzení není odpověď člověka.')),
      h('div', { class: 'card' }, h('h3', null, 'Bez jména neznamená neviditelný'), P('Nepotřebujeme tvé jméno, ale z toho, co napíšeš, tě někdo může poznat. Piš jen to, co chceš.')),
      h('div', { class: 'card' }, h('h3', null, 'Samopomoc'), P('Krátká cvičení od psychologů, která můžeš použít hned a sám – bez psaní a bez přihlášení. ', h('a', { href: '#/samopomoc' }, 'Otevřít cvičení'))),
      h('div', { class: 'card' }, h('h3', null, 'Nezávislá cesta'), P('Pokud nechceš řešit věc se školou nebo se týká někoho ze zaměstnanců či vedení, napiš nezávislému partnerovi mimo školu.'))),
    note('', 'Studenti z týmu OPORY ani Studentský parlament zprávy nečtou. Pomáhají s návrhem služby a hlídají, aby plnila svůj účel.'),
  ];

  routes['hned'] = () => [
    h('h1', null, 'Potřebuješ pomoc hned'),
    note('danger', h('strong', null, 'Je ohrožen život nebo zdraví? Volej 112 nebo 155.'), ' OPORA sama pomoc poslat neumí a pracovníci schránky nesledují zprávy nepřetržitě.'),
    crisisList(),
    h('h2', null, 'Co je dobré vědět'),
    h('ul', null,
      h('li', null, 'Bez znalosti tvé identity nebo polohy tě nikdo nemůže najít. Pokud jsi v nebezpečí, řekni záchranářům, kde jsi.'),
      h('li', null, 'Když v konverzaci napíšeš, kde jsi, a jde o život, pracovník zavolá pomoc sám. Zprávy ale čte jen v pracovní době – proto nečekej a volej.'),
      h('li', null, 'Linka bezpečí je pro děti a studenty, je zdarma a nemusíš říkat jméno.'),
      h('li', null, 'Nemůžeš telefonovat? Některé služby nabízejí chat nebo zprávy – jejich aktuální dostupnost ověř na jejich webu. Noční pomoc bez telefonu zatím OPORA vyřešenou nemá.'),
      h('li', null, 'Můžeš také oslovit dospělého, kterému věříš – kamaráda rodiny, trenéra, učitele.')),
    note('warn', 'V prototypu jsou uvedeny celostátní linky. Před spuštěním musí být dostupnost a návaznost krizové pomoci znovu ověřena a dohodnuta.'),
  ];

  routes['vyber'] = () => [
    h('h1', null, 'Komu chceš napsat?'),
    P('Vyber svou školu, nebo nezávislou pomoc mimo školu. Než začneš psát, uvidíš, kdo zprávu čte.'),
    h('h2', null, 'Moje škola'),
    D.RECIPIENTS.filter((r) => r.kind === 'school').map((r) => h('a', { class: 'btn choice card', href: '#/prijemce/' + r.id },
      h('h3', null, r.name), h('div', { class: 'small muted' }, 'Čte: ' + r.readerRole), availabilityBadge(r))),
    h('h2', null, 'Mimo školu'),
    D.RECIPIENTS.filter((r) => r.kind === 'external').map((r) => h('a', { class: 'btn choice card', href: '#/prijemce/' + r.id },
      h('h3', null, r.name), h('div', { class: 'small muted' }, 'Škola tyto zprávy nevidí. Vhodné i když se problém týká zaměstnance nebo vedení školy.'), availabilityBadge(r))),
  ];

  routes['prijemce'] = (id) => {
    const r = recipient(id);
    if (!r) return notFound();
    const n = now();
    const a = C.availability(r, n);
    const dl = C.responseDeadline(n, r.workingDays, r.holidays, r.closures);
    return [
      h('p', null, h('a', { href: '#/vyber' }, '← Zpět na výběr')),
      h('h1', null, r.name),
      availabilityBadge(r),
      a.state === 'paused' ? note('danger', `Během období „${a.closure.label}“ tuto schránku nikdo nečte. Zprávu můžeš poslat, ale přečtena bude nejdříve ${fmtDate(a.nextOpen)}. Pokud nechceš čekat, napiš `, h('a', { href: '#/prijemce/externi' }, 'nezávislé pomoci mimo školu'), ' nebo využij ', h('a', { href: '#/hned' }, 'okamžitou pomoc'), '.') : null,
      h('div', { class: 'card' },
        h('h2', { style: 'margin-top:0' }, 'Kdo zprávu přečte'),
        kv([
          ['Příjemce', r.reader],
          ['Zástup', r.substitute],
          ['S čím pomůže', r.handles],
          ['S čím nepomůže', r.notHandles],
          ['První lidská odpověď', `nejpozději do ${r.workingDays} pracovních dnů – při odeslání teď do ${fmtDate(dl)}`],
        ])),
      h('div', { class: 'card' }, h('h2', { style: 'margin-top:0' }, 'Kdy odpovídá'), scheduleTable(r),
        P({ class: 'small muted' }, 'Víkendy, svátky a prázdniny se do lhůty nepočítají.')),
      h('div', { class: 'card' },
        h('h2', { style: 'margin-top:0' }, 'Důvěrnost'),
        h('ul', null,
          h('li', null, 'Nemusíš uvádět jméno, e-mail ani se přihlašovat. ', r.seesIdentity),
          h('li', null, 'Zprávu může číst jen příjemce a jeho zástup. Každé otevření konverzace se zaznamenává.'),
          h('li', null, 'Nic nepředáme dál bez tvého souhlasu – vždy uvidíš komu, co a proč.'),
          h('li', null, 'Co napíšeš, zůstává mezi námi. Výjimkou je ohrožení života nebo vážný trestný čin. Tehdy musíme jednat, ale vždy ti nejdřív řekneme, co uděláme. Rodiče se automaticky neinformují.'),
          h('li', null, 'Obsah se nepoužívá k reklamě ani k trénování umělé inteligence.')),
        h('a', { href: '#/pravidla' }, 'Celá pravidla')),
      h('div', { class: 'row' }, h('a', { class: 'btn primary', href: '#/napsat/' + r.id }, 'Rozumím, chci napsat')),
    ];
  };

  routes['napsat'] = (id) => {
    const r = recipient(id);
    if (!r) return notFound();
    const hint = h('div', { 'aria-live': 'polite' });
    const ta = h('textarea', { id: 'msg', maxlength: '5000', placeholder: 'Napiš, co se děje, jak dlouho to trvá a co by ti pomohlo. Klidně jen pár vět.', required: true,
      oninput: () => {
        const hs = C.identifyingHints(ta.value);
        hint.replaceChildren(hs.length ? note('warn', `Zpráva možná obsahuje ${hs.join(', ')}. To je v pořádku, pokud chceš, aby tě pracovník mohl poznat. Jinak to raději vynech.`) : '');
        count.textContent = `${ta.value.length} / 5000`;
      } });
    const count = h('div', { class: 'small muted' }, '0 / 5000');
    const topic = h('select', { id: 'topic' }, D.TOPICS.map(([v, l]) => h('option', { value: v }, l)));
    const btn = h('button', { type: 'submit', class: 'primary' }, 'Odeslat zprávu');
    const form = h('form', { onsubmit: async (e) => {
      e.preventDefault();
      if (!ta.value.trim()) { toast('Zpráva je prázdná.'); ta.focus(); return; }
      btn.disabled = true;
      try {
        const code = C.generateAccessCode();
        const codeHash = await C.hashCode(code);
        const conv = C.createConversation({ codeHash, recipientId: r.id, text: ta.value, topic: topic.value, now: now(), workingDays: r.workingDays, recipient: r });
        convs().push(conv); save();
        session.codeHash = codeHash; session.freshCode = code;
        location.hash = '#/kod';
      } catch (err) { toast('Odeslání se nepovedlo: ' + err.message); btn.disabled = false; }
    } },
      h('label', { for: 'topic' }, 'O co jde? (nepovinné)'), topic,
      h('label', { for: 'msg' }, 'Tvoje zpráva'), ta, count, hint,
      P({ class: 'small muted' }, 'Píšeš: ', h('strong', null, r.name), '. Jméno ani kontakt nejsou potřeba.'),
      h('div', { class: 'note danger', role: 'region', 'aria-label': 'Okamžitá pomoc' },
        h('strong', null, 'Jsi v ohrožení života právě teď?'),
        P('Nečekej na odpověď. Zprávy tady čteme jen v pracovní době. Zavolej 155 nebo 112, případně Linku bezpečí 116 111.'),
        h('div', { class: 'row' }, h('a', { class: 'btn', href: '#/hned' }, 'Potřebuji pomoc hned'))),
      note('', h('strong', null, 'Důvěrnost: '), 'Co napíšeš, zůstává mezi námi. Výjimkou je ohrožení života nebo vážný trestný čin. Tehdy musíme jednat, ale vždy ti nejdřív řekneme, co uděláme.'),
      h('div', { class: 'row' }, btn, h('a', { class: 'btn', href: '#/prijemce/' + r.id }, 'Zpět')));
    return [h('h1', null, 'Napsat zprávu'), form];
  };

  routes['kod'] = () => {
    if (!session.freshCode) return [h('h1', null, 'Kód už není k zobrazení'), P('Z bezpečnostních důvodů kód ukazujeme jen jednou, hned po odeslání.'), h('a', { class: 'btn', href: '#/navrat' }, 'Zadat kód')];
    const code = session.freshCode;
    const ok = h('input', { type: 'checkbox', id: 'saved', onchange: () => { cont.disabled = !ok.checked; } });
    const cont = h('button', { class: 'primary', disabled: true, onclick: () => { session.freshCode = null; location.hash = '#/konverzace'; } }, 'Pokračovat ke konverzaci');
    return [
      h('h1', null, 'Zpráva je odeslaná. Ulož si kód.'),
      P('S tímto kódem se vrátíš ke konverzaci, uvidíš odpověď a můžeš psát dál.'),
      h('div', { class: 'code', 'aria-label': 'Přístupový kód' }, code),
      h('div', { class: 'row' },
        h('button', { onclick: async () => { try { await navigator.clipboard.writeText(code); toast('Kód zkopírován.'); } catch (e) { toast('Kopírování se nepovedlo, opiš si kód.'); } } }, 'Kopírovat'),
        h('button', { onclick: () => {
          const blob = new Blob([`OPORA – přístupový kód\n${code}\n\nKód nikomu neukazuj. Kdo ho zná, může číst tvou konverzaci.\n`], { type: 'text/plain' });
          const a = h('a', { href: URL.createObjectURL(blob), download: 'opora-kod.txt' }); document.body.append(a); a.click(); a.remove();
        } }, 'Stáhnout jako soubor')),
      note('warn', h('strong', null, 'Kód neukládáme a neumíme ho obnovit.'), ' Když ho ztratíš, ke konverzaci se už nedostaneš – budeš muset napsat znovu. Kód nikomu neukazuj: kdo ho zná, může konverzaci číst.'),
      h('label', { class: 'check' }, ok, 'Kód mám bezpečně uložený.'),
      h('div', { class: 'row' }, cont),
    ];
  };

  routes['navrat'] = () => {
    const input = h('input', { id: 'code', autocomplete: 'off', autocapitalize: 'characters', spellcheck: 'false', placeholder: 'XXXX-XXXX-XXXX-XXXX', inputmode: 'text' });
    const err = h('div', { 'aria-live': 'assertive' });
    return [
      h('h1', null, 'Vrátit se ke konverzaci'),
      h('form', { onsubmit: async (e) => {
        e.preventDefault();
        const c = C.normalizeCode(input.value);
        if (!c) { err.replaceChildren(note('danger', 'Kód má 16 znaků (písmena a číslice, bez 0, 1, I, L, O). Zkontroluj ho.')); return; }
        const hash = await C.hashCode(c);
        if (!convs().some((x) => x.codeHash === hash)) { err.replaceChildren(note('danger', 'Konverzaci s tímto kódem jsme nenašli. Mohla být smazána po uplynutí lhůty, nebo je kód jiný.')); return; }
        session.codeHash = hash; input.value = '';
        location.hash = '#/konverzace';
      } },
        h('label', { for: 'code' }, 'Přístupový kód'), input, err,
        h('div', { class: 'row' }, h('button', { class: 'primary', type: 'submit' }, 'Otevřít'))),
      P({ class: 'small muted' }, 'Kód si nepamatujeme. Po zavření stránky ho bude potřeba zadat znovu – na sdíleném zařízení tak po tobě nic nezůstane otevřené.'),
    ];
  };

  function thread(conv, viewer) {
    return h('div', { class: 'thread' + (viewer === 'worker' ? ' me' : '') }, conv.messages.map((m) => {
      const who = m.from === 'student' ? (viewer === 'worker' ? 'Student' : 'Ty') : m.from === 'worker' ? (m.author || 'Pracovník') : 'Systém';
      return h('div', { class: 'msg ' + m.from }, h('span', { class: 'meta' }, `${who} · ${fmtDT(m.at)}`), m.text);
    }));
  }

  function referralTarget(ref) {
    if (!ref.target) return '–';
    const p = D.professionals(now()).find((x) => x.id === ref.target);
    return p ? p.name : ref.target;
  }

  routes['konverzace'] = () => {
    const conv = convs().find((c) => c.codeHash === session.codeHash);
    if (!conv) return [h('h1', null, 'Nejsi přihlášen ke konverzaci'), h('a', { class: 'btn primary', href: '#/navrat' }, 'Zadat kód')];
    const r = recipient(conv.recipientId);
    const reply = h('textarea', { id: 'reply', maxlength: '5000', placeholder: 'Doplň situaci nebo odpověz…' });
    const status = conv.status === 'waiting_first' && now() > new Date(conv.deadline)
      ? badge('Lhůta pro první odpověď uplynula', 'bad') : badge(C.STATUS[conv.status], conv.status === 'answered' ? 'ok' : 'info');
    return [
      h('h1', null, 'Tvoje konverzace'),
      h('div', null, status, availabilityBadge(r)),
      kv([
        ['Příjemce', `${r.name} – ${r.readerRole}`],
        ['První lidská odpověď', conv.firstHumanResponseAt ? fmtDT(conv.firstHumanResponseAt) : `očekávaná nejpozději ${fmtDate(conv.deadline)}`],
      ]),
      conv.status === 'waiting_first' && now() > new Date(conv.deadline)
        ? note('warn', 'Omlouváme se, odpověď se zpozdila. Můžeš napsat také ', h('a', { href: '#/prijemce/externi' }, 'nezávislé pomoci'), '. Pokud je to naléhavé, ', h('a', { href: '#/hned' }, 'využij okamžitou pomoc'), '.') : null,
      thread(conv, 'student'),
      conv.referrals.length ? [h('h2', null, 'Nabídnutá další pomoc'), conv.referrals.map((ref) => referralCardStudent(conv, ref))] : null,
      conv.status === 'closed'
        ? note('', 'Konverzace je uzavřená. Pokud potřebuješ něco dalšího, můžeš ', h('a', { href: '#/vyber' }, 'napsat novou zprávu'), '.')
        : h('form', { onsubmit: (e) => {
          e.preventDefault();
          try { C.addMessage(conv, { from: 'student', text: reply.value, now: now() }); save(); render(); toast('Odesláno.'); }
          catch (err) { toast(err.message); }
        } }, h('label', { for: 'reply' }, 'Odpovědět'), reply, h('div', { class: 'row' }, h('button', { class: 'primary', type: 'submit' }, 'Odeslat'))),
      h('div', { class: 'row' },
        h('button', { onclick: () => { session.codeHash = null; location.hash = '#/'; toast('Odhlášeno. Pro návrat budeš potřebovat kód.'); } }, 'Odejít a zapomenout kód'),
        h('button', { class: 'danger', onclick: () => {
          if (!confirm('Opravdu smazat celou konverzaci? Nelze to vrátit.')) return;
          memory.conversations = convs().filter((c) => c !== conv); save(); session.codeHash = null; location.hash = '#/'; toast('Konverzace smazána.');
        } }, 'Smazat konverzaci')),
    ];
  };

  function referralCardStudent(conv, ref) {
    const lvl = C.SUPPORT_LEVELS[ref.level];
    const done = ref.status !== 'offered';
    return h('div', { class: 'card' },
      h('h3', null, lvl.label), badge(C.REFERRAL_STATUS[ref.status], ref.status === 'receiving_confirmed' ? 'ok' : ref.status === 'declined' ? '' : 'info'),
      P({ class: 'muted small' }, lvl.desc),
      ref.level === 'write' ? null : kv([
        ['Komu', referralTarget(ref)],
        ['Co se předá', ref.shared],
        ['Proč', ref.reason],
      ]),
      ref.status === 'contact_shared' ? note('warn', 'Dostal(a) jsi kontakt. To ještě neznamená, že je péče domluvená. Pokud chceš, pracovník ti pomůže ověřit, že tě služba přijme.') : null,
      ref.status === 'not_available' ? note('warn', 'Služba teď volnou kapacitu nemá. Pracovník s tebou bude hledat jinou možnost.') : null,
      done || ref.level === 'write' ? null : h('div', { class: 'row' },
        h('button', { class: 'primary', onclick: () => { C.updateReferral(conv, ref.id, 'accepted', { now: now(), by: 'student' }); save(); render(); } }, 'Souhlasím s předáním'),
        h('button', { onclick: () => { C.updateReferral(conv, ref.id, 'declined', { now: now(), by: 'student' }); save(); render(); } }, 'Teď ne')),
      !done ? P({ class: 'small muted' }, 'Odmítnutí nemá vliv na to, jestli ti pracovník bude dál odpovídat.') : null);
  }

  // ---------- Samopomoc ----------
  function exerciseBadge(ex) {
    const st = C.exerciseStatus(ex, now());
    return st.publishable ? badge('Odborně schváleno', 'ok') : badge('Návrh – čeká na odbornou kontrolu', 'warn');
  }
  const draftNote = () => note('warn', 'Ukázka: texty cvičení jsou pracovní návrhy. Před spuštěním je napíší nebo upraví a schválí psychologové. Ve skutečné službě se studentům zobrazí jen odborně schválená cvičení s platnou revizí.');

  routes['samopomoc'] = () => [
    h('h1', null, 'Samopomoc'),
    h('p', { class: 'lead' }, 'Krátká cvičení na chvíle, kdy je toho moc. Můžeš je použít kdykoli a sám. Nic se neukládá a nikdo nevidí, co děláš.'),
    draftNote(),
    h('div', { class: 'grid' }, D.EXERCISES.map((ex) => h('a', { class: 'btn choice card', href: '#/cviceni/' + ex.id },
      h('h3', null, ex.title), h('div', { class: 'small muted' }, ex.when), badge(ex.minutes + ' min', 'info'), exerciseBadge(ex)))),
    note('', 'Cvičení nenahrazují pomoc člověka. Když nepomáhají nebo je toho na tebe moc, ', h('a', { href: '#/vyber' }, 'napiš do schránky'), '. Jsi-li v ohrožení teď, ', h('a', { href: '#/hned' }, 'využij okamžitou pomoc'), '.'),
  ];

  routes['cviceni'] = (id) => {
    const ex = D.EXERCISES.find((e) => e.id === id);
    if (!ex) return notFound();
    const st = C.exerciseStatus(ex, now());
    return [
      h('p', { class: 'noprint' }, h('a', { href: '#/samopomoc' }, '← Všechna cvičení')),
      h('h1', null, ex.title),
      h('div', { class: 'noprint' }, badge(ex.minutes + ' min', 'info'), exerciseBadge(ex)),
      ex.safety ? note('danger', 'Pokud jsi v ohrožení teď, nevyplňuj plán – zavolej 155 nebo 112, případně Linku bezpečí 116 111.') : null,
      h('p', { class: 'lead' }, ex.intro),
      P({ class: 'muted' }, 'Kdy pomáhá: ', ex.when),
      ex.steps ? h('ol', { class: 'steps' }, ex.steps.map((s) => h('li', null, s))) : null,
      ex.fields ? h('div', { class: 'card' }, ex.fields.map((f, i) => [h('label', { for: 'f' + i }, f), h('textarea', { id: 'f' + i, style: 'min-height:70px', autocomplete: 'off' })]),
        ex.fixed ? P({ style: 'margin-top:14px' }, h('strong', null, ex.fixed)) : null,
        h('div', { class: 'row noprint' }, h('button', { onclick: () => window.print() }, 'Vytisknout'), h('span', { class: 'small muted' }, 'Nic se neukládá. Po zavření stránky text zmizí.'))) : null,
      h('div', { class: 'card noprint' }, h('h3', null, 'Nepomáhá to?'),
        P('To je v pořádku – cvičení nepomůže vždy a každému. Můžeš napsat člověku.'),
        h('div', { class: 'row' }, h('a', { class: 'btn primary', href: '#/vyber' }, 'Napsat do schránky'), h('a', { class: 'btn', href: '#/hned' }, 'Potřebuji pomoc hned'))),
      h('details', { class: 'card noprint' }, h('summary', null, 'O tomto cvičení'),
        kv([
          ['Pro věk', `${ex.ages[0]}–${ex.ages[1]} let`],
          ['Autor', ex.author || 'doplní odborník'],
          ['Odborná kontrola', ex.reviewer || 'zatím neproběhla'],
          ['Příští revize', ex.nextReview ? fmtDate(ex.nextReview) : 'určí se při schválení'],
        ]),
        st.publishable ? null : P({ class: 'small muted' }, 'Před zveřejněním chybí: ' + st.missing.join(', ') + '.')),
    ];
  };

  // ---------- Odborníci ----------
  const profFilter = { age: '', topic: '', region: 'any', remoteOk: false, freeOnly: false };
  routes['odbornici'] = () => {
    const list = D.professionals(now());
    const regions = [...new Set(list.map((p) => p.region))].sort();
    const out = h('div', { 'aria-live': 'polite' });
    const update = () => {
      const f = { age: profFilter.age === '' ? null : Number(profFilter.age), topic: profFilter.topic || null, region: profFilter.region, remoteOk: profFilter.remoteOk, freeOnly: profFilter.freeOnly };
      const res = C.searchProfessionals(list, f, now());
      const verified = res.filter((x) => x.capacity.acceptingNew === 'yes');
      out.replaceChildren(
        verified.length === 0
          ? note('warn', 'Podle zadání teď nemáme žádnou ověřenou volnou kapacitu. To se bohužel stává. Pověřený pracovník ti může pomoct hledat dál – ', h('a', { href: '#/vyber' }, 'napiš do schránky'), '.')
          : P({ class: 'small muted' }, `Nalezeno ${res.length}, z toho ${verified.length} s ověřenou kapacitou.`),
        ...res.map(profileCard));
    };
    const field = (label, el) => h('div', null, h('label', { for: el.id }, label), el);
    const ctl = (el, key, prop = 'value') => { el.addEventListener('input', () => { profFilter[key] = el[prop]; update(); }); el[prop] = profFilter[key]; return el; };
    const form = h('div', { class: 'card' },
      h('div', { class: 'grid' },
        field('Věk', ctl(h('input', { id: 'f-age', type: 'number', min: '6', max: '30', placeholder: 'např. 16' }), 'age')),
        field('Téma', ctl(h('select', { id: 'f-topic' }, h('option', { value: '' }, 'Jakékoli'), D.TOPICS.slice(1).map(([v, l]) => h('option', { value: v }, l))), 'topic')),
        field('Místo', ctl(h('select', { id: 'f-region' }, h('option', { value: 'any' }, 'Kdekoli'), regions.map((r) => h('option', { value: r }, r))), 'region'))),
      h('label', { class: 'check' }, ctl(h('input', { type: 'checkbox' }), 'remoteOk', 'checked'), 'Ukázat i vzdálené konzultace odjinud'),
      h('label', { class: 'check' }, ctl(h('input', { type: 'checkbox' }), 'freeOnly', 'checked'), 'Jen zdarma nebo hrazené pojišťovnou'));
    update();
    return [
      h('h1', null, 'Najít odborníka'),
      P('U každého odborníka rozlišujeme kvalifikaci, pro koho je vhodný a jeho aktuální kapacitu. Kapacita starší než ', String(C.CAPACITY_MAX_AGE_DAYS), ' dní se nezobrazuje jako ověřená.'),
      note('warn', 'Ukázková data: všichni odborníci jsou smyšlení. Pořadí neovlivňují žádné platby ani provize.'),
      form, out,
    ];
  };

  function profileCard({ profile: p, capacity: c }) {
    const acc = c.acceptingNew === 'yes' ? badge('Přijímá nové klienty', 'ok') : c.acceptingNew === 'no' ? badge('Nové klienty nepřijímá', 'bad') : badge('Kapacita neověřena', 'warn');
    return h('div', { class: 'card' },
      h('h3', null, p.name),
      h('div', null, acc,
        c.offeredSlot ? badge('Nabízí termín ' + fmtDT(c.offeredSlot), 'info') : badge('Termín nenabízen'),
        badge('Termín potvrzen: jen po domluvě přes pracovníka')),
      kv([
        ['Kvalifikace', p.qualification],
        ['Věk klientů', `${p.ages[0]}–${p.ages[1] > 90 ? 'bez omezení' : p.ages[1]} let`],
        ['Zaměření', p.topics.join(', ')],
        ['Místo', p.region + (p.remote ? ' · i vzdáleně' : '')],
        ['Jazyk', p.languages.join(', ')],
        ['Cena', p.price.text],
        ['Objednání', p.booking],
        ['Kapacita potvrzena', c.confirmedAt ? `${fmtDate(c.confirmedAt)} (před ${c.ageDays} dny)` : 'nikdy'],
      ]));
  }

  routes['pravidla'] = () => [
    h('h1', null, 'Pravidla schránky'),
    note('warn', 'Toto je návrh pravidel. Před spuštěním musí projít právním, bezpečnostním a odborným posouzením.'),
    section('Anonymita – co slibujeme a co ne', [
      'Nevyžadujeme jméno, e-mail, telefon ani školní přihlášení.',
      'Pracovník nevidí tvou IP adresu ani zařízení.',
      'Absolutní anonymitu slíbit nemůžeme: z popisu situace tě nebo další lidi může někdo poznat.',
      'Bez znalosti identity nebo místa nedokážeme najít člověka v ohrožení. Proto vždy uvádíme okamžitou pomoc.']),
    section('Kdo čte zprávy', [
      'Ve škole předem určený pracovník (např. školní psycholog nebo metodik prevence) a jeho zástup.',
      'V nezávislé cestě tým externího odborného partnera. Škola tyto zprávy nevidí.',
      'Studentský tým ani parlament zprávy nečtou a neposkytují krizové poradenství.',
      'Každé otevření konverzace se zaznamenává (kdo, kdy, co).']),
    section('Předání dál', [
      'Běžné předání jen s tvým souhlasem. Vždy uvidíš komu, co a proč.',
      'Při závažném ohrožení života nebo zdraví rozhoduje kompetentní pracovník podle předem odborně a právně schváleného postupu.',
      'Rodiče se automaticky neinformují – problém může vznikat právě doma.',
      'Samotné předání telefonního čísla neoznačujeme jako domluvenou péči.']),
    section('Když jde o život nebo vážný trestný čin', [
      'Co napíšeš, zůstává mezi námi. Výjimkou je ohrožení života nebo vážný trestný čin. Tehdy musíme jednat, ale vždy ti nejdřív řekneme, co uděláme.',
      'Při ohrožení života: když víme, kde jsi nebo kdo jsi, zavoláme záchranku (155) nebo tísňovou linku (112).',
      'Když ti někdo vážně ubližuje (týrání, sexuální zneužití, násilí doma), musíme to podle zákona řešit s OSPOD nebo policií. Pomůžeme ti s tím a řekneme ti předem, co se stane.',
      'Když někdo plánuje ublížit jiným, voláme policii.',
      'Zprávy nikdo automaticky neprohledává. Čte je jen pověřený člověk, a to v pracovní době.']),
    section('Dostupnost', [
      'Zprávu můžeš poslat kdykoli. Odpovídá se ve zveřejněné pracovní době.',
      'Cíl pro první lidskou odpověď: nejpozději do 2 pracovních dnů. Každá škola ho musí před zapojením potvrdit a zajistit.',
      'Automatické potvrzení přijetí není lidská reakce.',
      'Nepřetržitou živou pomoc OPORA zatím nenabízí. Pro okamžitou pomoc slouží krizové linky.']),
    section('Uchovávání a ochrana dat', [
      `Uzavřená konverzace se celá smaže po ${D.RETENTION_DAYS} dnech (návrh lhůty k posouzení). Konverzaci můžeš smazat i sám.`,
      'Systém si neukládá přístupový kód, jen jeho otisk. Kód proto neumíme obnovit.',
      'Citlivý obsah se nepoužívá pro reklamu ani trénování umělé inteligence a není zdrojem příjmů.']),
  ];
  function section(title, items) { return h('div', { class: 'card' }, h('h2', { style: 'margin-top:0' }, title), h('ul', null, items.map((i) => h('li', null, i)))); }

  // ---------- Pracovník (ukázka) ----------
  routes['pracovnik'] = (convId) => {
    if (!session.mailbox) return workerLogin();
    if (convId) return workerConversation(convId);
    const r = recipient(session.mailbox);
    const mine = convs().filter((c) => c.recipientId === r.id).sort((a, b) => (a.status === 'closed') - (b.status === 'closed') || (!!b.priority - !!a.priority) || new Date(a.deadline) - new Date(b.deadline));
    const m = C.responseMetrics(mine, now());
    return [
      h('h1', null, 'Schránka: ' + r.name),
      h('div', { class: 'row' }, badge('Přihlášen: ' + session.worker, 'info'), availabilityBadge(r), h('button', { onclick: () => { session.mailbox = null; session.worker = null; render(); } }, 'Odhlásit')),
      h('div', { class: 'grid' },
        stat('Čeká v termínu', m.pending), stat('Po termínu bez odpovědi', m.overdue, m.overdue ? 'bad' : ''), stat('Odpovězeno v termínu', m.met), stat('Medián první odpovědi', m.medianHours == null ? '–' : `${Math.round(m.medianHours)} h`)),
      mine.length === 0 ? P({ class: 'muted' }, 'Ve schránce nejsou žádné zprávy. V ', h('a', { href: '#/demo' }, 'nastavení ukázky'), ' můžeš vložit ukázkovou konverzaci.') :
        h('div', { class: 'tablewrap' }, h('table', null,
          h('thead', null, h('tr', null, h('th', null, 'Přijato'), h('th', null, 'Téma'), h('th', null, 'Stav'), h('th', null, 'Termín 1. odpovědi'), h('th', null, ''))),
          h('tbody', null, mine.map((c) => {
            const late = !c.firstHumanResponseAt && now() > new Date(c.deadline);
            return h('tr', null, h('td', null, fmtDT(c.createdAt)), h('td', null, c.priority && c.status !== 'closed' ? badge('Prioritní', 'bad') : null, c.topic), h('td', null, C.STATUS[c.status]),
              h('td', null, c.firstHumanResponseAt ? 'splněno' : late ? badge('po termínu ' + fmtDate(c.deadline), 'bad') : fmtDate(c.deadline)),
              h('td', null, h('a', { href: '#/pracovnik/' + c.id }, 'Otevřít')));
          })))),
    ];
  };
  const stat = (label, val, kind) => h('div', { class: 'card' }, h('div', { class: 'small muted' }, label), h('div', { style: 'font-size:28px;font-weight:700', class: kind === 'bad' ? 'badge bad' : '' }, String(val)));

  function workerLogin() {
    const mb = h('select', { id: 'mb' }, D.RECIPIENTS.map((r) => h('option', { value: r.id }, r.name)));
    const wk = h('select', { id: 'wk' }, D.WORKERS.map((w) => h('option', null, w)));
    return [
      h('h1', null, 'Pro pověřené pracovníky'),
      note('warn', 'Ukázka bez skutečného přihlášení. V provozu musí být přístup omezený na pověřené osoby, s dvoufázovým ověřením a záznamem přístupů.'),
      h('form', { class: 'card', onsubmit: (e) => { e.preventDefault(); session.mailbox = mb.value; session.worker = wk.value; render(); } },
        h('label', { for: 'mb' }, 'Schránka'), mb, h('label', { for: 'wk' }, 'Pracovník'), wk,
        h('div', { class: 'row' }, h('button', { class: 'primary', type: 'submit' }, 'Vstoupit'))),
    ];
  }

  function workerConversation(id) {
    const conv = convs().find((c) => c.id === id && c.recipientId === session.mailbox);
    if (!conv) return notFound();
    // Každé otevření se zaznamená (jednou za zobrazení, ne při každém překreslení).
    if (session.lastOpened !== id) { C.logAccess(conv, session.worker, 'otevření konverzace', now()); save(); session.lastOpened = id; }
    const reply = h('textarea', { id: 'wreply', placeholder: 'Odpověď studentovi…' });
    const profs = D.professionals(now());
    const lvl = h('select', { id: 'lvl' }, Object.entries(C.SUPPORT_LEVELS).map(([k, v]) => h('option', { value: k }, v.label)));
    const tgt = h('select', { id: 'tgt' }, h('option', { value: '' }, '– bez konkrétní služby –'),
      profs.map((p) => { const c = C.capacityStatus(p, now()); return h('option', { value: p.id }, `${p.name} (${c.acceptingNew === 'yes' ? 'přijímá' : c.acceptingNew === 'no' ? 'nepřijímá' : 'neověřeno'})`); }));
    const shared = h('textarea', { id: 'shared', style: 'min-height:80px', placeholder: 'Přesně co se předá – student to uvidí doslova.' });
    const reason = h('input', { id: 'reason', placeholder: 'Proč to navrhujete' });
    const closed = conv.status === 'closed';
    return [
      h('p', null, h('a', { href: '#/pracovnik' }, '← Zpět do schránky')),
      h('h1', null, 'Konverzace · ' + conv.topic),
      h('div', { class: 'row' }, conv.priority ? badge('Prioritní', 'bad') : null,
        h('button', { onclick: () => { C.setPriority(conv, !conv.priority, session.worker, now()); save(); render(); } }, conv.priority ? 'Zrušit prioritu' : 'Označit jako prioritní')),
      h('div', null, badge(C.STATUS[conv.status], 'info'), conv.firstHumanResponseAt ? badge('1. odpověď ' + fmtDT(conv.firstHumanResponseAt), 'ok') : badge('Termín 1. odpovědi ' + fmtDate(conv.deadline), now() > new Date(conv.deadline) ? 'bad' : 'warn')),
      thread(conv, 'worker'),
      closed ? null : h('form', { onsubmit: (e) => { e.preventDefault(); try { C.addMessage(conv, { from: 'worker', text: reply.value, now: now(), author: session.worker }); save(); render(); } catch (err) { toast(err.message); } } },
        h('label', { for: 'wreply' }, 'Odpovědět'), reply, h('div', { class: 'row' }, h('button', { class: 'primary', type: 'submit' }, 'Odeslat odpověď'))),
      h('h2', null, 'Předání a další pomoc'),
      conv.referrals.map((ref) => h('div', { class: 'card' },
        h('h3', null, C.SUPPORT_LEVELS[ref.level].label + ' → ' + referralTarget(ref)), badge(ref.status === 'offered' ? 'Nabídnuto – čeká na rozhodnutí studenta' : C.REFERRAL_STATUS[ref.status], 'info'),
        kv([['Předává se', ref.shared || '–'], ['Důvod', ref.reason || '–']]),
        h('div', { class: 'row' }, (C.REFERRAL_TRANSITIONS[ref.status] || []).filter((s) => s !== 'accepted' && s !== 'declined').map((s) =>
          h('button', { onclick: () => { try { C.updateReferral(conv, ref.id, s, { now: now(), by: session.worker }); C.logAccess(conv, session.worker, 'předání: ' + C.REFERRAL_STATUS[s], now()); save(); render(); } catch (err) { toast(err.message); } } }, C.REFERRAL_STATUS[s]))),
        ref.status === 'offered' ? P({ class: 'small muted' }, 'Souhlas nebo odmítnutí může dát jen student.') : null)),
      closed ? null : h('form', { class: 'card', onsubmit: (e) => {
        e.preventDefault();
        try { C.offerReferral(conv, { level: lvl.value, target: tgt.value || null, shared: shared.value.trim(), reason: reason.value.trim(), now: now(), actor: session.worker }); save(); render(); toast('Nabídka odeslána studentovi.'); }
        catch (err) { toast(err.message); }
      } },
        h('h3', null, 'Nabídnout další krok'),
        h('label', { for: 'lvl' }, 'Úroveň'), lvl, h('label', { for: 'tgt' }, 'Služba'), tgt,
        h('label', { for: 'shared' }, 'Co se předá'), shared, h('label', { for: 'reason' }, 'Proč'), reason,
        h('div', { class: 'row' }, h('button', { type: 'submit' }, 'Nabídnout studentovi'))),
      crisisPanel(conv),
      h('details', { class: 'card' }, h('summary', null, `Záznam přístupů (${conv.audit.length})`),
        h('ul', { class: 'small' }, conv.audit.map((a) => h('li', null, `${fmtDT(a.at)} · ${a.actor} · ${a.action}`)))),
      closed ? null : h('div', { class: 'row' }, h('button', { onclick: () => { C.closeConversation(conv, now(), session.worker); save(); render(); } }, 'Uzavřít konverzaci')),
    ];
  }

  // Krizový postup pro pracovníka: vodítko podle typu situace a záznam provedených kroků.
  function crisisPanel(conv) {
    const type = session.crisisType && C.CRISIS_TYPES[session.crisisType] ? session.crisisType : 'suicide';
    const t = C.CRISIS_TYPES[type];
    const done = (conv.crisis || []).filter((x) => x.type === type);
    const sel = h('select', { id: 'crisis-type', onchange: (e) => { session.crisisType = e.target.value; render(); } },
      Object.entries(C.CRISIS_TYPES).map(([k, v]) => h('option', { value: k, selected: k === type }, v.label)));
    return h('details', { class: 'card', open: (conv.crisis || []).length > 0 || !!session.crisisType },
      h('summary', null, 'Krizový postup' + ((conv.crisis || []).length ? ` (${conv.crisis.length} kroků zaznamenáno)` : '')),
      note('danger', 'Návrh postupu k odbornému a právnímu schválení. Prototyp nic automaticky neodesílá ani nikoho nekontaktuje – jen zaznamená, co jste udělali. Akutní ohrožení: jednejte hned, záznam doplňte potom.'),
      h('label', { for: 'crisis-type' }, 'Typ situace'), sel,
      h('h3', { style: 'margin-top:14px' }, 'Co udělat'),
      h('ol', null, t.guide.map((g) => h('li', null, g))),
      h('h3', null, 'Zaznamenat provedené kroky'),
      h('div', null, t.steps.map((step) => {
        const rec = done.find((x) => x.step === step);
        return h('div', { class: 'row', style: 'margin:6px 0' },
          rec ? badge('✓ ' + fmtDT(rec.at) + ' · ' + rec.by, 'ok') : h('button', { onclick: () => { C.recordCrisisStep(conv, type, step, session.worker, now()); save(); render(); } }, 'Zaznamenat'),
          h('span', null, step));
      })),
      P({ class: 'small muted' }, 'Vždy: konzultace s garantem nebo zástupem, krátký rozbor se supervizorem do 5 dnů a supervize pro vás.'));
  }

  // ---------- Nastavení ukázky ----------
  routes['demo'] = () => {
    const dt = h('input', { type: 'datetime-local', id: 'dt' });
    const n = now(); const pad = (x) => String(x).padStart(2, '0');
    dt.value = `${n.getFullYear()}-${pad(n.getMonth() + 1)}-${pad(n.getDate())}T${pad(n.getHours())}:${pad(n.getMinutes())}`;
    const persistOffset = () => { try { localStorage.setItem(STORE_KEY + ':offset', String(demoOffsetMs)); } catch (e) { /* ignorovat */ } };
    return [
      h('h1', null, 'Nastavení ukázky'),
      h('div', { class: 'card' }, h('h2', { style: 'margin-top:0' }, 'Simulovaný čas'),
        P('Pro vyzkoušení pracovní doby, prázdnin a lhůt.'), h('label', { for: 'dt' }, 'Datum a čas'), dt,
        h('div', { class: 'row' },
          h('button', { class: 'primary', onclick: () => { const v = new Date(dt.value); if (!isNaN(v)) { demoOffsetMs = v - Date.now(); persistOffset(); toast('Čas nastaven.'); render(); } } }, 'Nastavit'),
          h('button', { onclick: () => { demoOffsetMs = 0; persistOffset(); render(); } }, 'Skutečný čas'))),
      h('div', { class: 'card' }, h('h2', { style: 'margin-top:0' }, 'Data'),
        P(`Uložené konverzace v tomto prohlížeči: ${convs().length}.`),
        h('div', { class: 'row' },
          h('button', { onclick: async () => { const code = await seed(); toast('Vloženo. Kód: ' + code); render(); } }, 'Vložit ukázkovou konverzaci'),
          h('button', { class: 'danger', onclick: () => { if (confirm('Smazat všechna data ukázky v tomto prohlížeči?')) { memory = { conversations: [] }; save(); session.codeHash = null; render(); } } }, 'Smazat vše'))),
    ];
  };

  async function seed() {
    const r = recipient('skola-a');
    const code = C.generateAccessCode();
    const t0 = new Date(now().getTime() - 3 * 86400000);
    const conv = C.createConversation({ codeHash: await C.hashCode(code), recipientId: r.id, topic: 'vztahy', now: t0, workingDays: r.workingDays, recipient: r,
      text: 'Ve třídě se mi už pár týdnů posmívají v jedné skupině na sítích. Nevím, jestli to je šikana, ale nechce se mi chodit do školy.' });
    C.addMessage(conv, { from: 'worker', author: r.reader.split(',')[0], now: new Date(t0.getTime() + 20 * 3600000),
      text: 'Děkuju, že jsi napsal(a). Zní to opravdu nepříjemně a je dobře, že to neneseš sám/sama. Můžeš popsat, co se ve skupině děje a jak dlouho? Nemusíš uvádět jména.' });
    C.addMessage(conv, { from: 'student', now: new Date(t0.getTime() + 26 * 3600000), text: 'Posílají tam fotky a vtipy o mně. Je to asi měsíc.' });
    convs().push(conv); save();
    return code;
  }

  function notFound() { return [h('h1', null, 'Stránka nenalezena'), h('a', { class: 'btn', href: '#/' }, 'Na úvod')]; }

  // ---------- Směrování ----------
  function render() {
    const [, name = '', arg] = (location.hash || '#/').split('/');
    const view = routes[name] || notFound;
    let content;
    try { content = view(arg ? decodeURIComponent(arg) : undefined); }
    catch (e) { console.error(e); content = [h('h1', null, 'Něco se pokazilo'), P(e.message)]; }
    app.replaceChildren(...[content].flat(Infinity).filter(Boolean));
    document.querySelectorAll('nav.main a').forEach((a) => {
      const target = a.getAttribute('href').split('/')[1] || '';
      a.toggleAttribute('aria-current', target === name);
      if (target === name) a.setAttribute('aria-current', 'page');
    });
  }

  let lastRoute = null;
  window.addEventListener('hashchange', () => {
    const route = location.hash;
    if (!route.startsWith('#/pracovnik/')) session.lastOpened = null;
    render();
    if (route !== lastRoute) { window.scrollTo(0, 0); app.focus({ preventScroll: true }); }
    lastRoute = route;
  });

  document.getElementById('themeBtn').addEventListener('click', () => {
    const root = document.documentElement;
    const dark = root.dataset.theme ? root.dataset.theme === 'dark' : matchMedia('(prefers-color-scheme: dark)').matches;
    root.dataset.theme = dark ? 'light' : 'dark';
    try { localStorage.setItem(STORE_KEY + ':theme', root.dataset.theme); } catch (e) { /* ignorovat */ }
  });
  try { const th = localStorage.getItem(STORE_KEY + ':theme'); if (th) document.documentElement.dataset.theme = th; } catch (e) { /* ignorovat */ }

  load();
  render();
})();
