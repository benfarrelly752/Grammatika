# Grammatika

Deutsch Grammatik Lehrer: a German grammar trainer for nouns (article + plural),
verb endings and articles in sentences. When you get one wrong, it shows the word's
parts (Bausteine) and which rule applies. Topics follow Netzwerk neu A1.1, Kapitel 1–4.

## Live

**https://ragaire.pages.dev/grammatika/**, hosted as a hidden subpage of the ragaire site.
To publish changes there, run:

```powershell
.\publish-to-ragaire.ps1 -Message "What changed"        # real page (only from main)
.\publish-to-ragaire.ps1 -Test -Message "What changed"  # test page: /grammatika-test/
```

It builds the app, copies it into ragaire's `grammatika/` folder on a temporary checkout
of ragaire's `main` (your ragaire branches and unsaved files are never touched), commits,
and pushes. Cloudflare deploys within about a minute.

## Cloudflare Pages settings (if this repo ever gets its own Pages project)

- Framework preset: **None**
- Build command: `sh build.sh`
- Build output directory: `site`

## Files

| File | What it is |
|---|---|
| `index.html` | The page: layout and colours |
| `words.js` | All nouns, their article rule and word parts. **Add nouns here.** |
| `plurals.js` | The plural of each noun, and the plural rules |
| `topics.js` | Topics to practise (Kapitel 1–4, Familie, Zuhause, Zeit, Im Kurs) |
| `saetze.js` | Sentence patterns and noun groups for the Sätze trainer |
| `verbs.js` | Verbs (present tense), persons and verb rules |
| `weave.js` | Interface words that turn German as you score |
| `app.js` | The quiz engine, the trainers (Nomen, Articles, Plurals, Verbs, Sätze), rules and stats pages |

## Modes

Each trainer (Articles, Plurals, Verbs) has three modes:
- **All:** everything at your level, unseen and shaky items first.
- **Weakest:** up to 10 items you miss most, plus more items from your 2 weakest rules. Needs about 20 answers first.
- **Mistakes:** items you got wrong, until you get them right twice in a row.
| `make-site.ps1` | Builds a ready-to-host copy into `site/` |

Progress is saved in the browser (localStorage), so each device keeps its own scores.

## Pronunciation

The **speaker button** at the top right turns sound on or off for the whole app (it says "Ton an" when you switch it on). With sound on, answers are read out and each card has a Listen button. It uses the browser's own German voice.

On iPhone, switching sound on also puts the page in media-playback mode (Audio Session API plus a short silent clip), which can let speech play with the silent switch on, depending on the iOS version. If it still stays silent, the guaranteed fix is pre-recorded audio files.
- **Chrome / Edge on a computer:** have German voices built in (Edge's "Natural" voices sound best).
- **iPhone:** browser speech is **muted when the silent switch is on**. Flip it off and turn the volume up. Better voice: Settings → Accessibility → Spoken Content → Voices → German.
- **Android:** turn the media volume up. If there's still no sound: Settings → search "Text-to-speech" → Speech Services by Google → Install voice data → Deutsch (Deutschland).
- If nothing plays within 3 seconds, the app shows these tips under the word card.
- **No voice?** On Windows: Settings → Time & language → Speech → Add voices → Deutsch (Deutschland). Restart the browser.
- Inside claude.ai, if the device has no German voice, the app falls back to Claude's voice.

## Run it on your computer

```powershell
python -m http.server 5173
```
Then open http://localhost:5173

## Host it online (free)

1. Run `.\make-site.ps1`. This creates a `site` folder.
2. Pick one:
   - **Netlify Drop:** go to https://app.netlify.com/drop and drag the `site` folder onto the page. You get a link straight away.
   - **GitHub Pages:** create a repository, upload the contents of `site`, then Settings → Pages → Source: "Deploy from a branch" → `main` / root.
   - **Cloudflare Pages:** Workers & Pages → Create → Pages → Upload assets → drop the `site` folder.

There's no server code and no build step, so any static host works.

## Add a level

In `words.js`, fill the empty array, e.g. `"A1.2": [ W("die", "Rechnung", "bill", "ung", "Rechn:stem:rechnen = to calculate|ung:suffix!"), ... ]`.
Levels with words show up in the level menu automatically.
