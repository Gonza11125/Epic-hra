# 🍩 SNACK MONSTERS: Grow & Steal
### Kompletní herní a byznys plán (pracovní název)

> **Jednou větou:** Kupuješ vajíčka z pojízdného pásu. Líhnou se z nich roztomilá
> „jídlová“ monstra, která rostou i když nejsi online a vydělávají ti peníze.
> Ostatní hráči ti je můžou ukrást a ty jim taky.

Pracovní název si před vydáním ověř vyhledáním na Robloxu. Pokud je obsazený, vezmi
třeba *Snack Zoo*, *Yum Monsters* nebo *Grow a Snack*.

---

## 1. Proč zrovna tohle (a proč ne další simulátor sbírání mincí)

### Co teď na Robloxu vydělává
* Největší hity let 2025/26 (Grow a Garden, Steal a Brainrot) vyrostly za **týdny**,
  ne za roky. Roblox uvádí, že **28 % z top 100 her** podle odehraných hodin vyšlo
  během posledních 90 dní. Nová hra od malého tvůrce má tedy reálnou šanci.
* Co mají hity společné:
  1. **Postup v reálném čase**: věci rostou, i když nehraješ. Hráč se druhý den vrátí
     (retence D1).
  2. **Sociální chaos**: kradení a obrana. Vzniká drama, klipy na TikTok a hráči volají
     kamarády.
  3. **Rotující obchod s odpočtem**: každých 5 minut nové zboží. Lidi zůstávají
     a vracejí se.
  4. **Události pro celý server** (počasí, admin eventy): všichni chtějí být online
     ve stejnou chvíli.
  5. **Sběratelství, rarity a mutace**: obchodování mezi hráči, ekonomika a wiki
     na TikToku.
  6. **Jednoduché ovládání na mobilu**: většina hráčů jsou děti na telefonu.

### Čím budeme jiní (proč by si nás někdo vybral)
* **Fúze**: 3 stejná monstra spojíš ve větší a silnější. Hráči objevují recepty
  na vzácné fúze. Komunita to sdílí, a to je zadarmo marketing.
* **Jídlová monstra** (Toastový pejsek, Ramenový dráček…): okamžitě čitelná a roztomilá.
  Pro nás snadná na výrobu, protože jídlo se dobře staví z jednoduchých tvarů a obličej
  stačí jako obrázek.
* **Férové kradení**: ochrana nováčků, zámek základny a možnost ukradené monstrum
  zachránit. Kradení je zábava, ne frustrace, a to drží nové hráče.

### Upřímně o rizicích
* Žánr „steal/grow“ je přeplněný kopiemi. Uspějeme jen s **lepším zážitkem z prvních
  3 minut**, lepší grafikou a rychlými updaty.
* Většina her na Robloxu nemá skoro žádné hráče. Proto níže plánujeme **malý prototyp,
  měření a teprve pak velkou práci**, ať zbytečně neztratíš měsíce.

---

## 2. Herní smyčky

| Délka | Co hráč dělá | Pocit |
|---|---|---|
| **30 sekund** | Doběhne k pásu, koupí vajíčko, položí ho do výběhu, posbírá mince | „Ještě jedno!“ |
| **5 minut** | Obchod se obnoví, padne vzácné vajíčko, krmí monstra, ukradne někomu monstrum nebo ubrání svoje | napětí, štěstí |
| **Jedna session (20–40 min)** | Odemkne nové sloty a upgrady, chytí počasí s mutací, udělá fúzi | pokrok |
| **Dny a týdny** | Monstra rostou přes noc (offline příjem), denní odměny, rebirth, Index, obchodování, eventy | „musím se vrátit“ |

---

## 3. Herní systémy podrobně

### 3.1 Ostrov a základny
* Server pro **8 hráčů**, každý má vlastní **základnu** kolem centrálního náměstí.
* Na náměstí je **pás s vajíčky**, obchod s jídlem, místo na obchodování a tabule
  s žebříčky.
* Základna má **výběh se sloty** (začíná se 6, upgrady až 30) a **sběrnou plošinu**:
  na ni stoupneš a vybereš peníze. Dál **dveře se zámkem** a později **pasti**.

