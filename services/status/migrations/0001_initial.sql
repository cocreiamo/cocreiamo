-- What the monitor keeps. One row per check is never written: only a change
-- of state, one row per run of the schedule, and the configuration of each
-- site, so that the rows grow with incidents, not with time.

-- How each site is watched, as its last publication said.
CREATE TABLE configs (
    host TEXT PRIMARY KEY,
    name TEXT,
    paths TEXT NOT NULL,       -- JSON array of paths, each starting with "/"
    expect INTEGER NOT NULL,
    updated_at INTEGER NOT NULL
);

-- The state of each watched address now, and since when.
CREATE TABLE state (
    host TEXT NOT NULL,
    path TEXT NOT NULL,
    up INTEGER NOT NULL,
    since INTEGER NOT NULL,
    PRIMARY KEY (host, path)
);

-- Every change of state: the history the page computes uptime from.
CREATE TABLE events (
    host TEXT NOT NULL,
    path TEXT NOT NULL,
    up INTEGER NOT NULL,
    at INTEGER NOT NULL,
    status_code INTEGER,
    reason TEXT
);
CREATE INDEX events_by_host ON events (host, at);

-- When the schedule last ran.
CREATE TABLE runs (
    at INTEGER NOT NULL
);
