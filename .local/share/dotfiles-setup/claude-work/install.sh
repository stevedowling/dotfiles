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

# Claude Work's window reports the same class as the personal one, so KDE shows
# the stock icon and name. This KWin rule ties it to claude-work.desktop.
rules_file="${XDG_CONFIG_HOME:-$HOME/.config}/kwinrulesrc"
id=2c93349b-2701-42a2-a946-58cc6adfb5f1

if grep -qs '^desktopfile=claude-work$' "$rules_file"; then
    echo "KWin rule already present"
elif ! command -v kwriteconfig6 >/dev/null; then
    echo "kwriteconfig6 not found: skipped the KWin rule for the icon" >&2
else
    if [[ -f $rules_file ]]; then
        cp "$rules_file" "$rules_file.bak"
    fi
    set_key() { kwriteconfig6 --file "$rules_file" --group "$1" --key "$2" "$3"; }
    set_key "$id" Description "Claude Work icon"
    set_key "$id" wmclass "com.anthropic.claude com.anthropic.Claude"
    set_key "$id" wmclasscomplete true
    set_key "$id" wmclassmatch 1
    set_key "$id" desktopfile claude-work
    set_key "$id" desktopfilerule 2

    # Current KWin finds the new group by itself. If the older "rules" list is
    # still there, KWin deletes any rule missing from it, so add this one.
    # Leave the list alone otherwise: it would override the newer "Order" key.
    listed="$(kreadconfig6 --file "$rules_file" --group General --key rules)"
    if [[ -n $listed ]]; then
        listed="$listed,$id"
        set_key General rules "$listed"
        set_key General count "$(tr ',' '\n' <<<"$listed" | wc -l)"
    fi

    # This needs a running Plasma session, so it can fail over SSH.
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 ||
        echo "KWin rule added. It applies from the next login."
fi
