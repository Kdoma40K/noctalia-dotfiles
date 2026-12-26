#!/usr/bin/env bash
# Install this desktop (Hyprland + Noctalia, frosted telemetry) on Arch Linux.
#
#   ./install.sh                 core packages + configs + fonts
#   ./install.sh --dry-run       show what would happen, change nothing
#   ./install.sh --no-packages   configs + fonts only
#   ./install.sh --all-packages  every package from the snapshot (pacman.txt + aur.txt), not just core.txt
#   ./install.sh --greeter       also install the greetd + noctalia-greeter login screen and enable greetd
#   ./install.sh --hermes        also theme Hermes Agent from the Noctalia palette (needs hermes installed)
#
# Existing files are moved to ~/.dotfiles-backup/<timestamp>/ before being replaced.
# Root steps use sudo (or pkexec if sudo is missing).
set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
DOT="$REPO/dotfiles"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
DRY=0 PACKAGES=core GREETER=0 HERMES=0

for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --no-packages) PACKAGES=none ;;
    --all-packages) PACKAGES=all ;;
    --greeter) GREETER=1 ;;
    --hermes) HERMES=1 ;;
    -h|--help) sed -n '2,13p' "$0"; exit 0 ;;
    *) echo "unknown option: $arg (see --help)" >&2; exit 2 ;;
  esac
done

say()  { printf '\033[1;36m==>\033[0m %s\n' "$*"; }
run()  { if [ "$DRY" = 1 ]; then echo "    [dry-run] $*"; else "$@"; fi; }
ROOT=sudo; command -v sudo >/dev/null || ROOT=pkexec
root() { run "$ROOT" "$@"; }

[ -f /etc/arch-release ] || { echo "This installer is for Arch Linux." >&2; exit 1; }

# ── 1. Packages ──────────────────────────────────────────────────────────────
pkgs() { grep -v '^\s*#' "$1" | grep -v '^\s*$'; }
if [ "$PACKAGES" != none ]; then
  list="$DOT/packages/core.txt"; [ "$PACKAGES" = all ] && list="$DOT/packages/pacman.txt"
  say "Packages from ${list#"$REPO"/}"
  # Skip anything the repos don't have (renamed/removed packages) instead of failing the whole run.
  mapfile -t want < <(pkgs "$list" | while read -r p; do pacman -Si "$p" >/dev/null 2>&1 && echo "$p" || echo "    skipping $p (not in repos)" >&2; done)
  root pacman -S --needed --noconfirm "${want[@]}"

  if [ "$PACKAGES" = all ]; then
    if command -v yay >/dev/null; then
      say "AUR packages (yay)"
      mapfile -t aur < <(pkgs "$DOT/packages/aur.txt" | grep -v -- '-debug$')
      run yay -S --needed --noconfirm "${aur[@]}"
    else
      say "No yay: install these from the AUR yourself: $(pkgs "$DOT/packages/aur.txt" | tr '\n' ' ')"
    fi
  fi
fi

# ── 2. Configs (dotfiles/home → ~) ───────────────────────────────────────────
say "Configs into $HOME (backups in $BACKUP)"
ZEN="$(ls -d "$HOME"/.config/zen/*.Default\ \(release\) 2>/dev/null | head -1 || true)"

install_file() {  # src dst
  local src="$1" dst="$2"
  if [ -e "$dst" ] && ! cmp -s "$src" "$dst"; then
    run mkdir -p "$BACKUP/$(dirname "${dst#"$HOME"/}")"
    run cp -a "$dst" "$BACKUP/${dst#"$HOME"/}"
  fi
  run mkdir -p "$(dirname "$dst")"
  run cp "$src" "$dst"
  # Paths in the snapshot are the author's; point them at this user and this clone.
  if [ "$DRY" = 0 ] && grep -Iq . "$dst" 2>/dev/null; then
    sed -i -e "s|/home/kdoma|$HOME|g" \
           -e "s|~/Projects/git_projects/noctalia-dotfiles|$REPO|g" \
           -e "s|\$HOME/Projects/git_projects/noctalia-dotfiles|$REPO|g" "$dst"
  fi
}

while IFS= read -r -d '' src; do
  rel="${src#"$DOT/home/"}"
  case "$rel" in
    .config/zen/profile/*)
      if [ -n "$ZEN" ]; then install_file "$src" "$ZEN/${rel#.config/zen/profile/}"
      else echo "    skipping $rel (start Zen Browser once to create its profile, then re-run)"; fi ;;
    *) install_file "$src" "$HOME/$rel" ;;
  esac
done < <(find "$DOT/home" -type f -print0)
run chmod +x "$HOME/.local/bin/taskmgr" "$HOME/.local/bin/brightness-step" "$HOME/.local/bin/whatsapp-sort" 2>/dev/null || true

# Media folders: screenshots -> ~/Pictures/Screenshots (Noctalia config), Karere (WhatsApp)
# downloads staged in ~/Downloads/WhatsApp and sorted into Pictures/WhatsApp + Videos/WhatsApp.
run mkdir -p "$HOME/Pictures/Screenshots" "$HOME/Pictures/WhatsApp" "$HOME/Videos/WhatsApp" "$HOME/Downloads/WhatsApp"
run systemctl --user daemon-reload
run systemctl --user enable --now whatsapp-sort.path || true
gsettings list-keys io.github.tobagin.karere >/dev/null 2>&1 \
  && run gsettings set io.github.tobagin.karere download-directory "$HOME/Downloads/WhatsApp" || true

# ── 3. Fonts ─────────────────────────────────────────────────────────────────
say "Fonts (Departure Mono, JetBrains Mono)"
run mkdir -p "$HOME/.local/share/fonts"
run cp "$REPO"/theme/fonts/*.{otf,ttf} "$HOME/.local/share/fonts/"
run fc-cache -f >/dev/null

# ── 4. Login screen (optional) ───────────────────────────────────────────────
if [ "$GREETER" = 1 ]; then
  say "Login screen: greetd + noctalia-greeter"
  root install -Dm644 "$DOT/etc/greetd/config.toml" /etc/greetd/config.toml
  root install -Dm644 "$DOT/var/lib/noctalia-greeter/greeter.toml" /var/lib/noctalia-greeter/greeter.toml
  for dm in sddm gdm lightdm; do
    systemctl is-enabled "$dm" >/dev/null 2>&1 && root systemctl disable "$dm"
  done
  root systemctl enable greetd
fi

# ── 5. Hermes Agent theme (optional) ─────────────────────────────────────────
if [ "$HERMES" = 1 ]; then
  if command -v hermes >/dev/null; then
    say "Hermes Agent: noctalia skin"
    pgrep -x noctalia >/dev/null && run "$DOT/hermes-noctalia.sh" \
      || echo "    Noctalia isn't running yet: log in to Hyprland, then run dotfiles/hermes-noctalia.sh"
  else
    echo "    hermes not found: install it (https://hermesagent.com), then run dotfiles/hermes-noctalia.sh"
  fi
fi

say "Done."
cat <<EOF
    Next:
      - Log out and pick Hyprland (or reboot if you used --greeter). Noctalia starts from hyprland.lua.
      - Wallpaper: put images in ~/Pictures/Wallpapers and pick one in Noctalia settings (SUPER+,);
        colors follow the wallpaper.
      - Fingerprint: 'fprintd-enroll', then see README → Fingerprint.
EOF
