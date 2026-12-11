#!/usr/bin/env bash
# Runs OpenTofu (>= 1.10) on this stack from a workstation. Applies normally run
# in CI (Deploy to Production, on a version tag); locally this is for plans:
#
#   ./infrastructure/tofu.sh init
#   ./infrastructure/tofu.sh plan
#
# Backend values come from infrastructure/local.env (gitignored, template local.env.example),
# provider values from env.auto.tfvars (gitignored, template env.auto.tfvars.example).
set -euo pipefail

cd "$(dirname "$0")"

command -v tofu >/dev/null 2>&1 || { echo "Missing required tool: tofu (OpenTofu >= 1.10)" >&2; exit 1; }

# Credentials of other accounts in this shell must not reach the providers or the backend.
unset CF_API_TOKEN CLOUDFLARE_API_TOKEN CLOUDFLARE_API_KEY CLOUDFLARE_EMAIL
unset AWS_PROFILE AWS_DEFAULT_PROFILE AWS_SESSION_TOKEN AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY

if [ ! -f local.env ]; then
  echo "Missing infrastructure/local.env: copy infrastructure/local.env.example and fill it in." >&2
  exit 1
fi
# shellcheck source=/dev/null
. ./local.env

for name in AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY TF_VAR_state_bucket TF_VAR_cloudflare_account_id TF_VAR_state_passphrase; do
  if [ -z "${!name:-}" ]; then
    echo "Missing required value in infrastructure/local.env: $name" >&2
    exit 1
  fi
done
export AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY TF_VAR_state_bucket TF_VAR_cloudflare_account_id TF_VAR_state_passphrase

exec tofu "$@"
