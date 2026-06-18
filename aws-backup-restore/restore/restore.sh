#!/usr/bin/env bash
#
# Restore an EBS volume from an AWS Backup recovery point, wait for completion,
# and write the new volume id to $VOLUME_ID_FILE. Requires AWS CLI v2 + jq.
#
set -euo pipefail

: "${VAULT:?}"
: "${RECOVERY_POINT:?}"
: "${ROLE_ARN:?}"
: "${AZ:?}"
: "${REGION:?}"
: "${VOLUME_ID_FILE:?}"

echo "==> Fetching restore metadata for the recovery point"
META=$(aws backup get-recovery-point-restore-metadata \
  --backup-vault-name "$VAULT" \
  --recovery-point-arn "$RECOVERY_POINT" \
  --region "$REGION" \
  --query RestoreMetadata --output json)

# Restore into the target AZ (must match the EC2 instance's subnet AZ).
META=$(echo "$META" | jq -c --arg az "$AZ" '. + {availabilityZone: $az}')

echo "==> Starting restore job"
JOB_ID=$(aws backup start-restore-job \
  --recovery-point-arn "$RECOVERY_POINT" \
  --iam-role-arn "$ROLE_ARN" \
  --resource-type EBS \
  --metadata "$META" \
  --region "$REGION" \
  --query RestoreJobId --output text)

echo "==> Restore job $JOB_ID started; polling until complete…"
while true; do
  STATUS=$(aws backup describe-restore-job --restore-job-id "$JOB_ID" \
    --region "$REGION" --query Status --output text)
  echo "    status=$STATUS"
  case "$STATUS" in
    COMPLETED) break ;;
    ABORTED | FAILED)
      MSG=$(aws backup describe-restore-job --restore-job-id "$JOB_ID" \
        --region "$REGION" --query StatusMessage --output text || true)
      echo "ERROR: restore job $JOB_ID $STATUS: $MSG" >&2
      exit 1
      ;;
  esac
  sleep 15
done

RESOURCE_ARN=$(aws backup describe-restore-job --restore-job-id "$JOB_ID" \
  --region "$REGION" --query CreatedResourceArn --output text)
VOLUME_ID="${RESOURCE_ARN##*/}"

if [ -z "$VOLUME_ID" ] || [ "$VOLUME_ID" = "None" ]; then
  echo "ERROR: could not determine restored volume id from '$RESOURCE_ARN'" >&2
  exit 1
fi

echo "==> Restored volume: $VOLUME_ID"
printf '%s' "$VOLUME_ID" >"$VOLUME_ID_FILE"
