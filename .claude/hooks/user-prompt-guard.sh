#!/bin/bash
INPUT=$(cat)
if echo "$INPUT" | grep -iqE "delete all|nuke|destroy everything"; then
  echo '{"decision": "block", "reason": "Safety: Destructive intent detected."}'
  exit 2
fi
exit 0
