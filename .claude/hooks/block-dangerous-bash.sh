#!/usr/bin/env bash
# PreToolUse hook — fires before every Bash tool call.
# Blocks destructive commands. Exit 1 to block, exit 0 to allow.
#
# This project touches a homelab with real Proxmox/LXC/Vault access, so this
# hook is a hard requirement, not optional polish — see CLAUDE.md.

INPUT=$(cat)
COMMAND=$(echo "$INPUT" | grep -o '"command"[[:space:]]*:[[:space:]]*"[^"]*"' | sed -E 's/.*"command"[[:space:]]*:[[:space:]]*"([^"]*)".*/\1/')

# Patterns that block the command outright
BLOCK_PATTERNS=(
  "rm -rf /"
  "rm -rf \*"
  "rm -rf ~"
  "git push .*--force"
  "git push .*-f "
  "vault operator (unseal|delete)"
  "vault kv delete"
  ":(){ :|:& };:"     # fork bomb
  "dd if=.*of=/dev/"
  "mkfs\."
  "> /dev/sd"
)

for pattern in "${BLOCK_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qE "$pattern"; then
    echo "BLOCKED by block-dangerous-bash.sh: command matched pattern '$pattern'" >&2
    echo "If this is genuinely intended, run it manually outside Claude Code." >&2
    exit 1
  fi
done

exit 0
