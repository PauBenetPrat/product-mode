#!/usr/bin/env bash
# Self-check for install.sh. Usage: ./test.sh
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
install() { bash "$here/install.sh" "$1" > /dev/null; }
blocks() { grep -c 'product-mode:start' "$1"; }
fail() { echo "FAIL: $*"; exit 1; }

# Empty project
p="$tmp/empty"; mkdir "$p"; install "$p"
[ "$(blocks "$p/AGENTS.md")" = 1 ] || fail "empty: AGENTS.md block"
[ "$(cat "$p/CLAUDE.md")" = '@AGENTS.md' ] || fail "empty: CLAUDE.md"
[ "$(ls "$p/.agents/product" | wc -l | tr -d ' ')" = 4 ] || fail "empty: files"

# Existing files, re-run is idempotent and keeps PROJECT.md
p="$tmp/existing"; mkdir "$p"
printf '# Mine\nkeep me\n' > "$p/AGENTS.md"; printf '# Claude\n' > "$p/CLAUDE.md"
install "$p"; echo filled > "$p/.agents/product/PROJECT.md"
cp "$p/AGENTS.md" "$tmp/a1"; cp "$p/CLAUDE.md" "$tmp/c1"
install "$p"
cmp -s "$p/AGENTS.md" "$tmp/a1" || fail "existing: AGENTS.md changed on re-run"
cmp -s "$p/CLAUDE.md" "$tmp/c1" || fail "existing: CLAUDE.md changed on re-run"
grep -q 'keep me' "$p/AGENTS.md" || fail "existing: lost user content"
[ "$(blocks "$p/CLAUDE.md")" = 1 ] || fail "existing: CLAUDE.md block"
[ "$(cat "$p/.agents/product/PROJECT.md")" = filled ] || fail "existing: PROJECT.md overwritten"

# CLAUDE.md symlinked to AGENTS.md
p="$tmp/link"; mkdir "$p"; echo '# A' > "$p/AGENTS.md"; ln -s AGENTS.md "$p/CLAUDE.md"
install "$p"
[ -L "$p/CLAUDE.md" ] || fail "link: symlink replaced"
[ "$(blocks "$p/AGENTS.md")" = 1 ] || fail "link: block count"

# CLAUDE.md already imports AGENTS.md
p="$tmp/import"; mkdir "$p"; printf '# C\n@AGENTS.md\n' > "$p/CLAUDE.md"
install "$p"
[ "$(cat "$p/CLAUDE.md")" = "$(printf '# C\n@AGENTS.md')" ] || fail "import: CLAUDE.md changed"

# Uninstall restores the project exactly
uninstall() { bash "$here/install.sh" --uninstall "$1" > /dev/null; }
p="$tmp/un-empty"; mkdir "$p"; install "$p"; uninstall "$p"
[ -z "$(ls -A "$p")" ] || fail "uninstall empty: leftovers: $(ls -A "$p")"
p="$tmp/un-existing"; mkdir -p "$p/.agents/other"
printf '# Mine\nkeep me\n' > "$p/AGENTS.md"; printf '# Claude\n' > "$p/CLAUDE.md"
cp "$p/AGENTS.md" "$tmp/a0"; cp "$p/CLAUDE.md" "$tmp/c0"
install "$p"; uninstall "$p"
cmp -s "$p/AGENTS.md" "$tmp/a0" || fail "uninstall existing: AGENTS.md not restored"
cmp -s "$p/CLAUDE.md" "$tmp/c0" || fail "uninstall existing: CLAUDE.md not restored"
[ -d "$p/.agents/other" ] && [ ! -e "$p/.agents/product" ] || fail "uninstall existing: .agents"

echo "all install checks passed"
