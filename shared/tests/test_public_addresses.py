"""Every e-mail address in the tracked text is a role address of the organization or lies on
a domain reserved for examples, and every code owner is a team
(everyAddressInTheTextIsARoleOrAnExample)."""

import re
import subprocess

from sysml_model import ROOT

REPOSITORY = ROOT.parent
DOMAIN = "cocreiamo.com"
# The role mailboxes the public pages name; "someone" is the placeholder a test of the
# organization unit needs, whose validation asks for an address of the company.
ROLES = {"info", "community", "trademarks", "someone"}
# RFC 2606 and RFC 6761.
RESERVED = re.compile(r"(^|\.)(example(\.(com|net|org))?|invalid|test|localhost)$")
ADDRESS = re.compile(r"[A-Za-z0-9._%+-]+@([a-z0-9-]+\.)+[a-z]{2,}")
EXCLUDED = (":(exclude)third_party/**", ":(exclude)LICENSES/**", ":(exclude)**/*.lock")


def tracked_text():
    names = (
        subprocess.run(
            ["git", "ls-files", "-z", "--", ".", *EXCLUDED],
            cwd=REPOSITORY,
            capture_output=True,
            check=True,
        )
        .stdout.decode()
        .split("\0")
    )
    for name in filter(None, names):
        path = REPOSITORY / name
        if path.is_file() and not path.is_symlink():
            try:
                yield name, path.read_text()
            except UnicodeDecodeError:
                continue


def address_faults(name, text):
    faults = []
    for match in ADDRESS.finditer(text):
        local, domain = match.group(0).rsplit("@", 1)
        if domain == DOMAIN and local in ROLES or RESERVED.search(domain):
            continue
        faults.append(
            f"{name}: an address that is no declared role or example, at {domain}"
        )
    return faults


def owner_faults(codeowners):
    return [
        f"CODEOWNERS: {owner} is not a team"
        for line in codeowners.splitlines()
        if line.strip() and not line.startswith("#")
        for owner in line.split()[1:]
        if not re.fullmatch(r"@cocreiamo/[a-z0-9-]+", owner)
    ]


def test_every_address_in_the_text_is_a_role_or_an_example():
    faults = [f for name, text in tracked_text() for f in address_faults(name, text)]
    faults += owner_faults((REPOSITORY / "CODEOWNERS").read_text())
    assert faults == [], "replace the address with a role address or an example domain"


def test_every_address_in_the_text_is_a_role_or_an_example_detects_violation():
    person = "first.last" + "@" + DOMAIN
    assert address_faults("a.md", f"Contact: mailto:{person}")
    assert address_faults("a.md", "write to " + "someone" + "@" + "gmail.com")
    assert address_faults("a.md", "info" + "@" + DOMAIN) == []
    assert (
        address_faults("a.md", "user" + "@" + "example.org, t" + "@" + "e.test") == []
    )
    assert owner_faults("* @cocreiamo/founder\n/www/ @" + "a-person\n")
    assert owner_faults("* @cocreiamo/founder\n") == []
