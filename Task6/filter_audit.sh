#!/usr/bin/env bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
  echo "Usage: $0 /path/to/audit.log /path/to/audit-extract.json"
  exit 2
fi

AUDIT_LOG=$1
OUT_JSON=$2

TMP=$(mktemp)

echo "Filtering audit log: $AUDIT_LOG -> $OUT_JSON"

# 1) access to secrets (get)
jq -c 'select(.objectRef.resource=="secrets" and .verb=="get")' "$AUDIT_LOG" >> "$TMP" 2>/dev/null || true

# 2) kubectl exec (create with subresource exec)
jq -c 'select(.verb=="create" and .objectRef.subresource=="exec")' "$AUDIT_LOG" >> "$TMP" 2>/dev/null || true

# 3) privileged pods creation (search requestObject text for privileged": true)
jq -c 'select((.objectRef.resource=="pods") and (tostring | test("\"privileged\"\s*:\s*true")))' "$AUDIT_LOG" >> "$TMP" 2>/dev/null || true

# 4) RoleBinding creation giving cluster-admin
jq -c 'select(.objectRef.resource=="rolebindings" and .verb=="create" and (.requestObject.roleRef.name=="cluster-admin" or .requestObject.roleRef.name=="cluster-admin"))' "$AUDIT_LOG" >> "$TMP" 2>/dev/null || true

# 5) any references to audit-policy (deletion/modification)
jq -c 'select(tostring | test("audit-policy"; "i"))' "$AUDIT_LOG" >> "$TMP" 2>/dev/null || true

# Assemble unique events into an array
if [ -s "$TMP" ]; then
  awk 'BEGIN { print "[" } { if (NR>1) print ","; print $0 } END { print "]" }' "$TMP" > "$OUT_JSON"
else
  echo "[]" > "$OUT_JSON"
fi

rm -f "$TMP"

echo "Wrote suspicious events to $OUT_JSON"
