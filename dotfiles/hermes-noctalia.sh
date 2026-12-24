#!/usr/bin/env bash
# Hermes Agent follows the Noctalia palette (CLI, TUI and desktop app).
#
# How it works: Noctalia's community template "hermes" (enabled in
# home/.local/state/noctalia/settings.toml -> theme.templates.community_ids) renders
# ${HERMES_HOME:-~/.hermes}/skins/noctalia.yaml on every palette change, and Hermes
# repaints live. Kitty uses the same palette (builtin template "kitty"), so the TUI
# matches the terminal around it. This script does the one-time setup on a new machine.
set -euo pipefail

SETTINGS="$HOME/.local/state/noctalia/settings.toml"
if ! grep -q '"hermes"' "$SETTINGS"; then
  echo "Add \"hermes\" to theme.templates.community_ids in $SETTINGS (or Settings -> Templates)" >&2
  exit 1
fi

mkdir -p "${HERMES_HOME:-$HOME/.hermes}/skins"
noctalia msg config-reload >/dev/null
noctalia msg templates-apply >/dev/null   # writes skins/noctalia.yaml now
hermes config set display.skin noctalia
echo "Hermes skin: noctalia (follows the Noctalia palette)"
