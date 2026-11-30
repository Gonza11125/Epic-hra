/*
 * OPORA – grafická a interaktivní samopomoc.
 * Nic se neukládá ani neodesílá: všechno žije jen v otevřené stránce.
 * Texty cvičení jsou pracovní návrhy, které musí napsat nebo schválit odborníci.
 */
(function () {
  'use strict';

  window.OporaSelfHelp = function install(routes, ctx) {
    const { h, P, badge, note, kv, fmtDate, now, C, D, setDraft } = ctx;
    const SVGNS = 'http://www.w3.org/2000/svg';
    const reduceMotion = () => { try { return matchMedia('(prefers-reduced-motion: reduce)').matches; } catch (e) { return false; } };

    // Jednoduchý tvůrce SVG.
    function s(tag, attrs, ...kids) {
      const el = document.createElementNS(SVGNS, tag);
      for (const [k, v] of Object.entries(attrs || {})) if (v != null) el.setAttribute(k, v);
      for (const kid of kids.flat()) if (kid) el.append(kid);
      return el;
    }
    // Ikony kreslené čárou (24 × 24), barva podle textu.
    const ICONS = {
      wind: ['M3 8h11a3 3 0 1 0-3-3', 'M3 12h16a3 3 0 1 1-3 3', 'M3 16h7'],
      eye: ['M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z', 'M12 9a3 3 0 1 0 0 6 3 3 0 0 0 0-6z'],
      hand: ['M8 13V5.5a1.5 1.5 0 0 1 3 0V11', 'M11 11V4.5a1.5 1.5 0 0 1 3 0V11', 'M14 11V6a1.5 1.5 0 0 1 3 0v8a6 6 0 0 1-6 6h-.5a6 6 0 0 1-4.8-2.4L3.5 14.6a1.6 1.6 0 0 1 2.6-1.9L8 15'],
      ear: ['M7 10a5 5 0 0 1 10 0c0 3.2-3.5 4.2-3.5 7.5a3 3 0 0 1-6 .3', 'M10 10a2 2 0 0 1 4 0'],
      flower: ['M12 14v7', 'M12 14c-4 0-4-3-2-4.5C8 8 9.5 5 12 6.5 14.5 5 16 8 14 9.5c2 1.5 2 4.5-2 4.5z', 'M12 21c-2-2.5-5-3-7-2', 'M12 21c2-2.5 5-3 7-2'],
      drop: ['M12 3s6 7 6 11a6 6 0 0 1-12 0c0-4 6-11 6-11z'],
      cloud: ['M7 18h10a4 4 0 0 0 .7-7.9A6 6 0 0 0 6.1 9.2 4.5 4.5 0 0 0 7 18z'],
      shield: ['M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6l8-3z', 'M9 12l2 2 4-4'],
      chat: ['M4 5h16v11H9l-5 4V5z', 'M8 9h8', 'M8 12h5'],
      heart: ['M12 20s-7-4.4-7-10a4 4 0 0 1 7-2.6A4 4 0 0 1 19 10c0 5.6-7 10-7 10z'],
      people: ['M9 11a3 3 0 1 0 0-6 3 3 0 0 0 0 6z', 'M3 20a6 6 0 0 1 12 0', 'M16 5a3 3 0 0 1 0 6', 'M18 20a6 6 0 0 0-2.5-4.9'],
      star: ['M12 3l2.7 5.6 6.1.9-4.4 4.3 1 6.1L12 17l-5.4 2.9 1-6.1-4.4-4.3 6.1-.9z'],
      home: ['M3 11l9-7 9 7', 'M5 10v10h14V10'],
      phone: ['M5 3h4l2 5-2.5 1.5a11 11 0 0 0 6 6L16 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 5a2 2 0 0 1 2-2z'],
      signal: ['M4 18l5-6 4 3 7-9', 'M15 6h5v5'],
      question: ['M9 9a3 3 0 1 1 4 2.8c-.7.4-1 .9-1 1.7V14', 'M12 18h.01'],
      target: ['M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z', 'M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8z', 'M12 12h.01'],
      clock: ['M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z', 'M12 7v5l3 2'],
      check: ['M5 12l5 5L20 7'],
    };
    function icon(name, size) {
      return s('svg', { viewBox: '0 0 24 24', width: size || 24, height: size || 24, fill: 'none', stroke: 'currentColor', 'stroke-width': '1.8', 'stroke-linecap': 'round', 'stroke-linejoin': 'round', 'aria-hidden': 'true', class: 'ico' },
        (ICONS[name] || ICONS.star).map((d) => s('path', { d })));
    }
    const KIND_ICON = { dech: 'wind', uzemneni: 'eye', starosti: 'cloud', plan: 'shield', priprava: 'chat' };

    // Dekorativní ilustrace na kartu cvičení (měkké tvary + ikona).
    function art(ex, big) {
      const w = big ? 320 : 240, ht = big ? 150 : 110;
      const shapes = {
        dech: [s('circle', { cx: w * 0.5, cy: ht * 0.55, r: ht * 0.42, class: 'a2' }), s('circle', { cx: w * 0.5, cy: ht * 0.55, r: ht * 0.28, class: 'a1' })],
        uzemneni: [s('circle', { cx: w * 0.28, cy: ht * 0.6, r: ht * 0.2, class: 'a2' }), s('circle', { cx: w * 0.72, cy: ht * 0.42, r: ht * 0.26, class: 'a1' }), s('circle', { cx: w * 0.5, cy: ht * 0.78, r: ht * 0.1, class: 'a2' })],
        starosti: [s('ellipse', { cx: w * 0.42, cy: ht * 0.55, rx: w * 0.28, ry: ht * 0.3, class: 'a2' }), s('ellipse', { cx: w * 0.62, cy: ht * 0.45, rx: w * 0.2, ry: ht * 0.24, class: 'a1' })],
        plan: [s('rect', { x: w * 0.2, y: ht * 0.65, width: w * 0.18, height: ht * 0.2, rx: 8, class: 'a2' }), s('rect', { x: w * 0.41, y: ht * 0.45, width: w * 0.18, height: ht * 0.4, rx: 8, class: 'a1' }), s('rect', { x: w * 0.62, y: ht * 0.25, width: w * 0.18, height: ht * 0.6, rx: 8, class: 'a2' })],
        priprava: [s('rect', { x: w * 0.18, y: ht * 0.2, width: w * 0.42, height: ht * 0.42, rx: 16, class: 'a1' }), s('rect', { x: w * 0.42, y: ht * 0.45, width: w * 0.4, height: ht * 0.38, rx: 16, class: 'a2' })],
      };
      const ic = icon(KIND_ICON[ex.id], big ? 46 : 36);
      return h('div', { class: 'art' + (big ? ' big' : '') },
        s('svg', { viewBox: `0 0 ${w} ${ht}`, preserveAspectRatio: 'xMidYMid slice', 'aria-hidden': 'true' }, shapes[ex.id] || []),
        h('div', { class: 'art-ico' }, ic));
    }

    function exerciseBadge(ex) {
      const st = C.exerciseStatus(ex, now());
      return st.publishable ? badge('Odborně schváleno', 'ok') : badge('Návrh – čeká na odbornou kontrolu', 'warn');
    }

    function moreHelp() {
      return h('div', { class: 'card sh-more noprint' },
        h('div', { class: 'sh-more-ico' }, icon('heart', 28)),
        h('div', null, h('h3', null, 'Nepomáhá to?'),
          P('To je v pořádku – cvičení nepomůže vždy a každému. Můžeš napsat člověku.'),
          h('div', { class: 'row' }, h('a', { class: 'btn primary', href: '#/vyber' }, 'Napsat do schránky'), h('a', { class: 'btn', href: '#/hned' }, 'Potřebuji pomoc hned'))));
    }

    function about(ex) {
      const st = C.exerciseStatus(ex, now());
      return h('details', { class: 'card noprint' }, h('summary', null, 'O tomto cvičení'),
        kv([
          ['Pro věk', `${ex.ages[0]}–${ex.ages[1]} let`],
          ['Autor', ex.author || 'doplní odborník'],
          ['Odborná kontrola', ex.reviewer || 'zatím neproběhla'],
          ['Příští revize', ex.nextReview ? fmtDate(ex.nextReview) : 'určí se při schválení'],
        ]),
        st.publishable ? null : P({ class: 'small muted' }, 'Před zveřejněním chybí: ' + st.missing.join(', ') + '.'),
        ex.steps ? h('div', null, h('p', { class: 'small muted' }, 'Textová verze:'), h('ol', { class: 'small' }, ex.steps.map((x) => h('li', null, x)))) : null);
    }

    // ---------- 1. Zklidňující dech ----------
    function breath(ex) {
      const IN = 4, OUT = 6;
      let running = false, timer = null, cycles = 0;
      const label = h('div', { class: 'br-label', 'aria-live': 'polite' }, 'Připraven(a)?');
      const count = h('div', { class: 'br-count' }, '');
      const ring = h('div', { class: 'br-ring' });
      const orb = h('div', { class: 'br-orb' }, label, count);
      const stage = h('div', { class: 'br-stage' }, ring, orb);
      const done = h('div', { class: 'br-done small muted' }, '');
      const btn = h('button', { class: 'primary', onclick: () => (running ? stop() : start()) }, 'Začít');
      const alive = () => document.body.contains(stage);

      function phase(name, secs, scale, next) {
        if (!running || !alive()) return stop();
        label.textContent = name;
        orb.style.transitionDuration = reduceMotion() ? '0s' : secs + 's';
        orb.style.transform = `scale(${scale})`;
        ring.style.opacity = name === 'Nádech' ? '1' : '.35';
        let left = secs;
        count.textContent = left;
        const tick = () => {
          if (!running || !alive()) return stop();
          left -= 1;
          if (left > 0) { count.textContent = left; timer = setTimeout(tick, 1000); } else next();
        };
        timer = setTimeout(tick, 1000);
      }
      function loop() {
        phase('Nádech', IN, 1.45, () => phase('Výdech', OUT, 1, () => {
          cycles += 1;
          done.textContent = cycles === 1 ? '1 nádech za tebou' : `${cycles} nádechů za tebou` + (cycles >= 5 ? ' – skvělé. Klidně pokračuj, nebo skonči.' : '');
          loop();
        }));
      }
      function start() { running = true; cycles = 0; btn.textContent = 'Zastavit'; done.textContent = ''; loop(); }
      function stop() {
        running = false; clearTimeout(timer);
        if (!alive()) return;
        btn.textContent = 'Začít znovu'; label.textContent = cycles ? 'Jak se teď cítíš?' : 'Připraven(a)?'; count.textContent = '';
        orb.style.transitionDuration = '1.2s'; orb.style.transform = 'scale(1)';
      }
      return [
        h('div', { class: 'card sh-tool' }, stage,
          h('p', { class: 'center' }, 'Sleduj kruh: když roste, nadechuj se nosem. Když se zmenšuje, pomalu vydechuj pusou.'),
          h('div', { class: 'row center' }, btn), done),
        h('div', { class: 'sh-tips' },
          tip('clock', '4 doby nádech', 'Nosem, v klidu.'),
          tip('wind', '6 dob výdech', 'Pusou, ještě pomaleji.'),
          tip('target', '5–10 opakování', 'Když se točí hlava, dýchej normálně.')),
      ];
    }

    function tip(ic, title, text) {
      return h('div', { class: 'sh-tip' }, h('div', { class: 'sh-tip-ico' }, icon(ic, 22)), h('div', null, h('strong', null, title), h('div', { class: 'small muted' }, text)));
    }

    // ---------- 2. Uzemnění 5-4-3-2-1 ----------
    function senses() {
      const rows = [
        [5, 'eye', 'věcí, které vidíš', 'Třeba barvu, tvar, světlo.'],
        [4, 'hand', 'věci, kterých se můžeš dotknout', 'Látka, stůl, vlastní ruce.'],
        [3, 'ear', 'zvuky, které slyšíš', 'Blízko i daleko.'],
        [2, 'flower', 'vůně', 'Nebo dvě, které máš rád/a.'],
        [1, 'drop', 'chuť', 'Nebo se napij vody.'],
      ];
      const finish = h('div', { class: 'gr-finish', hidden: true }, icon('check', 34), h('strong', null, 'Hotovo.'), P('Pomalu se nadechni a vydechni. Jsi tady a teď.'));
      const state = rows.map(() => 0);
      const wrap = h('div', { class: 'gr-list' });
      function draw() {
        const active = state.findIndex((v, i) => v < rows[i][0]);
        wrap.replaceChildren(...rows.map(([n, ic, text, hint], i) => {
          const full = state[i] >= n;
          return h('div', { class: 'gr-row' + (full ? ' full' : '') + (i === active ? ' active' : '') },
            h('div', { class: 'gr-ico' }, icon(full ? 'check' : ic, 26)),
            h('div', { class: 'gr-text' }, h('strong', null, `${n} ${text}`), h('div', { class: 'small muted' }, hint)),
            h('div', { class: 'gr-dots' }, Array.from({ length: n }, (_, k) => h('button', {
              class: 'gr-dot' + (k < state[i] ? ' on' : ''), 'aria-label': `${text}: ${k + 1} z ${n}`, 'aria-pressed': k < state[i] ? 'true' : 'false',
              onclick: () => { state[i] = k < state[i] ? k : k + 1; draw(); },
            }))));
        }));
        finish.hidden = state.some((v, i) => v < rows[i][0]);
      }
      draw();
      return [h('div', { class: 'card sh-tool' }, P({ class: 'center' }, 'Postupně všímej věcí kolem sebe. Za každou ťukni na jednu tečku.'), wrap, finish,
        h('div', { class: 'row center' }, h('button', { onclick: () => { state.fill(0); draw(); } }, 'Začít znovu')))];
    }

    // ---------- 3. Rozepsat starosti ----------
    function worries() {
      const items = []; // { text, can }
      const input = h('input', { id: 'worry', placeholder: 'Co tě trápí? Třeba „test z matiky v pátek“', autocomplete: 'off', maxlength: '120' });
      const jarCan = h('div', { class: 'wr-chips' });
      const jarCant = h('div', { class: 'wr-chips' });
      const stepCan = h('input', { id: 'wr-step', placeholder: 'Jeden malý krok, který zvládnu do zítřka', autocomplete: 'off' });
      const stepCant = h('input', { id: 'wr-who', placeholder: 'Kdo by mi s tím mohl pomoct?', autocomplete: 'off' });
      function add(can) {
        const t = input.value.trim();
        if (!t) { input.focus(); return; }
        items.push({ text: t, can }); input.value = ''; input.focus(); draw();
      }
      function chip(it) {
        return h('div', { class: 'wr-chip' }, h('span', null, it.text),
          h('button', { class: 'wr-mini', title: 'Přesunout', 'aria-label': 'Přesunout do druhé sklenice', onclick: () => { it.can = !it.can; draw(); } }, '⇄'),
          h('button', { class: 'wr-mini', title: 'Odebrat', 'aria-label': 'Odebrat', onclick: () => { items.splice(items.indexOf(it), 1); draw(); } }, '×'));
      }
      function draw() {
        jarCan.replaceChildren(...items.filter((i) => i.can).map(chip));
        jarCant.replaceChildren(...items.filter((i) => !i.can).map(chip));
        if (!jarCan.childNodes.length) jarCan.append(h('div', { class: 'wr-empty small muted' }, 'Zatím prázdné'));
        if (!jarCant.childNodes.length) jarCant.append(h('div', { class: 'wr-empty small muted' }, 'Zatím prázdné'));
      }
      function release() {
        const chips = document.querySelectorAll('.wr-chip');
        if (!chips.length) return;
        chips.forEach((c, i) => { c.style.animationDelay = (i * 80) + 'ms'; c.classList.add('fly'); });
        setTimeout(() => { items.length = 0; stepCan.value = ''; stepCant.value = ''; draw(); }, reduceMotion() ? 0 : 1200 + chips.length * 80);
      }
      draw();
      return [h('div', { class: 'card sh-tool' },
        h('label', { for: 'worry' }, 'Napiš jednu starost'), input,
        h('div', { class: 'row' }, h('button', { class: 'primary', onclick: () => add(true) }, '+ Můžu ovlivnit'), h('button', { onclick: () => add(false) }, '+ Nemůžu ovlivnit')),
        h('div', { class: 'wr-jars' },
          h('div', { class: 'wr-jar can' }, h('div', { class: 'wr-jar-head' }, icon('target', 22), h('strong', null, 'Můžu ovlivnit')), jarCan, h('label', { for: 'wr-step', class: 'small' }, 'Malý krok'), stepCan),
          h('div', { class: 'wr-jar cant' }, h('div', { class: 'wr-jar-head' }, icon('cloud', 22), h('strong', null, 'Nemůžu ovlivnit')), jarCant, h('label', { for: 'wr-who', class: 'small' }, 'Kdo pomůže'), stepCant)),
        h('div', { class: 'row center' }, h('button', { onclick: release }, 'Pustit to z hlavy')),
        P({ class: 'small muted center' }, 'Nic se neukládá. Po zavření stránky vše zmizí.'))];
    }

    // ---------- 4. a 5. Plán na těžké chvíle, příprava na rozhovor ----------
    const PLAN_ICONS = ['signal', 'star', 'people', 'heart', 'home'];
    const PREP_ICONS = ['chat', 'clock', 'check', 'target', 'question'];
    function cards(ex) {
      const icons = ex.id === 'plan' ? PLAN_ICONS : PREP_ICONS;
      const fields = ex.fields.map((f, i) => h('div', { class: 'pc-card' },
        h('div', { class: 'pc-head' }, h('span', { class: 'pc-num' }, String(i + 1)), h('span', { class: 'pc-ico' }, icon(icons[i] || 'star', 22)), h('label', { for: 'f' + i }, f)),
        h('textarea', { id: 'f' + i, autocomplete: 'off', rows: '3' })));
      const out = [h('div', { class: 'pc-grid' }, fields)];
      if (ex.fixed) out.push(h('div', { class: 'pc-card sos' }, h('div', { class: 'pc-head' }, h('span', { class: 'pc-num' }, '!'), h('span', { class: 'pc-ico' }, icon('phone', 22)), h('strong', null, 'Když jde o život')), P(ex.fixed.replace('Když jde o život: ', ''))));
      const actions = [h('button', { onclick: () => window.print() }, 'Vytisknout')];
      if (ex.id === 'priprava') actions.unshift(h('button', { class: 'primary', onclick: () => {
        const text = ex.fields.map((f, i) => { const v = document.getElementById('f' + i).value.trim(); return v ? `${f}: ${v}` : ''; }).filter(Boolean).join('\n');
        if (!text) { document.getElementById('f0').focus(); return; }
        setDraft(text); location.hash = '#/vyber';
      } }, 'Použít ve zprávě'));
      out.push(h('div', { class: 'row noprint' }, actions, h('span', { class: 'small muted' }, 'Nic se neukládá. Po zavření stránky text zmizí.')));
      return out;
    }

    const TOOLS = { dech: breath, uzemneni: senses, starosti: worries, plan: cards, priprava: cards };

    // ---------- Stránky ----------
    routes['samopomoc'] = () => [
      h('div', { class: 'sh-hero' },
        h('div', null, h('h1', null, 'Samopomoc'),
          h('p', { class: 'lead' }, 'Krátká cvičení na chvíle, kdy je toho moc. Můžeš je použít kdykoli a sám. Nic se neukládá a nikdo nevidí, co děláš.')),
        h('div', { class: 'sh-hero-art', 'aria-hidden': 'true' },
          s('svg', { viewBox: '0 0 200 140' },
            s('circle', { cx: 70, cy: 75, r: 52, class: 'h1' }), s('circle', { cx: 135, cy: 60, r: 38, class: 'h2' }), s('circle', { cx: 150, cy: 112, r: 18, class: 'h3' }),
            s('path', { d: 'M40 80c18-22 40-22 58 0s40 22 58 0', class: 'hl', fill: 'none' })))),
      h('div', { class: 'sh-grid' }, D.EXERCISES.map((ex) => h('a', { class: 'sh-card t-' + ex.id, href: '#/cviceni/' + ex.id },
        art(ex), h('div', { class: 'sh-body' }, h('h3', null, ex.title), h('div', { class: 'small muted' }, ex.when),
          h('div', { class: 'sh-meta' }, h('span', { class: 'sh-pill' }, icon('clock', 14), ' ' + ex.minutes + ' min'), exerciseBadge(ex)))))),
      note('warn', 'Ukázka: texty cvičení jsou pracovní návrhy. Před spuštěním je napíší nebo upraví a schválí psychologové. Studentům se zobrazí jen odborně schválená cvičení.'),
      note('', 'Cvičení nenahrazují pomoc člověka. Když nepomáhají nebo je toho na tebe moc, ', h('a', { href: '#/vyber' }, 'napiš do schránky'), '. Jsi-li v ohrožení teď, ', h('a', { href: '#/hned' }, 'využij okamžitou pomoc'), '.'),
    ];

    routes['cviceni'] = (id) => {
      const ex = D.EXERCISES.find((e) => e.id === id);
      if (!ex) return [h('h1', null, 'Cvičení nenalezeno'), h('a', { class: 'btn', href: '#/samopomoc' }, 'Všechna cvičení')];
      const tool = TOOLS[ex.id];
      return h('div', { class: 't-' + ex.id },
        h('p', { class: 'noprint' }, h('a', { href: '#/samopomoc' }, '← Všechna cvičení')),
        h('div', { class: 'sh-head' }, art(ex, true),
          h('div', null, h('h1', null, ex.title), h('p', { class: 'lead' }, ex.intro),
            h('div', { class: 'sh-meta noprint' }, h('span', { class: 'sh-pill' }, icon('clock', 14), ' ' + ex.minutes + ' min'), exerciseBadge(ex)))),
        ex.safety ? note('danger', 'Pokud jsi v ohrožení teď, nevyplňuj plán – zavolej 155 nebo 112, případně Linku bezpečí 116 111.') : null,
        tool ? tool(ex) : null,
        moreHelp(),
        about(ex));
    };
  };
})();
