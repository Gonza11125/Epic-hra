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
    let gid = 0; // jedinečná id přechodů v SVG

    function s(tag, attrs, ...kids) {
      const el = document.createElementNS(SVGNS, tag);
      for (const [k, v] of Object.entries(attrs || {})) if (v != null) el.setAttribute(k, v);
      for (const kid of kids.flat(Infinity)) if (kid) el.append(kid);
      return el;
    }

    // ---------- Ikony (24 × 24, kreslené čárou) ----------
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
      zap: ['M13 3L5 13h6l-1 8 8-10h-6l1-8z'],
      spiral: ['M12 12a2 2 0 1 1 2-2 4 4 0 1 1-4-4 6 6 0 1 1-6 6'],
      flag: ['M5 21V4', 'M5 4h11l-2 4 2 4H5'],
      sun: ['M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8z', 'M12 2v2', 'M12 20v2', 'M4.9 4.9l1.4 1.4', 'M17.7 17.7l1.4 1.4', 'M2 12h2', 'M20 12h2', 'M4.9 19.1l1.4-1.4', 'M17.7 6.3l1.4-1.4'],
      lifebuoy: ['M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z', 'M12 16a4 4 0 1 0 0-8 4 4 0 0 0 0 8z', 'M5.6 5.6l3.6 3.6', 'M14.8 14.8l3.6 3.6', 'M18.4 5.6l-3.6 3.6', 'M9.2 14.8l-3.6 3.6'],
    };
    function icon(name, size) {
      return s('svg', { viewBox: '0 0 24 24', width: size || 24, height: size || 24, fill: 'none', stroke: 'currentColor', 'stroke-width': '1.8', 'stroke-linecap': 'round', 'stroke-linejoin': 'round', 'aria-hidden': 'true', class: 'ico' },
        (ICONS[name] || ICONS.star).map((d) => s('path', { d })));
    }
    // Ikona vložená do SVG scény.
    function gIcon(name, x, y, size, cls) {
      const k = size / 24;
      return s('g', { transform: `translate(${x - size / 2} ${y - size / 2}) scale(${k})`, class: cls || 'sc-ink', fill: 'none', 'stroke-width': 1.8 / Math.max(k, 0.6), 'stroke-linecap': 'round', 'stroke-linejoin': 'round' },
        (ICONS[name] || ICONS.star).map((d) => s('path', { d })));
    }

    // ---------- Ilustrované scény (viewBox 320 × 160) ----------
    function grad(id, a, b, vertical) {
      return s('linearGradient', { id, x1: 0, y1: 0, x2: vertical ? 0 : 1, y2: vertical ? 1 : 0 },
        s('stop', { offset: '0', style: `stop-color:${a}` }), s('stop', { offset: '1', style: `stop-color:${b}` }));
    }
    const SCENES = {
      dech(id) {
        return [
          s('defs', null, grad(id + 'bg', 'var(--cs)', 'var(--surface)', true)),
          s('rect', { width: 320, height: 160, fill: `url(#${id}bg)` }),
          s('path', { d: 'M0 118c40-14 70-14 110 0s70 14 110 0 70-14 100 0v42H0z', class: 'sc-m', opacity: '.55' }),
          s('path', { d: 'M0 132c40-12 70-12 110 0s70 12 110 0 70-12 100 0v28H0z', class: 'sc-c', opacity: '.22' }),
          s('g', { class: 'sc-float' }, s('circle', { cx: 160, cy: 70, r: 46, class: 'sc-c', opacity: '.10' }), s('circle', { cx: 160, cy: 70, r: 34, class: 'sc-c', opacity: '.16' })),
          s('circle', { cx: 160, cy: 70, r: 24, class: 'sc-paper' }),
          gIcon('wind', 160, 70, 26),
          s('path', { d: 'M40 52c14-8 28-8 42 0', class: 'sc-line' }), s('path', { d: 'M238 46c14-8 28-8 42 0', class: 'sc-line' }),
          s('path', { d: 'M262 92c8-14 22-16 30-10-8 2-18 8-30 10z', class: 'sc-m' }), s('path', { d: 'M30 96c6-12 18-14 26-8-6 1-16 6-26 8z', class: 'sc-m' }),
        ];
      },
      uzemneni(id) {
        const pts = [[56, 96, 'eye', '5'], [108, 62, 'hand', '4'], [160, 48, 'ear', '3'], [212, 62, 'flower', '2'], [264, 96, 'drop', '1']];
        return [
          s('defs', null, grad(id + 'bg', 'var(--cs)', 'var(--surface)', true)),
          s('rect', { width: 320, height: 160, fill: `url(#${id}bg)` }),
          s('path', { d: 'M56 96Q108 40 160 48T264 96', class: 'sc-line', 'stroke-dasharray': '4 6' }),
          pts.map(([x, y, ic, n], i) => s('g', { class: 'sc-pop', style: `animation-delay:${i * 90}ms` },
            s('circle', { cx: x, cy: y, r: 22, class: 'sc-paper' }), s('circle', { cx: x, cy: y, r: 22, class: 'sc-ring' }),
            gIcon(ic, x, y, 22),
            s('circle', { cx: x + 16, cy: y - 16, r: 8, class: 'sc-c' }),
            s('text', { x: x + 16, y: y - 12.5, class: 'sc-num', 'text-anchor': 'middle' }, document.createTextNode(n)))),
          s('path', { d: 'M0 140c60-10 110-10 160 0s100 10 160 0v20H0z', class: 'sc-m', opacity: '.5' }),
        ];
      },
      starosti(id) {
        return [
          s('defs', null, grad(id + 'bg', 'var(--cs)', 'var(--surface)', true)),
          s('rect', { width: 320, height: 160, fill: `url(#${id}bg)` }),
          s('g', { class: 'sc-float' }, s('path', { d: 'M62 52h34a12 12 0 0 0 1-24 18 18 0 0 0-34-3 11 11 0 0 0-1 27z', class: 'sc-paper sc-soft' })),
          s('g', { class: 'sc-float slow' }, s('path', { d: 'M232 40h30a10 10 0 0 0 1-20 15 15 0 0 0-29-2 9 9 0 0 0-2 22z', class: 'sc-paper sc-soft' })),
          // sklenice
          s('rect', { x: 128, y: 44, width: 64, height: 12, rx: 4, class: 'sc-c' }),
          s('path', { d: 'M132 58h56v66a16 16 0 0 1-16 16h-24a16 16 0 0 1-16-16z', class: 'sc-glass' }),
          s('rect', { x: 140, y: 106, width: 18, height: 12, rx: 3, class: 'sc-m', transform: 'rotate(-8 149 112)' }),
          s('rect', { x: 160, y: 112, width: 18, height: 12, rx: 3, class: 'sc-c', opacity: '.6', transform: 'rotate(10 169 118)' }),
          s('rect', { x: 150, y: 90, width: 18, height: 12, rx: 3, class: 'sc-m', opacity: '.8', transform: 'rotate(4 159 96)' }),
          s('path', { d: 'M138 66v48', class: 'sc-shine' }),
          s('circle', { cx: 228, cy: 110, r: 4, class: 'sc-c', opacity: '.4' }), s('circle', { cx: 92, cy: 120, r: 3, class: 'sc-c', opacity: '.35' }),
        ];
      },
      plan(id) {
        const steps = [[44, 132], [100, 112], [150, 96], [204, 74], [262, 46]];
        return [
          s('defs', null, grad(id + 'bg', 'var(--cs)', 'var(--surface)', true)),
          s('rect', { width: 320, height: 160, fill: `url(#${id}bg)` }),
          s('circle', { cx: 272, cy: 34, r: 16, class: 'sc-m', opacity: '.7' }),
          s('path', { d: 'M0 150c50-30 120-40 170-64s90-40 150-46v120H0z', class: 'sc-m', opacity: '.35' }),
          s('path', { d: 'M44 132C80 122 96 118 100 112s30-14 50-16 34-14 54-22 38-20 58-28', class: 'sc-line', 'stroke-dasharray': '5 6' }),
          steps.map(([x, y], i) => s('g', { class: 'sc-pop', style: `animation-delay:${i * 90}ms` },
            s('circle', { cx: x, cy: y, r: 9, class: i === 4 ? 'sc-c' : 'sc-paper' }), s('circle', { cx: x, cy: y, r: 9, class: 'sc-ring' }))),
          gIcon('flag', 266, 26, 22),
        ];
      },
      priprava(id) {
        return [
          s('defs', null, grad(id + 'bg', 'var(--cs)', 'var(--surface)', true)),
          s('rect', { width: 320, height: 160, fill: `url(#${id}bg)` }),
          s('g', { class: 'sc-float' },
            s('path', { d: 'M74 34h104a14 14 0 0 1 14 14v34a14 14 0 0 1-14 14H108l-20 16v-16H74a14 14 0 0 1-14-14V48a14 14 0 0 1 14-14z', class: 'sc-paper sc-soft' }),
            s('path', { d: 'M82 56h84', class: 'sc-line' }), s('path', { d: 'M82 72h56', class: 'sc-line' })),
          s('g', { class: 'sc-float slow' },
            s('path', { d: 'M150 72h96a14 14 0 0 1 14 14v26a14 14 0 0 1-14 14h-10v14l-18-14h-68a14 14 0 0 1-14-14V86a14 14 0 0 1 14-14z', class: 'sc-c', opacity: '.9' }),
            s('circle', { cx: 176, cy: 99, r: 5, class: 'sc-dot' }), s('circle', { cx: 196, cy: 99, r: 5, class: 'sc-dot d2' }), s('circle', { cx: 216, cy: 99, r: 5, class: 'sc-dot d3' })),
          s('path', { d: 'M268 46s-9-5.6-9-12.6a5 5 0 0 1 9-3.2 5 5 0 0 1 9 3.2c0 7-9 12.6-9 12.6z', class: 'sc-m' }),
        ];
      },
    };

    function art(ex, big) {
      const id = 'sc' + (++gid) + '-';
      const scene = SCENES[ex.id] ? SCENES[ex.id](id) : [];
      return h('div', { class: 'art' + (big ? ' big' : '') },
        s('svg', { viewBox: '0 0 320 160', preserveAspectRatio: 'xMidYMid slice', 'aria-hidden': 'true' }, scene));
    }

    function heroArt() {
      const id = 'hero' + (++gid) + '-';
      return s('svg', { viewBox: '0 0 320 200', 'aria-hidden': 'true' },
        s('defs', null,
          grad(id + 'sky', '#E9F3EF', '#F7F1E4', true),
          grad(id + 'h1', '#BFE0D4', '#8CC7B3', true),
          grad(id + 'h2', '#F3D9A8', '#E8C07A', true)),
        s('rect', { x: 0, y: 0, width: 320, height: 200, rx: 28, fill: `url(#${id}sky)`, class: 'hero-sky' }),
        s('circle', { cx: 236, cy: 64, r: 30, fill: '#F5C66B', class: 'sc-float slow' }),
        s('g', { class: 'sc-float' }, s('path', { d: 'M60 66h44a14 14 0 0 0 1-28 21 21 0 0 0-40-4 13 13 0 0 0-5 32z', fill: '#fff', opacity: '.95' })),
        s('path', { d: 'M0 150c50-34 110-44 170-20s110 18 150-6v76H0z', fill: `url(#${id}h2)` }),
        s('path', { d: 'M0 168c60-30 120-34 180-10s100 16 140 0v42H0z', fill: `url(#${id}h1)` }),
        s('path', { d: 'M120 200c10-20 30-30 60-36', stroke: '#fff', 'stroke-width': 6, 'stroke-linecap': 'round', fill: 'none', opacity: '.8' }),
        s('circle', { cx: 196, cy: 152, r: 7, fill: '#2E7A69' }), s('path', { d: 'M196 159v16', stroke: '#2E7A69', 'stroke-width': 4, 'stroke-linecap': 'round' }),
        s('circle', { cx: 212, cy: 156, r: 6, fill: '#6A4FA3' }), s('path', { d: 'M212 162v13', stroke: '#6A4FA3', 'stroke-width': 4, 'stroke-linecap': 'round' }));
    }

    function exerciseBadge(ex) {
      const st = C.exerciseStatus(ex, now());
      return st.publishable ? badge('Odborně schváleno', 'ok') : badge('Návrh – čeká na odbornou kontrolu', 'warn');
    }
    const pill = (ex) => h('span', { class: 'sh-pill' }, icon('clock', 14), ' ' + ex.minutes + ' min');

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

    function tip(ic, title, text) {
      return h('div', { class: 'sh-tip' }, h('div', { class: 'sh-tip-ico' }, icon(ic, 22)), h('div', null, h('strong', null, title), h('div', { class: 'small muted' }, text)));
    }

    // ---------- 1. Zklidňující dech ----------
    function breath() {
      const IN = 4, OUT = 6, GOAL = 10, R = 128, LEN = 2 * Math.PI * R;
      let running = false, timer = null, cycles = 0;
      const label = h('div', { class: 'br-label', 'aria-live': 'polite' }, 'Připraven(a)?');
      const count = h('div', { class: 'br-count' }, '');
      const arc = s('circle', { cx: 150, cy: 150, r: R, class: 'br-arc', 'stroke-dasharray': LEN, 'stroke-dashoffset': LEN, transform: 'rotate(-90 150 150)' });
      const ringSvg = s('svg', { viewBox: '0 0 300 300', class: 'br-svg', 'aria-hidden': 'true' },
        s('circle', { cx: 150, cy: 150, r: R, class: 'br-track' }), arc);
      const ripples = h('div', { class: 'br-ripples' }, h('span'), h('span'), h('span'));
      const orb = h('div', { class: 'br-orb' }, label, count);
      const stage = h('div', { class: 'br-stage' }, ripples, ringSvg, orb);
      const dots = h('div', { class: 'br-dots', 'aria-hidden': 'true' }, Array.from({ length: GOAL }, () => h('span')));
      const done = h('div', { class: 'br-done small muted', 'aria-live': 'polite' }, '');
      const btn = h('button', { class: 'primary br-btn', onclick: () => (running ? stop() : start()) }, 'Začít');
      const alive = () => document.body.contains(stage);

      function setArc(frac, secs) {
        arc.style.transition = reduceMotion() ? 'none' : `stroke-dashoffset ${secs}s linear`;
        arc.setAttribute('stroke-dashoffset', String(LEN * (1 - frac)));
      }
      function phase(name, secs, scale, next) {
        if (!running || !alive()) return stop();
        label.textContent = name;
        stage.classList.toggle('in', name === 'Nádech');
        stage.classList.toggle('out', name === 'Výdech');
        orb.style.transitionDuration = reduceMotion() ? '0s' : secs + 's';
        orb.style.transform = `scale(${scale})`;
        setArc(name === 'Nádech' ? 1 : 0, secs);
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
        phase('Nádech', IN, 1.32, () => phase('Výdech', OUT, 1, () => {
          cycles += 1;
          dots.childNodes.forEach((d, i) => d.classList.toggle('on', i < cycles));
          done.textContent = cycles >= GOAL ? 'Deset nádechů. Skvělá práce.' : cycles >= 5 ? `${cycles} nádechů – klidně pokračuj, nebo skonči.` : `${cycles} z ${GOAL}`;
          loop();
        }));
      }
      function start() { running = true; cycles = 0; dots.childNodes.forEach((d) => d.classList.remove('on')); btn.textContent = 'Zastavit'; done.textContent = ''; loop(); }
      function stop() {
        running = false; clearTimeout(timer);
        if (!alive()) return;
        stage.classList.remove('in', 'out');
        btn.textContent = cycles ? 'Pokračovat znovu' : 'Začít';
        label.textContent = cycles ? 'Jak se teď cítíš?' : 'Připraven(a)?'; count.textContent = '';
        orb.style.transitionDuration = '1.2s'; orb.style.transform = 'scale(1)';
        setArc(0, 0.8);
      }
      return [
        h('div', { class: 'card sh-tool br-card' }, stage, dots,
          h('p', { class: 'center' }, 'Když kruh roste, nadechuj se nosem. Když se zmenšuje, pomalu vydechuj pusou.'),
          h('div', { class: 'row center' }, btn), done),
        h('div', { class: 'sh-tips' },
          tip('clock', '4 doby nádech', 'Nosem, v klidu.'),
          tip('wind', '6 dob výdech', 'Pusou, ještě pomaleji.'),
          tip('target', '5–10 opakování', 'Když se točí hlava, dýchej normálně.')),
      ];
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
      const TOTAL = 15;
      const state = rows.map(() => 0);
      const bar = h('div', { class: 'gr-bar' }, h('span'));
      const barLabel = h('div', { class: 'small muted' }, '');
      const wrap = h('div', { class: 'gr-list' });
      const burst = h('div', { class: 'gr-burst', 'aria-hidden': 'true' }, Array.from({ length: 12 }, (_, i) => h('span', { style: `--a:${i * 30}deg` })));
      const finish = h('div', { class: 'gr-finish', hidden: true }, burst, h('div', { class: 'gr-finish-ico' }, icon('check', 34)), h('strong', null, 'Hotovo.'), P('Pomalu se nadechni a vydechni. Jsi tady a teď.'));
      function draw() {
        const active = state.findIndex((v, i) => v < rows[i][0]);
        const total = state.reduce((a, b) => a + b, 0);
        bar.firstChild.style.width = (total / TOTAL * 100) + '%';
        barLabel.textContent = `${total} z ${TOTAL}`;
        wrap.replaceChildren(...rows.map(([n, ic, text, hint], i) => {
          const full = state[i] >= n;
          return h('div', { class: 'gr-row' + (full ? ' full' : '') + (i === active ? ' active' : '') },
            h('div', { class: 'gr-num' }, String(n)),
            h('div', { class: 'gr-ico' }, icon(full ? 'check' : ic, 26)),
            h('div', { class: 'gr-text' }, h('strong', null, `${n} ${text}`), h('div', { class: 'small muted' }, hint)),
            h('div', { class: 'gr-dots' }, Array.from({ length: n }, (_, k) => h('button', {
              class: 'gr-dot' + (k < state[i] ? ' on' : ''), 'aria-label': `${text}: ${k + 1} z ${n}`, 'aria-pressed': k < state[i] ? 'true' : 'false',
              onclick: () => { state[i] = k < state[i] ? k : k + 1; draw(); },
            }))));
        }));
        const wasHidden = finish.hidden;
        finish.hidden = state.some((v, i) => v < rows[i][0]);
        if (wasHidden && !finish.hidden) { burst.classList.remove('go'); void burst.offsetWidth; burst.classList.add('go'); }
      }
      draw();
      return [h('div', { class: 'card sh-tool' },
        P({ class: 'center' }, 'Postupně si všímej věcí kolem sebe. Za každou ťukni na jednu tečku.'),
        h('div', { class: 'gr-progress' }, bar, barLabel),
        wrap, finish,
        h('div', { class: 'row center' }, h('button', { onclick: () => { state.fill(0); draw(); } }, 'Začít znovu')))];
    }

    // ---------- 3. Rozepsat starosti ----------
    function worries() {
      const items = [];
      const input = h('input', { id: 'worry', placeholder: 'Co tě trápí? Třeba „test z matiky v pátek“', autocomplete: 'off', maxlength: '120',
        onkeydown: (e) => { if (e.key === 'Enter') { e.preventDefault(); add(true); } } });
      const jarCan = h('div', { class: 'wr-chips' });
      const jarCant = h('div', { class: 'wr-chips' });
      const stepCan = h('input', { id: 'wr-step', placeholder: 'Jeden malý krok do zítřka', autocomplete: 'off' });
      const stepCant = h('input', { id: 'wr-who', placeholder: 'Kdo by mi s tím mohl pomoct?', autocomplete: 'off' });
      const sky = h('div', { class: 'wr-sky', 'aria-hidden': 'true' });
      const msg = h('div', { class: 'wr-msg center', 'aria-live': 'polite' }, '');
      function add(can) {
        const t = input.value.trim();
        if (!t) { input.focus(); return; }
        items.push({ text: t, can, n: items.length }); input.value = ''; input.focus(); msg.textContent = ''; draw();
      }
      const TINTS = ['t1', 't2', 't3'];
      function chip(it) {
        return h('div', { class: 'wr-chip ' + TINTS[it.n % 3] }, h('span', null, it.text),
          h('button', { class: 'wr-mini', title: 'Přesunout', 'aria-label': 'Přesunout do druhé sklenice', onclick: () => { it.can = !it.can; draw(); } }, '⇄'),
          h('button', { class: 'wr-mini', title: 'Odebrat', 'aria-label': 'Odebrat', onclick: () => { items.splice(items.indexOf(it), 1); draw(); } }, '×'));
      }
      function draw() {
        jarCan.replaceChildren(...items.filter((i) => i.can).map(chip));
        jarCant.replaceChildren(...items.filter((i) => !i.can).map(chip));
        if (!jarCan.childNodes.length) jarCan.append(h('div', { class: 'wr-empty small muted' }, 'Sem patří věci, se kterými můžeš něco udělat.'));
        if (!jarCant.childNodes.length) jarCant.append(h('div', { class: 'wr-empty small muted' }, 'Sem patří věci, které nezměníš sám/sama.'));
      }
      function release() {
        const chips = Array.from(document.querySelectorAll('.wr-chip'));
        if (!chips.length) return;
        const wait = reduceMotion() ? 0 : 1300 + chips.length * 90;
        chips.forEach((c, i) => {
          c.style.animationDelay = (i * 90) + 'ms'; c.classList.add('fly');
          if (!reduceMotion()) {
            const b = h('span', { class: 'wr-balloon', style: `left:${10 + (i * 23) % 80}%;animation-delay:${i * 90}ms` });
            sky.append(b); setTimeout(() => b.remove(), wait + 400);
          }
        });
        setTimeout(() => { items.length = 0; stepCan.value = ''; stepCant.value = ''; draw(); msg.textContent = 'Starosti jsou pryč z hlavy. Malý krok si klidně zapiš na papír.'; }, wait);
      }
      draw();
      const jar = (cls, ic, title, chips, labelFor, labelText, field) => h('div', { class: 'wr-jar ' + cls },
        h('div', { class: 'wr-lid' }),
        h('div', { class: 'wr-glass' },
          h('div', { class: 'wr-jar-head' }, h('span', { class: 'wr-jar-ico' }, icon(ic, 20)), h('strong', null, title)),
          chips,
          h('label', { for: labelFor, class: 'small' }, labelText), field));
      return [h('div', { class: 'card sh-tool wr-card' }, sky,
        h('label', { for: 'worry' }, 'Napiš jednu starost'), input,
        h('div', { class: 'row' }, h('button', { class: 'primary', onclick: () => add(true) }, '+ Můžu ovlivnit'), h('button', { onclick: () => add(false) }, '+ Nemůžu ovlivnit')),
        h('div', { class: 'wr-jars' },
          jar('can', 'target', 'Můžu ovlivnit', jarCan, 'wr-step', 'Malý krok', stepCan),
          jar('cant', 'cloud', 'Nemůžu ovlivnit', jarCant, 'wr-who', 'Kdo pomůže', stepCant)),
        h('div', { class: 'row center' }, h('button', { class: 'wr-release', onclick: release }, icon('wind', 18), ' Pustit to z hlavy')),
        msg,
        P({ class: 'small muted center' }, 'Nic se neukládá. Po zavření stránky vše zmizí.'))];
    }

    // ---------- 4. Plán na těžké chvíle (cesta) ----------
    const PLAN_ICONS = ['signal', 'star', 'people', 'heart', 'home'];
    function plan(ex) {
      const stops = ex.fields.map((f, i) => h('li', { class: 'pp-stop' },
        h('div', { class: 'pp-node' }, icon(PLAN_ICONS[i] || 'star', 20)),
        h('div', { class: 'pp-card' },
          h('label', { for: 'f' + i }, h('span', { class: 'pp-step' }, `Krok ${i + 1}`), f),
          h('textarea', { id: 'f' + i, autocomplete: 'off', rows: '2' }))));
      stops.push(h('li', { class: 'pp-stop sos' },
        h('div', { class: 'pp-node' }, icon('lifebuoy', 20)),
        h('div', { class: 'pp-card' }, h('strong', null, 'Když jde o život'), P(ex.fixed.replace('Když jde o život: ', '')))));
      return [
        h('ol', { class: 'pp-path' }, stops),
        h('div', { class: 'row noprint' }, h('button', { class: 'primary', onclick: () => window.print() }, 'Vytisknout plán'), h('span', { class: 'small muted' }, 'Nic se neukládá. Po zavření stránky text zmizí.')),
      ];
    }

    // ---------- 5. Příprava na rozhovor (bubliny) ----------
    const PREP_ICONS = ['chat', 'clock', 'check', 'target', 'question'];
    function prep(ex) {
      const bubbles = ex.fields.map((f, i) => h('div', { class: 'pb-bubble' + (i % 2 ? ' alt' : '') },
        h('label', { for: 'f' + i }, h('span', { class: 'pb-ico' }, icon(PREP_ICONS[i] || 'chat', 18)), f),
        h('textarea', { id: 'f' + i, autocomplete: 'off', rows: '2' })));
      return [
        h('div', { class: 'pb-list' }, bubbles),
        h('div', { class: 'row noprint' },
          h('button', { class: 'primary', onclick: () => {
            const text = ex.fields.map((f, i) => { const v = document.getElementById('f' + i).value.trim(); return v ? `${f}: ${v}` : ''; }).filter(Boolean).join('\n');
            if (!text) { document.getElementById('f0').focus(); return; }
            setDraft(text); location.hash = '#/vyber';
          } }, 'Použít ve zprávě'),
          h('button', { onclick: () => window.print() }, 'Vytisknout'),
          h('span', { class: 'small muted' }, 'Nic se neukládá.')),
      ];
    }

    const TOOLS = { dech: breath, uzemneni: senses, starosti: worries, plan, priprava: prep };

    // ---------- Jak se teď cítíš? ----------
    const MOODS = [
      ['zap', 'Jsem nervózní', 'dech', 'Zkus zklidňující dech. Pomalý výdech pomáhá tělu zpomalit.'],
      ['eye', 'Je toho na mě moc', 'uzemneni', 'Zkus uzemnění 5-4-3-2-1. Vrátí tě do přítomnosti.'],
      ['spiral', 'Pořád na něco myslím', 'starosti', 'Zkus rozepsat starosti a roztřídit je.'],
      ['shield', 'Chci se připravit', 'plan', 'Vytvoř si plán na těžké chvíle, dokud je ti relativně dobře.'],
      ['chat', 'Chci si o tom promluvit', 'priprava', 'Připrav si pár poznámek a napiš člověku.'],
      ['lifebuoy', 'Je mi opravdu zle', null, 'Nečekej. Zavolej Linku bezpečí 116 111, nebo v ohrožení života 155.'],
    ];
    function moodPicker() {
      const out = h('div', { class: 'mood-out', 'aria-live': 'polite' });
      const btns = MOODS.map(([ic, label, target, text]) => h('button', { class: 'mood' + (target ? '' : ' sos'), 'aria-pressed': 'false', onclick: (e) => {
        btns.forEach((b) => b.setAttribute('aria-pressed', 'false')); e.currentTarget.setAttribute('aria-pressed', 'true');
        const ex = target && D.EXERCISES.find((x) => x.id === target);
        out.replaceChildren(h('div', { class: 'mood-card' + (ex ? ' t-' + ex.id : ' sos') },
          h('div', { class: 'mood-card-ico' }, icon(ic, 26)), h('div', null, P(text),
            ex ? h('a', { class: 'btn primary', href: '#/cviceni/' + ex.id }, ex.title + ' →') : h('a', { class: 'btn primary danger-btn', href: '#/hned' }, 'Potřebuji pomoc hned'))));
      } }, h('span', { class: 'mood-ico' }, icon(ic, 22)), h('span', null, label)));
      return h('div', { class: 'card mood-box' }, h('h2', { style: 'margin-top:0' }, 'Jak se teď cítíš?'), P({ class: 'small muted' }, 'Vyber, co sedí nejvíc. Nic se neukládá.'), h('div', { class: 'mood-grid' }, btns), out);
    }

    // ---------- Stránky ----------
    routes['samopomoc'] = () => [
      h('div', { class: 'sh-hero' },
        h('div', { class: 'sh-hero-text' }, h('p', { class: 'sh-kicker' }, 'Samopomoc'), h('h1', null, 'Malé kroky pro těžké chvíle'),
          h('p', { class: 'lead' }, 'Krátká cvičení, která můžeš použít kdykoli a sám. Nic se neukládá a nikdo nevidí, co děláš.')),
        h('div', { class: 'sh-hero-art' }, heroArt())),
      moodPicker(),
      h('h2', null, 'Všechna cvičení'),
      h('div', { class: 'sh-grid' }, D.EXERCISES.map((ex) => h('a', { class: 'sh-card t-' + ex.id, href: '#/cviceni/' + ex.id },
        art(ex), h('div', { class: 'sh-body' }, h('h3', null, ex.title), h('div', { class: 'small muted' }, ex.when),
          h('div', { class: 'sh-meta' }, pill(ex), exerciseBadge(ex)))))),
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
          h('div', { class: 'sh-head-text' }, h('h1', null, ex.title), h('p', { class: 'lead' }, ex.intro),
            h('div', { class: 'sh-meta noprint' }, pill(ex), exerciseBadge(ex)))),
        ex.safety ? note('danger', 'Pokud jsi v ohrožení teď, nevyplňuj plán – zavolej 155 nebo 112, případně Linku bezpečí 116 111.') : null,
        tool ? tool(ex) : null,
        moreHelp(),
        about(ex));
    };
  };
})();
