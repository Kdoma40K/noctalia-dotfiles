# noctalia-dotfiles

My daily-driver Arch Linux desktop: **Hyprland** + the **Noctalia** shell (replacing my old
Quickshell setup) in a *frosted telemetry* style: frosted glass panels, Departure Mono, and
colors taken from the wallpaper. Kitty, btop, the login screen, Zen Browser and Hermes Agent all
follow the same palette.

![Desktop](docs/screenshots/01-desktop.jpg)

| Control center | Launcher |
|---|---|
| ![Control center](docs/screenshots/02-control-center.jpg) | ![Launcher](docs/screenshots/03-launcher.jpg) |

| Task manager (btop, workspace 5) | Kitty |
|---|---|
| ![btop](docs/screenshots/04-btop.jpg) | ![Kitty](docs/screenshots/05-kitty.jpg) |

## What's in it

- **Hyprland** (Lua config): frost blur, glass rules for Noctalia surfaces, three-finger workspace swipe,
  btop pinned to workspace 5.
- **Noctalia**: bar, control center, launcher, lock screen and greeter, with colors from the wallpaper.
  Noctalia templates keep **kitty, btop, Qt, Zen Browser and Hermes Agent** on the same palette.
- **Kitty + fish + starship**: transparent terminal, eza/zoxide/fzf, and a `hermes` wrapper so
  Ctrl+Shift+C copies inside the Hermes TUI.
- **Login**: greetd + noctalia-greeter, password login (unlocks the keyring), fingerprint for polkit, sudo and Bitwarden.
- **Plugins** (`plugins/`): `telemetry` (quick panel) and `airpods-handoff` (SUPER+SHIFT+A).

## Install

On a fresh Arch install with a user account and network:

```bash
sudo pacman -S --needed git
git clone https://github.com/Kdoma40K/noctalia-dotfiles.git ~/Projects/git_projects/noctalia-dotfiles
cd ~/Projects/git_projects/noctalia-dotfiles
./install.sh --dry-run      # see what it will do
./install.sh                # core packages + configs + fonts
```

Then log out, choose **Hyprland**, and Noctalia starts with it. Pick a wallpaper in Noctalia
settings (SUPER+,) and every themed app follows its colors.

| Option | What it adds |
|---|---|
| `--greeter` | greetd + noctalia-greeter login screen (disables sddm/gdm/lightdm), then reboot |
| `--hermes` | Hermes Agent follows the Noctalia palette (needs [Hermes Agent](https://hermesagent.com) installed) |
| `--all-packages` | every package I have installed (`dotfiles/packages/pacman.txt` + AUR via yay), not just `core.txt` |
| `--no-packages` | configs and fonts only |

The installer backs up any file it replaces to `~/.dotfiles-backup/<timestamp>/`, and points the
paths in the configs (home folder, plugin folder) at your user and wherever you cloned the repo.
Zen Browser's theme is only installed if Zen has been started once, so its profile exists.

### Fingerprint

```bash
fprintd-enroll
```

On my machine `/etc/pam.d/polkit-1` and `sudo` start with `auth sufficient pam_fprintd.so`
(add that line yourself; the installer doesn't touch PAM), so admin prompts take your finger, and so
does Bitwarden's "unlock with system authentication" (it goes through polkit).

The login screen is **password only** on purpose: GNOME Keyring can only unlock itself at login when
PAM sees the typed password. A fingerprint login leaves the keyring locked, and apps then ask to create
a new keyring with a new password. Keep `pam_fprintd` out of `/etc/pam.d/greetd` (copy in
`dotfiles/etc/pam.d/greetd`).

## Keys

| Keys | Action |
|---|---|
| SUPER+Space / SUPER+A | Launcher |
| SUPER+N | Control center |
| SUPER+, | Noctalia settings |
| SUPER+/ | Keybind cheatsheet |
| SUPER+T / SUPER+Return | Kitty |
| SUPER+B / SUPER+E | Zen Browser / Yazi |
| SUPER+Q or SUPER+C | Close window |
| SUPER+F / SUPER+D | Fullscreen / maximize |
| SUPER+1…0, SUPER+SHIFT+1…0 | Go to / move to workspace |
| SUPER+5 | Task manager (btop: `f` filter, `k` kill) |
| SUPER+L / SUPER+SHIFT+P | Lock / session menu |
| SUPER+P | Copy a Bitwarden password (rbw) |
| ALT+Tab | Window switcher |
| Print / SUPER+SHIFT+S | Screenshot / region screenshot |

## Repo layout

| Path | What it is |
|---|---|
| `install.sh` | Installer (above) |
| `dotfiles/` | Snapshot of the live configs: `home/` mirrors `~`, `etc/` and `var/` mirror `/`. See [dotfiles/README.md](dotfiles/README.md) |
| `dotfiles/sync.sh` | Copies the live configs back into the repo (run after changing something) |
| `theme/` | Fonts and the optional UPPERCASE label override |
| `plugins/` | Noctalia plugins (`telemetry`, `airpods-handoff`) |
| `harness/` | Headless screenshot harness: renders the live Noctalia config in a container (`./shot.sh live`) |
| `docs/screenshots/` | The screenshots above |

## Keeping it up to date

```bash
./dotfiles/sync.sh && git add -A && git commit -m "what changed" && git push
```

## License

MIT, see [LICENSE](LICENSE). Fonts in `theme/fonts/` are under the SIL Open Font License (see the
`*-OFL.txt` files).
