#!/bin/bash
# Simple append-only logger
TIMESTAMP=$(date -u "+%Y-%m-%d %H:%M:%SZ")
echo "[$TIMESTAMP] Tool execution logged." >> .claude/deploy.log
exit 0
