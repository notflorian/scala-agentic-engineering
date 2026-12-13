# Documentation

- Edit the French source in `guide.md`. It is the authoritative text.
- When renaming a heading, rename its key in `translations/sections.json` while keeping the existing section ID (for example `s-10`). Run `python3 scripts/docs.py sync` only for genuinely new headings; check that it did not replace existing anchors.
- After every source edit, run `python3 scripts/docs.py worklist`. For every listed language, chapter, and section, update the corresponding `translations/<lang>/ch-*.md` text using `translations/GLOSSARY.md`. Keep model IDs, code, links, numbers, units, Markdown structure, and claims aligned with the source. A model rename in `guide.md` also requires the affected translations.
- Record each updated translation with `python3 scripts/docs.py record --lang <lang> --chapter <chapter> --sections <section-id> [<section-id> ...]`. Use `--sections chapter` for chapter introductions. Never mark an unchanged or untranslated section current just to clear the worklist.
- Repeat `python3 scripts/docs.py worklist` until it prints nothing, then run `scripts/build` and fix failures before opening or updating a pull request. The build validates translations, tests, and both site layouts. Keep `_site/` out of version control.
