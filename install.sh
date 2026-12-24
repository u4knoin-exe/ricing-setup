#!/usr/bin/env bash
# Re-installs the Umbriel + Noctalia v5 rice (from 911Akashh/Ricing-stuffs,
# adapted for CachyOS) on a fresh system.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$(id -u)" -eq 0 ]; then
  echo "Run this as your normal user, not root (it calls sudo itself)." >&2
  exit 1
fi

echo "==> [1/5] Installing packages (sudo password required)"
sudo pacman -S --needed umbriel noctalia foot luciole brave-origin-bin paru

echo "==> [2/5] Copying wallpapers and assets"
mkdir -p "$HOME/Pictures/wallpapers" "$HOME/Pictures/Screenshots" \
         "$HOME/Videos" "$HOME/Downloads/images"
cp -a "$DIR/assets/wallpapers/." "$HOME/Pictures/wallpapers/"
cp -a "$DIR/assets/monster_fastfetch.png" "$HOME/Downloads/images/monster_fastfetch.png"

echo "==> [3/5] Installing configs"
mkdir -p "$HOME/.config/umbriel" "$HOME/.config/noctalia" "$HOME/.config/fastfetch"
if [ -f "$HOME/.config/fastfetch/config.jsonc" ]; then
  cp -a "$HOME/.config/fastfetch/config.jsonc" \
        "$HOME/.config/fastfetch/config.jsonc.bak-$(date +%Y%m%d-%H%M%S)"
fi
for f in umbriel/config.toml umbriel/noctalia.toml noctalia/config.toml fastfetch/config.jsonc; do
  sed "s|/home/drago|$HOME|g" "$DIR/config/$f" > "$HOME/.config/$f"
done

echo "==> [4/5] Seeding Noctalia state (default wallpaper + skip setup wizard)"
mkdir -p "$HOME/.local/state/noctalia"
touch "$HOME/.local/state/noctalia/.setup-complete"
if [ ! -f "$HOME/.local/state/noctalia/settings.toml" ]; then
  WALL="$HOME/Pictures/wallpapers/\$.jpg"
  cat > "$HOME/.local/state/noctalia/settings.toml" <<EOF
[wallpaper.default]
path = "$WALL"

[wallpaper.last]
path = "$WALL"
EOF
fi

echo "==> [5/5] Validating configs (plugin warnings clear after first launch)"
umbriel config validate
noctalia config validate || true

cat <<'EOF'

All done!

Next:
  1. Log out (or reboot).
  2. At the SDDM login screen, pick the "Umbriel" session.
  3. Log in. Noctalia starts automatically; the first launch may take a
     minute or two while it downloads the enabled plugins.
  4. Pick a wallpaper with Mod+Alt+W (Mod+Shift+W = random).

Handy keybinds:
  Mod+Space launcher | Mod+C control center | Mod+T foot | Mod+E luciole
  Mod+B brave-origin | Mod+O overview | Mod+Q close | Mod+Escape quit session
  Mod+Shift+L lock | Print screenshot | Mod+Shift+Comma settings
EOF
