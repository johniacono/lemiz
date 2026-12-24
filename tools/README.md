# Rebuilding / adding a tome

Scripts used to build `data/`. Sources: Project Gutenberg French text
(Tome I = 17489, II = 17493, III = 17494, IV = 17518, V = 17519),
dictionaries from kaikki.org (en.wiktionary French + fr.wiktionary Français).

    python3 parse.py pg17494.txt tome3.json                      # split into livres/chapitres/phrases
    venv/bin/python translate.py tome3.json tr3.json             # offline MT (torch + transformers, Opus-MT fr-en)
    python3 build_dict.py dict.json en-fr.jsonl fr-fr.jsonl tome2.json tome3.json
    python3 build_site.py .. dict.json '2:Tome II — Cosette:tome2.json:tr2.json' '3:Tome III — Marius:tome3.json:tr3.json'
    python3 apply_proofread.py                                   # corrected translations and added dictionary entries

`apply_proofread.py` applies the corrections kept in `proofread/` to the built files: `en.json` replaces the machine
translation of a sentence, `glosses.json` adds an English dictionary entry to a word that had none for that part of
speech. Run it after every `build_site.py`; running it twice changes nothing.

## After every change: web and Mac

The reader exists as the web app and as a Mac app, `/Applications/Les Misérables.app`. The Mac app is a
window around a bundled copy of `index.html` and `data/` (see `macapp/`), so there is one code base, but
the copy has to be refreshed. After changing `index.html` or `data/`, do both:

    # 1. bump VERSION in sw.js, so installed web copies download the new files (see sw.js)
    ./macapp/build.sh        # 2. rebuild the Mac app and reinstall it in /Applications

Keep features in `index.html`, not in `macapp/main.swift`, so that the two never differ. A new top-level
file that the page loads must also be added to the `cp` line of `macapp/build.sh` (and to `SHELL` in `sw.js`).
The Mac app keeps its own reading progress (not the browser's); Exporter / Importer moves it across.
