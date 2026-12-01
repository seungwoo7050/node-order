#!/usr/bin/env bash
source "$(dirname "$0")/lib.sh"

KEY="backups/order_api-$(date -u +%Y%m%dT%H%M%SZ).dump"
WORK=$(mktemp -d)
DUMP="$WORK/order_api.dump"
trap 'rm -rf "$WORK"' EXIT

log "백업 시작 → s3://$BUCKET/$KEY"
pg sh -c 'pg_dump "$ADMIN_DATABASE_URL" --format=custom --no-owner' > "$DUMP"
AWS_MOUNT_DIR="$WORK" aws_ s3 cp "$DUMP" "s3://$BUCKET/$KEY" --only-show-errors
SIZE=$(aws_ s3api head-object --bucket "$BUCKET" --key "$KEY" --query ContentLength --output text)
log "백업 끝: $KEY ($SIZE 바이트)"
TZ=Asia/Seoul date +%F > .last-backup-ok
