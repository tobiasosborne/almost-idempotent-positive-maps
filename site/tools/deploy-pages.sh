#!/bin/sh
# site/tools/deploy-pages.sh: publish the built page to GitHub Pages.
#
#   node site/tools/stage-also.mjs                 the paper and the film beside the page
#   (cd site/print && node build.mjs --release)    the edition in its five covers, and the site
#   site/tools/deploy-pages.sh                     site/web/build → branch gh-pages of origin
#
# The branch gh-pages holds nothing but the built site, as one commit that is replaced on every
# deploy; GitHub Pages serves it at https://tobiasosborne.github.io/almost-idempotent-positive-maps/.
# The page addresses its files relatively (vite.config.ts, paths.relative), so it needs no base
# path. The copy is made in a new temporary folder, which is left behind.
set -e
cd "$(dirname "$0")/../.."
BUILD=site/web/build
[ -f "$BUILD/index.html" ] || { echo "deploy-pages: no site in $BUILD; build it first" >&2; exit 1; }
[ -f "$BUILD/edition/edition.json" ] || echo "deploy-pages: the build offers no PDF edition (site/print/build.mjs --release)" >&2
[ -f "$BUILD/also/also.json" ] || echo "deploy-pages: the build offers neither paper nor film (site/tools/stage-also.mjs)" >&2
origin=$(git remote get-url origin)
commit=$(git rev-parse --short HEAD)
built=$(sed -n 's/.*"commit": *"\([0-9a-f]*\)".*/\1/p' site/web/src/lib/slug.json | head -1)
tmp=$(mktemp -d)
cp -R "$BUILD"/. "$tmp"/
# no Jekyll: it would drop the folder _app
: > "$tmp/.nojekyll"
cd "$tmp"
git init -q -b gh-pages
git add -A
git commit -q -m "the page as built from ${built:-$commit}"
git push -q -f "$origin" gh-pages
echo "deploy-pages: pushed $(git rev-parse --short HEAD) to gh-pages (site built from ${built:-$commit}); copy left in $tmp"
