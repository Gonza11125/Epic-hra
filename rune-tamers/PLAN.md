# ᚱ RUNE TAMERS
### Herní a byznys plán (pracovní název, před vydáním ověř, že není obsazený)

> **Jednou větou:** S kamarády porážíš obří runové bestie v prokletém lese. Kouzlíš
> tak, že **kreslíš runy prstem nebo myší**. Každého poraženého bosse můžeš
> **zkrotit**: stane se z něj tvůj parťák a nakonec i **jezdecké zvíře**.

**Styl:** kostičkové (voxel) bestie se svítícími runami, temný les, déšť, paprsky
světla, mlha. Malý hráč proti obřímu bossovi.

---

## 1. Proč tohle může fungovat

* **Boss fighty s kamarády** jsou na Robloxu oblíbené. Je to sociální, každá výhra
  je zážitek a vznikají klipy („porazili jsme ho s 1 HP!“).
* **Kosmetika vydělává nejvíc:** v roce 2026 vedou žebříček tržeb hry, které prodávají
  skiny (Rivals skiny zbraní, Dress to Impress oblečky).
  → U nás jsou to **barvy run, skiny zbraní, skiny zkrocených bossů a jezdecká zvířata**.
* **Voxel styl** jde stavět přímo kódem z bloků. Claude to umí (viz agent `roblox-modelar`),
  nepotřebuješ 3D modeláře a hra má jednotný a čistý vzhled.
* Roblox uvádí, že **28 % z top 100 her** podle odehraných hodin vyšlo během posledních
  90 dní. Nová hra má šanci.

### 3 věci, kterými se odlišíme (důvod hrát právě tohle)

| # | Prvek | Proč to lidi chytne |
|---|---|---|
| 1 | ✍️ **Kreslení run** | Kouzlo sešleš tak, že nakreslíš tvar runy (2–4 tahy). Přesná kresba = **kritický zásah ×2**. Je to dovednost, uspokojivé to vypadá ve videích a jinde to není. Pro slabší hráče jsou i normální tlačítka. |
| 2 | 🐻 **Zkroť bosse** | Z každého bosse může padnout **Runové jádro**. Z něj vznikne parťák (menší verze bosse), který bojuje s tebou, a na vysoké úrovni se z něj stane **jezdecké zvíře**. Projíždět se na zkroceném medvědovi = obrovský status. |
| 3 | 🌍 **Očista světa** | Všechny servery společně plní ukazatel očisty lesa. Když se naplní, odemkne se **nový region pro všechny** a v ohlášený čas přijde **Světový boss** („sobota 18:00“). Hráči se vracejí ve stejnou chvíli a hra žije. |

### Upřímně o rizicích
* Bojová hra je **těžší** na výrobu i vyvážení než simulátor. Proto začneme jedním
  bossem a otestujeme, jestli je to zábava (Fáze 0).
* Výkon na mobilu: obří bossové z bloků musí mít rozumný počet dílů (viz 7.3).

---

## 2. Herní smyčky

| Délka | Co hráč dělá | Pocit |
|---|---|---|
| **30 s** | Prochází les, poráží menší příšery, sbírá **runové střepy**, kreslí kouzla | „to bylo cool“ |
| **5–10 min** | **Raid na bosse** (1–4 hráči): fáze, uhýbání před červenými kruhy, oživování kamarádů | napětí, týmová výhra |
| **Session (30–60 min)** | Vylepší zbraň a runy, nakrmí parťáka, zkusí denního bosse s bonusem | pokrok |
| **Dny a týdny** | Sbírá všechny bosse do **Bestiáře**, obtížnosti Heroic a Mythic, sezónní pass, Světový boss | „ještě jednoho zkrotit“ |

---

## 3. Herní systémy

### 3.1 Svět
* **Táborák (lobby):** bezpečná zóna s ohněm, obchody, kovárnou, oltářem run,
  portály k bossům, tabulí žebříčků a ukazatelem očisty světa.
