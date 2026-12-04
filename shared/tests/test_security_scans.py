"""The configuration scan of the infrastructure code, run with the real scanner: it finds nothing in
the code of this repository, and it fails on a deliberately open firewall rule."""

import subprocess

from sysml_model import ROOT

REPOSITORY = ROOT.parent
SCAN = ["trivy", "config", "--quiet", "--exit-code", "1", "--skip-dirs", ".cache", "."]
OPEN_FIREWALL = """resource "aws_security_group" "open" {
  name = "open"
  ingress {
    from_port   = 0
    to_port     = 65535
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
"""


def scan(directory):
    return subprocess.run(
        SCAN, check=False, cwd=directory, capture_output=True, text=True
    )


def test_infrastructure_code_is_scanned_for_misconfiguration():
    result = scan(REPOSITORY / "infrastructure")
    assert result.returncode == 0, result.stdout + result.stderr
    code_check = (REPOSITORY / "infrastructure" / "mise.toml").read_text()
    assert "trivy config --quiet --exit-code 1" in code_check
    assert (REPOSITORY / "infrastructure" / ".trivyignore").is_file()


def test_infrastructure_code_is_scanned_for_misconfiguration_detects_violation(
    tmp_path,
):
    (tmp_path / "main.tf").write_text(OPEN_FIREWALL)
    assert scan(tmp_path).returncode != 0
    (tmp_path / ".trivyignore").write_text(
        "# a reason, then the id\nAWS-0107 exp:2099-01-01\nAWS-0099\nAWS-0124\n"
    )
    assert scan(tmp_path).returncode == 0
