"""The commands that write to the platform: findings, verdict, close comment
(skills/judging-a-lot/SKILL.md, references/templates/lot-close-comment.md).

They run against a recording stand-in for the platform's command line: it answers
from files and records each call and its input. The first real use is the proof
kept in the pull request that introduced them.
"""

import json
import os
import subprocess
import sys

import lots_tool as lt
from sysml_model import ROOT

STAND_IN = """#!/bin/sh
printf '%s\\n' "$*" >> "$FAKE_DIR/calls"
case "$*" in
  *"repo view"*) echo '{"nameWithOwner":"o/r"}';;
  *"pr view"*) cat "$FAKE_DIR/head.json";;
  *"pr list"*) cat "$FAKE_DIR/open.json";;
  *"/commits"*) cat "$FAKE_DIR/commits.json";;
  *"--paginate"*) cat "$FAKE_DIR/files.json";;
  *"--input -"*) cat > "$FAKE_DIR/input"; echo "https://example.test/review";;
  *"--body-file -"*) cat > "$FAKE_DIR/input";;
  *) echo "https://example.test/status";;
esac
"""
FULL_SHA = "0123456789abcdef0123456789abcdef01234567"
OTHER_SHA = "fedcba9876543210fedcba9876543210fedcba98"
PATCH = "@@ -1,2 +1,3 @@\n a\n+b\n c\n"
REPOSITORY = ("--repository", "o/r")


def platform(tmp_path, head=FULL_SHA, patches=None, commits=None, others=()):
    """A directory with the stand-in `gh` first on the path; returns the runner.
    The commits of the pull request default to the judged one and the head; the
    open pull requests are this one (number 7) and the others, number to head."""
    pages = [[{"sha": s} for s in (commits or {FULL_SHA, head})]]
    opened = [{"number": 7, "headRefOid": head}]
    opened += [{"number": n, "headRefOid": s} for n, s in others]
    (tmp_path / "open.json").write_text(json.dumps(opened))
    (tmp_path / "commits.json").write_text(json.dumps(pages))
    (tmp_path / "bin").mkdir()
    stand_in = tmp_path / "bin" / "gh"
    stand_in.write_text(STAND_IN)
    stand_in.chmod(0o755)
    (tmp_path / "head.json").write_text(json.dumps({"headRefOid": head}))
    files = [{"filename": n, "patch": p} for n, p in (patches or {}).items()]
    (tmp_path / "files.json").write_text(json.dumps([files]))
    environment = {
        **os.environ,
        "FAKE_DIR": str(tmp_path),
        "PATH": f"{tmp_path / 'bin'}:{os.environ['PATH']}",
    }
    return lambda *arguments: subprocess.run(
        [sys.executable, "-I", str(ROOT / "mise-tasks/lots/lots_tool.py"), *arguments],
        check=False,
        capture_output=True,
        text=True,
        env=environment,
    )


def calls(tmp_path):
    path = tmp_path / "calls"
    return path.read_text().splitlines() if path.exists() else []


def test_findings_posted_as_one_review(tmp_path):
    run = platform(tmp_path, patches={"a.md": PATCH, "mod": "-Subproject commit 1"})
    findings = tmp_path / "findings"
    findings.write_text(
        "blocking a.md:2 the rule is skipped when the input is empty\n"
        "note a.md:90 when the line is outside the diff nothing is shown\n"
        "question mod:1 if the pointer moves the check is blind\n"
    )
    result = run("post-findings", "7", FULL_SHA, str(findings), *REPOSITORY)
    assert result.returncode == 0, result.stdout + result.stderr
    posted = json.loads((tmp_path / "input").read_text())
    assert posted["event"] == "COMMENT" and posted["commit_id"] == FULL_SHA
    assert [c["line"] for c in posted["comments"]] == [2]
    assert posted["comments"][0]["body"].startswith("blocking a.md:2 ")
    assert "a.md:90" in posted["body"] and "mod:1" in posted["body"]
    assert len([c for c in calls(tmp_path) if "reviews" in c]) == 1
    (tmp_path / "empty").mkdir()
    empty_findings_review(tmp_path / "empty")


