import { fetchLogs } from "../lib/logs.js";

export async function POST(request) {
  return fetchLogs(await request.text());
}
