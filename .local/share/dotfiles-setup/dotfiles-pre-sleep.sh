#!/usr/bin/env bash
# /usr/lib/systemd/system-sleep/dotfiles-sync
#
# Runs as root before sleep and after wake.
# Installs with:
#   sudo cp dotfiles-pre-sleep.sh /usr/lib/systemd/system-sleep/dotfiles-sync
#   sudo chmod +x /usr/lib/systemd/system-sleep/dotfiles-sync
#
# NOTE: If your GitHub SSH key has a passphrase, the push may fail here
# since the SSH agent isn't accessible at this point. The commit will
# still happen locally and the timer will push it on next wake.

USER_NAME="steve"
USER_HOME="/home/$USER_NAME"
SYNC_SCRIPT="$USER_HOME/.local/bin/dotfiles-sync.sh"

case "$1" in
    pre)
        # Before sleep or shutdown — sync dotfiles
        runuser -l "$USER_NAME" -c "$SYNC_SCRIPT"
        ;;
    post)
        # After wake — do nothing (timer handles this via Persistent=true)
        ;;
esac