def test_findings_posted_as_one_review_detects_violation(tmp_path):
    run = platform(tmp_path, patches={"a.md": PATCH})
    findings = tmp_path / "findings"
    findings.write_text("blocking a.md:2 this is wrong\n")
    result = run("post-findings", "7", FULL_SHA, str(findings), *REPOSITORY)
    assert result.returncode == 1 and "state the scenario" in result.stdout
    assert not any("reviews" in c for c in calls(tmp_path))
    assert lt.new_side_lines(PATCH) == {1, 2, 3}
    findings.write_text("note a.md:2 when it moves it is said\n")
    short = run("post-findings", "7", "0123456", str(findings), *REPOSITORY)
    assert short.returncode == 1 and "full 40-digit" in short.stdout
    huge = tmp_path / "huge"
    huge.write_text(f"note a.md:{'9' * 5000} when the line is huge it is refused\n")
    wide = run("post-findings", "7", FULL_SHA, str(huge), *REPOSITORY)
    assert wide.returncode == 1 and "Traceback" not in wide.stderr
    (tmp_path / "moved").mkdir()
    moved_head_review(tmp_path / "moved")


def moved_head_review(tmp_path):
    run = platform(tmp_path, head=OTHER_SHA, patches={"a.md": PATCH})
    findings = tmp_path / "findings"
    findings.write_text("note a.md:2 when the head moves the line may not exist\n")
    result = run("post-findings", "7", FULL_SHA, str(findings), *REPOSITORY)
    assert result.returncode == 1 and "judged again" in result.stderr
    posted = json.loads((tmp_path / "input").read_text())
    assert posted["commit_id"] == FULL_SHA, "recorded on the judged commit"
    assert posted["comments"] == [] and "a.md:2" in posted["body"]
    assert (
        "The head moved" in posted["body"] and "Outside the diff" not in posted["body"]
    )


def foreign_commit(tmp_path):
    """A sha that is not a commit of the pull request, of another lot, of the base
    or unknown, is refused by both commands and nothing is posted."""
    run = platform(tmp_path, head=FULL_SHA, commits={FULL_SHA})
    findings = tmp_path / "findings"
    findings.write_text("note a.md:2 when it is another lot nothing is posted\n")
    for judged in (OTHER_SHA, "a" * 40, "0" * 40):
        verdict = run("set-verdict", "7", judged, "success", "x", *REPOSITORY)
        review = run("post-findings", "7", judged, str(findings), *REPOSITORY)
        assert verdict.returncode == 1 and review.returncode == 1
        assert "not a commit of pull request 7" in verdict.stdout
    assert not any("statuses" in c or "reviews" in c for c in calls(tmp_path))


def stacked_and_cut_short(tmp_path):
    """The head of another open pull request is refused even among this one's
    commits; a full list of 250 commits is said to be cut short, not blamed on the
    sha, and the head is accepted though the list lacks it."""
    run = platform(tmp_path, commits={FULL_SHA, OTHER_SHA}, others=[(8, OTHER_SHA)])
    stacked = run("set-verdict", "7", OTHER_SHA, "success", "x", *REPOSITORY)
    assert stacked.returncode == 1 and "lots are not stacked" in stacked.stdout
    assert not any("statuses" in c for c in calls(tmp_path))
    full = tmp_path / "full"
    full.mkdir()
    listed = {f"{n:040x}" for n in range(1, 251)}
    cut = platform(full, head=FULL_SHA, commits=listed)
    unknown = cut("set-verdict", "7", OTHER_SHA, "success", "x", *REPOSITORY)
    assert unknown.returncode == 1 and "at most 250 commits" in unknown.stdout
    assert not any("statuses" in c for c in calls(full))
    head = cut("set-verdict", "7", FULL_SHA, "success", "x", *REPOSITORY)
    assert head.returncode == 0, head.stdout + head.stderr
    many = tmp_path / "many"
    many.mkdir()
    crowd = [(n, f"{n:040x}") for n in range(100, 100 + lt.OPEN_LISTED)]
    full = platform(many, others=crowd)
    refused = full("set-verdict", "7", FULL_SHA, "success", "x", *REPOSITORY)
    assert refused.returncode == 1 and "cut at 200" in refused.stdout
    assert not any("statuses" in c for c in calls(many))


def proof_mode(tmp_path):
    """The proof mode writes the proof context and cannot write the real one; the
    real mode never writes the proof context."""
    run = platform(tmp_path)
    proof = run("set-verdict", "7", FULL_SHA, "pending", "x", "--proof", *REPOSITORY)
    assert proof.returncode == 0, proof.stdout + proof.stderr
    real = run("set-verdict", "7", FULL_SHA, "pending", "x", *REPOSITORY)
    assert real.returncode == 0, real.stdout + real.stderr
    first, second = [c for c in calls(tmp_path) if "statuses" in c]
    assert "context=judge/proof" in first and "judge/verdict" not in first
    assert "context=judge/verdict" in second and "judge/proof" not in second