### 3.2 Pás s vajíčky (rotující obchod)
* Každých **5 minut** se obnoví pro celý server, odpočet je velký nad pásem.
* Po pásu jede 8–12 vajíček. Rarita je náhodná podle šancí. Kdo je první, kupuje.
* Cena vajíčka roste s raritou. Vzácné vajíčko vyvolá hlášku pro celý server
  („🌟 Na pásu je MYTHIC vajíčko!“).
* **Šance musí být vidět přímo u pásu.** Pravidla Robloxu to vyžadují (viz 6.4).

### 3.3 Monstra
* Každé monstrum má **raritu, velikost a mutaci**.
* **Příjem za sekundu** = základ rarity × velikost × mutace × bonusy.
* **Růst:** monstrum roste v reálném čase (minuty až hodiny) až do maximální velikosti.
  Krmením jídlem z obchodu roste rychleji.
* **Offline příjem:** základna vydělává i když jsi pryč, maximálně 8 hodin. Gamepass
  to zvedne na 24 hodin.
* Monstra jsou fyzicky vidět ve výběhu, mají obličej, pohupují se a reagují.
  To je hlavní „pýcha“ hráče.

### 3.4 Mutace a počasí (události pro celý server)
| Počasí | Jak často | Mutace | Násobič |
|---|---|---|---|
| ✨ Golden Hour | každých ~20 min | Golden | ×2 |
| ❄️ Sněžení | ~30 min | Frozen | ×3 |
| 🌋 Erupce | ~45 min | Molten | ×5 |
| 🌈 Duha | ~90 min | Rainbow | ×10 |
| 🌌 Hvězdná noc | vzácně / admin event | Galaxy | ×25 |

Během počasí má každé monstrum ve výběhu malou šanci za minutu na mutaci. Proto
**hráči čekají online**, a to je přesně to, co chceme.

### 3.5 Kradení a obrana
* Do cizí základny vejdeš, jen když jsou **dveře odemčené**. Zámek se zamkne tlačítkem
  na 60 s a pak se musí znovu zamknout, takže je potřeba hlídat.
* Monstrum zvedneš a **neseš ho** (zpomalí tě). Majitel nebo kdokoli tě může
  **praštit** a monstrum pak upustíš. Když ho doneseš domů, je tvoje.
* **Ochrana:** nováček má prvních 15 minut a do prvního rebirthu štít. Nikdo nemůže
  ukrást poslední 3 monstra hráče. Z offline hráčů se krást nedá.
* Pasti (upgrady): laserové dveře, banánová slupka, pes hlídač. Jsou za herní měnu,
  ať obrana není jen pay-to-win.

### 3.6 Fúze (náš rozlišovací prvek)
* **3 stejná monstra = 1 větší verze** se stejným jménem: *Big*, pak *Huge*, pak *Titanic*.
* **Tajné recepty:** konkrétní kombinace 3 různých monster dá unikátní fúzní monstrum.
  Recepty se ukazují jen jako siluety v Indexu. Hráči je objevují a sdílejí.

### 3.7 Postup
* **Upgrady:** sloty, rychlost růstu, šťastný pás (vyšší rarity), rychlost běhu,
  síla úderu, délka zámku.
* **Rebirth:** reset peněz a slotů. Zůstává Index a trvalý násobič a odemkne se další
  patro základny a obchodování.
* **Index:** všechna monstra a mutace. Odměny za procenta kompletace.
* **Denní odměny**, **3 denní úkoly** (vylíhni 10, ukradni 1, nakrm 20) a **série dnů**.

### 3.8 Obchodování
* Od 1. rebirthu na náměstí: obě strany potvrdí s odpočtem 5 s.
* Respektovat `PolicyService` (`IsPaidItemTradingAllowed`): v některých zemích je
  obchodování s placenými věcmi omezené.
* Data musí mít **zámek relace** (ProfileStore), jinak hrozí duplikace monster (viz 7.2).

### 3.9 Prvních 3 minut (nejdůležitější část celé hry)
1. Hráč se objeví u své základny. Šipka ukazuje na pás a nápis zní „Kup své první
   vajíčko!“.
