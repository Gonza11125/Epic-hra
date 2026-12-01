# Styl postav – „Runové voxel bestie“

Brief pro vývojáře / modeláře (a pro agenta `roblox-modelar`). Popisuje vizuální styl,
ne konkrétní postavy z inspiračního videa – naše bestie navrhujeme vlastní.

## 1. Jednou větou
**Masivní, těžkopádné fantasy bestie postavené z mnoha kostiček různé velikosti, v tlumených
přírodních barvách, s tenkými svítícími runami a očima jako jediným zdrojem barvy – v temném,
mlžném lese.**

## 2. Tvar a stavba
- **Voxel, ale ne jednotná mřížka.** Tělo je složené z kvádrů různých velikostí (velké bloky
  na trup, menší na detaily). Hrany jsou **stupňovité** (zaoblení vzniká skládáním menších
  bloků), žádné hladké koule ani válce.
- **Hustota detailu:** hrubé bloky na trupu a nohách, jemné (¼–½ velikosti) na obličeji,
  drápech, prstech, srsti, kůře – tam se dívá hráč.
- **Proporce přehnané a těžké:** mohutná ramena/hrb, předloktí a tlapy větší než ve skutečnosti,
  hlava nízko a vpředu, krátké silné nohy. Postava působí **těžce a nebezpečně**, ne roztomile.
- **Silueta čitelná na první pohled** i jako černý stín (rohy, hrb, koruna listí, drápy).
- **Povrch rozbitý vrstvami:** chomáče srsti, šupiny, odštěpky kůry a mech jako vystouplé
  bloky, aby plochy nebyly prázdné.
- Velikosti: hráč ~5 studů, menší příšera 3–8, parťák 3–6, **boss 10–25 studů**.

## 3. Barvy
- **Základ tlumený a přírodní:** hnědá kůra/srst, tmavě mechová zelená, břidlicová indigová,
  kostěná bílá. Sytost střední, **nic křiklavého v základních plochách**.
- **3–5 odstínů na materiál:** tmavší spodek a stíny, světlejší horní hrany. Každý blok
  s jemnou náhodnou odchylkou jasu (±4–6 %), aby povrch vypadal „texturovaně“.
- **Matný povrch**, žádný lesk ani odrazy, žádná průhlednost.
- **Jedna akcentová barva na bestii** (zlatá/jantarová, azurová, žlutozelená, fialová…).
  Ta patří jen runám a očím.

## 4. Runy a světlo (to hlavní, čím styl působí)
- **Runy** = tenké svítící linky ve tvaru starých run (ᚱ ᚲ ᛁ ᛋ ᛟ ᛒ ᛞ ᚠ) „vyryté“ do těla:
  na hrudi, plecích, zádech, čele. Na tlapách/končetinách **svítící obručové pásy**.
- **Oči svítí** stejnou akcentovou barvou.
- Svítící části tvoří **max ~5 % povrchu** – akcent, ne celé tělo.
- Runy reálně svítí do okolí (slabé světlo pod bestií), takže ve tmě je bestie čitelná.
- **Fáze 2 bosse:** runy se rozzáří víc, mohou změnit barvu (zlatá → rudá), přibudou
  efekty (jiskry, oheň, kouř), postava se „zlomí“ – víc praskne kůra, ukáže se jádro.

## 5. Prostředí, ve kterém postavy žijí
- Noc / šero, **paprsky světla skrz koruny stromů**, mírná mlha, déšť, stébla trávy.
- Prostředí je tmavší a chladnější (modrozelené), bestie s runami jsou nejjasnější
  bod scény → oko hráče jde vždy na nepřítele.
- Stromy a skály ve stejném voxel stylu jako bestie.

## 6. Pohyb a animace
- **Váha:** pomalý, výrazný nápřah (0,4–0,8 s), rychlý úder, těžký dopad (třes kamery,
  prach, bloky odletí), pomalý návrat.
- **Idle je živý:** dýchání (zvedání hrudi), čenichání, rozhlížení, občas řev.
- Typická sada pro bosse: idle, čenichání, rozhlížení, řev, chůze, sprint, těžký úder tlapou,
  dvojitý úder do země, útok v běhu, výpad s kousnutím, kombo drápy, zuřivé kombo,
  chycení a odhození hráče, zásah, zapotácení, smrt (rozpad na bloky).
- Ent / stromové bytosti: úder větví, dvojité rozdrcení, kořeny ze země, chycení kořenem,
  pád a rozpad.

## 7. Technicky (Roblox)
- Stavět z `Part`ů přes kód (data bloků + builder) nebo exportovat jako mesh (GLB/OBJ)
  a nahrát jako `MeshPart` – mesh je výkonnější pro velké bosse.
- Rig: `Motor6D` po částech těla, procedurální animace na klientovi.
- Limity: boss ≤ ~400 dílů (nebo několik MeshPartů), parťák ≤ ~120. Vizuální díly bez kolizí,
  malé díly bez stínů, kolize jen přes neviditelné hitboxy.
- Runy: `Neon` bloky nebo `SurfaceGui` se znakem + `PointLight` v barvě akcentu (1–2 na bestii).

## 8. Co NEdělat
- Hladké koule, válce a „plastový“ lesk.
- Jednolité velké plochy bez detailu.
- Celé tělo svítící nebo neonové.
- Roztomilé proporce (velká hlava, malé tělo) – tohle jsou **nebezpečné bestie**.
- Kopírovat konkrétní postavy z cizích her či videí – styl ano, design vlastní.
