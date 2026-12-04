# GraniteStack Log Viewer

## Start without command windows
1. Extract the ZIP.
2. Double-click **Start Log Viewer.vbs** (not `index.html` and not the `.bat` file).
3. The launcher starts Node.js invisibly and opens the viewer in your default browser.
4. To stop the background server, double-click **Stop Log Viewer.vbs**.

The launcher reuses the viewer if it is already running. The HTML file cannot start its own server because browsers restrict local file access to local API endpoints.

## Requirements
- Node.js 18 or newer (uses built-in `fetch`; no npm dependencies)

## Features
- One-click fetch using the default pool, project, and log group.
- The viewer defaults to the last 4 hours and 1,000 events. Time ranges extend through 24 hours, and the server requests up to 2,000 events.
- Set the polling interval in seconds, then select **Apply**. Turn on **Auto Poll** to refresh immediately and continue at the applied interval. The default interval is 10 seconds.
- Choose **Light** or **Dark** in the header. The theme and applied polling interval are remembered in the browser.
- UTC / IST display timezone toggle.
- Search message and stream names; filter errors and successful HTTP responses.
- Skip `/health` by default or show all logs, including `/health`.
- Newest/oldest sorting, expandable raw event details, and filtered JSON export.
- Displays elapsed time for each completed API request; upstream request timeout is 60 seconds.

## Security
Enter a GraniteStack bearer token in the viewer's connection settings. The viewer does not save it to browser storage.

## Vercel
Vercel serves the viewer from `public/` and runs the log proxy at `/api/logs`. Sign in with a Vercel account that has project access, enter your GraniteStack bearer token, and select **Fetch logs**.

## Timestamp handling
The viewer displays timestamps in UTC or IST (UTC+05:30). It treats timestamps without an explicit timezone as UTC, matching the sample event values.
"# granitestack-log-viewer" 