2. **První vajíčko je zdarma a zaručeně Uncommon.**
3. Animace líhnutí, monstrum ve výběhu a hned **padají mince**.
4. Šipka vede na sběrnou plošinu: „+120“ s létajícími mincemi.
5. Po 60 s **přijde počasí Golden Hour** (první vždy brzy), aby hráč viděl mutaci.
6. Ve 2. minutě ukázková krádež: NPC zloděj se pokusí ukrást monstrum a hráč ho
   praští. Tím se naučí obranu.
7. Ve 3. minutě má hráč 3 monstra a první upgrade a vidí, že na pásu jede vzácné
   vajíčko.

Cíl: **po 3 minutách hráč chápe celou hru a má důvod zůstat.**

---

## 4. Obsah na start (26 monster)

| Rarita | Šance (pás) | Monstra |
|---|---|---|
| Common | 55 % | 🍞 Toast Pup, 🫘 Jelly Bean Blob, 🍪 Cookie Crab, 🥨 Pretzel Snake, 🍿 Popcorn Chick |
| Uncommon | 25 % | 🍩 Donut Turtle, 🍣 Sushi Fish, 🌮 Taco Cat, 🧁 Muffin Mole, 🍬 Gummy Bun |
| Rare | 12 % | 🍕 Pizza Fox, 🍔 Burger Bull, 🎂 Cupcake Bunny, 🍜 Ramen Dragonling, 🧇 Waffle Golem |
| Epic | 5 % | 🍦 Ice Cream Yeti, 🌭 Hotdog Hound, 🥞 Pancake Owl, 🧋 Boba Octopus |
| Legendary | 2,4 % | 🍰 Cake Phoenix, 🌶️ Chili Dragon, 🍨 Sundae Kraken |
| Mythic | 0,59 % | 🥐 Golden Croissant Lion, 🍭 Candy Hydra |
| Secret | 0,01 % | 🍪👑 Cosmic Cookie King |

Plus 3 tajné fúzní recepty na start. Každé 1–2 týdny přidat **nový pás nebo vajíčko
se 4–6 monstry** jako update.

---

## 5. Grafika (aby to vypadalo jako top hra)

* **Styl:** syté plné barvy, kreslený vzhled, žádné přesvícení a žádné průhledné plochy
  (stejná pravidla jako agenti `roblox-svet` a `roblox-ui`).
* **Monstra:** tělo z jednoduchých tvarů (koule, válce, klíny) ve tvaru jídla.
  K tomu **obličej jako obrázek** (velké oči, pusa), nahraný přes Roblox Studio MCP
  `upload_image`. Výraz se mění: šťastný, spící nebo vyděšený při krádeži.
* **Velikost** monstra je opravdu vidět. Titanic monstrum je obří a to je ta pýcha.
* **Mutace** = materiál a efekt: Golden je zlatá fólie s jiskrami, Frozen ledový
  materiál s vločkami, Rainbow přelévající se barva a Galaxy tmavá s hvězdami.
* **Ikona hry a náhledy:** nejdůležitější grafika vůbec, rozhoduje o kliknutí.
  Udělat 3–5 variant (vyděšené monstrum nesené zlodějem, obří Titanic monstrum, duha)
  a **A/B testovat** v Creator Hubu.
* UI navázat na hotovou knihovnu z `roblox-simulator/` (UI.lua, Effects.lua).

---

## 6. Monetizace (tady se vydělává)

### 6.1 Principy
* **Developer Products (opakované nákupy) vydělávají nejvíc.** Gamepassy jsou základ.
* **Nákupy pro celý server** (štěstí, počasí): kupující je hrdina, ostatní to vidí
  a chtějí taky.
* **Dárky:** všechno jde koupit kamarádovi. To dělá velkou část tržeb.
* **Férovost:** za Robux se nedá koupit „nedobytná“ základna ani okamžité kradení.
  Platící hráči mají pohodlí a rychlost, neplatící to pořád můžou hrát a vyhrávat.