* **Regiony** (každý má vlastní atmosféru a příšery):
  1. 🌲 **Šepotající les:** mlha, déšť, paprsky světla
  2. 🪨 **Opuštěný lom:** prach a lávové pukliny
  3. ❄️ **Zamrzlé jezero:** sněžení, polární záře
  4. 🌑 **Stínová rokle:** tma, potřeba světelných run
* Na jednom serveru až **12 hráčů**. Raidové arény jsou na stejném serveru,
  takže hráči vidí, kdo jde na bosse, a přidávají se.

### 3.2 Boj (musí jít hrát na mobilu)
* **Útok** ťuknutím (automatické míření na nejbližší cíl), **úskok** tlačítkem
  (krátká nezranitelnost).
* **3 runové sloty** (4. za gamepass nebo vysokou úroveň). Kouzlo sešleš:
  * **nakreslením runy**: přesnost ≥ 85 % = kritický zásah ×2 se zlatým efektem, nebo
  * **tapnutím na slot**: normální síla, pro přístupnost.
* **Mana** se dobíjí útoky, takže kombinuješ obojí.
* **Runy** (role vzniká volbou run):

| Runa | Tvar | Účinek | Role |
|---|---|---|---|
| ᚲ Oheň | „<“ | ohnivá koule | poškození |
| ᛁ Mráz | „I“ | zpomalí bosse | kontrola |
| ᛋ Bouře | „S/blesk“ | řetězový blesk | plošné poškození |
| ᛟ Země | „◇ s nožkama“ | štít pro tým | tank |
| ᛒ Život | „B“ | léčení kolem | léčitel |
| ᛞ Světlo | „⋈“ | rozžene tmu, odhalí slabinu | podpora |

### 3.3 Bossové
* Každý boss má **2–3 fáze**, **5–7 útoků s varováním** (červený kruh nebo linka
  na zemi s odpočtem), **slabé místo** (svítící runa na těle = ×1,5 poškození)
  a **řev**, který omráčí toho, kdo neuhne.
* Obtížnosti: **Normal**, **Heroic** (od úrovně 20) a **Mythic** (od 40, týdenní
  modifikátory jako „boss je rychlejší“ nebo „léčení −50 %“).
* **5 bossů na start + Světový boss:**

| Boss | Region | Fáze a útoky |
|---|---|---|
| 🐻 **Grimfang**, runový medvěd | Les | Útok v běhu, kombo drápy, řev, ve 2. fázi se runy rozzáří a zrychlí |
| 🌳 **Strážce háje**, runový Ent | Les | Kořeny ze země, dupnutí, vyvolá sazeničky, ve 2. fázi hoří |
| 🪨 **Železná žíla**, golem | Lom | Hod balvanem, úder do země, ve fázi štítu musí tým trefit 3 runy na těle |
| 🦌 **Dutý roh**, mrazivý jelen | Jezero | Ledová kopí, vánice, kluzká ledová podlaha |
| 🐺 **Nyx**, stínová vlčice | Rokle | Stínové klony, tma (nutná runa Světla), útok ze zálohy |
| 🐉 **Prastarý drak** (Světový boss) | celý svět | Jednou týdně pro všechny servery, 3 fáze, exkluzivní odměny |

### 3.4 Zkrocení (hlavní cíl)
* Po výhře padne **Runové jádro** bosse se šancí **8 % na Normal, 15 % na Heroic
  a 25 % na Mythic**.
* Jádro vložíš do **oltáře run**. Vznikne **parťák**: menší verze bosse s vlastní
  schopností. Medvěd ohromí, Ent léčí, golem tankuje.
* Parťák sbírá zkušenosti. Na **úrovni 25** se odemkne **ježdění**.
* **Varianty jader:** Normal; ✨ **Ancient** (1 %, zlaté runy, +20 % statistik);
  🌈 **Prismatic** (0,1 %, duhově přelévající se runy, jen vzhled navíc).
  Jsou to sběratelské trofeje a hráči je budou předvádět.
