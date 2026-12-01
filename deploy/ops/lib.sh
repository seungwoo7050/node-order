set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

env_of() { sed -n "s/^$1=//p" .env; }
BUCKET=$(env_of S3_BUCKET)
REGION=$(env_of AWS_REGION)
S3_ENDPOINT=$(env_of S3_ENDPOINT)
S3_ACCESS_KEY=$(env_of S3_ACCESS_KEY)
S3_SECRET_KEY=$(env_of S3_SECRET_KEY)
ACTIVE_TAG=$(env_of "$(env_of ACTIVE | tr a-z A-Z)_TAG")
log() { printf '%s %s\n' "$(date -u +%FT%TZ)" "$*"; }

pg() {
  docker compose exec -T \
    -e PGOPTIONS="-c client_min_messages=warning" \
    -e ADMIN_DATABASE_URL="$(env_of ADMIN_DATABASE_URL)" \
    db "$@"
}

aws_() {
  local extra=()
  [ -n "$S3_ENDPOINT" ] && extra+=(--endpoint-url "$S3_ENDPOINT")
  docker run --rm -i \
    ${AWS_MOUNT_DIR:+-v "$AWS_MOUNT_DIR:$AWS_MOUNT_DIR"} \
    -e AWS_REGION="$REGION" \
    -e AWS_ACCESS_KEY_ID="$S3_ACCESS_KEY" \
    -e AWS_SECRET_ACCESS_KEY="$S3_SECRET_KEY" \
    amazon/aws-cli "${extra[@]}" "$@"
}
