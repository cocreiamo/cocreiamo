// The status page of one site, written on the server: no script, no asset
// from elsewhere. The colours of a day follow the thresholds of
// UptimeFlare's status page (99.9, 99 and 95 percent).

/** @typedef {import("./types").Status} Status */

/** @param {unknown} text */
const escape = (text) =>
    String(text).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c] ?? c);

/** @param {number | null} seconds */
function time(seconds) {
    if (seconds === null) return "never";
    const iso = new Date(seconds * 1000).toISOString();
    return `<time datetime="${iso}">${iso.slice(0, 16).replace("T", " ")} UTC</time>`;
}

/** @param {number} seconds */
function duration(seconds) {
    const minutes = Math.round(seconds / 60);
    if (minutes < 60) return `${minutes} min`;
    const hours = Math.floor(minutes / 60);
    return minutes % 60 ? `${hours} h ${minutes % 60} min` : `${hours} h`;
}

/** @param {number | null} percent */
export function level(percent) {
    if (percent === null) return "none";
    if (percent >= 99.9) return "good";
    if (percent >= 99) return "fair";
    if (percent >= 95) return "poor";
    return "bad";
}

const HEADLINE = {
    up: "All addresses are up",
    partial: "Some addresses are down",
    down: "The site is down",
    unknown: "Not checked yet",
    stale: "The checks have stopped: the state of the site is not known",
};

/** @param {boolean | null} up @param {boolean} stale */
const stateWord = (up, stale) => (up === null ? (stale ? "not checked" : "not checked yet") : up ? "up" : "down");

/** @param {Status} status */
export function render(status) {
    const rows = status.paths
        .map((entry) => {
            const known = entry.days.filter((day) => day.percent !== null);
            const average = known.length ? known.reduce((sum, day) => sum + /** @type {number} */ (day.percent), 0) / known.length : null;
            const bars = entry.days
                .map((day) => {
                    const label = `${day.day}: ${day.percent === null ? "no data" : `${day.percent.toFixed(2)}%`}${day.down ? `, down ${duration(day.down)}` : ""}`;
                    return `<li class="${level(day.percent)}" title="${escape(label)}"><span class="hidden">${escape(label)}</span></li>`;
                })
                .join("");
            return `<section class="address">
<h2><span class="dot ${entry.up === null ? "none" : entry.up ? "good" : "bad"}" aria-hidden="true"></span>${escape(entry.path)} <span class="state">${stateWord(entry.up, status.overall === "stale")}${entry.since !== null ? ` since ${time(entry.since)}` : ""}</span></h2>
<p class="average">${average === null ? "No data yet" : `${average.toFixed(2)}% over the last ${entry.days.length} days`}</p>
<ol class="bars" aria-label="Uptime of each of the last ${entry.days.length} days, oldest first">${bars}</ol>
</section>`;
        })
        .join("\n");
    const incidents = status.incidents.length
        ? `<ul class="incidents">${status.incidents
              .map(
                  (incident) =>
                      `<li><strong>${escape(incident.path)}</strong> down from ${time(incident.start)} ${incident.end === null ? "and still down" : `to ${time(incident.end)} (${duration(incident.end - incident.start)})`}${incident.reason ? `: ${escape(incident.reason)}` : ""}</li>`,
              )
              .join("")}</ul>`
        : "<p>No incidents in the last 90 days.</p>";
    return `<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light dark">
<title>Status of ${escape(status.name)}</title>
<link rel="stylesheet" href="/style.css">
</head>
<body>
<main>
<header>
<h1>Status of ${escape(status.name)}</h1>
<p class="overall ${status.overall}" role="status">${HEADLINE[status.overall]}</p>
<p class="checked">Last checked: ${time(status.checkedAt)}</p>
</header>
${rows}
<section>
<h2>Recent incidents</h2>
${incidents}
</section>
</main>
<footer><a href="/status.json">Data as JSON</a></footer>
</body>
</html>
`;
}

export const STYLE = `:root{--bg:#fff;--fg:#1f2328;--muted:#59636e;--card:#f6f8fa;--good:#1a7f37;--fair:#7fd99a;--poor:#bf8700;--bad:#cf222e;--none:#afb8c1}
@media (prefers-color-scheme:dark){:root{--bg:#0d1117;--fg:#e6edf3;--muted:#9198a1;--card:#161b22;--good:#3fb950;--fair:#2ea043;--poor:#d29922;--bad:#f85149;--none:#3d444d}}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--fg);font:16px/1.5 system-ui,sans-serif}
main{max-width:52rem;margin:0 auto;padding:2rem 1rem}footer{max-width:52rem;margin:0 auto;padding:0 1rem 2rem;color:var(--muted)}
a{color:inherit}h1{font-size:1.6rem;margin:0 0 .5rem}h2{font-size:1.05rem;margin:0 0 .25rem}
.overall{font-weight:600;padding:.75rem 1rem;border-radius:.5rem;background:var(--card);border-left:.4rem solid var(--none)}
.overall.up{border-color:var(--good)}.overall.partial{border-color:var(--poor)}.overall.down{border-color:var(--bad)}.overall.stale{border-color:var(--poor)}
.checked,.average,.state{color:var(--muted);font-weight:400}.address{margin:1.5rem 0}
.dot{display:inline-block;width:.7rem;height:.7rem;border-radius:50%;margin-right:.5rem;background:var(--none)}
.bars{display:flex;gap:2px;list-style:none;margin:.25rem 0 0;padding:0}.bars li{flex:1;height:1.75rem;border-radius:2px;background:var(--none)}
.good{background:var(--good)!important}.fair{background:var(--fair)!important}.poor{background:var(--poor)!important}.bad{background:var(--bad)!important}.none{background:var(--none)}
.hidden{position:absolute;width:1px;height:1px;overflow:hidden;clip:rect(0 0 0 0);white-space:nowrap}
.incidents{padding-left:1.2rem}
`;