### 6.2 Developer Products (opakovatelné)
| Produkt | Cena (R$) | Proč to lidi koupí |
|---|---|---|
| ⏩ Obnovit pás teď (jen pro tebe) | 29 | nechce čekat 5 min |
| 🍀 Štěstí na pás 15 min (jen pro tebe) | 49 | lepší rarity |
| 🌍 **Štěstí pro celý server 15 min** | 199 | hláška pro všechny, sociální status |
| 🌈 **Přivolat počasí (Duha / Hvězdná noc)** | 299 / 499 | celý server slaví, nejsilnější produkt |
| 🥚 Koupit vajíčko z pásu na dálku | 19 | už je u pásu někdo jiný |
| 🍰 Super krmení (okamžitě max velikost) | 39–149 | podle rarity |
| 🛡️ Štít proti krádeži 1 h | 49 | ochrana na noc |
| 💰 Balíčky peněz (škálované podle postupu) | 25 / 99 / 299 | rychlý postup |
| 🎁 Dárek: cokoli výše pro kamaráda | stejná cena | dárkování |

### 6.3 Gamepassy (jednorázové)
| Gamepass | Cena (R$) |
|---|---|
| 👑 VIP (×1,5 peněz, VIP chat tag, extra slot, VIP pás) | 349 |
| 💰 ×2 peníze | 199 |
| 🤖 Automatický sběr peněz | 149 |
| 🌙 Offline příjem 24 h místo 8 h | 149 |
| 🏃 Rychlejší nošení monster | 99 |
| 🔒 Delší zámek (60 → 120 s) | 99 |
| 🥚 +5 slotů ve výběhu | 249 |
| 🎒 Nos 2 monstra najednou | 299 |

### 6.4 Pravidla Robloxu (povinné)
* Vajíčka jsou **placené náhodné předměty**, takže **šance musí být vidět před
  nákupem**. Platí to i pro nákup herní měnou, kterou jde koupit za Robux. Při aktivním
  štěstí se zobrazené šance musí **živě přepočítat**.
* Kontrolovat `PolicyService:GetPolicyInfoForPlayerAsync()`:
  * `ArePaidRandomItemsRestricted`: takovým hráčům nabídnout jen přímý nákup
    konkrétních monster místo náhodných vajíček.
  * `IsPaidItemTradingAllowed`: obchodování jen kde je povolené.
* Vyplnit **dotazník o vhodnosti obsahu** (Maturity & Compliance) v Creator Hubu.

### 6.5 Další příjmy
* **Premium Payouts:** Roblox platí za čas, který u hry stráví hráči s Premium.
  Delší sessions = víc peněz automaticky.
* Později: **předplatné** (např. „Snack Club“ měsíčně s denními odměnami).

---

## 7. Technický plán

### 7.1 Co převezmeme z `roblox-simulator/`
* `UI.lua`, `Effects.lua` a styl oken (už předělané na syté barvy)
* zpracování nákupů (`ProcessReceipt` s ochranou proti dvojímu připsání)
* struktura Remotes, rate limit a serverová autorita

### 7.2 Co se musí udělat lépe
* **Ukládání: ProfileStore** (knihovna od loleris) se **zámkem relace**. Bez toho
  jde při obchodování duplikovat monstra a ekonomika se zhroutí.
* **Server rozhoduje o všem:** pozice při kradení, vzdálenosti, ceny, náhoda vajíček,
  růst podle serverového času (`os.time()`), ne podle klienta.
* **Anti-exploit:** kontrola rychlosti pohybu při nošení, teleportu a vzdálenosti
  při úderu. Logovat podezřelé hráče.
* **Výkon:** `StreamingEnabled`, monstra ve výběhu jako lehké modely, animace
  na klientovi. Cíl: plynulé na levném mobilu.
* **Analytika:** `AnalyticsService`
  * **Funnel onboardingu** (kroky 1–7 z bodu 3.9), abys věděl, kde hráči odpadají.
  * **Ekonomika** (`LogEconomyEvent`): příjmy a výdaje měny.
  * **Progrese:** rebirth, Index.

