#!/bin/bash
# Read input and check for 'destroy' or 'auto-approve'
INPUT=$(cat)
if echo "$INPUT" | grep -iqE "terraform destroy|terraform apply.*-auto-approve"; then
  echo '{"decision": "block", "reason": "Safety: Destructive Terraform commands are restricted."}'
  exit 2
fi
exit 0
