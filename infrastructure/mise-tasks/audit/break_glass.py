"""Every use of the break-glass of the owners becomes a work record (requirement
`everyUseOfTheBreakGlassOpensAWorkRecord`).

  break_glass.py INPUT_DIR OUTPUT_DIR [--hours N] [--run URL]

INPUT_DIR holds what the task fetched, as JSON files: `suites-<repository>.json` (the rule suites
of a repository that ended in a bypass), `audit-<action>.json` (the entries of the organization's
audit log for an action) and `pam.json` (the entries of Privileged Access Manager). A file that is
missing or is not what it should be fails the run: a question that could not be answered is never
read as "nothing happened". The record names what happened, where and when, never who or why: the
justification of a grant is read in the log of the platform. Standard library only.
"""

import argparse
import json
import re
import sys
from datetime import UTC, datetime, timedelta
from pathlib import Path

REPOSITORIES = ("cocreiamo", "cocreiamo-private")
# What the audit log says of a branch rule overridden by an administrator, and of a ruleset
# changed: a change by the pipeline's own App is the apply, not a use of the break-glass.
AUDIT_ACTIONS = (
    "protected_branch.policy_override",
    "repository_ruleset.create",
    "repository_ruleset.update",
    "repository_ruleset.destroy",
)
PIPELINE_ACTOR = "cocreiamo-infrastructure[bot]"
PAM_PREFIX = "google.cloud.privilegedaccessmanager.v1.PrivilegedAccessManager."
PAM_METHODS = {
    f"{PAM_PREFIX}CreateGrant": "a grant was requested",
    f"{PAM_PREFIX}ApproveGrant": "a grant was approved",
    f"{PAM_PREFIX}RevokeGrant": "a grant was revoked",
    "PAMActivateGrant": "a grant became active",
}
ENTITLEMENT = re.compile(r"/entitlements/([a-z][a-z0-9-]{3,62})")


def load(path):
    """The list a file holds; a missing file or another shape is a fault."""
    try:
        found = json.loads(Path(path).read_text())
    except OSError, json.JSONDecodeError:
        raise ValueError(f"{Path(path).name}: not read") from None
    if not isinstance(found, list):
        raise TypeError(f"{Path(path).name}: not a list")
    return found


def instant(text):
    """A moment from an ISO text with or without the Z."""
    return datetime.fromisoformat(str(text).replace("Z", "+00:00"))


def suite_findings(repository, suites, since):
    found = []
    for suite in suites:
        if (
            suite.get("result") != "bypass"
            and suite.get("evaluation_result") != "bypass"
        ):
            continue
        when = instant(suite["pushed_at"])
        if when >= since:
            found.append(
                {
                    "kind": "a rule was bypassed",
                    "when": when,
                    "what": f"{repository}, {suite.get('ref', 'a ref')}, suite {suite.get('id')}",
                }
            )
    return found


def audit_findings(action, entries, since):
    found = []
    for entry in entries:
        when = datetime.fromtimestamp(entry["@timestamp"] / 1000, UTC)
        if when < since:
            continue
        if (
            action != "protected_branch.policy_override"
            and entry.get("actor") == PIPELINE_ACTOR
        ):
            continue
        found.append(
            {
                "kind": "a branch rule was overridden"
                if action == "protected_branch.policy_override"
                else f"a ruleset was changed outside the pipeline ({action})",
                "when": when,
                "what": f"{entry.get('repo', 'the organization')}, entry {entry.get('_document_id', 'unnumbered')}",
            }
        )
    return found


def pam_findings(entries, since):
    found = []
    for entry in entries:
        payload = entry.get("protoPayload") or {}
        method = payload.get("methodName")
        if method not in PAM_METHODS:
            continue
        when = instant(entry["timestamp"])
        if when < since:
            continue
        name = ENTITLEMENT.search(str(payload.get("resourceName", "")))
        found.append(
            {
                "kind": PAM_METHODS[method],
                "when": when,
                "what": f"entitlement {name.group(1) if name else 'unnamed'}, entry {entry.get('insertId', 'unnumbered')}",
            }
        )
    return found


def collect(input_dir, now, hours):
    since = now - timedelta(hours=hours)
    base = Path(input_dir)
    found = []
    for repository in REPOSITORIES:
        found += suite_findings(
            repository, load(base / f"suites-{repository}.json"), since
        )
    for action in AUDIT_ACTIONS:
        found += audit_findings(action, load(base / f"audit-{action}.json"), since)
    found += pam_findings(load(base / "pam.json"), since)
    return sorted(found, key=lambda f: (f["when"], f["what"]))


def record(found, day, run):
    """The work record, or None when there is nothing to record."""
    if not found:
        return None
    lines = "\n".join(
        f"{n}. {f['when']:%Y-%m-%dT%H:%MZ}: {f['kind']}: {f['what']}."
        for n, f in enumerate(found, 1)
    )
    return f"""---
id: "{day}-the-break-glass-of-the-owners-was-used"
scope: infrastructure
title: "The break-glass of the owners was used on {day}"
type: work-item
state: open
owner: platform
author: platform / break-glass-audit (script)
created: "{day}"
priority: high
satisfies: none
satisfies-reason: "an alert of the daily check of the break-glass; it satisfies no requirement"
outcome: decision
---

# The break-glass of the owners was used on {day}

## Description

The daily check of the break-glass found these uses in the last day ({run}). Each is a way out of a block that an owner took; none is wrong in itself. The record names what happened and when, never who or why.

{lines}

## Evidence

Where each is read in full: a bypass of a rule in the rule insights of the repository (Settings, Rules, Insights); a change of a ruleset in the audit log of the organization; a grant in the Logs Explorer of the cloud organization with the filter `protoPayload.serviceName="privilegedaccessmanager.googleapis.com"`, where the owner's justification is.

## Acceptance

Done when an owner has written in the Log, for each use, one of: a drill (`docs/runbooks/break-glass.md`), a real emergency with what was repaired, or a misuse with what was done about it; and the block or the code that the use changed is back as the code declares it.

## Log

- {datetime.now(UTC):%Y-%m-%dT%H:%MZ} platform / break-glass-audit (script): opened by the daily check, {run}.
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("input_dir")
    parser.add_argument("output_dir")
    parser.add_argument("--hours", type=int, default=24)
    parser.add_argument("--run", default="a run of the daily check")
    args = parser.parse_args()
    now = datetime.now(UTC)
    try:
        found = collect(args.input_dir, now, args.hours)
    except (ValueError, TypeError, KeyError) as fault:
        print(f"break_glass: {fault!s}", file=sys.stderr)
        return 1
    day = f"{now:%Y-%m-%d}"
    text = record(found, day, args.run)
    print(f"the last {args.hours} hours hold {len(found)} uses of the break-glass")
    if text:
        out = Path(args.output_dir)
        out.mkdir(parents=True, exist_ok=True)
        (out / f"{day}-the-break-glass-of-the-owners-was-used.md").write_text(text)
    return 0


if __name__ == "__main__":
    sys.exit(main())
