# Deploying

Live at https://sortalgos.renatocervati.com, a static site on the personal VPS
(`/var/www/sortalgos`, nginx site `sortalgos`).

1. `npm ci` (first time, or after dependency changes)
2. `tools/deploy.sh` builds and uploads; `tools/deploy.sh --dry-run` only shows what would change

The script copies `static/` into `dist/` because Vite doesn't bundle the images
that `src/App.tsx` loads by URL. A plain `npm run build` leaves them out.
