#!/usr/bin/env bash
# Umbriel + Noctalia v5 — CachyOS rice installer
# Installs packages, configs, wallpapers and assets on a fresh system.
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES=(umbriel noctalia foot luciole brave-origin-bin paru)

# ── Colors ───────────────────────────────────────────────────────────────────
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ]; then
  BOLD=$'\e[1m'; DIM=$'\e[2m'; RESET=$'\e[0m'
  ACCENT=$'\e[38;5;110m'; BLUE=$'\e[38;5;75m'; GRAY=$'\e[38;5;245m'
  GREEN=$'\e[38;5;114m'; YELLOW=$'\e[38;5;221m'; RED=$'\e[38;5;203m'
  CLEAR=$'\e[2K\r'
else
  BOLD=''; DIM=''; RESET=''; ACCENT=''; BLUE=''; GRAY=''
  GREEN=''; YELLOW=''; RED=''; CLEAR=''
fi

# ── Output helpers ───────────────────────────────────────────────────────────
banner() {
  printf '\n'
  printf '  %s%s┌────────────────────────────────────────────────┐%s\n' "$BOLD" "$ACCENT" "$RESET"
  printf '  %s%s│%s  %sUmbriel + Noctalia v5%s  %s·  CachyOS rice%s       %s%s│%s\n' \
    "$BOLD" "$ACCENT" "$RESET" "$BOLD" "$RESET" "$GRAY" "$RESET" "$BOLD" "$ACCENT" "$RESET"
  printf '  %s%s│%s  %sone-command installer%s                         %s%s│%s\n' \
    "$BOLD" "$ACCENT" "$RESET" "$GRAY" "$RESET" "$BOLD" "$ACCENT" "$RESET"
  printf '  %s%s└────────────────────────────────────────────────┘%s\n\n' "$BOLD" "$ACCENT" "$RESET"
}

step() {
  printf '\n  %s%s▸ %s%s\n' "$BOLD" "$BLUE" "$1" "$RESET"
}
ok()   { printf '    %s✓%s %s\n' "$GREEN" "$RESET" "$1"; }
info() { printf '    %s•%s %s%s%s\n' "$GRAY" "$RESET" "$GRAY" "$1" "$RESET"; }
warn() { printf '    %s!%s %s\n' "$YELLOW" "$RESET" "$1"; }
die()  { printf '\n  %s✗ %s%s\n\n' "$RED" "$1" "$RESET" >&2; exit 1; }

spinner() {
  local pid=$1 msg=$2
  local frames=('⠋' '⠙' '⠹' '⠸' '⠼' '⠴' '⠦' '⠧' '⠇' '⠏')
  local i=0 rc=0
  if [ ! -t 1 ]; then
    wait "$pid" || rc=$?
    return "$rc"
  fi
  tput civis 2>/dev/null || true
  while kill -0 "$pid" 2>/dev/null; do
    printf '%s    %s%s%s %s%s%s' "$CLEAR" "$ACCENT" "${frames[$((i % ${#frames[@]}))]}" "$RESET" "$GRAY" "$msg" "$RESET"
    i=$((i + 1))
    sleep 0.1
  done
  wait "$pid" || rc=$?
  tput cnorm 2>/dev/null || true
  printf '%s' "$CLEAR"
  return "$rc"
}

# ── Preflight ────────────────────────────────────────────────────────────────
[ "$(id -u)" -eq 0 ] && die "Run this as your normal user, not root (it calls sudo itself)."
for f in config/umbriel/config.toml config/noctalia/config.toml config/fastfetch/config.jsonc \
         assets/monster_fastfetch.png assets/wallpapers; do
  [ -e "$DIR/$f" ] || die "Missing installer file: $f (run install.sh from inside the ricing-setup folder)."
done

banner

# ── 1. Packages ──────────────────────────────────────────────────────────────
step "Installing packages"
info "${PACKAGES[*]}"
info "You may be prompted for your sudo password."
sudo -v || die "sudo authentication failed."

LOG="$(mktemp)"
( sudo pacman -S --needed --noconfirm "${PACKAGES[@]}" >"$LOG" 2>&1 ) &
if ! spinner "$!" "Installing packages with pacman…"; then
  cat "$LOG" >&2; rm -f "$LOG"
  die "Package installation failed — see pacman output above."
fi
rm -f "$LOG"
ok "All packages installed."

