#!/bin/bash
# Bootstrap script: links this repo's configs into ~/.claude/ on any device.
# Run once per device. Re-run after adding new skills/commands/rules.
#
# Usage: bash /path/to/this/repo/bootstrap.sh

set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

link_file() {
    local src="$1"
    local dest="$2"

    if [ ! -e "$src" ]; then
        echo "  SKIP (source missing): $src"
        return
    fi

    local dest_dir
    dest_dir="$(dirname "$dest")"
    mkdir -p "$dest_dir"

    if [ -L "$dest" ]; then
        local current_target
        current_target="$(readlink "$dest")"
        if [ "$current_target" = "$src" ]; then
            echo "  OK (already linked): $dest"
            return
        fi
        echo "  UPDATE (relink): $dest"
        rm "$dest"
    elif [ -e "$dest" ]; then
        echo "  BACKUP: $dest -> ${dest}.bak"
        mv "$dest" "${dest}.bak"
    fi

    # Windows (MSYS/Git Bash) needs special handling for symlinks
    if command -v cmd.exe &>/dev/null; then
        # Convert paths to Windows format for mklink
        local win_src win_dest
        win_src="$(cygpath -w "$src" 2>/dev/null || echo "$src")"
        win_dest="$(cygpath -w "$dest" 2>/dev/null || echo "$dest")"

        if [ -d "$src" ]; then
            cmd.exe /c "mklink /D \"$win_dest\" \"$win_src\"" &>/dev/null && echo "  LINKED (dir): $dest -> $src" && return
        else
            cmd.exe /c "mklink \"$win_dest\" \"$win_src\"" &>/dev/null && echo "  LINKED: $dest -> $src" && return
        fi
        # Fallback to cp if mklink fails (no admin/dev mode)
        echo "  COPY (symlink failed, using copy): $dest"
        cp -r "$src" "$dest"
    else
        ln -s "$src" "$dest"
        echo "  LINKED: $dest -> $src"
    fi
}

echo "=== Claude Code Bootstrap ==="
echo "Source: $REPO_DIR"
echo "Target: $CLAUDE_DIR"
echo ""

# Global CLAUDE.md
echo "[CLAUDE.md]"
link_file "$REPO_DIR/global/CLAUDE.md" "$CLAUDE_DIR/CLAUDE.md"
echo ""

# Global rules
echo "[rules/]"
if [ -d "$REPO_DIR/global/rules" ]; then
    for rule in "$REPO_DIR/global/rules"/*.md; do
        [ -e "$rule" ] || continue
        link_file "$rule" "$CLAUDE_DIR/rules/$(basename "$rule")"
    done
fi
echo ""

# Skills
echo "[skills/]"
if [ -d "$REPO_DIR/skills" ]; then
    for skill_dir in "$REPO_DIR/skills"/*/; do
        [ -d "$skill_dir" ] || continue
        local_name="$(basename "$skill_dir")"
        link_file "$skill_dir" "$CLAUDE_DIR/skills/$local_name"
    done
fi
echo ""

# Commands (legacy)
echo "[commands/]"
if [ -d "$REPO_DIR/commands" ]; then
    for cmd in "$REPO_DIR/commands"/*.md; do
        [ -e "$cmd" ] || continue
        link_file "$cmd" "$CLAUDE_DIR/commands/$(basename "$cmd")"
    done
fi
echo ""

echo "=== Done ==="
echo ""
echo "Next steps:"
echo "  - Fill in global/CLAUDE.md with your preferences (if not already done)"
echo "  - Use /setup-project in any project to deploy templates"
