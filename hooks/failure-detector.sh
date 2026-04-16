#!/bin/bash
# Detect consecutive Bash failures and remind to switch approach.
# No jargon, no pressure levels, no flavors — just a practical nudge.

set -euo pipefail

COUNTER_FILE="${HOME}/.just-do-it/failure_count"
SESSION_FILE="${HOME}/.just-do-it/session_id"
mkdir -p "${HOME}/.just-do-it"

HOOK_INPUT=$(cat)

TOOL_NAME=$(echo "$HOOK_INPUT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('tool_name',''))" 2>/dev/null || echo "")
if [ "$TOOL_NAME" != "Bash" ]; then
  exit 0
fi

TOOL_RESULT=$(echo "$HOOK_INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
result = data.get('tool_result', '')
if isinstance(result, dict):
    result = result.get('content', result.get('text', str(result)))
print(str(result)[:2000])
" 2>/dev/null || echo "")

IS_ERROR="false"

if echo "$TOOL_RESULT" | grep -qiE 'error|exit code [1-9]|command not found|No such file|Permission denied|FAILED|fatal:|panic:|Traceback|Exception:'; then
  IS_ERROR="true"
fi

EXIT_CODE=$(echo "$HOOK_INPUT" | python3 -c "
import sys, json
data = json.load(sys.stdin)
result = data.get('tool_result', {})
if isinstance(result, dict):
    print(result.get('exit_code', result.get('exitCode', 0)))
else:
    print(0)
" 2>/dev/null || echo "0")

if [ "$EXIT_CODE" != "0" ] && [ "$EXIT_CODE" != "" ]; then
  IS_ERROR="true"
fi

# Reset counter on new session
CURRENT_SESSION=$(echo "$HOOK_INPUT" | python3 -c "import sys,json; print(json.load(sys.stdin).get('session_id','unknown'))" 2>/dev/null || echo "unknown")
STORED_SESSION=""
[ -f "$SESSION_FILE" ] && STORED_SESSION=$(cat "$SESSION_FILE" 2>/dev/null || echo "")

if [ "$CURRENT_SESSION" != "$STORED_SESSION" ]; then
  echo "0" > "$COUNTER_FILE"
  echo "$CURRENT_SESSION" > "$SESSION_FILE"
fi

COUNT=0
[ -f "$COUNTER_FILE" ] && COUNT=$(cat "$COUNTER_FILE" 2>/dev/null || echo "0")
[ -z "$COUNT" ] && COUNT=0

if [ "$IS_ERROR" = "true" ]; then
  COUNT=$((COUNT + 1))
  echo "$COUNT" > "$COUNTER_FILE"
else
  [ "$COUNT" -gt 0 ] && echo "0" > "$COUNTER_FILE"
  exit 0
fi

# Only intervene after 2+ consecutive failures
if [ "$COUNT" -lt 2 ]; then
  exit 0
fi

if [ "$COUNT" -eq 2 ]; then
  cat << 'EOF'
[just-do-it] 2 consecutive failures. Stop and think before trying again:
- Read the error message carefully — the answer is usually in there.
- Try a fundamentally different approach, not just tweaking parameters.
EOF
elif [ "$COUNT" -eq 3 ]; then
  cat << 'EOF'
[just-do-it] 3 consecutive failures. Run through this checklist:
1. Read the full error output word by word.
2. Search for the error message or core problem.
3. Read the source code around the failure point (50+ lines of context).
4. Verify your assumptions — paths, versions, permissions, formats.
5. Try the opposite of what you've been assuming.
EOF
else
  cat << 'EOF'
[just-do-it] 4+ consecutive failures. You're likely stuck in a loop.
- List every approach you've tried so far.
- What do they all have in common? That shared assumption is probably wrong.
- If you've exhausted your options, say so clearly: what you tried, what you ruled out, what's left.
EOF
fi

exit 0
