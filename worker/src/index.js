/**
 * Project J API — Cloudflare Worker + D1
 *
 * Public read-only endpoints for the first backend milestone.
 * Authentication and write routes are intentionally not enabled yet.
 */
const JSON_HEADERS = {
  "content-type": "application/json; charset=utf-8",
  "cache-control": "no-store"
};

function json(data, status = 200, extraHeaders = {}) {
  return new Response(JSON.stringify(data), {
    status,
    headers: { ...JSON_HEADERS, ...extraHeaders }
  });
}

function corsHeaders(request, env) {
  const origin = request.headers.get("Origin");
  const allowed = env.ALLOWED_ORIGIN;
  const headers = { "vary": "Origin" };

  // Same-origin requests do not need CORS headers.
  if (!origin) return headers;
  if (!allowed || origin !== allowed) return null;

  headers["access-control-allow-origin"] = allowed;
  headers["access-control-allow-methods"] = "GET, OPTIONS";
  headers["access-control-allow-headers"] = "content-type";
  headers["access-control-max-age"] = "86400";
  return headers;
}

function safeError(message, status) {
  return json({ error: message }, status);
}

async function handleRequest(request, env) {
  const url = new URL(request.url);
  const cors = corsHeaders(request, env);

  if (!cors) return safeError("Origin not allowed.", 403);

  if (request.method === "OPTIONS") {
    return new Response(null, { status: 204, headers: cors });
  }

  if (request.method !== "GET") {
    return json({ error: "Method not allowed." }, 405, {
      ...cors,
      allow: "GET, OPTIONS"
    });
  }

  if (!env.DB) {
    return json({ error: "Database binding is not configured." }, 503, cors);
  }

  try {
    if (url.pathname === "/api/health") {
      await env.DB.prepare("SELECT 1 AS ok").first();
      return json({ name: "Project J API", status: "online", database: "connected" }, 200, cors);
    }

    if (url.pathname === "/api/catalog") {
      const type = url.searchParams.get("type");
      const allowedTypes = new Set(["hat", "face", "shirt", "pants", "accessory", "body_part"]);
      let statement;

      if (type && allowedTypes.has(type)) {
        statement = env.DB.prepare(
          "SELECT id, name, description, item_type, price, creator_id FROM catalog_items WHERE status = 'published' AND item_type = ? ORDER BY id DESC LIMIT 50"
        ).bind(type);
      } else if (type) {
        return json({ error: "Invalid catalog type." }, 400, cors);
      } else {
        statement = env.DB.prepare(
          "SELECT id, name, description, item_type, price, creator_id FROM catalog_items WHERE status = 'published' ORDER BY id DESC LIMIT 50"
        );
      }

      const result = await statement.all();
      return json({ items: result.results || [] }, 200, cors);
    }

    if (url.pathname === "/api/experiences") {
      const result = await env.DB.prepare(
        "SELECT id, creator_id, name, description, thumbnail_path FROM experiences WHERE status = 'published' AND visibility = 'public' ORDER BY id DESC LIMIT 50"
      ).all();
      return json({ experiences: result.results || [] }, 200, cors);
    }

    const userMatch = url.pathname.match(/^\/api\/users\/(\d+)$/);
    if (userMatch) {
      const userId = Number(userMatch[1]);
      if (!Number.isSafeInteger(userId) || userId < 1) {
        return json({ error: "Invalid user ID." }, 400, cors);
      }

      const profile = await env.DB.prepare(
        `SELECT u.id, u.username, u.created_at,
          p.display_name, p.description, p.avatar_asset_id, p.is_private,
          (SELECT COUNT(*) FROM follows f WHERE f.followed_id = u.id) AS followers_count,
          (SELECT COUNT(*) FROM follows f WHERE f.follower_id = u.id) AS following_count
        FROM users u
        LEFT JOIN profiles p ON p.user_id = u.id
        WHERE u.id = ? AND u.account_status = 'active'`
      ).bind(userId).first();

      if (!profile) return json({ error: "User not found." }, 404, cors);
      if (profile.is_private) {
        delete profile.description;
        delete profile.avatar_asset_id;
      }
      delete profile.is_private;
      return json({ user: profile }, 200, cors);
    }

    return json({ error: "Not found." }, 404, cors);
  } catch {
    return json({ error: "The API could not complete this request." }, 500, cors);
  }
}

export default {
  fetch(request, env) {
    return handleRequest(request, env);
  }
};
