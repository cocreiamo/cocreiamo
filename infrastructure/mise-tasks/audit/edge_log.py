"""The audit log of the account of the edge platform, read through its API (requirement
`edgeAuditLogIsReadDailyThroughTheApi`).

  edge_log.py OUTPUT_FILE [--hours N]

The token is `CLOUDFLARE_API_TOKEN`, the one of the pipeline that only reads; it is never printed. The
entries name people and addresses, so they go only to OUTPUT_FILE, which the task encrypts; what is
printed is the number of entries of each kind of action. Standard library only.
"""

import argparse
import json
import os
import sys
import urllib.error
import urllib.request
from collections import Counter
from datetime import UTC, datetime, timedelta

API = "https://api.cloudflare.com/client/v4"
PER_PAGE = 1000
MAX_PAGES = 50


def result_of(answer):
    """The result of an answer of the API, or a refusal that names no value."""
    if not isinstance(answer, dict) or answer.get("success") is not True:
        raise ValueError("the platform refused the call")
    return answer.get("result")


def entries_of(answer):
    result = result_of(answer)
    if not isinstance(result, list):
        raise TypeError("the audit log is not a list")
    return result


def summary(entries):
    """The number of entries of each kind of action, which holds no name and no address."""
    kinds = Counter(
        str((entry.get("action") or {}).get("type", "unknown"))
        if isinstance(entry, dict)
        else "unknown"
        for entry in entries
    )
    return dict(sorted(kinds.items()))


def call(token, path):
    request = urllib.request.Request(
        f"{API}{path}", headers={"Authorization": f"Bearer {token}"}
    )
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return json.load(response)
    except urllib.error.URLError, json.JSONDecodeError:
        raise ValueError(f"GET {path.split('?')[0]}: no answer") from None


def read(token, hours, now):
    accounts = result_of(call(token, "/accounts"))
    account = accounts[0]["id"]
    since = (now - timedelta(hours=hours)).strftime("%Y-%m-%dT%H:%M:%SZ")
    found = []
    for page in range(1, MAX_PAGES + 1):
        answer = call(
            token,
            f"/accounts/{account}/audit_logs?since={since}&per_page={PER_PAGE}&page={page}",
        )
        batch = entries_of(answer)
        found += batch
        if len(batch) < PER_PAGE:
            return found
    raise ValueError("the audit log of the day holds more pages than the limit")


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("output")
    parser.add_argument("--hours", type=int, default=26)
    args = parser.parse_args()
    token = os.environ.get("CLOUDFLARE_API_TOKEN", "")
    if not token:
        print("edge_log: no token among the credentials", file=sys.stderr)
        return 1
    try:
        entries = read(token, args.hours, datetime.now(UTC))
    except (ValueError, TypeError) as fault:
        print(f"edge_log: {fault}", file=sys.stderr)
        return 1
    with open(args.output, "w") as out:
        out.writelines(json.dumps(entry) + "\n" for entry in entries)
    print(f"the audit log of the last {args.hours} hours holds {len(entries)} entries")
    for kind, count in summary(entries).items():
        print(f"  {kind}: {count}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
