# Project J database foundation

The SQL in schema.sql defines the first relational data model for Project J and targets SQLite / Cloudflare D1.

## Included systems
- Users and profiles
- Hashed-token sessions
- Follows and friend requests
- Catalog items and player inventory
- Saved avatar outfits
- Wallets and transaction ledger
- Experiences and discovery visibility
- Badges and badge awards

## Security rules
1. Hash passwords on the server with a modern password-hashing algorithm. Never store plaintext passwords.
2. Generate random session tokens on the server; store only a cryptographic hash of each token.
3. Validate sessions on the server and expire or revoke them.
4. Enforce permissions and account status on every protected endpoint. Never trust a role or user ID supplied by the browser.
5. Perform wallet changes and ledger inserts in one database transaction. Never let the browser set balances or prices.
6. Validate asset file types, sizes, ownership, and licenses before publishing.
7. Use parameterized SQL statements.
8. Add rate limits and abuse protections to registration, login, follows, and friend requests.
9. Keep private account data out of public profile responses.

## Apply later
This is a schema definition in the repository, not a live database. When a D1 database is provisioned, review the schema, apply it as a migration, configure the Worker binding, and implement authenticated API routes.

## Initial API plan
- POST /api/auth/register
- POST /api/auth/login
- POST /api/auth/logout
- GET /api/users/:id
- PATCH /api/users/me/profile
- POST /api/users/:id/follow
- DELETE /api/users/:id/follow
- POST /api/users/:id/friend-request
- GET /api/users/me/inventory
- GET /api/catalog
- GET /api/experiences
