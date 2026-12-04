const UPSTREAM = "https://ryze.granitestack.io/metrics/";
const NO_STORE = { "Cache-Control": "no-store" };

function errorResponse(status, error) {
  return new Response(JSON.stringify({ error }), {
    status,
    headers: { ...NO_STORE, "Content-Type": "application/json" }
  });
}

async function fetchLogs(body) {
  if (body.length > 1_000_000) return errorResponse(413, "The logs request is too large.");

  let input;
  try {
    input = JSON.parse(body || "{}");
  } catch {
    return errorResponse(400, "The logs request must contain valid JSON.");
  }
  if (!input || typeof input !== "object" || Array.isArray(input)) {
    return errorResponse(400, "The logs request must contain a JSON object.");
  }

  const token = String(input.token || "").trim();
  if (!token) return errorResponse(400, "Enter your Bearer token in the UI.");

  const params = new URLSearchParams({
    pool_id: String(input.pool_id || "gpool900acf"),
    project_pk: String(input.project_pk || "1885"),
    metric: "LogStream",
    log_group: String(input.log_group || "/ecs/gpool900acf-thredd"),
    page_size: String(Math.min(2000, Math.max(1, Number(input.page_size) || 250))),
    timePeriod: String(input.timePeriod || "60m")
  });

  try {
    const upstream = await fetch(`${UPSTREAM}?${params}`, {
      headers: { accept: "application/json", authorization: `Bearer ${token}` },
      signal: AbortSignal.timeout(60000)
    });
    const text = upstream.body ? await upstream.text() : null;
    return new Response(text, {
      status: upstream.status,
      headers: {
        ...NO_STORE,
        "Content-Type": "application/json",
        "X-Content-Type-Options": "nosniff"
      }
    });
  } catch (error) {
    return errorResponse(502, error.name === "TimeoutError"
      ? "The logs API took longer than 60 seconds. Try a shorter time range or fewer events."
      : "Could not reach the GraniteStack logs API.");
  }
}

module.exports = { fetchLogs };
