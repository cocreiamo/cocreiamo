"""The lots of parallel work: a lot is a pull request (skills/running-a-lot/SKILL.md,
skills/judging-a-lot/SKILL.md).

  lots_tool.py check                    the templates, their examples and the verdict context
  lots_tool.py status [--repository R]  the open pull requests: state, checks, verdict,
                                        files shared with another, the pull rule; only reads
  lots_tool.py cost [--repository R]    the close comments of merged pull requests, summed;
                                        only reads

  lots_tool.py post-findings PR SHA FILE  the findings of the file as one review of type
                                        comment on the judged commit
  lots_tool.py set-verdict PR SHA STATE TEXT  the commit status judge/verdict on the judged
                                        commit; a head that has moved is said, and exits 1
  lots_tool.py close PR FILE            the close comment, built from a file of numbers

Standard library only. The last three write to the platform through its command line.
"""

import argparse
import json
import os
import re
import subprocess
import sys
from pathlib import Path

VERDICT_CONTEXT = "judge/verdict"
PROOF_CONTEXT = "judge/proof"
NOT_CHECKS = (VERDICT_CONTEXT, PROOF_CONTEXT)
COMMITS_LISTED = 250
OPEN_LISTED = 200
VERDICT_STATES = ("pending", "failure", "success")

LIMITS = {"maxReadyNotMerged": 6}

FLOW = "skills/running-a-lot/SKILL.md"
FLOW_POINTERS = (
    "references/templates/brief.md",
    "roles/author.md",
    "roles/reviewer.md",
)

TEMPLATES = {
    "references/templates/brief.md": (
        "Lot",
        "Tasks it closes",
        "Owned paths",
        "Forbidden paths",
        "Decisions taken",
        "Known and assumed",
        "Options considered",
        "Reserved identifiers",
        "Effort and stop",
        "Before you design a guard",
        "Verification",
        "Report",
    ),
    "references/templates/lot-pull-request.md": (
        "Tasks closed",
        "Reserved identifiers",
        "Effort and stop",
        "Decisions taken",
        "Done",
        "Ran",
        "Only read",
        "Denials",
        "Deviations from the brief",
        "Requests outside the paths",
        "Coverage removed or weakened",
        "Learnings",
    ),
    "references/templates/lot-close-comment.md": ("Form",),
    "references/templates/judge-review.md": (
        "Questions of the lot pass",
        "Questions of the wave pass",
        "Finding form",
        "Verdict",
    ),
    "references/templates/wave-design-note.md": (
        "Names",
        "Shared declarations",
        "Patterns",
        "Choices that cross lots",
    ),
}
COVERAGE_LINE = "Coverage removed or weakened: none | what, why"

AGENTS = ("author", "judge", "fixer")
CLOSE_KEYS = (
    *(
        f"{kind}_{agent}"
        for agent in AGENTS
        for kind in ("tokens", "seconds", "tool_uses")
    ),
    "verification_rounds",
    "rework_rounds",
    "findings_blocking",
    "findings_question",
    "findings_note",
    "findings_confirmed",
)
BLOCK = re.compile(r"```lot-close\n(.*?)```", re.DOTALL)
FINDING = re.compile(r"^(blocking|question|note) (\S+):([0-9]{1,9}) (.+)$")
SCENARIO = re.compile(r"\b(when|if)\b", re.IGNORECASE)


def template_faults(name, text, headings, line=None):
    """The headings a template carries, once and in order, and the line it holds;
    each fault says what to add."""
    found = [h[3:].strip() for h in text.splitlines() if h.startswith("## ")]
    faults = [f"{name}: add the heading '## {h}'" for h in headings if h not in found]
    if not faults and found != list(headings):
        faults.append(f"{name}: keep the headings once and in this order: {headings}")
    if line and line not in text.splitlines():
        faults.append(f"{name}: add the line '{line}'")
    return faults


def verdict_faults(text):
    """The judge's template names the context of the verdict, the one declared here."""
    wanted = f"Verdict context: {VERDICT_CONTEXT}"
    if wanted not in text.splitlines():
        return [f"references/templates/judge-review.md: add the line '{wanted}'"]
    return []


def close_comment_faults(text):
    """The close comment of a lot: one fenced block with exactly the keys, each a
    count; nothing else that could carry a path, an identifier or a private text."""
    match = BLOCK.search(text)
    if not match:
        return ["add a fenced block opened with ```lot-close"]
    found = {}
    faults = []
    for line in match[1].splitlines():
        key, _, value = line.partition(": ")
        if not COUNT.match(value):
            faults.append(f"'{line[:40]}': write 'key: <count>' with a whole number")
        else:
            found[key] = int(value)
    faults += [f"add the key {k}" for k in CLOSE_KEYS if k not in found]
    faults += [
        f"remove the key {k}: it is not one of the form"
        for k in found
        if k not in CLOSE_KEYS
    ]
    return faults


