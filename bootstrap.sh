#!/usr/bin/env bash
# From a fresh CachyOS (installed with "No Desktop") or Arch to the whole Majula desktop:
# packages, dotfiles, boot and login, services and the extras. Run it as your user, not root.
# Safe to run again: it only does what is missing.
#   ./bootstrap.sh              everything
#   ./bootstrap.sh --no-apps    only the desktop (skips packages-apps.txt)
# Coming from another install? Run migrate/restore first (see migrate/PASSO-A-PASSO.md).
set -euo pipefail

repo="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$repo"
[[ $EUID -ne 0 ]] || { echo "Run it as your own user; it asks for the password when needed." >&2; exit 1; }
command -v pacman >/dev/null || { echo "This needs Arch or an Arch-based system." >&2; exit 1; }
apps=true
[[ ${1:-} == --no-apps ]] && apps=false

list() { grep -hv -E '^\s*(#|$)' "$@"; }

if [[ ! -d ds2-assets/build ]]; then
  echo "!! ds2-assets/build is missing: this would install the plain Majula look, without the Dark"
  echo "!! Souls II font, menu, cursor and loading screen. It comes in the migrate/ backup, or is"
  echo "!! built from the game with ds2-extract/extract."
  read -rp "Go on without it? [y/N] " answer
  [[ $answer == [yY]* ]] || exit 1
fi

echo "==> Packages"
if ! grep -q '^\[multilib\]' /etc/pacman.conf; then   # Steam and its 32-bit drivers live there
  printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' | sudo tee -a /etc/pacman.conf >/dev/null
fi
files=(packages.txt)
$apps && files+=(packages-apps.txt)
mapfile -t packages < <(list "${files[@]}")
sudo pacman -Syu --needed "${packages[@]}"

echo "==> AUR"
aur=$(command -v paru || command -v yay || true)
if [[ -z $aur ]]; then
  if pacman -Si paru &>/dev/null; then   # CachyOS has it ready
    sudo pacman -S --needed paru
    aur=paru
  else
    echo "    no paru or yay here: install one and run this again for packages-aur.txt" >&2
  fi
fi
if [[ -n $aur ]]; then
  mapfile -t packages < <(list packages-aur.txt)
  "$aur" -S --needed "${packages[@]}" || echo "    some AUR packages failed; run this again later" >&2
fi

echo "==> Claude Code"
[[ -x $HOME/.local/bin/claude ]] || curl -fsSL https://claude.ai/install.sh | bash ||
  echo "    could not install it now; see https://claude.com/claude-code" >&2

./install.sh

echo "==> VS Code extensions"
if command -v code >/dev/null; then
  while read -r extension; do
    code --install-extension "$extension" --force >/dev/null || echo "    $extension failed" >&2
  done < vscode/extensions.txt
fi

echo "==> Bash as the login shell (CachyOS starts with fish)"
[[ $(getent passwd "$USER" | cut -d: -f7) == */bash ]] || sudo usermod -s /bin/bash "$USER"

# Bluetooth pairings, the ZeroTier identity and the firewall rules of the old system, once.
old=$HOME/majula-migrate
if [[ -f $old/root.tar && ! -e $old/root.done ]]; then
  echo "==> Bluetooth, ZeroTier and firewall from the backup"
  sudo tar -C / -xpf "$old/root.tar" --numeric-owner
  sudo systemctl try-restart bluetooth.service zerotier-one.service || true
  touch "$old/root.done"
fi

echo "==> Services"
sudo systemctl enable NetworkManager.service fstrim.timer systemd-timesyncd.service
if $apps; then
  sudo systemctl enable ufw.service zerotier-one.service
  sudo ufw --force enable >/dev/null   # the default rules: nothing comes in, everything goes out
fi

if $apps && [[ -f $HOME/Projects/cobra-rgb-linux/PKGBUILD ]] && ! pacman -Q cobra-rgb-git &>/dev/null; then
  echo "==> Mouse colors (cobra-rgb)"
  (cd "$HOME/Projects/cobra-rgb-linux" && makepkg -si --needed) ||
    echo "    cobra-rgb failed; later: cd ~/Projects/cobra-rgb-linux && makepkg -si" >&2
fi

sudo bash system/apply-system.sh

echo
echo "All set. Reboot: the Dark Souls II screen comes up, then the desktop."
