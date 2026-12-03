#!/usr/bin/env bash
# Install product-mode into a project. Safe to re-run.
# Usage: install.sh [project-dir]   (default: current directory)
set -euo pipefail

src="$(cd "$(dirname "$0")" && pwd)/scaffold"
target="$(cd "${1:-.}" && pwd)"
dest="$target/.agents/product"
start='<!-- product-mode:start -->'
end='<!-- product-mode:end -->'

block="$start
## Product mode

Assume the user may not be a developer. Before planning or changing anything, read and follow:

- \`.agents/product/collaboration.md\`: how to work with the user
- \`.agents/product/guardrails.md\`: what never to do, and when to hand off to a developer
- \`.agents/product/workflows.md\`: explain, fix a crash, add a simple feature
- \`.agents/product/PROJECT.md\`: facts about this project (if it still has TODOs, offer to fill them first)
$end"

# Replace our marked block in $1 (or append it). Writes through symlinks.
upsert_block() {
  local file="$1" tmp
  tmp="$(mktemp)"
  if [ -e "$file" ]; then
    awk -v s="$start" -v e="$end" '$0==s{skip=1} !skip{print} $0==e{skip=0}' "$file" > "$tmp"
    [ -n "$(tail -n 1 "$tmp")" ] && echo >> "$tmp"
  fi
  printf '%s\n' "$block" >> "$tmp"
  cat "$tmp" > "$file"
  rm -f "$tmp"
  echo "updated ${file#"$target"/}"
}

mkdir -p "$dest"
for f in "$src"/*.md; do
  name="$(basename "$f")"
  # PROJECT.md holds this project's answers: never overwrite it.
  if [ "$name" = PROJECT.md ] && [ -e "$dest/$name" ]; then
    echo "kept    .agents/product/$name"
    continue
  fi
  cp "$f" "$dest/$name"
  echo "wrote   .agents/product/$name"
done

# Codex, Cursor and others read AGENTS.md.
upsert_block "$target/AGENTS.md"

# Claude Code reads CLAUDE.md.
claude="$target/CLAUDE.md"
if [ ! -e "$claude" ]; then
  echo '@AGENTS.md' > "$claude"
  echo "created CLAUDE.md (imports AGENTS.md)"
elif [ "$claude" -ef "$target/AGENTS.md" ] || grep -q '@AGENTS.md' "$claude"; then
  echo "kept    CLAUDE.md (already loads AGENTS.md)"
else
  upsert_block "$claude"
fi