def finding_faults(line):
    """A finding: `<blocking|question|note> <file>:<line> <the scenario in which it
    breaks>`."""
    match = FINDING.match(line)
    if not match:
        return [
            (
                "write '<blocking|question|note> <file>:<line> <what breaks, and when>': "
                f"{line[:40]}"
            )
        ]
    if not SCENARIO.search(match[4]):
        return [
            f"state the scenario in which it breaks, with 'when' or 'if': {line[:40]}"
        ]
    return []


def example_findings(text):
    """The lines of the judge's template that are findings, marked by `finding:`."""
    return [
        t[len("finding: ") :] for t in text.splitlines() if t.startswith("finding: ")
    ]


def flow_faults(name, text):
    """The brief and the roles point to the flow of a lot, in the first lines after their front matter."""
    body = re.sub(r"\A---\n.*?\n---\n", "", text, flags=re.DOTALL)
    if FLOW in "\n".join(body.splitlines()[:12]):
        return []
    return [f"{name}: point to '{FLOW}' in the first lines"]


def flow_repository_faults(root):
    """A repository that carries any part of the flow carries all of it: the skill
    exists and each of the brief and the three roles exists and points to it."""
    carried = [n for n in (FLOW, *FLOW_POINTERS) if (root / n).exists()]
    if not carried:
        return []
    faults = [
        f"{n}: missing, the flow of a lot is carried in full"
        for n in FLOW_POINTERS
        if n not in carried
    ]
    if FLOW not in carried:
        faults.append(f"{FLOW}: missing, the pointers lead nowhere")
    for name in FLOW_POINTERS:
        if name in carried:
            faults += flow_faults(name, (root / name).read_text())
    return faults


def check_repository(root):
    root = Path(root)
    faults, read = flow_repository_faults(root), 0
    for name, headings in TEMPLATES.items():
        path = root / name
        if not path.exists():
            continue
        read += 1
        text = path.read_text()
        line = COVERAGE_LINE if name.endswith("lot-pull-request.md") else None
        faults += template_faults(name, text, headings, line)
        if name.endswith("judge-review.md"):
            faults += verdict_faults(text)
            for finding in example_findings(text):
                faults += [f"{name}: {f}" for f in finding_faults(finding)]
        if name.endswith("lot-close-comment.md"):
            faults += [f"{name}: {f}" for f in close_comment_faults(text)]
    return faults, read


def bucket(entry):
    """pass, fail or pending for a check run or a commit status of the platform."""
    value = entry.get("conclusion") or entry.get("state") or ""
    if entry.get("status", "COMPLETED") != "COMPLETED" and "state" not in entry:
        return "pending"
    if value in ("SUCCESS", "NEUTRAL", "SKIPPED"):
        return "pass"
    if value in ("FAILURE", "ERROR", "TIMED_OUT", "CANCELLED", "STARTUP_FAILURE"):
        return "fail"
    return "pending"


def verdict_of(pr):
    """The verdict status on the head commit of a pull request, or None."""
    for entry in pr.get("statusCheckRollup") or []:
        if entry.get("context") == VERDICT_CONTEXT:
            return {"pass": "success", "fail": "failure", "pending": "pending"}[
                bucket(entry)
            ]
    return None


def pr_state(pr):
    """The state of a lot is the state of its pull request."""
    if pr["isDraft"]:
        return "draft"
    return {
        None: "ready",
        "pending": "in-review",
        "failure": "findings",
        "success": "approved",
    }[verdict_of(pr)]


def failing_checks(pr):
    return [
        (
            e.get("name") or e.get("context"),
            e.get("detailsUrl") or e.get("targetUrl") or "",
        )
        for e in pr.get("statusCheckRollup") or []
        if bucket(e) == "fail" and e.get("context") not in NOT_CHECKS
    ]


def shared_files(prs):
    """[(pull request, pull request, file)] where two open pull requests of the same
    base change one file."""
    found = []
    for index, first in enumerate(prs):
        for second in prs[index + 1 :]:
            if first["baseRefName"] != second["baseRefName"]:
                continue
            both = {f["path"] for f in first["files"]} & {
                f["path"] for f in second["files"]
            }
            found += [
                (first["number"], second["number"], path) for path in sorted(both)
            ]
    return found


