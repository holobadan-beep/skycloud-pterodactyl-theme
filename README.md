# SkyCloud — Pterodactyl visual theme

A light, sky-blue and cloud-white visual skin for the Pterodactyl Panel frontend source supplied for this project. It restyles the login/recovery screens, navigation, dashboard/server rows, common form controls, tables, dialogs and admin surfaces while leaving application components and API logic intact.

## Compatibility

This package targets the supplied Pterodactyl frontend source structure (React 16, styled-components, twin.macro and Tailwind utility classes). It is **not** a Pterodactyl v2 `theme.json`/`tokens.css` drop-in theme. A CSS import and frontend rebuild are required. Confirm the installed panel has the same frontend structure before applying it.

## Installation

1. Back up the panel and its current frontend assets. Prefer testing on a staging copy first.
2. Copy `skycloud.css` to `resources/scripts/assets/css/skycloud.css`.
3. Copy `assets/skycloud-mark.svg` to `public/assets/skycloud/skycloud-mark.svg` (create the directory if needed).
4. Open `resources/scripts/assets/css/GlobalStylesheet.ts` and add this import with the other imports:

   ```ts
   import './skycloud.css';
   ```

5. Rebuild the frontend using the build procedure documented for your exact installed Pterodactyl version. Do not replace backend files or alter authentication/API components.
6. Clear browser cache and verify login, password recovery, dashboard, console, files, databases, schedules, backups, account settings and admin pages.

## Safety notes

- The stylesheet and SVG do not change React handlers, routes, API requests, permissions, authentication or server operations.
- The login logo is visually swapped using a CSS `content` override on the existing Pterodactyl logo image. The original login form and its Formik/reCAPTCHA flow remain untouched.
- The login-specific layout uses the modern CSS `:has()` selector. Older browsers may retain the original login layout while still receiving global styling.
- This is a visual override, not a guarantee that every third-party addon or custom admin page has bespoke styling.
- Test on staging first. Never overwrite the panel source with a full upstream archive just to apply a theme.

## Rollback

Remove `import './skycloud.css';`, delete the copied CSS and SVG files, then rebuild the frontend. No database migration is involved.

## Files

- `skycloud.css` — visual overrides
- `assets/skycloud-mark.svg` — custom SkyCloud login mark
- `assets/favicon.svg` — SVG brand asset for optional favicon integration
- `patches/GlobalStylesheet.import.patch` — minimal import patch