* **Bestiář:** všichni bossové a jejich varianty. Za kompletaci jsou tituly a odměny.

### 3.5 Postup
* **Úroveň hráče** (zkušenosti za boj): odemyká regiony, obtížnosti a runové sloty.
* **Zbraně** (meč, sekera, hůl, luk) se kovají ze střepů a materiálů z bossů.
  Mají 5 úrovní vzácnosti a vzhled se mění s úrovní.
* **Úrovně run** (1–10): víc poškození. Na úrovni 5 a 10 se odemknou nové efekty
  (např. ohnivá koule se rozdělí na 3).
* **Mistrovství bossů:** za 10, 50 a 100 porážek odznaky (Roblox Badges), tituly
  a rámečky.

### 3.6 Sociální prvky
* **Party** až 4 hráčů. Bonus +10 % k odměnám za každého kamaráda.
* **Oživování** padlého spoluhráče podržením tlačítka u něj.
* **Žebříčky:** nejrychlejší zabití bosse (týdně, pro party).
* Později **klany** s klanovou tabulí a týmovými raidy.

### 3.7 Prvních 3 minut
1. Hráč se objeví v temném lese, nebe se zablýskne a v dálce zařve medvěd.
2. Rychlý tutoriál: „Nakresli tuto runu!“ Na obrazovce svítí tvar ohňové runy,
   hráč ji obtáhne a ohnivá koule zničí příšeru (+ zlatý efekt „PERFECT!“).
3. Hráč dojde k táboráku a dostane **startovní zbraň a parťáka-vlčka** zdarma,
   aby hned viděl, jak parťák funguje.
4. Portál „Grimfang, doporučeno 1–4 hráči“. První boj je **zkrácený tutoriálový
   boss** s 50 % životů a garantovaným jádrem, aby hráč hned zažil zkrocení.
5. Zkrocený medvídek se objeví vedle hráče s velkou animací a textem
   „Na úrovni 25 na něm budeš jezdit!“.

Cíl: **po 3 minutách hráč kreslil runu, porazil bosse a má parťáka.**

---

## 4. Monetizace

### 4.1 Principy
* Kooperativní PvE, takže boosty nikomu neubližují. Přesto: **všechno podstatné
  jde získat hraním**, za Robux se kupuje **rychlost, pohodlí a hlavně vzhled**.
* Nejvíc se utrácí v **emočních chvílích**: oživení během bossovy poslední fáze,
  ukázat se před kamarády a pomoct celé partě.
* **Dárky:** všechno jde koupit kamarádovi.

### 4.2 Developer Products (opakované)
| Produkt | Cena (R$) | Kdy to lidi koupí |
|---|---|---|
| 💖 **Okamžité oživení** v boji | 19 | boss má 5 % života a ty jsi padl |
| 🛡️ **Požehnání party** (+25 % poškození a štěstí pro celou partu na 1 raid) | 49 | chce pomoct kamarádům, ostatní to vidí |
| 🍀 **Štěstí na jádro** 30 min (šance ×2) | 79 | lov konkrétního bosse |
| 🐉 **Přivolat Světového bosse pro celý server** | 499 | hláška pro všechny, celý server slaví |
| 💎 Balíčky runových střepů | 25 / 99 / 299 | rychlejší postup |
| 🔁 Přehodit statistiky zbraně nebo runy | 15 | hledá ideální build |
| 🎁 Dárek (cokoli výše kamarádovi) | stejná cena | dárkování |

### 4.3 Gamepassy (jednorázové)
| Gamepass | Cena (R$) |
|---|---|
| 👑 VIP (+25 % XP a střepů, VIP tábor, chat tag, denní truhla) | 349 |
| 🐾 Druhý parťák v boji | 399 |
| 🏇 **Ježdění hned** (bez čekání na úroveň 25) | 299 |
| ✍️ 4. runový slot | 249 |
| 💎 ×2 runové střepy | 199 |
| 🧲 Automatické sbírání kořisti | 99 |
| 🔒 Soukromé raidy (jen s kamarády) | Roblox private servers, 100 R$ měsíčně |

