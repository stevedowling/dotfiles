#!/usr/bin/env bash
# dotfiles-sync.sh — commit and push any changes to tracked dotfiles.
# Safe to run repeatedly; exits silently if nothing has changed.

GIT="git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME"

# Exit silently if no changes to tracked files
if $GIT diff --quiet && $GIT diff --cached --quiet; then
    exit 0
fi

$GIT add -u

# Re-check after staging (edge case: diff reported changes but add found none)
if $GIT diff --cached --quiet; then
    exit 0
fi

$GIT commit -m "auto: sync dotfiles $(date '+%Y-%m-%d %H:%M')"

# Push, but don't fail if offline — changes are committed locally and will
# push next time the timer runs with a network connection.
$GIT push || true