### 7.3 Struktura projektu (stejná konvence jako teď)
```
snack-monsters/
  src/ReplicatedStorage/Shared/   Config (monstra, ceny, šance), Format, Odds
  src/ServerScriptService/Server/ Main, Data (ProfileStore), Conveyor, Monsters,
                                  Weather, Steal, Fusion, Trade, Shop, Analytics
  src/StarterPlayer/.../Client/   UI, Effects, Windows, Hud, Onboarding, MonsterView
  build.py, default.project.json
```

---

## 8. Plán práce (s Claude Code a Roblox Studio MCP)

### Fáze 0: Prototyp „je to zábava?“ (3–5 dní)
- [ ] Šedý svět: 8 základen, pás, výběh, sběrná plošina
- [ ] 6 monster (bez grafiky, jen barevné tvary), růst a příjem za sekundu
- [ ] Kradení: zvednout, nést, praštit, upustit; zámek dveří
- [ ] Jedno počasí s mutací
- [ ] **Test s 3–5 kamarády.** Hrají sami od sebe i po 20 minutách? Smějí se při kradení?
  * **Když ne:** upravit kradení a odměny. Jestli to nepomůže, vzít jiný nápad
    (ušetří to měsíce).

### Fáze 1: Hratelná hra (1–2 týdny)
- [ ] Všech 26 monster s grafikou a obličeji
- [ ] 5 počasí a mutace
- [ ] Fúze a 3 tajné recepty
- [ ] Upgrady, rebirth, Index, denní odměny a úkoly
- [ ] Onboarding přesně podle bodu 3.9
- [ ] Ovládání na mobilu, zvuky, hudba
- [ ] Ikona a 3 náhledy

### Fáze 2: Peníze a bezpečnost (1 týden)
- [ ] ProfileStore se zámkem relace
- [ ] Všechny produkty a gamepassy z kapitoly 6, dárky, nákupy pro server
- [ ] Šance u pásu a PolicyService kontroly
- [ ] Obchodování
- [ ] Analytika (funnely)
- [ ] Anti-exploit kontroly

### Fáze 3: Tiché spuštění (2–3 týdny)
- [ ] Publikovat a nastavit žánr, popis s klíčovými slovy a věkový dotazník
- [ ] Reklama v Ads Manageru za malý rozpočet (např. 2 000–5 000 R$) a měření
- [ ] **Sledovat metriky a podle nich opravovat:**

| Metrika | Minimum | Dobré | Skvělé |
|---|---|---|---|
| Retence D1 | 20 % | 30 % | 40 %+ |
| Retence D7 | 5 % | 10 % | 15 %+ |
| Průměrná session | 12 min | 20 min | 30 min+ |
| Platící hráči | 1 % | 2–3 % | 5 %+ |

* Každý týden: změnit 1–2 věci, změřit, nechat jen to, co pomohlo.

### Fáze 4: Velké spuštění a živý provoz
- [ ] Když D1 ≥ 25 % a session ≥ 18 min, přidat **víc do reklam**
- [ ] **Updaty každou sobotu** ve stejný čas s odpočtem ve hře („UPDATE za 2:14:00“).
  Hráči přijdou všichni naráz a algoritmus Robloxu to vidí.
- [ ] **Admin eventy:** jednou týdně živě přivolat Hvězdnou noc pro všechny servery
  (MessagingService)

---

## 9. Marketing

* **Ikona a náhled** dělají většinu úspěchu. Testovat varianty, nechat vítěze
  a vyměnit ho každý update.
* **TikTok / YouTube Shorts:** 15–30 s klipy z vlastní hry.
  * Témata: „ukradl jsem mu SECRET monstrum 😱“, „vylíhnul jsem Galaxy Titanic“,
    „tajný recept fúze“.
  * Natáčet přímo ve Studiu nebo ve hře, 1 klip denně první měsíc.
* **Kódy** za odměny (`SNACKS`, `1KLIKES`) sdílet na Discordu, TikToku a v popisu.
  Za like ani oblíbení hry přímo neodměňuj (Roblox to může brát jako porušení pravidel).
  Stačí slušná připomínka.
* **Roblox skupina:** odměna +10 % peněz za připojení do skupiny. Skupina = kanál
  pro oznámení updatů.
