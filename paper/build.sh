#!/bin/sh
# Build paper.pdf with LuaLaTeX through latexmk. Run from anywhere.
set -e
cd "$(dirname "$0")"
commit=$(git rev-parse --short HEAD 2>/dev/null || echo unknown)
git diff --quiet HEAD -- . ':!paper.pdf' ../nodes ../dictionary.tex 2>/dev/null || commit="$commit+"
printf '\\def\\ps@commit{%s}\\def\\ps@leancheck{2 Dec 2026, e001bf4}\n' "$commit" > build-info.tex
latexmk -lualatex -interaction=nonstopmode -halt-on-error paper.tex
