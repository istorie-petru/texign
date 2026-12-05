# Changelog

All notable changes to Texign are recorded here, one entry per tagged
release. The format loosely follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

- Debian 12's TeX Live (2022) builds every document, once the IBM Plex Math font is added
  (it is newer than that TeX Live). Romanian months stay lower case there, and the glossary sorts
  correctly when the build runs without a UTF-8 locale.
- Margin notes now print on pages without header and footer (title, chapter
  and other `empty` pages), which showed only the note numbers.
- Timeline dots and connecting lines both use the accent colour.
- Much more space above and below headings.
- Long words and URLs: looser line breaking, URLs in notes and bibliography
  break anywhere, table cells can hyphenate their first word.
- Comparison tables keep their caption on the same page.
- `texign doctor` reports missing Romanian (and, as a note, French) hyphenation patterns.
- New class `texign-worksheet`: exercises, questions, multiple choice,
  answer lines, boxes and grids, inline blanks, summed points, and answers
  hidden, shown in place or collected at the end.
- Languages: `lang=ro|en|fr` (full names accepted), `\inlang` and
  `inlanguage` for passages in another language, French punctuation spacing.
  All names LaTeX generates (figure, table, contents...) come from Texign's
  own tables and survive language switches. Bibliography, glossary and index
  sort by the document's language.
- Chicago styles cite laws as plain documents (no more "at art. 31").
- `\printsources` no longer triggers "Empty bibliography"; the biblatex
  "nil" language warning is gone.
- Templates for books and worksheets; GitHub Actions updated.

## [0.1.0]

The first release: two document classes with one visual identity.

- Classes: `texign-article` and `texign-book` (KOMA-Script, LuaLaTeX), in
  Romanian (default) or English. IBM Plex type, Bordo accent, numbered
  headings with a "CAPITOLUL 1" label in a wide margin column.
- Notes: one `\note{}` command set as footnotes (default), margin notes or
  endnotes by a class option. Notes inside information boxes reach the foot
  of the page.
- Images: `\image` with automatic placement, `[body]` and `[wide]`
  variants, capped heights, captions always below, and `imagegrid`.
- Components: information boxes, sources, quotations with their source in
  the margin, booktabs tables in two styles, timelines and comparison
  tables.
- Citations: `citations=academia` (Romanian Academy norms, the default),
  `chicago`, `chicago-authordate`, `authordate`, `numeric`;
  `\printsources` splits primary sources from secondary literature.
- Glossary and abbreviations through bib2gls with Romanian order; contents,
  figure and table lists; a Romanian index through upmendex.
- Books: title page, parts, appendices, notes restarting per chapter, full
  citation again at the start of every chapter.
- Layout: half-line paragraph spacing, airier floats, emergency stretch for
  justified Romanian text, headings never stranded at the foot of a page.
- `texign` command: `build` (the visible build sequence), `watch`, `new`,
  `clean`, `doctor`.
- Installation: `texign-ctl` installs, updates, reverts and removes Texign
  for one user, without root; a new release must build a test document
  before it becomes current.