* **Discord:** obchodování, recepty fúzí, hlášení chyb a giveaway.
* **Pozvi kamaráda:** Friend Boost +10 % za kamaráda na serveru (už máme hotové).

---

## 10. Kolik to může vydělat (hrubý odhad)

Předpoklady:
* ~40 různých hráčů denně na každého průměrně současně hrajícího hráče (CCU)
* 1,5 % hráčů denně zaplatí, v průměru 120 R$
* Roblox si bere 30 %, DevEx kurz je $0,0038 za 1 R$

| Průměrné CCU | Hráčů za den | Čistý zisk měsíčně (cca) |
|---|---|---|
| 50 | 2 000 | ~ $290 (≈ 7 000 Kč) |
| 200 | 8 000 | ~ $1 150 (≈ 27 000 Kč) |
| 1 000 | 40 000 | ~ $5 700 (≈ 135 000 Kč) |
| 5 000 | 200 000 | ~ $29 000 (≈ 690 000 Kč) |

> Jsou to **jen odhady**, skutečnost se může lišit klidně 3× oběma směry. Plus Premium
> Payouts navíc. Na výplatu přes DevEx potřebuješ **13+ let, aspoň 30 000 vydělaných
> Robuxů**, ověřený účet a dodržování pravidel. Přes rodiče je dobré vyřešit i daně.
> Realistický první cíl je **stabilních 50–200 CCU**. To už jsou pravidelné peníze
> a důkaz, že se vyplatí investovat do reklamy.

---

## 11. Plán živého provozu na prvních 8 týdnů

| Týden | Update |
|---|---|
| 1 | Spuštění: 26 monster, 5 počasí, fúze |
| 2 | Opravy z analytiky, vylepšený onboarding, nové kódy |
| 3 | 🍫 **Čokoládové vajíčko** (5 monster) a 2 nové recepty |
| 4 | Pasti 2.0 a obranné NPC, týdenní žebříček nejbohatších |
| 5 | 🎃/🎄 **Sezónní event** (podle data) s limitovanými monstry na 7 dní |
| 6 | Patro 2 základny (po 3. rebirthu) |
| 7 | 🌊 **Mořský pás** (sushi monstra) a podvodní počasí |
| 8 | Klany a týmové kradení (sociální růst) |

---

## 12. Jak začít hned (příkazy pro Claude Code na PC)

Spusť Clauda ve složce `Epic-hra` s připojeným Roblox Studiem a zadávej **po fázích**:

1. > Přečti snack-monsters/PLAN.md. Vytvoř projekt snack-monsters/ podle kapitoly 7.3
   > (převezmi UI.lua a Effects.lua z roblox-simulator) a udělej Fázi 0 z kapitoly 8.
   > Postav to v otevřeném Roblox Studiu, spusť Play a oprav chyby z Output.
2. > Udělej screenshot základny a pásu. Pak ať agent roblox-svet vylepší grafiku
   > podle kapitoly 5.
3. Po testu s kamarády:
   > Testovali jsme to. [napiš, co bavilo a co ne]. Uprav to podle toho.
4. > Udělej Fázi 1 z PLAN.md, krok po kroku. Po každém kroku Play test a screenshot.
5. Na konci každého dne:
   > Ulož změny do snack-monsters/src, spusť build.py, commitni a pushni.

---

*Zdroje k trendům a pravidlům:*
* [Roblox: pravidla pro placené náhodné předměty](https://create.roblox.com/docs/production/monetization/paid-random-items)
* [Roblox: zvýšení DevEx kurzu na $0,0038](https://www.businesswire.com/news/home/20250905587466/en)
* [Roblox: nejvýdělečnější tvůrci a rychle rostoucí hity 2026](https://www.ibtimes.co.uk/roblox-top-creators-devex-payouts-2026-1819403)
* [Grow a Garden a Steal a Brainrot táhnou tržby Robloxu](https://www.pocketgamer.biz/roblox-revenue-up-36-yy-as-grow-a-garden-and-steal-a-brainrot-drive-multiple-milestones)
* [Newzoo: Top Roblox hry 2025](https://gamedevreports.substack.com/p/newzoo-top-roblox-games-in-2025)
