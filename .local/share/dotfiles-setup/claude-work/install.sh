#!/bin/bash
# Install the second "Claude Work" instance of Claude Desktop.
# Run as steve, not with sudo. Safe to run again.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
icon=.local/share/icons/claude-work.png
launcher=.local/share/applications/claude-work.desktop

# The refresh script, hook and launcher all use this path.
if [[ $HOME != /home/steve || $EUID -eq 0 ]]; then
    echo "Run this as steve, without sudo." >&2
    exit 1
fi

# Check everything before changing anything.
missing=0
if [[ ! -x /usr/lib/claude-desktop/claude-desktop ]]; then
    echo "Missing /usr/lib/claude-desktop: install claude-desktop first." >&2
    missing=1
fi
for f in "$icon" "$launcher"; do
    if [[ ! -f $HOME/$f ]]; then
        echo "Missing ~/$f. Copy it from the other PC:" >&2
        echo "  mkdir -p ~/$(dirname "$f"); scp OTHER_PC:$f ~/$f" >&2
        missing=1
    fi
done
[[ $missing -eq 0 ]] || exit 1

mkdir -p "$HOME/.local/lib"
sudo install -Dm755 "$here/claude-work-refresh" /usr/local/bin/claude-work-refresh
sudo install -Dm644 "$here/claude-work-refresh.hook" /etc/pacman.d/hooks/claude-work-refresh.hook

/usr/local/bin/claude-work-refresh

if command -v kbuildsycoca6 >/dev/null; then
    kbuildsycoca6
fi
