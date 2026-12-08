# LevelGuide — guide di levelling per WoW Forever

Addon in italiano con guide passo-passo e **freccia GPS** che ti porta al prossimo NPC o obiettivo.
Guide disponibili, divise per zone che si concatenano da sole:

- **Paladino Non Morto 1-20**: Tirisfal Glades (1-12) → Silverpine Forest (12-20)
- **Mago Troll 1-24**: Durotar (1-12) → The Barrens (12-22) → Stonetalon Mountains (20-24)
- **Orda 20-40** (per tutti e due): Ashenvale (20-27) → Hillsbrad Foothills (23-32) → Thousand Needles (26-35)
  → Alterac Mountains (33-40) → Desolace (33-40) → Arathi Highlands (34-40).

Al login l'addon sceglie la guida giusta per razza e classe del personaggio.

Stile grafico ispirato a [Daylight UI](https://www.daylightui.com/): scuro morbido, accento nel colore della classe,
obiettivi completati in oro, la guida si dissolve in combattimento.

ID delle quest da [QuestieDB](https://github.com/Questie/QuestieDB) (GPLv3) e da warcraft.wiki.gg/Wowhead per le quest nuove di Forever; gli ID mancanti li impara in gioco.
Percorsi ispirati alle guide di Taverne Eternelle ([Paladino Non Morto](https://www.taverne-eternelle.fr/en/leveling-guide/undead/paladin/), [Mago Troll](https://www.taverne-eternelle.fr/en/leveling-guide/troll/mage/)).

## Plugin per Daylight UI

Se hai [Daylight UI](https://www.daylightui.com/) installato, LevelGuide si registra da solo come suo plugin
(lo trovi in *General > Plugins*):

- la finestra usa skin, font e colore d'accento di Daylight, e li segue se cambi tema;
- guida e freccia si spostano con i *movers* di Daylight, insieme al resto della UI;
- le dissolvenze le gestisce Daylight, con le stesse opzioni delle sue parti;
- le **opzioni** sono nella finestra opzioni di Daylight, sezione **Plugins > LevelGuide**
  (guida, dimensione, ricerca al login, segnalino, scia, freccia, accetta/consegna automatica); `/dui guida` apre/chiude la guida;
- tasto destro su una quest nel quest tracker → **Mostra nella guida** porta la guida al passo di quella quest.

Senza Daylight UI l'addon funziona da solo come prima. Usa solo `DaylightUI.API`, l'interfaccia che Daylight
dichiara stabile ([guida per i plugin](https://www.daylightui.com/plugins/guide)).

## Installazione

1. Copia la cartella `LevelGuide` in `World of Warcraft\_<client>_\Interface\AddOns\`
   (es. `_classic_era_` o la cartella del client Forever).
2. Avvia il gioco e abilita **LevelGuide** nella lista AddOn.
3. Se risulta "non aggiornato": in chat scrivi `/dump select(4, GetBuildInfo())`
   e metti quel numero in `## Interface:` dentro `LevelGuide.toc` (ora c'è 16001, il valore riportato per Forever).

## Uso

- **Al login** l'addon controlla le quest già fatte con `C_QuestLog.IsQuestFlaggedCompleted` (ID presi da
  QuestieDB; per le quest nuove di Forever senza ID usa il nome), guarda il tuo livello e **la zona in cui sei**:
  se la zona fa parte del percorso ed è adatta al tuo livello riparte da lì, altrimenti dal primo passo non grigio.
- **Quest mancante**: se un passo chiede di completare o consegnare una quest che non hai, la finestra lo segnala
  in rosso e il segnalino ti porta dall'NPC che la dà (come RestedXP).
- La finestra mostra il passo corrente: **Accetta** (giallo), **Completa** (arancione), **Consegna** (verde),
  con NPC e coordinate. Sotto c'è un'anteprima del passo successivo.
- Il passo avanza **da solo** quando accetti, completi o consegni le quest indicate, quando sali al livello
  richiesto o, per i passi di solo viaggio, quando arrivi alle coordinate.
- Pulsanti `<` `>` per spostarti a mano. Finestra e freccia si trascinano col tasto sinistro.
- **Navigazione**: il prossimo obiettivo viene segnato col segnalino nativo del gioco (rombo nel mondo con la
  distanza). La freccia dell'addon compare solo se la meta è su un altro continente o se il segnalino non è disponibile.
  Una scia di puntini nel colore della classe va dai piedi del personaggio al segnalino (con Daylight UI attivo la disegna Daylight e quella dell'addon si spegne).
  Clic destro sulla freccia per nasconderla.
- **Accetta/consegna automatica**: parlando con un NPC, le quest del percorso vengono accettate e consegnate da sole
  (tieni premuto **Shift** per evitarlo). Se c'è da scegliere una ricompensa, scegli tu.
- **Voli**: se la meta è in un'altra zona lontana, il segnalino ti porta prima al maestro di volo dell'Orda più vicino
  e la guida ti dice dove volare; quando atterri ti porta alla meta. Usa i punti di volo che hai già scoperto
  (li legge quando apri la mappa dei voli).
- **Talenti**: quando hai punti da spendere la finestra ti dice dove metterli e perché; a ogni livello
  lo scrive anche in chat. Puoi scegliere la build (dalle guide Mobalytics):
  **Retribution** (consigliata per livellare, 10-60), **Protection** (tank, 10-40) o **Shockadin** (Holy ibrido, 10-60),
  con `/lg talenti ret|prot|holy` o dalle opzioni di Daylight. Mago: build **Arcane** (10-60) da
  [Mobalytics](https://mobalytics.gg/wow-forever/classes/mage-leveling-guide).
- **Percorso talenti**: quando apri la finestra dei talenti (anche quella di Daylight) a destra compare il percorso
  della build, livello per livello, con i talenti già presi spuntati e il prossimo evidenziato (rotella per scorrere).
  Si apre anche da solo con `/lg talenti pannello`.
- La finestra mostra anche i **prossimi 3 passi**.
- Se hai **TomTom** installato, il waypoint viene aggiunto anche lì.

| Comando | Cosa fa |
|---|---|
| `/lg` | mostra/nasconde la guida |
| `/lg avanti` / `/lg indietro` | passo successivo / precedente |
| `/lg passo N` | vai al passo N |
| `/lg freccia` | attiva/disattiva la freccia GPS |
| `/lg segnalino` | segnalino nativo nel mondo (rombo con distanza) on/off |
| `/lg scia` | scia di puntini verso il segnalino on/off |
| `/lg talenti` | consigli sui talenti on/off (mostra i prossimi 5) |
| `/lg talenti pannello` | mostra/nasconde il percorso dei talenti |
| `/lg talenti ret` / `prot` / `holy` | sceglie la build dei talenti (Retribution consigliata) |
| `/lg volo` | suggerimento del volo per le mete lontane on/off |
| `/lg autoquest` | accetta/consegna automatica delle quest del percorso on/off |
| `/lg guide` | elenco guide |
| `/lg guida <id>` | cambia guida |
| `/lg trova` | cerca il primo passo da fare (livello + quest completate) |
| `/lg auto` | attiva/disattiva la ricerca automatica al login |
| `/lg reset` | ricomincia dalla guida adatta al personaggio |

## Limiti noti

- Il riconoscimento automatico usa i **nomi inglesi** delle quest: con il client in un'altra lingua usa i pulsanti `<` `>`.
- Tieni espanse le intestazioni del registro missioni, altrimenti le quest nascoste non vengono viste.
- WoW Forever è nuovo: alcuni NPC, coordinate o passi potrebbero essere cambiati. Le coordinate di Undercity sono indicative.

## Aggiungere una guida

Crea un file in `LevelGuide/Guides/`, aggiungilo a `LevelGuide.toc` e registra la guida:

```lua
local ADDON, ns = ...
ns.RegisterGuide({
  id = "mia_guida", title = "Titolo", race = "Scourge", class = "PALADIN", start = true,
  next = "id_guida_successiva",
  steps = {
    { zone = "Brill", map = 1420, x = 61.7, y = 52.0, npc = "Innkeeper Renee",
      a = { "Quest da accettare" }, c = { "Quest da completare" }, t = { "Quest da consegnare" },
      lvl = 10, text = "Nota libera" },
  },
})
```

ID mappe utili: Tirisfal 1420, Silverpine 1421, Undercity 1458, Hillsbrad 1424, Alterac 1416, Arathi 1417, Ashenvale 1440, Thousand Needles 1441, Desolace 1443, Barrens 1413, Orgrimmar 1454.