### 4.4 Kosmetika (největší potenciál)
* **Rotující obchod** každý den: 4 položky, odpočet a limitované kusy. Obsahuje
  **barvy run** (azurová, krvavá, zlatá, jedovatá, animovaná duha), **skiny zbraní**,
  **skiny parťáků** (krystalový medvěd, lávový Ent), stopy za hráčem, emoty a tituly.
* **Runový pass** (sezóna 6–8 týdnů): zdarma linka i prémiová za 499 R$, se 40
  úrovněmi a exkluzivním skinem bosse na konci. To je hlavní stabilní příjem.
* Později **předplatné** (Roblox Subscriptions): denní střepy a měsíční exkluzivní skin.

### 4.5 Pravidla Robloxu (povinné)
* Když hráč platí za zvýšení šance (štěstí na jádro), **musíš ukázat přesné šance**
  na jádra a varianty **ještě před nákupem** a při aktivním boostu je **živě přepočítat**.
* `PolicyService:GetPolicyInfoForPlayerAsync()`:
  * `ArePaidRandomItemsRestricted`: hráčům z regionů s omezením neprodávat štěstí
    na náhodné drop.
  * `IsPaidItemTradingAllowed`: hlídat, pokud přidáš obchodování.
* Vyplnit dotazník o vhodnosti obsahu. Boj s příšerami je fantasy násilí bez krve,
  stačí běžná věková kategorie.

### 4.6 Premium Payouts
Dlouhé raidy znamenají dlouhé sessions. Roblox platí za čas Premium hráčů automaticky.

---

## 5. Grafika (styl z videa)

* **Voxel:** všechno z kostek. Bossové obří (10–25 studů), hráč malý. Silueta musí
  být čitelná i z dálky.
* **Paleta:** syté a plné barvy, 3–5 odstínů na materiál, žádná průhlednost
  (pravidla z agentů `roblox-svet` a `roblox-ui`).
* **Runy svítí** (Neon nebo `SurfaceGui` se znakem) jen jako **akcent**: oči, runy
  na těle, slabé místo. Ve 2. fázi bosse se runy rozzáří a změní barvu.
* **Atmosféra:** Future lighting, mírná mlha, paprsky světla mezi stromy (`Beam`
  nebo `SunRays`), déšť a světlušky (částice) a teplé světlo táboráku proti modrému lesu.
  Ani tady nic přesvíceného.
* **Animace:** procedurální přes Motor6D (dýchání, chůze, nápřah, úder, řev).
  Silné nápřahy, aby hráč stihl uhnout, a třes kamery a záblesk při zásahu.
* **Varování útoků:** červené plné disky nebo linky na zemi, které se plní.
  Musí být čitelné i na malém mobilu.
* Ikona a náhledy: obří boss s rozzářenými runami nad malou partou hráčů a nápis
  hry. Testovat 3–5 variant.

---

## 6. Technika

### 6.1 Architektura
* **Server rozhoduje o všem:** životy, poškození, cooldowny, drop jader, AI bosse.
  Klient jen kreslí efekty a posílá „chci seslat runu X na cíl Y“.
* **Rozpoznání run:** algoritmus **$1 Unistroke Recognizer** (veřejný a jednoduchý)
  v Luau na klientovi. Klient pošle ID runy a přesnost, server ověří cooldown, manu
  a rozumnou přesnost. Jen kritický bonus závisí na přesnosti, takže podvádění
  moc nepomůže.
* **Zásahy:** serverové hitboxy (`GetPartBoundsInBox`) a ochrana proti rychlosti
  a teleportu.
* **AI bosse:** stavový automat (`Idle → Vyber útok → Varování → Útok → Pauza`),
  fáze podle životů a víc hráčů = víc života bosse.
