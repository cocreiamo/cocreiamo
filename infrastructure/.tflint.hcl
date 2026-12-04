# The rulesets of tflint that know the providers the units use. The AWS and
# Google ones are maintained by the tflint project (MPL-2.0); no maintained
# ruleset exists for Cloudflare, GitHub or Mailtrap. Each version is exact;
# `mise run code:check` installs them into .cache/ with `tflint --init`.

plugin "aws" {
  enabled = true
  version = "0.50.0"
  source  = "github.com/terraform-linters/tflint-ruleset-aws"
}

plugin "google" {
  enabled = true
  version = "0.41.0"
  source  = "github.com/terraform-linters/tflint-ruleset-google"
}
