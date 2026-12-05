#!/usr/bin/env bash
# Build every example through the real build sequence (tools/texign-build):
# each note mode, and each citation convention. Fails on any LaTeX error,
# Biber error or Texign warning. Output goes to a temporary directory.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export TEXINPUTS="$ROOT/tex/latex/texign//:${TEXINPUTS:-}"
out="$(mktemp -d)"; trap 'rm -rf "$out"' EXIT
fail=0
variants=(
  "notes=margin"  "notes=foot"  "notes=end"
  "notes=foot,citations=chicago"  "notes=foot,citations=chicago-authordate"
  "notes=foot,citations=authordate"  "notes=foot,citations=numeric"
)
for src in "$ROOT"/examples/*/*.tex; do
  for opts in "${variants[@]}"; do
    name="$(basename "${src%.tex}")-${opts//[=,]/-}"
    dir="$out/$name"; mkdir -p "$dir"; cp -r "$(dirname "$src")"/. "$dir"/
    sed -E "s/\\\\documentclass(\[[^]]*\])?\{/\\\\documentclass[$opts]{/" "$src" > "$dir/$name.tex"
    if "$ROOT/tools/texign-build" "$dir/$name.tex" >"$dir/build.out" 2>&1 \
       && ! grep -q 'Package texign Warning' "$dir/.texign/$name.log"; then
      echo "ok    $name"
    else
      echo "FAIL  $name"; sed 's/^/      /' "$dir/build.out" | tail -8; fail=1
    fi
  done
done
# the Romanian Academy profile against the examples of the norms
dir="$out/academia"; cp -r "$ROOT/tests/academia" "$dir"
if "$ROOT/tools/texign-build" "$dir/norme.tex" >"$dir/build.out" 2>&1 \
   && diff <(pdftotext -raw "$dir/norme.pdf" - | tr -d '\f' | grep -v '^$' | sed -n '/^1 Sabina/,$p') \
           <(tr -d '\f' <"$ROOT/tests/academia/expected-notes.txt" | grep -v '^$') >"$dir/diff.out"; then
  echo "ok    academia-norms"
else
  echo "FAIL  academia-norms"; sed 's/^/      /' "$dir/diff.out" "$dir/build.out" | tail -12; fail=1
fi
# Romanian alphabetical order in the glossary
dir="$out/glossary"; cp -r "$ROOT/tests/glossary" "$dir"
if "$ROOT/tools/texign-build" "$dir/sortare.tex" >"$dir/build.out" 2>&1 \
   && diff <(pdftotext -raw "$dir/sortare.pdf" - | tr -d '\f' | sed -n '/^Glosar/,$p' | grep -v '^$' | sed '/^[0-9]*$/d') \
           <(tr -d '\f' <"$ROOT/tests/glossary/expected.txt" | grep -v '^$') >"$dir/diff.out"; then
  echo "ok    glossary-order"
else
  echo "FAIL  glossary-order"; sed 's/^/      /' "$dir/diff.out" "$dir/build.out" | tail -12; fail=1
fi
# worksheets: the three answer modes
for a in hide show end; do
  dir="$out/ws-$a"; mkdir -p "$dir"
  sed "s/\\\\documentclass{texign-worksheet}/\\\\documentclass[answers=$a]{texign-worksheet}/" "$ROOT/examples/worksheet/fisa.tex" > "$dir/fisa.tex"
  if "$ROOT/tools/texign-build" "$dir/fisa.tex" >"$dir/build.out" 2>&1; then echo "ok    worksheet-$a"
  else echo "FAIL  worksheet-$a"; tail -8 "$dir/build.out"; fail=1; fi
done
# the names LaTeX generates, in every language
for l in ro en fr; do
  dir="$out/strings-$l"; mkdir -p "$dir"
  sed "s/lang=ro/lang=$l/" "$ROOT/tests/strings/nume.tex" > "$dir/nume.tex"
  if "$ROOT/tools/texign-build" "$dir/nume.tex" >"$dir/build.out" 2>&1 \
     && diff <(pdftotext "$dir/nume.pdf" - | grep '=') "$ROOT/tests/strings/expected-$l.txt" >"$dir/diff.out"; then
    echo "ok    strings-$l"
  else echo "FAIL  strings-$l"; sed 's/^/      /' "$dir/diff.out" "$dir/build.out" | tail -12; fail=1; fi
done
# nothing runs past the margins: no line more than 1pt too wide
# (needs the Romanian hyphenation patterns, which not every TeX Live has)
dir="$out/overflow"; cp -r "$ROOT/tests/overflow" "$dir"
if [ -z "$(kpsewhich hyph-ro.tex)" ]; then
  echo "skip  overflow (no Romanian hyphenation patterns: see texign doctor)"
elif "$ROOT/tools/texign-build" "$dir/margini.tex" >"$dir/build.out" 2>&1 \
   && ! grep -E 'Overfull .hbox \(([1-9]|[0-9]{2,})\.' "$dir/.texign/margini.log" >"$dir/over.out"; then
  echo "ok    overflow"
else
  echo "FAIL  overflow"; sed 's/^/      /' "$dir/over.out" "$dir/build.out" | tail -12; fail=1
fi
exit $fail
