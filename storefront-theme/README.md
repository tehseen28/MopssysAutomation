# Mopssys Storefront Theme (OpenCart 2.0.3)

Custom storefront theme for the Mopssys OpenCart 2.0.3 store hosted on Bluehost
shared hosting. Keeps the existing engine, admin, data, and URLs; replaces only
the storefront presentation and adds a performance pass for Core Web Vitals.

## Requirements

- Node.js 18+ (for Tailwind + esbuild locally; not needed on Bluehost)
- PHP 7.4+ locally (for `tools/webp-convert.php`)
- `lftp` (for FTPS deploy to Bluehost)

## Quick start

    npm install
    cp .env.example .env          # fill in FTP credentials
    npm run build                 # build CSS + JS into catalog/view/theme/mopssys/
    npm run deploy                # upload theme to Bluehost via FTPS

## Activating the theme on Bluehost

1. `npm run deploy` — uploads theme files to `public_html/`.
2. OpenCart admin → Extensions → Modifications → Upload `ocmod/mopssys-theme.ocmod.xml` → Refresh.
3. System → Settings → (edit store) → Store tab → Template = `mopssys` → Save.
4. **Rollback:** set Template back to `default` (instant, no file changes needed).

## Scripts

| Command               | What it does                                                          |
| --------------------- | --------------------------------------------------------------------- |
| `npm run build`       | Production CSS + JS build into `catalog/view/theme/mopssys/`.         |
| `npm run watch:css`   | Watch and rebuild CSS during development.                             |
| `npm run watch:js`    | Watch and rebuild JS during development.                              |
| `npm run webp`        | Generate `.webp` siblings for `image/catalog/**/*.{jpg,png}`.         |
| `npm run deploy`      | Build and upload via FTPS to Bluehost.                                |
| `npm run lighthouse`  | Run Lighthouse against production URLs.                               |

## Layout

    src/                 # CSS + JS source (built into catalog/view/theme/mopssys/)
    catalog/view/theme/mopssys/
        template/        # .tpl files (edited directly, not built)
        stylesheet/      # build output — gitignored
        javascript/      # build output — gitignored
    image/catalog/mopssys/   # static theme images (logo, hero, icons)
    ocmod/               # OCMod XML modifications
    tools/               # deploy / webp / lighthouse scripts

## Phase status

- **Phase 1 (this scaffold):** theme is installable but visually identical to
  the default theme. Template stubs delegate to `default/`. Confirms toolchain
  works end-to-end against Bluehost.
- **Phase 2:** header, footer, home, menu restyled (Tailwind + Alpine).
- **Phase 3:** product, category, search (image pipeline, JSON-LD parity).
- **Phase 4:** checkout, cart, account.
- **Phase 5:** `.htaccess` caching, critical CSS, font preload, Search Console pass.
