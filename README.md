# Umbriel × Noctalia v5 — CachyOS Rice

Personal CachyOS rice built around the **Umbriel** Wayland compositor and the **Noctalia v5** desktop shell, adapted from [911Akashh/Ricing-stuffs](https://github.com/911Akashh/Ricing-stuffs).

![Shell](https://img.shields.io/badge/shell-Noctalia%20v5-6c8ebf?style=flat-square)
![Compositor](https://img.shields.io/badge/compositor-Umbriel-8fbf8f?style=flat-square)
![OS](https://img.shields.io/badge/OS-CachyOS-23a7d8?style=flat-square)

## What's inside

```text
ricing-setup/
├── install.sh                 # one-command installer
├── config/
│   ├── umbriel/
│   │   ├── config.toml        # compositor settings, keybinds, window/layer rules
│   │   └── noctalia.toml      # generated theme colors (optional include)
│   ├── noctalia/
│   │   └── config.toml        # full Noctalia v5 configuration
│   └── fastfetch/
│       └── config.jsonc       # fastfetch layout + monster logo
└── assets/
    ├── monster_fastfetch.png  # fastfetch / avatar art
    └── wallpapers/            # 6 wallpapers from the rice
```

## Requirements

- Fresh **CachyOS** install with SDDM (any CachyOS profile works — Hyprland/Ryoku is left intact and remains selectable)
- Internet connection
- Normal user account with `sudo` rights

## Install

```bash
git clone https://github.com/u4knoin-exe/ricing-setup.git ~/ricing-setup
cd ~/ricing-setup
./install.sh
```

The script asks for your sudo password once, then installs everything and validates the configs.

**After it finishes:** log out (or reboot), pick the **Umbriel** session at the SDDM login screen, and log in. Noctalia starts automatically; the first launch may take a minute while it downloads the enabled plugins.

> The repo is private. On a fresh machine, authenticate first with `gh auth login` (or use a personal access token).

## What the installer does

1. **Installs packages** — `umbriel`, `noctalia`, `foot`, `luciole`, `brave-origin-bin`, `paru` (plus `xdg-desktop-portal-umbriel`, `wlroots0.20` as dependencies).
2. **Copies assets** — wallpapers to `~/Pictures/wallpapers/`, `monster_fastfetch.png` to `~/Downloads/images/`.
3. **Installs configs** — to `~/.config/umbriel/`, `~/.config/noctalia/`, `~/.config/fastfetch/`; any existing files are backed up with a `.bak-<timestamp>` suffix. Paths are rewritten for your `$HOME`.
4. **Seeds Noctalia state** — sets `$.jpg` as the default wallpaper and skips the first-run setup wizard.
5. **Validates** — runs `umbriel config validate` and `noctalia config validate`.

## Keybinds

| Keys | Action |
| --- | --- |
| `Mod+Space` | Application launcher |
| `Mod+T` | foot terminal |
| `Mod+E` | Luciole file manager |
| `Mod+B` | Brave Origin |
| `Mod+C` / `Mod+Shift+C` | Control center / clipboard |
| `Mod+X` | Session menu (lock, suspend, reboot, shutdown) |
| `Mod+Shift+L` | Lock screen |
| `Mod+Alt+W` / `Mod+Shift+W` | Wallpaper panel / random wallpaper |
| `Mod+Shift+Comma` | Noctalia settings |
| `Mod+O` / `Mod+Shift+O` | Overview (spread) / overview |
| `Mod+Q` | Close window |
| `Mod+F` | Toggle fullscreen |
| `Mod+V` | Toggle floating |
| `Mod+1…9` | Switch workspace |
| `Mod+Shift+1…9` | Move window to workspace |
| `Mod+Escape` | Quit session |
| `Print` | Screenshot / annotate |

## Notes & known limitations

- **Unpublished local plugins removed** — upstream references five `local/*` plugins (`minimal-clock`, `minimal-sysmon`, `minimal-fetch`, `minimal-places`, `wallcraft`) that were never pushed to the repo. Their widget entries were cleaned from the config so Noctalia loads without errors.
- **`undershell` not installed** — its prebuilt package requires `onnxruntime`, which isn't in the CachyOS repos; the `undershell` bar widget simply shows as inactive.
- **`hyprpolkitagent` autostart removed** — the binary isn't on `PATH` on Arch; Noctalia's built-in polkit agent handles authentication.
- **Weather auto-locate** is enabled instead of the original author's hardcoded city.
- **Startup terminal** — the upstream config autostarts a floating `foot` terminal (`foot-startup`) at login. Remove `"foot --app-id=foot-startup"` from `autostart` in `~/.config/umbriel/config.toml` if you don't want it.
- **First launch plugins** — the 9 referenced public plugins are enabled in config and fetched automatically on first start. To refresh them later:
  ```bash
  noctalia msg plugins update official
  noctalia msg plugins update community
  ```
- **Noctalia templates** — with `sync_color_scheme` enabled, Noctalia rewrites themes for kitty, foot, btop, GTK, Qt, Luciole, starship, etc. based on the current wallpaper.

## Manual install (without the script)

```bash
sudo pacman -S --needed umbriel noctalia foot luciole brave-origin-bin paru
mkdir -p ~/Pictures/wallpapers ~/Downloads/images ~/.config/umbriel ~/.config/noctalia ~/.config/fastfetch
cp -a assets/wallpapers/. ~/Pictures/wallpapers/
cp -a assets/monster_fastfetch.png ~/Downloads/images/
sed "s|/home/drago|$HOME|g" config/umbriel/config.toml  > ~/.config/umbriel/config.toml
sed "s|/home/drago|$HOME|g" config/umbriel/noctalia.toml > ~/.config/umbriel/noctalia.toml
sed "s|/home/drago|$HOME|g" config/noctalia/config.toml > ~/.config/noctalia/config.toml
sed "s|/home/drago|$HOME|g" config/fastfetch/config.jsonc > ~/.config/fastfetch/config.jsonc
umbriel config validate && noctalia config validate
```

## Credits

- Original rice configs & wallpapers: [911Akashh/Ricing-stuffs](https://github.com/911Akashh/Ricing-stuffs)
- [Noctalia](https://noctalia.dev/) · [Umbriel](https://github.com/noctalia-dev/umbriel)
- [CachyOS](https://cachyos.org/)
