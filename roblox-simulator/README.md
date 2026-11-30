# MEGA COIN SIMULATOR (Roblox)

Kompletní Roblox simulátor ve stylu top her (Pet Simulator / Clicker
simulatory). **Celá hra je v kódu**, takže nic nemusíš modelovat ani kreslit:
mapa, UI i efekty se vytvoří samy při spuštění.

## Co ve hře je

| Část | Popis |
|---|---|
| 🪙 Sbírání mincí | Mince, drahokamy a hvězdy se točí na mapě. Hráč je sbírá chůzí (magnet), truhly dají ×12. |
| 🌍 4 zóny | Sunny Meadow → Golden Desert → Crystal Caves → Galaxy Island. Každá se odemyká bránou a mince v ní mají větší hodnotu. |
| 🥚 Vajíčka a 20 mazlíčků | 7 rarit (Common až **Secret** 0,01 %), animace líhnutí se paprsky, konfetami a štítkem „NEW!“. |
| 🐾 Mazlíčci | Chodí za tebou (vidí je i ostatní), mají tlačítko Equip Best, mazání a sloty. |
| 📖 Index | Sbírka všech mazlíčků, neobjevení jsou jako „???“. |
| 🔁 Rebirth | Trvalý násobič mincí + tlačítko **SKIP za Robuxy**. |
| ⚡ Upgrades | Magnet, rychlost a hodnota mincí. |
| 🎁 Denní odměny | 7denní série s odpočtem a červeným „!“ na tlačítku. |
| ⭐ Level a XP | Pruh dole a banner „LEVEL UP!“. |
| 👥 Friend Boost | +10 % za každého kamaráda na serveru (víc hráčů = víc zisku). |
| ⚙️ Nastavení | Music, Sounds, Low Graphics, Hide Players, Hide Pets s přepínači ON/OFF. |
| 🛒 Shop | 5 gamepassů a 4 developer products. |
| 💾 Ukládání | DataStore: autosave, uložení při odchodu i vypnutí serveru, ochrana proti ztrátě dat. |
| 🛡️ Bezpečnost | Mince, nákupy i šance počítá server, takže podvádění je těžké. Nákupy se nepřipíšou dvakrát. |
| 📱 Mobil i PC | UI se samo přizpůsobí velikosti obrazovky. |

## Jak to spustit (2 minuty)

1. Stáhni **`MegaCoinSimulator.rbxlx`** z této složky.
2. Otevři **Roblox Studio**, zvol **File → Open from File…** a vyber stažený soubor.
3. Klikni na **Play** ▶. Mapa se postaví sama během pár sekund.
4. Aby se ve Studiu ukládal postup: **Home → Game Settings → Security →
   Enable Studio Access to API Services**. Funguje to až po prvním publikování hry.

> Tip: při testu ve Studiu si v `ReplicatedStorage → Shared → Config` nastav
> `Config.StudioOwnsAllPasses = true` a vyzkoušíš všechny gamepassy zdarma.

## Jak na tom vydělávat Robux 💰

1. **File → Publish to Roblox** (hru pojmenuj a dej jí ikonu a náhledový obrázek).
2. Na [create.roblox.com](https://create.roblox.com) otevři svou hru a jdi do
   **Monetization**:
   * **Passes**: vytvoř 5 gamepassů (2x Coins, VIP, Lucky Eggs, Super Magnet,
     +3 Pet Equips).
   * **Developer Products**: vytvoř 4 produkty (Bag/Chest/Vault of Coins, Skip Rebirth).
3. Zkopíruj jejich **ID** (číslo v URL) do `Config.lua` do `Config.GamePasses`
   a `Config.Products` místo `Id = 0`. Ceny tam jsou jen popisky. Skutečnou cenu
   nastavuješ na webu, tak ji drž stejnou.
4. Znovu publikuj.

Doporučené ceny jsou už v Configu (99 až 299 R$ za passy, 25 až 299 R$ za produkty).
Balíčky mincí se automaticky škálují podle toho, kolik hráč vydělává, takže mají
pro hráče hodnotu v každé fázi hry.

**Realisticky:** Roblox si z každého prodeje bere 30 %. Na skutečné peníze
(DevEx) potřebuješ aspoň 30 000 vydělaných Robuxů, ověřený e-mail a věk 13+.
Peníze přijdou jen tehdy, když hru hrají lidi. Proto:

* udělej poutavou **ikonu a thumbnail**, protože to je nejdůležitější věc pro kliknutí,
* pusť pár set Robuxů do **Sponsored ads** (Ads Manager) a sleduj retenci,
* pravidelně přidávej obsah (nová zóna nebo vajíčko = „UPDATE“ v názvu hry).

## Úpravy

Všechno důležité je v **`src/ReplicatedStorage/Shared/Config.lua`**: ceny zón,
vajíček, šance mazlíčků, bonusy, rebirth, vylepšení, zvuky a hudba (`Config.MusicId`).

Po úpravě souborů v `src/` spusť `python3 build.py`. Ten znovu vytvoří `.rbxlx`.
Můžeš taky používat [Rojo](https://rojo.space) (`rojo serve`) s přiloženým
`default.project.json`, nebo upravovat skripty přímo ve Studiu.

| Soubor | Co dělá |
|---|---|
| `Shared/Config.lua` | nastavení celé hry |
| `Shared/Format.lua` | čísla 1.2K, 3.4M, 572,831 |
| `Server/Main.server.lua` | logika hry, nákupy, sbírání mincí |
| `Server/DataService.lua` | ukládání postupu |
| `Server/World.lua` | stavba mapy, dekorace a osvětlení |
| `Client/UI.lua` | UI knihovna (tlačítka, okna, přepínače) |
| `Client/Windows.lua` | Shop, Pets, Index, Rebirth, Upgrades, Daily, Settings |
| `Client/Effects.lua` | líhnutí, konfety, létající mince, oznámení |
| `Client/Main.client.lua` | HUD, mazlíčci, animace světa |

Klávesové zkratky na PC: **F** Pets, **G** Shop, **R** Rebirth, **U** Upgrades
a **E** líhnutí u vajíčka nebo odemčení brány.

## Co je dobré vědět

* Kód je zkontrolovaný (syntaxe a překlepy), ale **nebyl spuštěný v Roblox
  Studiu**. Pokud se v Output okně objeví červená chyba, pošli ji a opravím ji.
* Zvuky jsou zatím vestavěné Roblox zvuky. Pro lepší dojem nahraj vlastní
  (Creator Store → Audio) a vlož jejich ID do `Config.Sounds`.
* Mazlíčci se zobrazují jako emoji. Až budeš chtít 3D modely, stačí v
  `Main.client.lua → makePet` místo emoji naklonovat model.
