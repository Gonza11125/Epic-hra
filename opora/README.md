# OPORA – prototyp schránky důvěry

Klikací návrhový prototyp systému studentské pomoci OPORA (iniciativa členů Studentského parlamentu Plzeňského kraje, nejde o oficiální projekt parlamentu).
Slouží k představení a připomínkování toho, **jak má schránka fungovat** – nejde o provozní službu.

Otevření: `opora/index.html` (lokálně i přes GitHub Pages, např. `https://gonza11125.github.io/Epic-hra/opora/`).

> Školy, pracovníci, partneři i odborníci jsou smyšlení. Partneři, financování ani odborné kapacity nejsou potvrzené.
> Zprávy se nikam neodesílají; data zůstávají jen v `localStorage` daného prohlížeče.

## Co prototyp ukazuje

| Oblast návrhu | V prototypu |
|---|---|
| Vstup bez instalace a identity | Webová stránka, zpráva bez jména, e-mailu i přihlášení. Volitelné téma včetně „Nevím, jak to pojmenovat“. |
| Před napsáním vidět příjemce | Příjemce, zástup, s čím pomůže a s čím ne, pracovní doba, aktuální dostupnost, termín první odpovědi, pravidla důvěrnosti. |
| Přístupový kód | 16 znaků bez zaměnitelných 0/1/I/L/O (≈ 79 bitů), zobrazen jen jednou, kopírování / stažení. Ukládá se pouze otisk SHA-256, ne kód. Kód se nepamatuje mezi načteními stránky. Ztráta = ztráta přístupu (otevřená otázka obnovy). |
| Obousměrná komunikace | Student odpovídá a doplňuje, vidí stav. Automatické potvrzení je odlišené a **nepočítá se** jako lidská reakce. |
| Nezávislá cesta | Samostatná schránka mimo školu, doporučená i při problému se zaměstnancem nebo vedením. |
| Úrovně další pomoci | Pět úrovní z návrhu. Každá nabídka (kromě „jen psát“) musí uvádět komu, co se předá a proč; souhlas/odmítnutí dává jen student. |
| Kontakt ≠ domluvená péče | Oddělené stavy „předán kontakt“, „služba potvrdila přijetí“, „kapacitu nepotvrdila – hledáme alternativu“. |
| Odborníci | Kvalifikace, věk, zaměření, místo, jazyk, vzdáleně, cena, objednání, datum potvrzení kapacity. „Přijímá nové klienty“ a „nabízí termín“ oddělené; kapacita starší 14 dní se zobrazí jako neověřená. Pořadí bez placené priority. Poctivé sdělení, když ověřená kapacita chybí. |
| Dostupnost | Web vždy, člověk v pracovní době. Termín = konec 2. pracovního dne po přijetí (bez víkendů, svátků a prázdnin). Prázdniny pozastaví schránku a odkážou na nezávislou / okamžitou pomoc. Upozornění při překročení lhůty. |
| Okamžitá pomoc | Stále viditelný pruh 112 / 155 / Linka bezpečí 116 111 a stránka s poctivými hranicemi (OPORA nikoho nenajde bez identity či polohy; noční pomoc bez telefonu není vyřešena). |
| Soukromí | Upozornění, když zpráva možná obsahuje jméno, třídu, e-mail či telefon. Záznam přístupů pracovníků. Smazání konverzace studentem. Mazání uzavřených konverzací po lhůtě (návrh 180 dní). |
| Samopomoc | Grafická a interaktivní stránka „Samopomoc“ (`opora-selfhelp.js`) s ilustrovanou úvodní scénou, výběrem „Jak se teď cítíš?“ (doporučí cvičení, u „Je mi opravdu zle“ okamžitou pomoc) a 5 cvičeními s vlastními SVG scénami: animovaný dechový kruh (4 doby nádech, 6 dob výdech), uzemnění 5-4-3-2-1 se smysly a ťukacími tečkami, třídění starostí do dvou „sklenic“ s tlačítkem „Pustit to z hlavy“, barevné karty plánu na těžké chvíle a přípravy na rozhovor (poznámky lze vložit do zprávy). Každé cvičení má vlastní barvu a ilustraci, respektuje omezení animací v systému. Bez přihlášení, nic se neukládá, vyplněné plány lze jen vytisknout. Každé cvičení končí nabídkou napsat do schránky a okamžitou pomocí. Texty jsou pracovní návrhy: cvičení se studentům zobrazí jen s autorem, odbornou kontrolou, věkovou skupinou, schválením garantem a platnou revizí (`exerciseStatus`). |
| Krizové situace | Před odesláním výzva „Jsi v ohrožení života právě teď?“ s tlačítkem „Potřebuji pomoc hned“ a srozumitelná pravidla důvěrnosti (výjimky: ohrožení života, vážný trestný čin). Pracovník může zprávu označit jako prioritní (řadí se nahoru) a v panelu „Krizový postup“ vidí vodítko pro 4 typy situací (sebevražedné myšlenky nebo pokus, oběť vážného trestného činu, ohrožení jiných, méně závažné věci) a zaznamenává provedené kroky do záznamu přístupů. Nic se neodesílá automaticky a zprávy se automaticky nevyhodnocují. Postup je návrh k odbornému a právnímu schválení. |
| Pracovník | Schránka s termíny a metrikami pro pilot (v termínu, po termínu, medián první odpovědi), odpověď, nabídka předání, evidence potvrzení služby, uzavření, kontrolní seznam pro závažné ohrožení (jen záznam, nic automatického). |

