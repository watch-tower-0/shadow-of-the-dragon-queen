#!/usr/bin/env bash
# build.sh: builds the published site into dist/
#
#   bash tools/build.sh
#
# The one deploy build. Cloudflare runs it on every push to main (through
# "build" in wrangler.jsonc), and .github/workflows/deploy.yml runs it for
# GitHub Pages. It does not run _build/build.py: the pages are committed.
#
#   1. copy    every committed file the site serves. DM notes (_dm/), the page
#              builder, process files and the Worker's source stay out.
#   2. guard   stops the deploy if any of those reached dist/.
#   3. index   the player Pagefind index, at /pagefind/. Never committed.
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf dist
mkdir dist
git ls-files -z -- . \
  ':!:.git*' ':!:SITE-GUIDE.md' ':!:wrangler.jsonc' \
  ':!:_dm' ':!:_build' ':!:tools' ':!:worker' \
  | tar --null -T - -cf - | tar -xf - -C dist

for private in _dm _build tools worker SITE-GUIDE.md wrangler.jsonc .git .github; do
  if [ -e "dist/$private" ]; then
    echo "build stopped: $private must not be published" >&2
    exit 1
  fi
done

# An explicit glob: the gate, the hub, the search page, the guest pages and
# the redirect stubs are never matched.
npx -y pagefind \
  --site dist \
  --glob "{unexpected-journeys/journey-*.html,unexpected-journeys/index.html,road-so-far/*.html,quests/*.html,the-embers/*.html,dossiers/*.html,atlas/*.html,armory/*.html,war-intel/*.html}" \
  --exclude-selectors "[data-pagefind-ignore], nav, footer" \
  --verbose

echo "built: dist/ ($(find dist -type f | wc -l | tr -d ' ') files)"
