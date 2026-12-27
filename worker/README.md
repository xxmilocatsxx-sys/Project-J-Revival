# Project J API Worker

This folder contains the first Cloudflare Worker API layer for Project J.

## Included public endpoints

- `GET /api/health` — checks that the D1 binding responds.
- `GET /api/catalog` — lists published catalog items (up to 50).
- `GET /api/catalog?type=hat` — filters by an allowed item type.
- `GET /api/experiences` — lists public, published experiences.
- `GET /api/users/:id` — returns public profile fields and follower/following counts.

All SQL values are bound through D1 prepared statements. Private profiles omit their description and avatar asset ID. Only active accounts are returned.

## Not implemented yet

Registration, login, logout, session cookies, profile editing, following, inventory, purchases, uploads, moderation, and game runtime routes are deliberately not exposed. Do not collect real passwords or payment information through the current frontend preview.

## Configure Cloudflare

1. Create a D1 database named `project-j`.
2. From the `worker/` directory, apply the checked-in migration with `wrangler d1 migrations apply project-j --remote`. The migration is in `worker/migrations/` and is configured in `wrangler.toml`.
3. Replace the placeholder `database_id` in `wrangler.toml` with the D1 database ID.
4. Set `ALLOWED_ORIGIN` to the exact frontend origin if the frontend is hosted on a different domain. Do not use `*`.
5. Deploy this Worker only after the binding and origin are configured.

The repository does not contain a real database ID, account credentials, or deployment secrets. This Worker is committed source code; it is not deployed or connected to a live D1 database yet.
