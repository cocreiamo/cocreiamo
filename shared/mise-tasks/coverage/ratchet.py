"""The ratchet of a coverage floor (requirement `coverageFloorsFollowTheMeasure`).

  ratchet.py vitest REPORT CONFIG    REPORT is the coverage-summary.json of vitest, CONFIG its vitest.config.ts
  ratchet.py pytest REPORT CONFIG    REPORT is the JSON of coverage.py, CONFIG a TOML file with [tool.coverage.report]

The tool of the component already fails below its floor; this adds the other half: a measure more than
one point above the floor fails until the floor is raised in the same change. Standard library only.
"""

import json
import re
import sys
import tomllib

SLACK = 1.0
VITEST_FLOOR = re.compile(r"thresholds:\s*\{\s*statements:\s*(\d+)\s*\}")


def floor_of(kind, config_text):
    if kind == "vitest":
        found = VITEST_FLOOR.search(config_text)
        return int(found.group(1)) if found else None
    value = (
        tomllib.loads(config_text)
        .get("tool", {})
        .get("coverage", {})
        .get("report", {})
        .get("fail_under")
    )
    return None if value is None else int(value)


def measured_of(kind, report_text):
    report = json.loads(report_text)
    if kind == "vitest":
        return float(report["total"]["statements"]["pct"])
    return float(report["totals"]["percent_covered"])


def ratchet_faults(measured, floor):
    """No floor, a measure below it, or a measure that left it behind by more than a point."""
    if floor is None:
        return ["no coverage floor is declared"]
    if measured < floor:
        return [f"coverage {measured:.2f} is below the floor {floor}"]
    if measured - floor > SLACK:
        return [
            (
                f"coverage {measured:.2f} is more than {SLACK:g} above the floor {floor}: "
                f"raise the floor to {int(measured)} in this change"
            )
        ]
    return []


def main(argv):
    if len(argv) != 4 or argv[1] not in ("vitest", "pytest"):
        print(__doc__, file=sys.stderr)
        return 2
    kind, report, config = argv[1:]
    with open(report) as handle:
        measured = measured_of(kind, handle.read())
    with open(config) as handle:
        floor = floor_of(kind, handle.read())
    faults = ratchet_faults(measured, floor)
    for fault in faults:
        print(f"ratchet: {fault}", file=sys.stderr)
    return 1 if faults else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
