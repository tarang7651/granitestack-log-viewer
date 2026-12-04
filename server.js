const http = require("node:http");
const { URL } = require("node:url");
const { fetchLogs } = require("./lib/logs.js");

const PORT = Number(process.env.PORT || 8787);

const server = http.createServer(async (req, res) => {
  const cors = {
    "Access-Control-Allow-Origin": "*",
    "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
    "Access-Control-Allow-Headers": "Content-Type"
  };
  if (req.method === "OPTIONS") {
    res.writeHead(204, cors); return res.end();
  }

  const url = new URL(req.url, `http://localhost:${PORT}`);
  if (url.pathname === "/api/stop" && req.method === "POST") {
    const remote = req.socket.remoteAddress || "";
    if (!["127.0.0.1", "::1", "::ffff:127.0.0.1"].includes(remote)) {
      res.writeHead(403, { ...cors, "Content-Type": "application/json" });
      return res.end(JSON.stringify({ error: "Local requests only." }));
    }
    res.writeHead(200, { ...cors, "Content-Type": "application/json" });
    res.end(JSON.stringify({ ok: true }));
    setTimeout(() => server.close(() => process.exit(0)), 150);
    return;
  }

  if (url.pathname === "/api/logs" && req.method === "POST") {
    let body = "";
    req.on("data", chunk => { body += chunk; if (body.length > 1_000_000) req.destroy(); });
    req.on("end", async () => {
      const response = await fetchLogs(body);
      res.writeHead(response.status, { ...cors, ...Object.fromEntries(response.headers) });
      res.end(await response.text());
    });
    return;
  }

  if (url.pathname === "/") {
    res.writeHead(200, { "Content-Type": "text/html; charset=utf-8" });
    return res.end(require("node:fs").readFileSync(require("node:path").join(__dirname, "public", "index.html")));
  }
  res.writeHead(404, { "Content-Type": "text/plain" }); res.end("Not found");
});

server.listen(PORT, "127.0.0.1", () => {
  console.log(`GraniteStack Log Viewer running at http://127.0.0.1:${PORT}`);
});
