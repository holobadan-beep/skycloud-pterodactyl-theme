# SkyCloud — Pterodactyl visual theme

SkyCloud is a sky-blue / cloud-white visual theme for the Pterodactyl frontend source structure provided for this project. It styles the login/recovery screen, navigation, dashboard/server rows, common controls, tables, dialogs and admin surfaces. It does not replace application components or backend logic.

## One-command installer (Bash)

Run this on the Pterodactyl **panel server** as root. Replace the path if your panel source is not in `/var/www/pterodactyl`:

```bash
curl -fsSL https://raw.githubusercontent.com/holobadan-beep/skycloud-pterodactyl-theme/main/install.sh | sudo bash -s -- /var/www/pterodactyl
```

The installer:
- checks that the target is the supported Pterodactyl frontend source structure;
- backs up `GlobalStylesheet.ts` and any existing SkyCloud files under `/root/skycloud-backup-TIMESTAMP`;
- downloads the CSS and logo from this repository;
- adds one CSS import to `GlobalStylesheet.ts` (without duplicating it);
- runs `yarn run build:production` automatically.

To install files but skip the frontend build:

```bash
curl -fsSL https://raw.githubusercontent.com/holobadan-beep/skycloud-pterodactyl-theme/main/install.sh | sudo bash -s -- /var/www/pterodactyl --no-build
```

Then, from the panel source directory, run:

```bash
yarn run build:production
```

## Requirements and compatibility

This installer targets the source structure supplied for this project: `resources/scripts/assets/css/GlobalStylesheet.ts`, a `package.json` named `pterodactyl-panel`, Node.js 22+, Yarn, and installed `node_modules`. It is **not** a Pterodactyl v2 `theme.json`/`tokens.css` theme installer. The `theme.json` file in this repository is metadata only.

If the script reports that the source structure is unsupported, stop. Do not force the install on a different panel version. The script deliberately checks before editing.

## Rollback

Use the backup path printed by the installer. Restore the backed-up `GlobalStylesheet.ts` and any prior `skycloud.css` / logo file, then rebuild the frontend. If this was a first-time install, remove the added import and the two installed SkyCloud assets, then rebuild.

## Safety

The installer only copies CSS/SVG assets and inserts a CSS import. It does not edit PHP, database schema, routes, React component logic, authentication handlers, API endpoints, permissions, server data or Wings. Always test on a staging copy and keep a current panel backup before rebuilding.
