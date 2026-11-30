#!/usr/bin/env bash
set -euo pipefail

INPUT=$(cat)
FILE=$(echo "$INPUT" | jq -r '.tool_input.file_path // empty')
{ [ -z "$FILE" ] || [ ! -f "$FILE" ]; } && exit 0

# The harness names the project root; the shell's own directory may be elsewhere (another repository included).
REPO_ROOT=${CLAUDE_PROJECT_DIR:-$(git rev-parse --show-toplevel 2>/dev/null || pwd)}

# Files outside the project are none of this hook's business -- above all, they must not be
# staged into whatever repository the working directory happens to belong to.
[[ "$FILE" == "$REPO_ROOT"/* ]] || exit 0
REL_FILE="${FILE#"$REPO_ROOT"/}"

TOOL_NAME=$(echo "$INPUT" | jq -r '.tool_name // empty')

# Register created files with the git index so they are visible to diff/status/mv/rm.
if [ "$TOOL_NAME" = "Write" ]; then
    git -C "$REPO_ROOT" add -N -- "$REL_FILE" 2>/dev/null || true
fi
