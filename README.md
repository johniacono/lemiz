# Les Misérables

A web app for reading *Les Misérables* in French, with English translations and a dictionary.

Read it at https://johniacono.github.io/lemiz/

On a Mac it can also be built as a standalone app, which works without a browser or a network: `./macapp/build.sh`.

## Credits

- Text: Victor Hugo, from [Project Gutenberg](https://www.gutenberg.org/) (public domain).
- Dictionary: derived from [Wiktionary](https://www.wiktionary.org/) via [kaikki.org](https://kaikki.org/), available under [CC BY-SA](https://creativecommons.org/licenses/by-sa/4.0/).
- Translations: made with Claude, sentence by sentence (they replace a first machine translation by Opus-MT).
  They are kept in `tools/proofread/en.json` and `titles.json`.
- About 1,400 English dictionary entries, for words of the book that had none for the sense used there, were
  written with Claude and are not from Wiktionary.

See `tools/README.md` for how the data is built.
