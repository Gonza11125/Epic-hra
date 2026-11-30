/*
 * OPORA – ukázková (fiktivní) data prototypu.
 * Školy, pracovníci, partneři a odborníci jsou smyšlení. Skutečné subjekty nejsou potvrzené.
 * Krizové kontakty jsou veřejné celostátní linky; před spuštěním je nutné jejich dostupnost
 * a návaznost znovu ověřit a dohodnout.
 */
(function (root, factory) {
  if (typeof module === 'object' && module.exports) module.exports = factory();
  else root.OporaData = factory();
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict';

  const SCHOOL_WEEK = (from, to) => ({ 1: [[from, to]], 2: [[from, to]], 3: [[from, to]], 4: [[from, to]], 5: [[from, to]] });

  // Ukázkové státní svátky 2026–2027 (ČR). Zdroj je nutné v provozu spravovat centrálně.
  const HOLIDAYS = [
    '2026-01-01', '2026-04-03', '2026-04-06', '2026-05-01', '2026-05-08', '2026-07-05', '2026-07-06',
    '2026-09-28', '2026-10-28', '2026-11-17', '2026-12-24', '2026-12-25', '2026-12-26',
    '2027-01-01', '2027-03-26', '2027-03-29', '2027-05-01', '2027-05-08', '2027-07-05', '2027-07-06',
  ];

  const RECIPIENTS = [
    {
      id: 'skola-a',
      kind: 'school',
      name: 'Ukázkové gymnázium Plzeň',
      reader: 'Mgr. Eva Ukázková, školní psycholožka',
      readerRole: 'Školní psycholog',
      substitute: 'Mgr. Petr Zástupný, metodik prevence',
      schedule: { 1: [['08:00', '15:30']], 2: [['08:00', '15:30']], 3: [['10:00', '17:00']], 4: [['08:00', '15:30']], 5: [['08:00', '13:00']] },
      workingDays: 2,
      holidays: HOLIDAYS,
      closures: [
        { from: '2026-12-23', to: '2027-01-03', label: 'Vánoční prázdniny' },
        { from: '2027-07-01', to: '2027-08-31', label: 'Letní prázdniny' },
      ],
      handles: 'Šikana, vztahy ve třídě, školní stres, obavy o spolužáka, osobní a rodinné potíže.',
      notHandles: 'Krizová pomoc v reálném čase, lékařská péče.',
      seesIdentity: 'Pracovník nevidí tvé jméno, e-mail ani IP adresu. Vidí jen to, co napíšeš.',
    },
    {
      id: 'skola-b',
      kind: 'school',
      name: 'Ukázková střední odborná škola',
      reader: 'Bc. Jana Vzorová, metodička prevence',
      readerRole: 'Metodik prevence',
      substitute: 'Mgr. Tomáš Příkladný, výchovný poradce',
      schedule: SCHOOL_WEEK('07:30', '14:30'),
      workingDays: 2,
      holidays: HOLIDAYS,
      closures: [
        { from: '2026-12-23', to: '2027-01-03', label: 'Vánoční prázdniny' },
        { from: '2027-07-01', to: '2027-08-31', label: 'Letní prázdniny' },
      ],
      handles: 'Šikana, vztahy, školní stres, problémy doma, obavy o spolužáka.',
      notHandles: 'Krizová pomoc v reálném čase, lékařská péče.',
      seesIdentity: 'Pracovník nevidí tvé jméno, e-mail ani IP adresu. Vidí jen to, co napíšeš.',
    },
    {
      id: 'externi',
      kind: 'external',
      name: 'Nezávislá pomoc mimo školu',
      reader: 'Tým nezávislého odborného partnera (ukázka – partner zatím nepotvrzen)',
      readerRole: 'Externí odborný pracovník',
      substitute: 'Druhý člen týmu partnera',
      schedule: { 1: [['09:00', '18:00']], 2: [['09:00', '18:00']], 3: [['09:00', '18:00']], 4: [['09:00', '18:00']], 5: [['09:00', '16:00']] },
      workingDays: 2,
      holidays: HOLIDAYS,
      closures: [],
      handles: 'Cokoli, co nechceš řešit se školou – včetně situací, které se týkají zaměstnance nebo vedení školy.',
      notHandles: 'Krizová pomoc v reálném čase, lékařská péče.',
      seesIdentity: 'Škola tvé zprávy nevidí a nedozví se o nich, pokud s tím nesouhlasíš – výjimkou je jen schválený postup při závažném ohrožení.',
    },
  ];

  // Krizové kontakty – celostátní veřejné linky.
  const CRISIS = [
    { name: 'Tísňová linka', phone: '112', note: 'Ohrožení života nebo zdraví, nonstop.' },
    { name: 'Zdravotnická záchranná služba', phone: '155', note: 'Akutní zdravotní ohrožení, nonstop.' },
    { name: 'Linka bezpečí', phone: '116 111', note: 'Pro děti a studenty, zdarma, nonstop. Nabízí i chat a e-mail.', web: 'https://www.linkabezpeci.cz' },
    { name: 'Linka první psychické pomoci', phone: '116 123', note: 'Pro dospělé i dospívající v psychické tísni.' },
  ];

  const TOPICS = [
    ['nevím', 'Nevím, jak to pojmenovat'],
    ['šikana', 'Šikana nebo ubližování'],
    ['vztahy', 'Vztahy (kamarádi, třída, partner)'],
    ['domov', 'Problémy doma'],
    ['škola', 'Školní stres, známky, zkoušky'],
    ['psychika', 'Psychické obtíže (úzkost, smutek…)'],
    ['spolužák', 'Mám obavy o spolužáka'],
    ['zaměstnanec', 'Týká se zaměstnance nebo vedení školy'],
  ];

  // Fiktivní odborníci. Kapacita je potvrzena relativně k "dnešku", aby šlo ukázat stárnutí údajů.
  function professionals(now) {
    const ago = (days) => new Date(now.getTime() - days * 86400000).toISOString();
    const inDays = (days, h) => { const d = new Date(now.getTime() + days * 86400000); d.setHours(h, 0, 0, 0); return d.toISOString(); };
    return [
      {
        id: 'p1', name: 'Poradna Ukázka – psycholog pro dospívající', qualification: 'Klinický psycholog (ukázkový údaj)',
        ages: [12, 19], topics: ['psychika', 'vztahy', 'škola', 'domov'], region: 'Plzeň', languages: ['čeština', 'angličtina'], remote: true,
        price: { amount: 0, covered: true, text: 'Hrazeno zdravotní pojišťovnou' }, booking: 'Objednání přes OPORU nebo telefonicky, bez doporučení.',
        capacity: { acceptingNew: true, offeredSlot: inDays(6, 14), confirmedAt: ago(3) },
      },
      {
        id: 'p2', name: 'Rodinná poradna Vzor', qualification: 'Sociální pracovnice a terapeut (ukázkový údaj)',
        ages: [10, 26], topics: ['domov', 'vztahy', 'spolužák'], region: 'Plzeň', languages: ['čeština'], remote: false,
        price: { amount: 0, covered: true, text: 'Zdarma (sociální služba)' }, booking: 'Osobně nebo telefonicky.',
        capacity: { acceptingNew: false, offeredSlot: null, confirmedAt: ago(5) },
      },
      {
        id: 'p3', name: 'Terapeutka Mgr. Příkladová', qualification: 'Psychoterapeut ve výcviku pod supervizí (ukázkový údaj)',
        ages: [15, 99], topics: ['psychika', 'vztahy', 'škola'], region: 'Klatovy', languages: ['čeština', 'němčina'], remote: true,
        price: { amount: 900, covered: false, text: '900 Kč / 50 min, možnost slevy z fondu dostupných konzultací (návrh)' }, booking: 'Online formulář, odpověď do 3 dnů.',
        capacity: { acceptingNew: true, offeredSlot: inDays(3, 16), confirmedAt: ago(40) },
      },
      {
        id: 'p4', name: 'Dětská a dorostová psychiatrie Ukázka', qualification: 'Lékař – pedopsychiatr (ukázkový údaj)',
        ages: [0, 18], topics: ['psychika'], region: 'Plzeň', languages: ['čeština'], remote: false,
        price: { amount: 0, covered: true, text: 'Hrazeno zdravotní pojišťovnou' }, booking: 'Nutné doporučení praktického lékaře.',
        capacity: { acceptingNew: true, offeredSlot: null, confirmedAt: ago(10) },
      },
      {
        id: 'p5', name: 'Centrum pro oběti šikany Vzor', qualification: 'Speciální pedagog a psycholog (ukázkový údaj)',
        ages: [11, 20], topics: ['šikana', 'spolužák', 'zaměstnanec'], region: 'Rokycany', languages: ['čeština', 'ukrajinština'], remote: true,
        price: { amount: 0, covered: true, text: 'Zdarma' }, booking: 'Přes pověřeného pracovníka OPORY.',
        capacity: { acceptingNew: true, offeredSlot: inDays(2, 10), confirmedAt: ago(1) },
      },
    ];
  }

  // Cvičení samopomoci – PRACOVNÍ NÁVRHY. Před zveřejněním je napíší nebo upraví a schválí
  // psychologové a další odborníci. Bez autora, odborné kontroly a platné revize se studentům nezobrazí.
  const DRAFT = { ages: [12, 19], author: null, reviewer: null, status: 'draft', approvedAt: null, nextReview: null };
  const EXERCISES = [
    Object.assign({}, DRAFT, {
      id: 'dech', title: 'Zklidňující dech', minutes: '2–3',
      when: 'Když jsi nervózní, máš strach nebo tě čeká zkouška',
      intro: 'Pomalý výdech pomáhá tělu zpomalit. Cvičení můžeš dělat kdekoli a nikdo nic nepozná.',
      steps: [
        'Sedni si nebo se postav pohodlně a nech ramena volně klesnout.',
        'Nadechni se nosem a pomalu počítej do 4.',
        'Vydechuj pusou ještě pomaleji a počítej do 6.',
        'Opakuj 5–10krát. Když se ti zatočí hlava, dýchej zase normálně.',
        'Všimni si, jestli se něco změnilo. I malá změna se počítá.',
      ],
    }),
    Object.assign({}, DRAFT, {
      id: 'uzemneni', title: 'Uzemnění 5-4-3-2-1', minutes: '3–5',
      when: 'Když tě něco zahltí nebo máš pocit paniky',
      intro: 'Pozornost se přes smysly vrátí sem a teď.',
      steps: [
        'Najdi 5 věcí, které vidíš.',
        'Všimni si 4 věcí, kterých se můžeš dotknout.',
        'Poslouchej a najdi 3 zvuky.',
        'Zkus rozpoznat 2 vůně, nebo si vzpomeň na dvě, které máš rád/a.',
        'Uvědom si 1 chuť, nebo se napij vody.',
        'Pomalu se nadechni a vydechni.',
      ],
    }),
    Object.assign({}, DRAFT, {
      id: 'starosti', title: 'Rozepsat starosti', minutes: '10',
      when: 'Když se ti v hlavě pořád točí stejné myšlenky',
      intro: 'Když starosti dostaneš na papír, bývají menší a líp se s nimi pracuje.',
      steps: [
        'Vezmi papír a 5 minut piš všechno, co tě trápí. Nemusí to dávat smysl.',
        'Rozděl to na dvě skupiny: co můžeš ovlivnit a co ne.',
        'U věcí, které ovlivnit můžeš, vyber jednu a napiš jeden malý krok, který zvládneš do zítřka.',
        'U věcí, které ovlivnit nemůžeš, napiš, kdo by ti s nimi mohl pomoct.',
        'Papír si nech, nebo ho roztrhej – jak je ti lépe.',
      ],
    }),
    Object.assign({}, DRAFT, {
      id: 'plan', title: 'Můj plán na těžké chvíle', minutes: '15', safety: true,
      when: 'Když chceš být připravený/á na chvíli, kdy ti bude nejhůř',
      intro: 'Plán si vyplň, když je ti relativně dobře. V těžké chvíli ho pak jen vytáhneš. Nic se neukládá – vytiskni si ho nebo opiš.',
      fields: [
        'Podle čeho poznám, že přichází těžká chvíle',
        'Co mi pomáhá, když to zvládám sám/sama (činnosti, místa, hudba)',
        'Lidé, kterým můžu napsat nebo zavolat',
        'Dospělý nebo odborník, na kterého se obrátím',
        'Jak si udělám okolí bezpečnější',
      ],
      fixed: 'Když jde o život: záchranná služba 155, tísňová linka 112, Linka bezpečí 116 111 (zdarma, nonstop).',
    }),
    Object.assign({}, DRAFT, {
      id: 'priprava', title: 'Příprava na první rozhovor', minutes: '10',
      when: 'Než napíšeš do schránky nebo půjdeš za psychologem',
      intro: 'Nemusíš mít všechno vymyšlené. Pár poznámek ale pomůže začít. Nic se neukládá.',
      fields: [
        'Co se děje (pár vět stačí)',
        'Jak dlouho to trvá',
        'Co jsem už zkusil/a',
        'Co bych od rozhovoru chtěl/a',
        'Na co se chci zeptat',
      ],
    }),
  ];

  return { RECIPIENTS, CRISIS, TOPICS, HOLIDAYS, EXERCISES, professionals, RETENTION_DAYS: 180, WORKERS: ['Mgr. Eva Ukázková', 'Mgr. Petr Zástupný', 'Bc. Jana Vzorová', 'Externí partner – službu konající'] };
});
