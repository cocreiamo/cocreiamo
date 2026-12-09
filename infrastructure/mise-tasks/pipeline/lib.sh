# shellcheck shell=bash
# Shared by the tasks of the pipeline; sourced, never run.
#
# Nothing OpenTofu prints reaches the terminal or a job log (ADR-0008): its
# output goes to a file, the file is encrypted with the key of the state, and
# what is printed is the result of each unit and nothing else.

top="$(git rev-parse --show-toplevel)"
# The folder of the monorepo, or the top of a throwaway tree of the tests.
if [ -f "$top/infrastructure/root.hcl" ]; then top="$top/infrastructure"; fi
root="${MISE_PROJECT_ROOT:-$top}"
out="$root/.cache/pipeline"

# On a runner the sign-in is the federated identity of the job (ADR-0006). On
# the maintainer's machine it is their own, taken from gcloud for the length
# of the command. No credential file is written by this.
sign_in() {
    if [ -z "${GOOGLE_APPLICATION_CREDENTIALS:-}" ] && [ -z "${GOOGLE_OAUTH_ACCESS_TOKEN:-}" ]; then
        GOOGLE_OAUTH_ACCESS_TOKEN="$(gcloud auth print-access-token)"
        export GOOGLE_OAUTH_ACCESS_TOKEN
    fi
}

# credentials plan|apply: put the credentials of the platforms in the
# environment of this command, where each provider looks for its own
# (ADR-0005). Each is named like the variable its provider reads. The ones
# that only read come first; "apply" then replaces them with the ones that
# change, which only the identity that applies can decrypt. No value is
# printed or written to a file.
credentials() {
    local pair file decrypted
    # Decrypted first: the failure of sops inside a process substitution would be lost.
    decrypted="$(sops decrypt --output-type json "$root/secrets/plan.enc.yaml")"
    while IFS= read -r -d '' pair; do
        export "${pair?}"
    done < <(jq -j 'to_entries[] | "\(.key)=\(.value)\u0000"' <<<"$decrypted")
    if [ "$1" = apply ]; then
        for file in "$root"/secrets/apply/*.enc.yaml; do
            decrypted="$(sops decrypt --output-type json "$file")"
            while IFS= read -r -d '' pair; do
                export "${pair?}"
            done < <(jq -j 'to_entries[] | "\(.key)=\(.value)\u0000"' <<<"$decrypted")
        done
    fi
}

# github_token: on a runner, put in GH_TOKEN a token of the App whose
# credentials are in the environment (credentials plan|apply), for the calls
# its provider cannot make. On the maintainer's machine, their own sign-in.
github_token() {
    if [ -z "${GITHUB_APP_ID:-}" ] || [ -z "${GITHUB_APP_PEM_FILE:-}" ]; then return 0; fi
    local key now head body jwt
    b64() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }
    key="$(mktemp)"
    if [ -f "$GITHUB_APP_PEM_FILE" ]; then cp "$GITHUB_APP_PEM_FILE" "$key"; else printf '%s\n' "$GITHUB_APP_PEM_FILE" >"$key"; fi
    now="$(date +%s)"
    head="$(printf '{"alg":"RS256","typ":"JWT"}' | b64)"
    body="$(printf '{"iat":%d,"exp":%d,"iss":"%s"}' "$((now - 60))" "$((now + 540))" "$GITHUB_APP_ID" | b64)"
    jwt="$head.$body.$(printf '%s' "$head.$body" | openssl dgst -sha256 -sign "$key" | b64)"
    rm -f "$key"
    # A JWT is accepted only as a Bearer, which gh does not send.
    GH_TOKEN="$(curl -fsS -X POST -H "Authorization: Bearer $jwt" -H "Accept: application/vnd.github+json" \
        "https://api.github.com/app/installations/$GITHUB_APP_INSTALLATION_ID/access_tokens" | jq -r .token)"
    export GH_TOKEN
}

# seal <name>: encrypt .cache/pipeline/log/<name>.log into the artifact, with
# the key .sops.yaml gives to that path. A log that cannot be encrypted is
# not kept in clear anywhere.
seal() {
    mkdir -p "$out/artifact"
    (cd "$root" && sops encrypt --filename-override ".cache/pipeline/log/$1.log" \
        --input-type binary --output-type json "$out/log/$1.log" >"$out/artifact/$1.log.enc.json") ||
        { rm -f "$out/artifact/$1.log.enc.json" && echo "the log could not be encrypted and is not kept" >&2; }
    rm -f "$out/log/$1.log"
}

# The result of each unit, from Terragrunt's own report: names and outcomes.
results() {
    if [ -s "$out/report.json" ]; then
        jq -r '.[] | "\(.Name): \(.Result)\(if .Reason then " (\(.Reason))" else "" end)"' "$out/report.json"
    else
        echo "no unit was run"
    fi
}
