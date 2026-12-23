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

After changing `index.html` or `data/`, bump `VERSION` in `sw.js` so installed copies
download the new files (see `sw.js`).
