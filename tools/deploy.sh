#!/usr/bin/env bash
# Build the site and upload it to https://sortalgos.renatocervati.com
#
#   tools/deploy.sh             deploy
#   tools/deploy.sh --dry-run   build, then show what would change
#
# Needs rsync and a "vps" host in ~/.ssh/config. Run "npm ci" first.
set -euo pipefail

HOST=vps
DEST=/var/www/sortalgos/
URL=https://sortalgos.renatocervati.com/

dry_run=()
case "${1-}" in
  "") ;;
  --dry-run) dry_run=(--dry-run) ;;
  *) echo "Usage: tools/deploy.sh [--dry-run]" >&2; exit 2 ;;
esac

cd "$(dirname "${BASH_SOURCE[0]}")/.."

npm run build

# App.tsx and the og:image tag use /static/images/ URLs, which Vite doesn't bundle.
cp -r static dist/

# --checksum: compare contents, since every build rewrites all files.
# --delete-delay: remove old files only after the new ones are in place.
rsync -rtz --checksum --delay-updates --delete-delay --chmod=D755,F644 \
  --exclude=.DS_Store --itemize-changes "${dry_run[@]}" dist/ "$HOST:$DEST"

if [[ ${#dry_run[@]} -gt 0 ]]; then
  echo "Dry run: nothing was uploaded."
  exit 0
fi

curl -fsS --max-time 20 "$URL" | cmp - dist/index.html
echo "Live: $URL"
