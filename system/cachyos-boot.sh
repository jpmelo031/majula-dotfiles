#!/usr/bin/env bash
# The boot settings on CachyOS (Limine + limine-mkinitcpio-hook), called by apply-system.sh.
# There the kernel entries in /boot/limine.conf are written by a tool: kernel options go in a
# drop-in of its own, and only the menu settings at the top of limine.conf are edited.
#
# MAJULA_ROOT points it at a copy of /etc and /boot instead of the real ones (for tests; then
# it does not rebuild anything).
set -euo pipefail

root=${MAJULA_ROOT:-}
defaults=$root/etc/default/limine
dropin=$root/etc/limine-entry-tool.d/50-majula.conf
hooks=$root/etc/mkinitcpio.conf
silent="quiet splash loglevel=3 rd.udev.log_level=3 udev.log_level=3 vt.global_cursor_default=0 fbcon=nodefer"

# Plymouth must be in the initramfs, and so must the screen's driver (kms): CachyOS leaves kms
# out, and the loading screen would start late, after a resolution change.
for f in "$hooks" "$defaults"; do
  [[ -e $f ]] && [[ ! -e $f.majula-orig ]] && cp "$f" "$f.majula-orig"
done
grep -Eq '^HOOKS=\(.*\bplymouth\b' "$hooks" ||
  sed -i -E 's/^(HOOKS=\(.*\b(systemd|udev)\b)/\1 plymouth/' "$hooks"
grep -Eq '^HOOKS=\(.*\bkms\b' "$hooks" ||
  sed -i -E 's/^(HOOKS=\(.*\b(modconf|autodetect)\b)/\1 kms/' "$hooks"
grep -Eq '^HOOKS=\(.*\bplymouth\b.*\)' "$hooks" && grep -Eq '^HOOKS=\(.*\bkms\b.*\)' "$hooks" ||
  { echo "    could not add plymouth and kms to HOOKS in $hooks" >&2; exit 1; }
echo "    $(grep '^HOOKS=' "$hooks")"

# Silent boot for every kernel, except the LTS one: it keeps the plain text boot, for when
# something goes wrong (the same idea as "Arch Linux (safe, text boot)" on Arch).
# A kernel's own line replaces the default one, so it needs the full options, root= included.
base=$(python3 - "$defaults" $silent <<'PY'
import re, sys
cmd = ""
try:
    for line in open(sys.argv[1]):
        m = re.match(r'\s*KERNEL_CMDLINE\[\s*"?default"?\s*\](\+?=)(.*)', line)
        if m:
            value = m.group(2).strip()
            if len(value) > 1 and value[0] == value[-1] and value[0] in "\"'":
                value = value[1:-1]
            cmd = value if m.group(1) == "=" else f"{cmd} {value}".strip()
except FileNotFoundError:
    pass
print(" ".join(o for o in cmd.split() if o not in sys.argv[2:]))
PY
)
install -d "$(dirname "$dropin")"
{
  echo "# Written by majula-dotfiles (system/cachyos-boot.sh)"
  echo "KERNEL_CMDLINE[default]+=$silent"
  [[ " $base" == *" root="* ]] && echo "KERNEL_CMDLINE[linux-cachyos-lts]=$base plymouth.enable=0"
} > "$dropin"
[[ " $base" == *" root="* ]] ||
  echo "    no root= in $defaults: the LTS kernel gets the silent boot too"

# The menu: hidden, hold a key while the notebook starts to see it.
esp=$(sed -n -E 's/^ESP_PATH="?([^"]*)"?.*/\1/p' "$defaults" 2>/dev/null | tail -n1)
conf=$root${esp:-/boot}/limine.conf
if [[ -f $conf ]]; then
  [[ -e $conf.majula-orig ]] || cp "$conf" "$conf.majula-orig"
  python3 - "$conf" <<'PY'
import re, sys
path = sys.argv[1]
lines = open(path).read().splitlines()
first = next((i for i, l in enumerate(lines) if l.lstrip().startswith("/")), len(lines))
drop = r"\s*(timeout|quiet|remember_last_entry)\s*:"
head = [l for l in lines[:first] if not re.match(drop, l, re.I)]
# remember_last_entry off: picking the LTS kernel once does not make it the default.
head = ["timeout: 1", "quiet: yes", "remember_last_entry: no"] + head
open(path, "w").write("\n".join(head + lines[first:]) + "\n")
PY
  echo "    $conf"
else
  echo "    $conf not found; the menu stays as it is"
fi

[[ -n $root ]] && exit 0

# The tool's own reading of the options. If a kernel would lose root= (it could not boot), the
# drop-in goes away and the entries are rebuilt with CachyOS' own options: text boot, but it boots.
for kernel in linux-cachyos linux-cachyos-lts; do
  pacman -Q "$kernel" &>/dev/null || continue
  if ! limine-entry-tool --get-cmdline "$kernel" 2>/dev/null | grep -q 'root='; then
    rm -f "$dropin"
    echo "    could not confirm root= for $kernel: kept CachyOS' own kernel options" >&2
    break
  fi
done
limine-mkinitcpio
