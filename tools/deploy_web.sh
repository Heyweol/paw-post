#!/usr/bin/env bash
# Exports the Web build and publishes it to the gh-pages branch.
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$(pwd)"
OUT="$ROOT/build/web"
PAGES="$ROOT/build/gh-pages"

rm -rf "$OUT"
mkdir -p "$OUT"
godot --headless --export-release "Web" "$OUT/index.html"

if [ ! -d "$PAGES/.git" ] && [ ! -f "$PAGES/.git" ]; then
  git worktree prune
  if git ls-remote --exit-code --heads origin gh-pages >/dev/null 2>&1; then
    git fetch -q origin gh-pages
    git worktree add -f "$PAGES" gh-pages
  else
    git worktree add -f --detach "$PAGES"
    git -C "$PAGES" checkout -q --orphan gh-pages
  fi
fi

cd "$PAGES"
git rm -rfq --ignore-unmatch . >/dev/null
git clean -fdxq
cp -R "$OUT"/. .
touch .nojekyll
git add -A
git commit -q -m "${1:-Update web build}" || echo "No changes to publish"
git push -q origin gh-pages
echo "Published: https://heyweol.github.io/paw-post/"
