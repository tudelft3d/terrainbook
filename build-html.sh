#!/bin/sh
# Builds the HTML version of the book (one page per chapter, for the website)
# in docs/book/. Requires Typst >= 0.15 (HTML and bundle export are experimental).
set -e
cd "$(dirname "$0")"

# the PDF figures of the chapters
figs() { find . -path ./docs -prune -o -name '*.pdf' -path '*/figs/*' "$@"; }

# PDF figures that would be huge as SVG are rendered as PNG: those that embed
# raster images, and the large ones (eg many small vector shapes); the other
# ones (small, pure vector) are rendered as SVG
png_pdfs=$( {
  figs -print0 | xargs -0 grep -laE '/Subtype[[:space:]]*/Image'
  figs -size +100k -print
} | sed 's|^\./||' | sort -u | paste -sd, -)

# Typst does not remove the files of a previous build
rm -rf docs/book
typst compile --features html,bundle --format bundle \
  --input html=true --input png-pdfs="$png_pdfs" --ppi 192 \
  --font-path fonts terrainbook-html.typ docs/book