Pro vyzkoušení lhůt a prázdnin lze v **Nastavení ukázky** posunout simulovaný čas a vložit ukázkovou konverzaci.

## Soubory

- `opora-core.js` – logika (kódy, termíny, dostupnost, kapacity, konverzace, předání, metriky, uchovávání). Bez závislostí, běží v prohlížeči i Node.
- `opora-data.js` – fiktivní ukázková data a celostátní krizové linky.
- `opora-selfhelp.js` – grafická samopomoc (SVG ikony a ilustrace, interaktivní cvičení).
- `opora-app.js` – rozhraní; veškerý uživatelský text se vkládá přes `textContent`.
- `opora-core.test.js` – testy: `node opora/opora-core.test.js`.

## Ověření

- `node opora/opora-core.test.js`: 21 testů, ~5 710 dílčích kontrol (tvar a rovnoměrnost kódů, normalizace a otisk, termíny přes víkendy/svátky/prázdniny po celý rok, dostupnost, stárnutí kapacity, filtry, stavy konverzace a předání, metriky, mazání, upozornění na identifikující údaje). Prošly v časových pásmech Europe/Prague i America/New_York.
- Průchod v Chromiu (Playwright) na šířce 1100 px a 375 px (tmavý motiv): odeslání zprávy, kód, doplnění, odpověď pracovníka, nabídka předání, návrat kódem zadaným malými písmeny s mezerami, souhlas, vyhledání odborníků. Bez chyb v konzoli, bez vodorovného posunu stránky.
- Neověřeno: Safari/iOS, čtečky obrazovky, skutečné nasazení na Pages.

## Co prototyp záměrně neřeší (nutné před pilotem)

- Skutečný server: šifrované uložení, oddělení dat škol, přihlášení pracovníků s dvoufázovým ověřením, zálohy, výpadky.
- Obnova ztraceného kódu bez oslabení soukromí; diskrétní upozornění na novou odpověď.
- Odborně a právně schválený postup při závažném ohrožení, pravidla předávání, správce osobních údajů, DPIA, stížnosti, incidenty.
- Ověřená a smluvně zajištěná krizová návaznost (včetně noční pomoci bez telefonu); svátky a prázdniny spravované centrálně.
- Ochrana proti zahlcení schránky a zneužití; přístupnost ověřená s uživateli.
- Skutečná data odborníků a proces potvrzování kapacit.
