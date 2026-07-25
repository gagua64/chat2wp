# chat2wp

Paste Claude chats (or any Markdown text) into **WordPerfect** keeping the formatting —
bold, headings, lists, accents — with a single toolbar button.

> **Languages:** English (below) · [Italiano](#italiano)

## The problem

When you copy a chat from the browser, the clipboard holds plain text (Markdown, with
literal `**`) and HTML. Word 365 reads the HTML and rebuilds the formatting;
**WordPerfect can't read clipboard HTML** and falls back to raw text, losing everything.
WP's Paste Special only offers Unicode / unformatted text — no HTML.

## How it works

Route the text through a format WordPerfect *can* import: **RTF**.

1. The PowerShell script reads the Markdown from the clipboard.
2. `pandoc` converts it to RTF.
3. The script puts the RTF back on the clipboard (Rich Text Format).
4. A PerfectScript macro runs the script, then pastes (`EditPaste`) into the open document.

The toolbar button runs the macro: copy the chat, click, pasted. If conversion fails,
the script shows an error and the macro does not paste stale content.

## Requirements

- WordPerfect (tested on 2021 / X-series).
- [pandoc](https://pandoc.org/) on the PATH. No-admin install: download the standalone ZIP,
  extract `pandoc.exe` into a folder of yours and add it to the user PATH
  (or `winget install JohnMacFarlane.Pandoc`).
- PowerShell (Windows PowerShell is fine).

## Setup

### 1. Script
Put `chat2clip.ps1` somewhere convenient, e.g. `C:\Tools\chat2clip.ps1`
(the macro points there; update the quoted path in the macro if you move it).

### 2. Macro
Create the macro **natively**, not by renaming a text file (see *Pitfalls*):

1. Tools ▸ Macro ▸ **Record**, name `chat2wp`, start and **stop immediately**.
2. Tools ▸ Macro ▸ **Edit**, open `chat2wp.wcm` (the "Convert File Format" dialog must NOT appear).
3. Paste the code from `chat2wp.macro.txt`, then **Save & Compile**.

### 3. Button and icon
1. Right-click the toolbar ▸ **Edit**, **Macros** tab, drag `chat2wp.wcm` onto the bar.
2. Custom icon (WordPerfect X7+ dropped the icon editor): right-click the button ▸
   **Customize** ▸ **Import**, pick a **16×16 PNG** (transparency recommended).

## Customization

All knobs live in the script — no need to touch WordPerfect:

- **Body font** — the `-replace` line on `\fswiss Helvetica`. Change the font name;
  use `\froman` for serif, `\fswiss` for sans (Aptos, Calibri…).
- **Body size** — the `\fs22` value (half-points: 22 = 11pt, 24 = 12pt, 20 = 10pt).
  Headings keep their own size. Or drop the line and let the body inherit WordPerfect's
  default document font.
- **Russian stress mark** — `$stressDisplay = 'Accent'` places the acute accent visually
  over the stressed vowel. Use `'Highlight'` for the bold-and-underlined fallback.

## Usage

Copy the chat → click the toolbar button → pasted and formatted at the cursor.
Repeat for as many chats as you like in the same document.

## Pitfalls (and fixes)

Worth remembering, because they're not obvious:

- **Accents turning into `?`** — Windows PowerShell, when piping a string to an external
  program, defaults to **ASCII**: accented letters become `?` *before* pandoc sees them.
  Fix: write the input to a **UTF-8 no-BOM** file and feed that to pandoc.
- **Russian (Cyrillic) tonic stress** — a stressed vowel is a base vowel + a *combining*
  acute accent (U+0301), with no precomposed form; WordPerfect can render it over the
  following consonant. The script temporarily replaces each stressed vowel with a neutral
  token, then emits the combining mark *before* the vowel in the RTF, deliberately
  compensating for WordPerfect's reversed placement. The `Highlight` mode remains available
  if a WordPerfect version does not exhibit this behavior. Both modes work inside existing
  bold text and inline code.
- **Wrong font** — pandoc sets the body font to **Helvetica**, which doesn't exist on
  Windows and gets substituted badly. Replaced in the RTF font table.
- **Size falling back to WordPerfect's default** — pandoc doesn't write a body font size;
  without `\fs`, WordPerfect applies its own default (and even ignores the run's font).
  Fix: inject an explicit `\fs` into every paragraph.
- **The macro vanishes on Save & Compile** — happens if the `.wcm` is actually a renamed
  text file. Create it as a native macro (Record → Edit). The tell: the "Convert File
  Format" dialog on opening means it's text, not a macro.
- **No icon editor** — from WordPerfect X7 on, icons are **imported** from a file
  (16×16 PNG/BMP/GIF/ICO), not drawn inside the program.

## Files

| File | What it is |
|------|-----------|
| `chat2clip.ps1` | Markdown → RTF conversion on the clipboard |
| `chat2wp.macro.txt` | PerfectScript source of the macro |
| `LICENSE` | MIT |

## License

MIT — see `LICENSE` (gagua64).

---

<a id="italiano"></a>

# chat2wp — Italiano

Incolla le chat di Claude (o qualsiasi testo Markdown) dentro **WordPerfect** mantenendo
la formattazione — grassetti, titoli, elenchi, accenti — con un solo pulsante sulla barra
degli strumenti.

## Il problema

Quando copi una chat dal browser, negli Appunti finiscono testo semplice (in Markdown,
con i `**` letterali) e HTML. Word 365 legge l'HTML e ricostruisce la formattazione;
**WordPerfect non sa leggere l'HTML degli Appunti** e ripiega sul testo grezzo, perdendo
tutto. L'Incolla speciale di WP offre solo Unicode / testo non formattato, niente HTML.

## La soluzione

Far passare il testo da un formato che WordPerfect sa importare: **RTF**.

1. Lo script PowerShell legge il Markdown dagli Appunti.
2. `pandoc` lo converte in RTF.
3. Lo script rimette l'RTF negli Appunti (formato Rich Text Format).
4. Una macro PerfectScript lancia lo script e poi incolla (`EditPaste`) nel documento aperto.

Il pulsante sulla barra esegue la macro: copi la chat, clic, incollata. Se la conversione
fallisce, lo script mostra un errore e la macro non incolla contenuti vecchi.

## Requisiti

- WordPerfect (testato su 2021 / X-series).
- [pandoc](https://pandoc.org/) raggiungibile dal PATH. Installazione senza permessi di
  amministratore: scarica lo ZIP standalone, estrai `pandoc.exe` in una cartella tua e
  aggiungila al PATH utente (oppure `winget install JohnMacFarlane.Pandoc`).
- PowerShell (quello di Windows va bene).

## Installazione

### 1. Script
Metti `chat2clip.ps1` dove preferisci, es. `C:\Tools\chat2clip.ps1`
(la macro punta lì; se cambi cartella aggiorna il percorso tra virgolette nella macro).

### 2. Macro
La macro va creata **nativa**, non rinominando un file di testo (vedi *Insidie* sotto):

1. Strumenti ▸ Macro ▸ **Registra**, nome `chat2wp`, avvia e **ferma subito** (Stop).
2. Strumenti ▸ Macro ▸ **Modifica**, apri `chat2wp.wcm` (NON deve comparire la finestra
   "Convert File Format").
3. Incolla il codice da `chat2wp.macro.txt`, poi **Save & Compile**.

### 3. Pulsante e icona
1. Tasto destro sulla barra ▸ **Edit**, scheda **Macro**, trascina `chat2wp.wcm` sulla barra.
2. Per l'icona personalizzata (da WordPerfect X7 in poi non c'è più l'editor di icone):
   tasto destro sul pulsante ▸ **Customize** ▸ **Import**, scegli un **PNG 16×16** (meglio
   con trasparenza).

## Personalizzazione

Tutto si regola nello script, senza toccare WordPerfect:

- **Font del corpo** — riga del `-replace` su `\fswiss Helvetica`. Cambia il nome del font;
  usa `\froman` per un serif, `\fswiss` per un sans (Aptos, Calibri…).
- **Dimensione del corpo** — il valore `\fs22` (mezzi-punti: 22 = 11pt, 24 = 12pt, 20 = 10pt).
  I titoli mantengono la loro. In alternativa togli la riga e lascia che il corpo erediti
  il font di default del documento WordPerfect.
- **Accento tonico russo** — `$stressDisplay = 'Accent'` colloca visivamente l'accento acuto
  sulla vocale tonica. Usa `'Highlight'` per il fallback in grassetto e sottolineato.

## Uso

Copia la chat → clic sul pulsante della barra → incollata e formattata nel punto del cursore.
Ripeti per quante chat vuoi nello stesso documento.

## Insidie incontrate (e risolte)

Vale la pena ricordarle, perché non sono ovvie:

- **Accenti che diventano `?`** — Windows PowerShell, quando manda una stringa in pipe a un
  programma esterno, di default la codifica in **ASCII**: le accentate diventano `?` *prima*
  di pandoc. Soluzione: scrivere l'input su un file **UTF-8 senza BOM** e dare quello a pandoc.
- **Accenti tonici russi (cirillico)** — la vocale tonica è una vocale base + un accento
  acuto *combinante* (U+0301), senza forma precomposta; WordPerfect può visualizzarlo sulla
  consonante successiva. Lo script sostituisce temporaneamente ogni vocale tonica con un
  token neutro, poi nell'RTF emette il segno combinante *prima* della vocale, compensando
  intenzionalmente il posizionamento invertito di WordPerfect. La modalità `Highlight`
  resta disponibile se una versione di WordPerfect si comporta diversamente. Entrambe le
  modalità funzionano anche dentro testo già in grassetto e codice inline.
- **Font sbagliato** — pandoc imposta come font del corpo **Helvetica**, che su Windows non
  esiste e viene sostituito male. Si rimpiazza nella tabella font dell'RTF.
- **Dimensione che cade sul default di WordPerfect** — pandoc non scrive la dimensione del
  corpo; senza `\fs` WordPerfect applica il proprio default (e ignora anche il font del run).
  Si inietta un `\fs` esplicito in ogni paragrafo.
- **La macro sparisce al Save & Compile** — succede se il `.wcm` è in realtà un file di testo
  rinominato. Va creata come macro nativa (Registra → Modifica). Il segnale: all'apertura
  compare "Convert File Format" → è testo, non una macro.
- **Niente editor di icone** — da WordPerfect X7 in poi le icone si **importano** da file
  (PNG/BMP/GIF/ICO 16×16), non si disegnano più dentro il programma.

## File

| File | Cosa è |
|------|--------|
| `chat2clip.ps1` | Conversione Markdown → RTF negli Appunti |
| `chat2wp.macro.txt` | Sorgente PerfectScript della macro |
| `LICENSE` | MIT |

## Licenza

MIT — vedi `LICENSE` (gagua64).