def capacity_faults(prs, limits=LIMITS):
    """A new lot launched while more than the limit of pull requests are ready,
    reviewed and not merged; lots being written are not limited."""
    faults = []
    waiting = [pr for pr in prs if not pr["isDraft"]]
    if len(waiting) > limits["maxReadyNotMerged"]:
        faults.append(
            f"{len(waiting)} pull requests are ready or reviewed and not merged, over "
            f"{limits['maxReadyNotMerged']}; judge, fix and merge before launching a lot"
        )
    return faults


def status_rows(prs):
    """(pull request, state, base, checks, failing checks with links, verdict)."""
    rows = []
    for pr in prs:
        found = [
            e
            for e in pr.get("statusCheckRollup") or []
            if e.get("context") not in NOT_CHECKS
        ]
        failing = failing_checks(pr)
        pending = sum(1 for e in found if bucket(e) == "pending")
        passing = len(found) - len(failing) - pending
        rows.append(
            (
                pr["number"],
                pr_state(pr),
                pr["baseRefName"],
                f"{passing} pass, {pending} pending, {len(failing)} fail",
                "; ".join(f"{name} {link}" for name, link in failing),
                verdict_of(pr) or "none",
            )
        )
    return rows


def cost_totals(comments):
    """The sum of every key over the close comments, and their number; a comment
    that is not well formed is counted apart."""
    totals = dict.fromkeys(CLOSE_KEYS, 0)
    counted = rejected = 0
    for text in comments:
        if close_comment_faults(text):
            rejected += 1
            continue
        counted += 1
        for line in BLOCK.search(text)[1].splitlines():
            key, _, value = line.partition(": ")
            totals[key] += int(value)
    return {"lots": counted, "not_well_formed": rejected, **totals}


def gh(*arguments, repository=""):
    command = ["gh", *arguments]
    if repository:
        command += ["-R", repository]
    result = subprocess.run(command, check=False, capture_output=True, text=True)
    if result.returncode != 0 or not result.stdout.strip():
        sys.exit(
            f"lots: gh {' '.join(arguments[:2])} failed: {result.stderr.strip()[:200]}"
        )
    return json.loads(result.stdout)


def status(repository):
    prs = gh(
        "pr",
        "list",
        "--limit",
        "100",
        "--json",
        "number,isDraft,baseRefName,files,statusCheckRollup",
        repository=repository,
    )
    rows = status_rows(prs)
    for row in rows:
        print(" | ".join(str(cell) for cell in row))
    for first, second, path in shared_files(prs):
        print(
            f"WARN: pull requests {first} and {second} both change {path}; merge one first"
        )
    for fault in capacity_faults(prs):
        print(f"HOLD: {fault}")
    return 1 if any(row[4] for row in rows) else 0


def cost(repository):
    merged = gh(
        "pr",
        "list",
        "--state",
        "merged",
        "--limit",
        "100",
        "--json",
        "comments",
        repository=repository,
    )
    comments = [
        c["body"]
        for pr in merged
        for c in pr["comments"]
        if "```lot-close" in c["body"]
    ]
    print(json.dumps(cost_totals(comments), indent=2))
    return 0


HEAD_SHA = re.compile(r"^[0-9a-f]{40}$")
COUNT = re.compile(r"^[0-9]{1,12}$")
PULL_REQUEST = re.compile(r"^[0-9]{1,9}$")
HUNK = re.compile(r"^@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@")


def gh_text(*arguments, stdin=None):
    result = subprocess.run(
        ["gh", *arguments],
        check=False,
        capture_output=True,
        text=True,
        input=stdin,
    )
    if result.returncode != 0:
        sys.exit(
            f"lots: gh {' '.join(arguments[:2])} failed: {result.stderr.strip()[:200]}"
        )
    return result.stdout


def repository_of(repository):
    if repository:
        return repository
    out = json.loads(gh_text("repo", "view", "--json", "nameWithOwner"))
    return out["nameWithOwner"]


def head_sha(number, repository):
    """The full head commit, read from the platform now; never a short one."""
    out = json.loads(
        gh_text("pr", "view", str(number), "--json", "headRefOid", "-R", repository)
    )
    sha = out.get("headRefOid", "")
    if not HEAD_SHA.match(sha):
        sys.exit(f"lots: the head commit '{sha[:12]}' is not a full 40-digit hash")
    return sha


def parse_findings(text):
    """([(type, file, line, what)], faults) of a findings file, one per line."""
    findings, faults = [], []
    for line in text.splitlines():
        if not line.strip():
            continue
        found = finding_faults(line)
        if found:
            faults += found
            continue
        match = FINDING.match(line)
        findings.append((match[1], match[2], int(match[3]), match[4]))
    return findings, faults