* **Ukládání:** ProfileStore se zámkem relace (bezpečné i pro budoucí obchodování).
* **Globální očista:** `MemoryStoreService` (sdílený čítač) a `MessagingService`
  (ohlášení Světového bosse všem serverům).
* **Analytika:** `AnalyticsService` (funnel prvních 3 minut, výhry a prohry u bossů,
  ekonomika střepů, konverze nákupů).

### 6.2 Struktura projektu
```
rune-tamers/
  src/ReplicatedStorage/Shared/   Config (runy, bossové, ceny, šance), Format, Odds,
                                  Models/ (voxel definice bossů a parťáků)
  src/ServerScriptService/Server/ Main, Data, Combat, BossAI/, Taming, Progression,
                                  WorldPurification, Shop, Analytics
  src/StarterPlayer/.../Client/   UI, Effects, Hud, RuneDrawing, CameraFx,
                                  BossTelegraphs, Animator, Onboarding
  build.py, default.project.json
```
Převzít z `roblox-simulator/`: UI knihovnu, efekty, zpracování nákupů a build skript.

### 6.3 Výkon
* Boss maximálně ~400 dílů, parťák ~120, příšery ~40. Malé díly bez stínů a bez
  kolizí (`CanCollide`, `CanQuery`, `CanTouch` = false), kolize jen přes neviditelné
  hitboxy.
* `StreamingEnabled`, animace na klientovi a efekty se ztlumí při Low Graphics.
* Cíl: 60 FPS na PC a 30+ FPS na průměrném mobilu.

---

## 7. Plán práce (s Claude Code a Roblox Studio MCP)

### Fáze 0: „Je to zábava?“ (5–7 dní)
- [ ] Malá lesní mapa a táborák (šedý svět stačí)
- [ ] Boj: útok, úskok a 3 runy (Oheň, Země, Život) s kreslením i tlačítky
- [ ] **Grimfang** (voxel medvěd) se 4 útoky, varováními a 2 fázemi
- [ ] Zkrocení: jádro, parťák chodí za hráčem a pomáhá
- [ ] **Test s 3–5 kamarády:**
  * Chtějí jít znovu?
  * Baví je kreslení run?
  * Křičí radostí, když boss padne?
  * **Když ne:** upravit boj. Jestli to nepomůže, vrátit se k plánu `snack-monsters`.

### Fáze 1: Hratelná hra (2–3 týdny)
- [ ] 5 bossů, 2 regiony, menší příšery
- [ ] 6 run s úrovněmi, zbraně a kovárna
- [ ] Parťáci, varianty Ancient a Prismatic, ježdění, Bestiář
- [ ] Obtížnosti Normal a Heroic
- [ ] Onboarding přesně podle bodu 3.7
- [ ] Atmosféra, zvuky a hudba, ladění pro mobil
- [ ] Ikona a 3 náhledy

### Fáze 2: Peníze a bezpečnost (1 týden)
- [ ] ProfileStore, všechny produkty a gamepassy a dárky
- [ ] Rotující kosmetický obchod a Runový pass (1. sezóna)
- [ ] Zobrazení šancí a PolicyService
- [ ] Analytika a anti-exploit

### Fáze 3: Tiché spuštění (2–3 týdny)
- [ ] Publikovat a pustit malou reklamu (2 000–5 000 R$)
- [ ] Sledovat metriky:

| Metrika | Minimum | Dobré | Skvělé |
|---|---|---|---|
| Retence D1 | 20 % | 30 % | 40 %+ |
| Retence D7 | 6 % | 12 % | 18 %+ |
| Průměrná session | 15 min | 25 min | 40 min+ |
| Platící hráči | 1 % | 3 % | 5 %+ |
| Výhra v 1. boss fightu | 70 % | 85 % | 90 %+ (aby nováčci neodcházeli) |

