# Project J

A community-built virtual worlds platform prototype inspired by the 2020–2022 era of online social game websites.

## Current build

The first responsive homepage prototype is live in this repository:
- **Discover page** with featured experience cards
- **Search and category filters** that work in the browser
- **Marketplace and creator-tool preview dialogs**
- **Login and sign-up preview dialogs** (no account data is collected)
- **Responsive desktop and mobile layouts**, including mobile bottom navigation

## Run locally

Open `index.html` in a modern browser. The page uses Google Fonts for Inter; it has system-font fallbacks.

## Database foundation

- `database/schema.sql` defines SQLite / Cloudflare D1 tables for accounts, profiles, sessions, social connections, inventory, avatar outfits, wallets, experiences, and badges.
- `database/README.md` documents security rules and the planned API routes.
- The schema is committed but is not yet applied to a live database or connected to a backend.

## Planned milestones

1. Backend foundation and database
2. Accounts, sessions, profiles, and social features
3. Avatar editor, original rigs, inventory, and catalog
4. Virtual currency and item transactions
5. Experience discovery and game runtime integration
6. Badges, moderation, and administration

## Important scope note

This repository currently contains an original front-end prototype. It is **not yet a complete revival platform** and does not include Roblox services, Roblox client code, game servers, avatar rigs, or a ready-made avatar-item catalog. Those systems must be implemented or integrated separately, using assets and software that we have permission to use.

MercuryCore is being evaluated as a possible backend foundation; it has not yet been imported or connected to this repository.

## New pages added

- [Avatar editor preview](avatar.html) — body, clothing, accessory and face category tabs with a placeholder character.
- [Marketplace preview](catalog.html) — searchable and filterable sample item cards.
- [Player profile preview](profile.html) — sample player identity, profile tabs, stats and follow-button placeholder.
- `features.css` and `features.js` — shared styling and browser-side demo interactions for these pages.

These pages are interface prototypes. They do not yet load 3D rigs or real avatar assets, save outfits, manage ownership, or process purchases. The sample item names, icons and prices are demonstration data only.

## Next implementation step

Inspect and select a legal backend foundation, then define the account, profile, inventory, catalog and experience data contracts before connecting any real asset archive.

## API Worker foundation

- `worker/src/index.js` contains read-only Cloudflare Worker routes for API health, published catalog items, public experiences, and public player profiles.
- `worker/wrangler.toml` is a D1 binding template; its database ID is intentionally a placeholder.
- `worker/migrations/0001_initial_schema.sql` is the initial D1 migration, configured through the Worker migrations directory.
- `worker/README.md` explains setup and the current API limits.
- The Worker source is committed but is **not deployed** and has **not** been connected to a live D1 database. Authentication and write routes are not enabled.