# ── 2. Assets ────────────────────────────────────────────────────────────────
step "Copying wallpapers & assets"
mkdir -p "$HOME/Pictures/wallpapers" "$HOME/Pictures/Screenshots" \
         "$HOME/Videos" "$HOME/Downloads/images"
cp -a "$DIR/assets/wallpapers/." "$HOME/Pictures/wallpapers/"
cp -a "$DIR/assets/monster_fastfetch.png" "$HOME/Downloads/images/monster_fastfetch.png"
ok "$(find "$DIR/assets/wallpapers" -maxdepth 1 -type f | wc -l) wallpapers → ~/Pictures/wallpapers"
ok "monster_fastfetch.png → ~/Downloads/images"

# ── 3. Configs ───────────────────────────────────────────────────────────────
step "Installing configs"
mkdir -p "$HOME/.config/umbriel" "$HOME/.config/noctalia" "$HOME/.config/fastfetch"
STAMP="$(date +%Y%m%d-%H%M%S)"
for f in umbriel/config.toml umbriel/noctalia.toml noctalia/config.toml fastfetch/config.jsonc; do
  target="$HOME/.config/$f"
  if [ -f "$target" ]; then
    cp -a "$target" "$target.bak-$STAMP"
  fi
  sed "s|/home/drago|$HOME|g" "$DIR/config/$f" > "$target"
done
ok "Umbriel, Noctalia and Fastfetch configs installed"
[ -f "$HOME/.config/fastfetch/config.jsonc.bak-$STAMP" ] && info "Previous configs backed up with .bak-$STAMP"

# ── 4. Noctalia state ────────────────────────────────────────────────────────
step "Seeding Noctalia state"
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
  ok "Default wallpaper set to \$.jpg"
else
  info "Existing Noctalia settings kept"
fi

# ── 5. Validate ──────────────────────────────────────────────────────────────
step "Validating configuration"
if OUT="$(umbriel config validate 2>&1)"; then
  ok "Umbriel: $OUT"
else
  printf '%s\n' "$OUT" >&2
  die "Umbriel config validation failed."
fi
if OUT="$(noctalia config validate 2>&1)"; then
  ok "Noctalia: config valid (plugin warnings clear after first launch)"
else
  printf '%s\n' "$OUT" >&2
  die "Noctalia config validation failed."
fi

# ── Done ─────────────────────────────────────────────────────────────────────
printf '\n  %s%s──────────────────────────────────────────────────%s\n' "$DIM" "$ACCENT" "$RESET"
printf '\n  %s%sReady!%s\n\n' "$BOLD" "$GREEN" "$RESET"
printf '  %sNext steps%s\n' "$BOLD" "$RESET"
printf '  %s1.%s Log out (or reboot)\n' "$ACCENT" "$RESET"
printf '  %s2.%s At the SDDM login screen, choose the %sUmbriel%s session\n' "$ACCENT" "$RESET" "$BOLD" "$RESET"
printf '  %s3.%s Log in — Noctalia starts automatically\n' "$ACCENT" "$RESET"
printf '     %s(first launch may take a minute while it fetches plugins)%s\n' "$GRAY" "$RESET"
printf '  %s4.%s Change wallpaper with %sMod+Alt+W%s (%sMod+Shift+W%s = random)\n\n' \
  "$ACCENT" "$RESET" "$BOLD" "$RESET" "$BOLD" "$RESET"

printf '  %sKeybinds%s\n' "$BOLD" "$RESET"
printf '  %sMod+Space%s launcher   %sMod+C%s control center   %sMod+T%s foot\n' \
  "$ACCENT" "$RESET" "$ACCENT" "$RESET" "$ACCENT" "$RESET"
printf '  %sMod+E%s luciole     %sMod+B%s brave-origin     %sMod+O%s overview\n' \
  "$ACCENT" "$RESET" "$ACCENT" "$RESET" "$ACCENT" "$RESET"
printf '  %sMod+Q%s close       %sMod+Escape%s quit        %sMod+Shift+L%s lock\n' \
  "$ACCENT" "$RESET" "$ACCENT" "$RESET" "$ACCENT" "$RESET"
printf '  %sPrint%s screenshot  %sMod+Shift+Comma%s settings\n\n' \
  "$ACCENT" "$RESET" "$ACCENT" "$RESET"