### Fáze 4: Velké spuštění a živý provoz
- [ ] **Nový boss každé 2 týdny** (sobotní update s odpočtem ve hře)
- [ ] **Světový boss každou sobotu** ve stejný čas
- [ ] Nová sezóna Runového passu každých 6–8 týdnů
- [ ] Mythic obtížnost, klany a týdenní žebříčky

---

## 8. Marketing

* **TikTok / Shorts:**
  * „Claude postavil tohohle bosse“: tvůj vlastní příběh, lidi to baví (viz video,
    které tě inspirovalo).
  * „Porazili jsme ho s 1 HP“, „PRISMATIC jádro 0,1 %“, „perfektní runa = 2× poškození“.
  * Klip denně první měsíc.
* **Odpočet do Světového bosse** ve hře i na Discordu, aby všichni přišli naráz.
* **Kódy** za střepy (`RUNES`, `GRIMFANG`), Roblox skupina s bonusem +10 % XP
  a Discord (party, recepty buildů, hlášení chyb).
* Ikonu a náhled měnit s každým novým bossem.

---

## 9. Kolik to může vydělat (hrubý odhad)

Předpoklady:
* ~35 hráčů denně na každého průměrně současně hrajícího hráče (sessions jsou delší)
* 2 % hráčů denně zaplatí, v průměru 140 R$
* Roblox si bere 30 %, DevEx $0,0038 za 1 R$, Premium Payouts navíc

| Průměrné CCU | Hráčů za den | Čistý zisk měsíčně (cca) |
|---|---|---|
| 50 | 1 750 | ~ $390 (≈ 9 000 Kč) |
| 200 | 7 000 | ~ $1 560 (≈ 37 000 Kč) |
| 1 000 | 35 000 | ~ $7 800 (≈ 185 000 Kč) |
| 5 000 | 175 000 | ~ $39 000 (≈ 930 000 Kč) |

> Jsou to **jen odhady**, skutečnost se může lišit klidně 3× oběma směry. Většina
> her má skoro nula hráčů. Rozhodne zábavnost prvního boss fightu, ikona a
> pravidelné updaty. Na DevEx potřebuješ **13+ let a 30 000 vydělaných Robuxů**.
> Daně je dobré vyřešit s rodiči.

---

## 10. Jak začít (příkazy pro Claude Code na PC)

Ve složce `Epic-hra` s připojeným Roblox Studiem, **po krocích**:

1. > Přečti rune-tamers/PLAN.md. Vytvoř projekt rune-tamers/ podle kapitoly 6.2
   > (převezmi UI a build.py z roblox-simulator). Postav malou lesní mapu
   > s táborákem podle kapitoly 5 a udělej screenshot.
2. > Použij agenta roblox-modelar: postav voxel bosse Grimfang (runový medvěd)
   > podle PLAN.md 3.3 a 5, s procedurálními animacemi (dýchání, chůze, řev, útok).
   > Ukaž ho ve Studiu a udělej screenshot.
3. > Udělej boj z kapitoly 3.2: útok, úskok a runy Oheň, Země, Život
   > s kreslením ($1 Unistroke) i tlačítky. Otestuj Play.
4. > Udělej AI Grimfanga se 4 útoky, varováními a 2 fázemi a zkrocení z 3.4.
   > Otestuj Play a oprav chyby.
5. Pak test s kamarády a podle výsledku Fáze 1.
6. Každý den na konci:
   > Ulož změny do rune-tamers/src, spusť build.py, commitni a pushni.

---

*Zdroje:*
* [Roblox: pravidla pro placené náhodné předměty](https://create.roblox.com/docs/production/monetization/paid-random-items)
* [Roblox: DevEx $0,0038](https://www.businesswire.com/news/home/20250905587466/en)
* [Rychle rostoucí hity a výdělky tvůrců 2026](https://www.ibtimes.co.uk/roblox-top-creators-devex-payouts-2026-1819403)
* [Nejvýdělečnější Roblox hry 2026 (skiny a kosmetika)](https://rowatcher.com/news/the-10-highest-earning-roblox-games-in-2026-and-what-they-mean-for-the-platform)