def empty_findings_review(tmp_path):
    run = platform(tmp_path)
    findings = tmp_path / "findings"
    findings.write_text("")
    result = run("post-findings", "7", FULL_SHA, str(findings), *REPOSITORY)
    assert result.returncode == 0, result.stdout + result.stderr
    posted = json.loads((tmp_path / "input").read_text())
    assert posted["comments"] == [] and posted["body"].startswith("0 findings")


def test_verdict_set_on_the_full_head_sha(tmp_path):
    run = platform(tmp_path)
    result = run("set-verdict", "7", FULL_SHA, "success", "no blocking", *REPOSITORY)
    assert result.returncode == 0, result.stdout + result.stderr
    (status,) = [c for c in calls(tmp_path) if "statuses" in c]
    assert f"statuses/{FULL_SHA}" in status and "context=judge/verdict" in status
    assert "state=success" in status


def test_verdict_set_on_the_full_head_sha_detects_violation(tmp_path):
    run = platform(tmp_path, head=OTHER_SHA)
    moved = run("set-verdict", "7", FULL_SHA, "success", "x", *REPOSITORY)
    assert moved.returncode == 1 and "judged again" in moved.stderr
    (status,) = [c for c in calls(tmp_path) if "statuses" in c]
    assert f"statuses/{FULL_SHA}" in status, "recorded on the judged commit"
    assert OTHER_SHA not in status
    short = run("set-verdict", "7", "0123456", "success", "x", *REPOSITORY)
    assert short.returncode == 1 and "full 40-digit" in short.stdout
    assert len([c for c in calls(tmp_path) if "statuses" in c]) == 1
    (tmp_path / "foreign").mkdir()
    foreign_commit(tmp_path / "foreign")
    for name, case in (("stacked", stacked_and_cut_short), ("proof", proof_mode)):
        (tmp_path / name).mkdir()
        case(tmp_path / name)
    assert lt.verdict_call_faults("success", "x", FULL_SHA) == []
    assert lt.verdict_call_faults("maybe", "x", FULL_SHA)
    assert lt.verdict_call_faults("success", "", FULL_SHA)
    assert lt.verdict_call_faults("success", "a\nb", FULL_SHA)
    assert lt.verdict_call_faults("success", "x" * 141, FULL_SHA)
    assert lt.verdict_call_faults("success", "x", "0123456")


def numbers(**changes):
    values = {**dict.fromkeys(lt.CLOSE_KEYS, 0), **changes}
    return "".join(f"{k}: {v}\n" for k, v in values.items())


def test_close_comment_posts_only_numbers(tmp_path):
    run = platform(tmp_path)
    file = tmp_path / "numbers"
    file.write_text(numbers(tokens_author=12))
    result = run("close", "7", str(file), *REPOSITORY)
    assert result.returncode == 0, result.stdout + result.stderr
    body = (tmp_path / "input").read_text()
    assert lt.close_comment_faults(body) == [] and "tokens_author: 12" in body


def test_close_comment_posts_only_numbers_detects_violation(tmp_path):
    run = platform(tmp_path)
    file = tmp_path / "numbers"
    for bad in (
        numbers() + "note: /home/x\n",
        numbers().replace("rework_rounds: 0", "rework_rounds: many"),
        numbers().replace("rework_rounds: 0", "rework_rounds: ²"),
        numbers().replace("rework_rounds: 0", "rework_rounds: " + "9" * 5000),
        numbers().replace("rework_rounds: 0\n", ""),
        numbers() + "tokens_author: 3\n",
    ):
        file.write_text(bad)
        result = run("close", "7", str(file), *REPOSITORY)
        assert result.returncode == 1, bad
        assert "Traceback" not in result.stderr, bad
    assert not (tmp_path / "input").exists()
    (tmp_path / "args").mkdir()
    pull_request_argument(tmp_path / "args")
    wide = "```lot-close\n" + numbers().replace("rework_rounds: 0", "rework_rounds: ²")
    assert any("whole number" in f for f in lt.close_comment_faults(wide + "```"))
    assert lt.cost_totals([wide + "```"])["not_well_formed"] == 1


def pull_request_argument(tmp_path):
    run = platform(tmp_path)
    file = tmp_path / "f"
    file.write_text("")
    for bad in ("--edit-last", "-1", "https://example.test/o/r/pull/7", "7a", ""):
        for command in (
            ("post-findings", bad, FULL_SHA, str(file)),
            ("set-verdict", bad, FULL_SHA, "success", "x"),
            ("close", bad, str(file)),
        ):
            result = run(*command, *REPOSITORY)
            assert result.returncode != 0, command
    assert calls(tmp_path) == [], "no call reaches the platform"
