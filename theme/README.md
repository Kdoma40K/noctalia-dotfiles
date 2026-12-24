# theme

Source files for the **frosted telemetry** look (frosted glass panels, telemetry-style
UPPERCASE labels, Departure Mono). The live configs themselves are in `dotfiles/`.

| Path | What it is |
|---|---|
| `fonts/` | Departure Mono and JetBrains Mono (copy to `~/.local/share/fonts`) |
| `assets/` | `build_assets.py`: UPPERCASE / telemetry-wording label override for Noctalia (see its README) |
| `config.toml` | Noctalia config the screenshot harness renders (`../harness/shot.sh ../theme`) |

Colors come from the wallpaper (`[theme] source = "wallpaper"`), so there is no custom palette.

```bash
cd ../harness && ./shot.sh ../theme out/<step-name> steps/panels.txt
```