def new_side_lines(patch):
    """The line numbers of the new side that a patch shows."""
    shown, current = set(), None
    for line in patch.splitlines():
        hunk = HUNK.match(line)
        if hunk:
            current = int(hunk[1])
        elif current is not None and not line.startswith(("-", "\\")):
            shown.add(current)
            current += 1
    return shown


def review_payload(sha, findings, patches, moved=False):
    """One review of type comment: a finding on a line the diff shows is an inline
    comment; one outside the diff, on a submodule or on a file not changed goes
    into the body with its path and line. When the head has moved after the
    judgement no line can be placed: every finding goes into the body, as judged."""
    if moved:
        lines = "\n".join(f"- {k} {p}:{n} {w}" for k, p, n, w in findings)
        body = (
            f"The head moved after this was judged; {len(findings)} findings "
            f"as judged, not placed inline:\n{lines}"
        )
        return {"commit_id": sha, "event": "COMMENT", "body": body, "comments": []}
    inline, outside = [], []
    for kind, path, line, what in findings:
        text = f"{kind} {path}:{line} {what}"
        patch = patches.get(path)
        if patch and "Subproject commit" not in patch and line in new_side_lines(patch):
            inline.append({"path": path, "line": line, "side": "RIGHT", "body": text})
        else:
            outside.append(text)
    body = f"{len(findings)} findings, {len(inline)} inline."
    if outside:
        body += "\n\nOutside the diff:\n" + "\n".join(f"- {t}" for t in outside)
    return {"commit_id": sha, "event": "COMMENT", "body": body, "comments": inline}


def judged_faults(sha):
    return (
        [] if HEAD_SHA.match(sha) else ["the judged commit is not a full 40-digit hash"]
    )


def moved_message(judged, head):
    return (
        f"lots: the head has moved from {judged} to {head}: recorded on the judged "
        "commit, and the lot must be judged again"
    )


def pull_commits(number, repository):
    """The commits of the pull request, as the platform lists them now."""
    pages = json.loads(
        gh_text(
            "api",
            "--paginate",
            "--slurp",
            f"repos/{repository}/pulls/{number}/commits?per_page=100",
        )
    )
    return {c["sha"] for page in pages for c in page}


def other_heads(number, repository):
    """The heads of the other open pull requests: lots are not stacked, so such a
    commit is never the judged one of this lot even if it is among its commits."""
    opened = json.loads(
        gh_text(
            "pr",
            "list",
            "--state",
            "open",
            "--limit",
            str(OPEN_LISTED),
            "--json",
            "number,headRefOid",
            "-R",
            repository,
        )
    )
    heads = {p["headRefOid"] for p in opened if str(p["number"]) != str(number)}
    return heads, len(opened) >= OPEN_LISTED


def refuse_foreign(number, judged, repository):
    """None when the judged sha is a commit of the pull request and not the head of
    another open one; else the message of the refusal, and nothing may be posted.
    The platform lists at most 250 commits of a pull request: when the list is full
    and does not hold the sha, the head (always a commit of the pull request) is
    compared, and the refusal says the list is cut short, not that the sha is wrong."""
    heads, cut = other_heads(number, repository)
    if judged in heads:
        return (
            f"lots: {judged} is the head of another open pull request; lots are not "
            "stacked: nothing posted"
        )
    if cut:
        return (
            f"lots: the list of open pull requests is cut at {OPEN_LISTED}: whether "
            f"{judged} is the head of another cannot be verified, nothing posted"
        )
    commits = pull_commits(number, repository)
    if judged in commits or judged == head_sha(number, repository):
        return None
    if len(commits) >= COMMITS_LISTED:
        return (
            f"lots: the platform lists at most {COMMITS_LISTED} commits of a pull "
            f"request and {judged} is not among them or its head: it cannot be "
            "verified, nothing posted"
        )
    return (
        f"lots: {judged} is not a commit of pull request {number} "
        "(another lot, the base or an unknown commit): nothing posted"
    )


