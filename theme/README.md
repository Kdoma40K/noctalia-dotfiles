# theme

Source files for the **frosted telemetry** look (frosted glass panels, telemetry-style
labels, Departure Mono). The Noctalia config itself is the live one in
`dotfiles/home/.config/noctalia/config.toml`.

| Path | What it is |
|---|---|
| `fonts/` | Departure Mono and JetBrains Mono (`install.sh` copies them to `~/.local/share/fonts`) |
| `assets/` | `build_assets.py`: optional UPPERCASE / telemetry-wording label override for Noctalia (see its README) |

Colors come from the wallpaper (`[theme] source = "wallpaper"`), so there is no custom palette.

Screenshot the live config in the headless harness (fonts from here are mounted in):

```bash
cd ../harness && ./shot.sh live out/<step-name> steps/panels.txt
```
