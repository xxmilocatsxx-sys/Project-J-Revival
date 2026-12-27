-- Project J database foundation
-- SQLite / Cloudflare D1 compatible. Not connected to a live database yet.
-- D1 enforces foreign-key constraints; migration omits connection-local PRAGMA.
CREATE TABLE IF NOT EXISTS users (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 username TEXT NOT NULL COLLATE NOCASE UNIQUE,
 password_hash TEXT NOT NULL,
 role TEXT NOT NULL DEFAULT 'player' CHECK(role IN ('player','moderator','admin')),
 account_status TEXT NOT NULL DEFAULT 'active' CHECK(account_status IN ('active','suspended','terminated')),
 created_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now')),
 updated_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE TABLE IF NOT EXISTS profiles (
 user_id INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
 display_name TEXT,
 description TEXT NOT NULL DEFAULT '',
 avatar_asset_id INTEGER,
 is_private INTEGER NOT NULL DEFAULT 0 CHECK(is_private IN (0,1)),
 updated_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE TABLE IF NOT EXISTS sessions (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 token_hash TEXT NOT NULL UNIQUE,
 expires_at TEXT NOT NULL,
 created_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now')),
 revoked_at TEXT
);
CREATE INDEX IF NOT EXISTS idx_sessions_user ON sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_sessions_expiry ON sessions(expires_at);
CREATE TABLE IF NOT EXISTS follows (
 follower_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 followed_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 created_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now')),
 PRIMARY KEY(follower_id,followed_id),
 CHECK(follower_id <> followed_id)
);
CREATE INDEX IF NOT EXISTS idx_follows_followed ON follows(followed_id);
CREATE TABLE IF NOT EXISTS friendships (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 requester_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 addressee_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','accepted','declined','cancelled')),
 created_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now')),
 updated_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now')),
 CHECK(requester_id <> addressee_id),
 UNIQUE(requester_id,addressee_id)
);
CREATE INDEX IF NOT EXISTS idx_friendships_addressee ON friendships(addressee_id,status);
CREATE TABLE IF NOT EXISTS catalog_items (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 creator_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
 name TEXT NOT NULL,
 description TEXT NOT NULL DEFAULT '',
 item_type TEXT NOT NULL CHECK(item_type IN ('hat','face','shirt','pants','accessory','body_part')),
 asset_path TEXT,
 price INTEGER NOT NULL DEFAULT 0 CHECK(price >= 0),
 status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','review','published','rejected','archived')),
 license_note TEXT NOT NULL DEFAULT '',
 created_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE INDEX IF NOT EXISTS idx_catalog_status_type ON catalog_items(status,item_type);
CREATE TABLE IF NOT EXISTS inventory_items (
 user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 item_id INTEGER NOT NULL REFERENCES catalog_items(id) ON DELETE RESTRICT,
 acquired_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now')),
 source TEXT NOT NULL DEFAULT 'grant' CHECK(source IN ('grant','purchase','creator_reward')),
 PRIMARY KEY(user_id,item_id)
);
CREATE TABLE IF NOT EXISTS avatar_outfits (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 name TEXT NOT NULL DEFAULT 'My Outfit',
 body_asset_id INTEGER,
 face_asset_id INTEGER,
 created_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now')),
 updated_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE TABLE IF NOT EXISTS avatar_outfit_items (
 outfit_id INTEGER NOT NULL REFERENCES avatar_outfits(id) ON DELETE CASCADE,
 item_id INTEGER NOT NULL REFERENCES catalog_items(id) ON DELETE RESTRICT,
 PRIMARY KEY(outfit_id,item_id)
);
CREATE TABLE IF NOT EXISTS wallets (
 user_id INTEGER PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
 balance INTEGER NOT NULL DEFAULT 0 CHECK(balance >= 0),
 updated_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE TABLE IF NOT EXISTS wallet_transactions (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
 amount INTEGER NOT NULL CHECK(amount <> 0),
 reason TEXT NOT NULL,
 reference_type TEXT,
 reference_id INTEGER,
 created_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE INDEX IF NOT EXISTS idx_wallet_transactions_user ON wallet_transactions(user_id,id);
CREATE TABLE IF NOT EXISTS experiences (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 creator_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
 name TEXT NOT NULL,
 description TEXT NOT NULL DEFAULT '',
 thumbnail_path TEXT,
 visibility TEXT NOT NULL DEFAULT 'private' CHECK(visibility IN ('private','public','unlisted')),
 status TEXT NOT NULL DEFAULT 'draft' CHECK(status IN ('draft','review','published','rejected','archived')),
 created_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now')),
 updated_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE INDEX IF NOT EXISTS idx_experiences_discovery ON experiences(status,visibility);
CREATE TABLE IF NOT EXISTS badges (
 id INTEGER PRIMARY KEY AUTOINCREMENT,
 name TEXT NOT NULL UNIQUE,
 description TEXT NOT NULL DEFAULT '',
 icon_path TEXT,
 created_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE TABLE IF NOT EXISTS user_badges (
 user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
 badge_id INTEGER NOT NULL REFERENCES badges(id) ON DELETE CASCADE,
 awarded_at TEXT NOT NULL DEFAULT(strftime('%Y-%m-%dT%H:%M:%fZ','now')),
 awarded_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
 PRIMARY KEY(user_id,badge_id)
);

-- Wallet changes and ledger inserts must run together in a server-side transaction.
-- Never trust client-provided prices, balances, roles, or ownership.