def post_findings(number, judged, path, repository):
    findings, faults = parse_findings(Path(path).read_text())
    faults += judged_faults(judged)
    if faults:
        for fault in faults:
            print(f"lots: {fault}")
        return 1
    repository = repository_of(repository)
    refusal = refuse_foreign(number, judged, repository)
    if refusal:
        print(refusal)
        return 1
    pages = json.loads(
        gh_text(
            "api",
            "--paginate",
            "--slurp",
            f"repos/{repository}/pulls/{number}/files?per_page=100",
        )
    )
    patches = {f["filename"]: f.get("patch") for page in pages for f in page}
    head = head_sha(number, repository)
    moved = head != judged
    payload = review_payload(judged, findings, patches, moved)
    print(
        gh_text(
            "api",
            "-X",
            "POST",
            f"repos/{repository}/pulls/{number}/reviews",
            "--input",
            "-",
            "--jq",
            ".html_url",
            stdin=json.dumps(payload),
        ).strip()
    )
    if moved:
        print(moved_message(judged, head), file=sys.stderr)
    return 1 if moved else 0


def verdict_call_faults(state, description, sha):
    faults = []
    if state not in VERDICT_STATES:
        faults.append(f"the state is one of {', '.join(VERDICT_STATES)}")
    if not 0 < len(description) <= 140 or "\n" in description:
        faults.append("the description is one line of 1 to 140 characters")
    if not HEAD_SHA.match(sha):
        faults.append("the head commit is not a full 40-digit hash")
    return faults


def set_verdict(number, sha, state, description, repository, proof=False):
    context = PROOF_CONTEXT if proof else VERDICT_CONTEXT
    faults = verdict_call_faults(state, description, sha)
    if faults:
        for fault in faults:
            print(f"lots: {fault}")
        return 1
    repository = repository_of(repository)
    refusal = refuse_foreign(number, sha, repository)
    if refusal:
        print(refusal)
        return 1
    head = head_sha(number, repository)
    print(
        gh_text(
            "api",
            "-X",
            "POST",
            f"repos/{repository}/statuses/{sha}",
            "-f",
            f"state={state}",
            "-f",
            f"context={context}",
            "-f",
            f"description={description}",
            "--jq",
            ".url",
        ).strip()
    )
    if head != sha:
        print(moved_message(sha, head), file=sys.stderr)
        return 1
    return 0


def numbers_of(text):
    """({key: count}, faults) of a file of numbers: every line a known key with a
    whole number, every key once."""
    values, faults = {}, []
    for line in text.splitlines():
        if not line.strip():
            continue
        key, _, value = line.partition(": ")
        if key not in CLOSE_KEYS:
            faults.append(f"'{key[:30]}' is not a key of the form")
        elif not COUNT.match(value):
            faults.append(f"{key}: write a whole number")
        elif key in values:
            faults.append(f"{key} is given twice")
        else:
            values[key] = int(value)
    faults += [f"add the key {k}" for k in CLOSE_KEYS if k not in values]
    return values, faults


def close_body(values):
    lines = "".join(f"{key}: {values[key]}\n" for key in CLOSE_KEYS)
    return f"```lot-close\n{lines}```\n"


def close_lot(number, path, repository):
    values, faults = numbers_of(Path(path).read_text())
    body = close_body(values) if not faults else ""
    faults += close_comment_faults(body) if body else []
    if faults:
        for fault in faults:
            print(f"lots: {fault}")
        return 1
    repository = repository_of(repository)
    gh_text(
        "pr", "comment", str(number), "-R", repository, "--body-file", "-", stdin=body
    )
    print(f"lots: close comment posted on {number}")
    return 0


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "command",
        choices=("check", "status", "cost", "post-findings", "set-verdict", "close"),
    )
    parser.add_argument("arguments", nargs="*")
    parser.add_argument("--root", default=os.environ.get("MISE_PROJECT_ROOT", "."))
    parser.add_argument("--repository", default="")
    parser.add_argument(
        "--proof",
        action="store_true",
        help=f"set-verdict only: write {PROOF_CONTEXT}, never {VERDICT_CONTEXT}",
    )
    args = parser.parse_args(argv)
    wanted = {"post-findings": 3, "set-verdict": 4, "close": 2}.get(args.command, 0)
    if len(args.arguments) != wanted:
        parser.error(f"{args.command} takes {wanted} arguments")
    if wanted and not PULL_REQUEST.match(args.arguments[0]):
        parser.error("the pull request is its number, digits only")
    if args.command == "post-findings":
        return post_findings(*args.arguments, args.repository)
    if args.command == "set-verdict":
        return set_verdict(*args.arguments, args.repository, args.proof)
    if args.command == "close":
        return close_lot(*args.arguments, args.repository)
    if args.command == "status":
        return status(args.repository)
    if args.command == "cost":
        return cost(args.repository)
    faults, read = check_repository(args.root)
    for fault in faults:
        print(f"lots: {fault}")
    if faults:
        print(f"lots: {len(faults)} faults, {read} templates read", file=sys.stderr)
        return 1
    print(f"lots: ok, {read} templates read", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
