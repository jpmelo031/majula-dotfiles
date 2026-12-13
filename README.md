# Majula dotfiles

A warm, dark Hyprland desktop for Arch Linux and CachyOS inspired by Majula from Dark Souls II: ember and gold on charcoal, with the sea at sunset as the wallpaper.

![Desktop](screenshots/desktop.png)

![Rice showcase: fastfetch, btop, cava, tty-clock and cbonsai](screenshots/rice.png)

![VS Code with the Majula theme](screenshots/vscode.png)

## What's inside

| Part | Files |
|---|---|
| Hyprland look, autostart and keybinds | `home/.config/hypr/majula.lua` |
| Second monitor: layout, brightness that follows the laptop, matched colors | `home/.config/hypr/majula.lua`, `scripts/screens`, `screens.conf` |
| Wallpaper, lock screen and idle | `home/.config/hypr/hyprpaper.conf`, `hyprlock.conf`, `hypridle.conf` |
| Bar, launcher and notifications | `home/.config/waybar/`, `rofi/`, `swaync/` |
| Bonfire menu (Dark Souls II style launcher) | `home/.config/hypr/scripts/bonfire`, `home/.config/rofi/bonfire.rasi` |
| Dark Souls II font, menu art, cursor, loading screen and the Qt theme, built from your copy of the game | `ds2-extract/` (see its [README](ds2-extract/README.md)) |
| Qt apps (Dolphin) in Dark Souls II style | `home/.config/Kvantum/`, `home/.config/qt6ct/` |
| An equalizer for each sound device, loaded by itself | `home/.local/share/easyeffects/` |
| Recording: a key that saves the last 30 s, OBS on its own workspace | `scripts/obs-clip`, `home/.config/hypr/majula.lua` |
| Phone mirror (scrcpy) without a terminal | `scripts/scrcpy-launch` |
| Games and sound that keep up on 2 cores: realtime audio, a game-friendly scheduler | `home/.config/pipewire/`, `system/apply-system.sh` |
| Terminal | `home/.config/kitty/kitty.conf` |
| GTK, Qt and KDE apps (Dolphin) in dark Majula | `home/.config/gtk-3.0/`, `gtk-4.0/`, `qt6ct/`, `kdeglobals`, `home/.local/share/color-schemes/` |
| VS Code theme and settings | `vscode/majula-theme/`, `home/.config/Code/User/settings.json` |
| Rice showcase | `home/.config/hypr/scripts/rice`, `home/.config/fastfetch/`, `cava/`, `btop/` |
| Keypad keyboard option | `home/.config/xkb/` |
| Login screen (SDDM), boot screen, Limine and system settings | `system/` |
| Moving to a new install: encrypted backup and restore | `migrate/` |
| Package lists: the desktop, the everyday apps and the AUR ones | `packages.txt`, `packages-apps.txt`, `packages-aur.txt` |
| A Windows with the same look, performance and cleanup | `windows/` |

The setup targets one notebook (Samsung 300E5M, 1366x768, Hyprland 0.57 with the Lua config under UWSM, SDDM, ABNT2 keyboard), so sizes are tuned for that screen, plus an LG W1943 monitor (also 1366x768) on its left.

## Install

On a fresh CachyOS (installed with "No Desktop" and Limine) or Arch, with the Dark Souls II art in place (see below):

```bash
./bootstrap.sh              # or --no-apps for the desktop alone
```

It installs the packages, the dotfiles, the boot and login screens, the services and the extras, and can be run again. Then reboot. **Moving from another install?** Start with [`migrate/PASSO-A-PASSO.md`](migrate/PASSO-A-PASSO.md) (in Portuguese).

The same steps by hand:

1. Install the packages:

   ```bash
   grep -hv '^#' packages.txt packages-apps.txt | sudo pacman -S --needed -
   grep -v '^#' packages-aur.txt | paru -S --needed -
   ```

2. Optional, needs Dark Souls II: Scholar of the First Sin from Steam. Build the Dark Souls II look from the game files: the bonfire menu, the Drangleic font, the loading screen, the cursor and the Qt theme (they stay in `ds2-assets/`, which git ignores):

   ```bash
   ds2-extract/extract
   ```

   The game is only needed to build it. `ds2-assets/` is about 50 MB and goes in the `migrate/` backup, so a new install gets the look without the game. Without it, everything keeps the plain Majula look and the boot stays as it was.

3. Copy the dotfiles into your home folder. Files that would be replaced are backed up to `~/.local/state/majula-backup/` first.

   ```bash
   ./install.sh
   ```

4. Apply the parts that need root: the SDDM login theme, automatic login, the Dark Souls II loading screen and silent boot, Limine, Num Lock from boot, the ABNT2 keymap, Bluetooth, the lid and hibernation rules, the game-friendly scheduler and the graphics chip's timeout.

   ```bash
   sudo bash system/apply-system.sh
   ```

5. Reboot.

## Moving to a new install

`migrate/backup FOLDER` packs what cannot be downloaded again into one encrypted backup (AES-256, with a passphrase): SSH keys and known hosts, the conversations with Claude, projects, the browser profile, OBS, game saves, the Dark Souls II art, Wi-Fi networks, Bluetooth pairings, the ZeroTier identity and firewall rules. `--list` shows it all with sizes and writes nothing. It never leaves an open copy on a disk, splits into 3 GB pieces (FAT pen drives) and opens the result again to check it. `migrate/restore` travels with the backup and puts everything back.

None of that belongs in this repo, which is public.

## Keybinds

| Keys | Action |
|---|---|
| `Super + Q` | Terminal (kitty) |
| `Super + R` | Bonfire menu (again closes it) |
| `Super + E` | Files (Dolphin) |
| `Super + B` | Browser (Zen) |
| `Super + C` | Close window |
| `Super + F` | Fullscreen |
| `Super + V` | Toggle floating |
| `Super + L` | Lock screen |
| `Super + Escape` | Burn: lock, log out, suspend, reboot, shut down |
| `Super + Shift + V` | Item box: clipboard history |
| `Super + Shift + R` | Open or close the rice showcase |
| `F9` | Save the last 30 s of OBS as a clip |
| `Print` / `Shift + Print` | Screenshot of an area or of the screen in focus (saved and copied) |
| `Super + 1..0` or `Super + keypad 1..0` | Switch workspace (add `Shift` to move the window): 1-5 on the notebook, 6-10 on the monitor |
| `Shift + keypad 1..0` | `! @ # $ % ¨ & * ( )`, like the number row |
| `AltGr + F1` / `AltGr + F4` | Send `F2` / `F5` |

The last three rows exist because the notebook's `5`, `6`, `F2` and `F5` keys are broken. The keypad always types numbers, whatever the Num Lock state.

## Rice

`rice` (or `Super + Shift + R`) opens fastfetch, btop, cava, tty-clock and cbonsai as neat panels on an empty workspace of the screen in focus. Run it again to close them. Each panel also runs alone: `rice fetch`, `rice top`, `rice cava`, `rice clock` and `rice bonsai`. `pipes.sh` and `cmatrix` are installed too.

## Second monitor

The LG W1943 sits to the left of the notebook and runs at its panel's own 1366x768 (its EDID asks for 1360x768, which it would stretch), so both screens line up pixel for pixel and the bonfire menu fits either one. Workspaces 1-5 live on the notebook and 6-10 on the monitor, as numbered in each bar. Without the monitor, the notebook goes back to being the only screen on its own.

**Brightness.** The monitor is plugged in through an HDMI-to-VGA adapter, which does not carry DDC/CI, so its own brightness cannot be set from the computer. `scripts/screens` (started with Hyprland) dims it with a gamma ramp instead, following the notebook's backlight: the brightness keys, scrolling on the bar's brightness and hypridle's dimming move both screens. The ramp only darkens, and only the monitor's own backlight makes its black darker, so its menu was set once (brightness 60, contrast 100) to match the notebook at 70%; `follow = 70` in `screens.conf` says so. Above 70% the monitor stays at its full.

**Colors.** Both screens use `cm = "edid"`: Hyprland converts colors for each panel's primaries (read from its EDID), so the theme looks the same on both; only very saturated colors (pure red, green, blue) stay stronger on the monitor, since the notebook's panel cannot show them. White balance is set per screen in `screens.conf` (`white = 0.88 0.92 1` takes the monitor's yellow out). To compare the two, `screens test` puts the same test card on every screen; after editing `screens.conf`, run `screens reload`.

## Bluetooth

Click the Bluetooth icon in the bar (left of Wi-Fi) to connect or disconnect a paired device, or to turn Bluetooth on and off. Right-click it, or pick "Pair a new device", to open Blueman and pair something new.

## Bonfire menu

`Super + R` (or the icon at the left of the bar) opens the bonfire menu, drawn like the one in Dark Souls II when you rest at a bonfire:

| Entry | What it does |
|---|---|
| Travel | Apps, grouped into areas (Games, Internet, Development, Multimedia...) |
| Attune spells | Sound: open the equalizer, load a preset, bypass the effects |
| Burn | Lock, log out, suspend, reboot, shut down |
| Item box | Clipboard history |

Esc goes back one menu, like B in the game. Typing filters the list; on the first menu and on Travel it also lists every app whose name matches, best match first. Each part also opens on its own: `bonfire travel`, `bonfire attune`, `bonfire burn`, `bonfire items`.

## Sound

EasyEffects runs in the background (no window until you open it) and loads a preset by itself when the output changes:

| Output | Preset | What it does |
|---|---|---|
| Notebook speakers | Flat | Nothing |
| Redragon H510 Zeus-X (USB) | Redragon H510 Zeus-X AutoEQ | Its measured AutoEQ curve |
| Redragon Zeus (Bluetooth) | Redragon H510 Zeus-X AutoEQ | The same curve |
| AL-5290 speaker (Bluetooth) | Caixinha AL-5290 | Made by ear: more bass around 95 Hz, meant for 100% volume |

Also there: Redragon Zeus (mono, for a headset receiver that only carries one channel, with a 16-band equalizer and a limiter), Earbud P2 AutoEQ and generico. Open the equalizer from Attune spells and save over the preset after tuning. The headset was renamed for every app with:

```bash
busctl set-property org.bluez /org/bluez/hci0/dev_41_42_C3_40_87_A3 org.bluez.Device1 Alias s "Redragon Zeus"
```

## Recording

"OBS Clips" in the app list opens OBS with the replay buffer on, and `F9` saves the last 30 s to `~/Videos/Clipes` (`scripts/obs-clip` talks to OBS over its websocket, because OBS' own global hotkeys do not work on Wayland). The profile records 1364x768 at 60 fps through the HD 620's encoder (VAAPI, CQP 20): about 10% of the processor and no skipped frames with a game open. OBS stays on workspace 10 and never takes the focus from a game. The profiles, scenes and microphone filters are in the `migrate/` backup, since OBS keeps its passwords and stream keys next to them.

To edit, Kdenlive (`packages-apps.txt`) with proxy clips turned on (Settings > Configure Kdenlive > Proxy Clips) keeps the preview smooth on this processor.

## Under load

The i5-7200U has 2 cores (4 threads), so a game takes most of it, and anything else that starts (a file manager, a browser, typing in an Electron app) used to make the game's sound crackle and its frame rate drop:

- **Sound**: `rtkit` lets PipeWire, WirePlumber and EasyEffects run their audio threads at realtime priority, ahead of everything else, and `home/.config/pipewire/` keeps app buffers at 512 samples or more (about 11 ms), so a busy moment no longer empties them. Check it with `ps -L -o cls,rtprio,comm -C pipewire`: `data-loop.0` should show `RR 20`.
- **Processor**: `apply-system.sh` runs `scx_bpfland` (a sched_ext scheduler, `majula-scheduler.service`), which runs a game's frames, input and the window in use ahead of busy background work. With a 60 fps test "game" next to 3 programs keeping the processor full, the kernel's own scheduler dropped 18.5% of the frames, `scx_lavd` 1.8% and bpfland none. `systemctl disable --now majula-scheduler` goes back to the kernel's own scheduler at once.
- **Stability**: the desktop died without a word three times in November 2026. Two changes came out of it: `HYPRLAND_NO_RT=1` (`home/.config/uwsm/env`), because the kernel kills a realtime process that runs 200 ms without a pause (the likely cause, not proven), and 2 s instead of 640 ms before the kernel resets a busy graphics chip (`/etc/tmpfiles.d/i915-preempt-timeout.conf`). `scripts/keep-log` keeps Hyprland's log in `~/.local/state/hypr-crashlogs`: after a crash, look at `previous.log`.
- **Desktop**: Hyprland's `render:new_render_scheduling` switches to triple buffering when the shared HD 620 is late with a frame, instead of waiting a whole refresh.

## Boot

With the DS2 art built and `plymouth` installed, `apply-system.sh` hides all boot text and shows the Dark Souls II loading screen instead: the book, the bonfire burning in the corner and one random item (of 48 picked when the theme was built) with its description. It fades in from black, the item a moment later like in the game, stays at least about 10 seconds (time to read the item; `/usr/local/lib/majula/hold-loading-screen`), and fades back to black. Then the desktop starts directly (automatic login). Shutting down and rebooting show the same screen for 5 seconds and power off once it has faded to black (`majula-hold-shutdown-screen.service`). Run `ds2-extract/extract boot` and `apply-system.sh` again for 48 new items.

The password is still asked by the lock screen (lid, idle, `Super + L`). To get the login screen back at boot, delete `/etc/sddm.conf.d/20-majula-autologin.conf`.

The Limine menu is hidden; hold any key while the notebook starts to see it. For when something goes wrong, it has a second entry that boots with all the usual text and no splash: "Arch Linux (safe, text boot)" on Arch, the `linux-cachyos-lts` kernel on CachyOS.

On CachyOS, `system/cachyos-boot.sh` does this part through the distribution's own tools: the kernel options go in `/etc/limine-entry-tool.d/50-majula.conf`, and `plymouth` and `kms` in the initramfs (CachyOS leaves `kms` out). The originals stay next to the files as `.majula-orig`.

## Dual boot with Windows

This notebook had Windows until 2026-11-20; the disk is all Linux now, and the bonfire menu no longer offers it. On Arch, `apply-system.sh` still adds Windows to the Limine menu when it finds one, and keeps a second copy of Limine with its own firmware entry ("Majula (Limine)"), because the Windows installer replaces the first. Run it before and after installing Windows.

## Windows

Windows gets the same look where it lets you change it, plus a performance and cleanup pass. From Arch, `sudo bash windows/copy-to-windows` puts a "Majula" folder on the Windows desktop. It refuses while Windows is hibernated by Fast Startup, since writing to it then can corrupt it. In Windows, run the folder's two scripts; each asks for admin rights and can be run again.

**1 - Majula theme** (`windows/theme.ps1`)

- The Majula wallpaper on the desktop and the lock screen, without Spotlight pictures or tips
- Dark mode with the gold accent (`#D1A35C`), saved as the "Majula" theme in Settings
- The game's cursor (only the arrow, like on Arch), also listed as the "Majula" pointer scheme
- Drangleic and JetBrainsMono Nerd Font installed
- Windows Terminal with kitty's colors, font, opacity and padding (its old settings are kept as `settings.json.majula-backup`)
- VS Code with the Majula theme, and the Arch settings added on top of the existing ones (also backed up)

**2 - Performance and cleanup** (`windows/tune.ps1`)

- Clock in UTC, and Fast Startup and hibernation off, for the dual boot
- Ultimate Performance power plan: the CPU stays at full speed, on battery too. The screen turns off after 15 minutes; no sleep when plugged in
- No animations or transparency (shadows and font smoothing stay), Game Mode on, background game recording off
- No ads, tips, suggested apps or web results in Start; no advertising ID, feedback prompts or telemetry service (DiagTrack); Windows Update downloads only from Microsoft
- No Widgets or Task View button, search as an icon, file extensions shown, Explorer opens on This PC
- Removes preinstalled extras such as Clipchamp, News, Weather, Solitaire, Teams, the new Outlook, Copilot and promoted apps (Spotify, TikTok...), when present. Store, Edge, OneDrive, Xbox and the basic apps stay
- Clears temporary files and old update files

Left alone on purpose: the system font (Windows has no setting for it, and registry tricks leave parts of it broken) and the Windows boot animation (changing it means patching boot files, which can break the dual boot). To pick another lock screen picture later, delete the `HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP` key.

## Idle

The screen dims after 5 minutes, locks after 10 and turns off after 15. The notebook never hibernates, and closing the lid only locks it.

## Keeping the repo up to date

After changing something on the machine, copy the tracked files back and commit:

```bash
./sync.sh
git diff
```

## Palette

| Name | Hex | Used for |
|---|---|---|
| Background | `#0E1114` | Base of everything |
| Surface | `#171C20` | Panels and sidebars |
| Elevated | `#20272C` | Menus and popups |
| Border | `#465056` | Inactive borders |
| Text | `#DDD6C6` | Main text |
| Muted | `#A39B8C` | Secondary text |
| Accent | `#D1A35C` | Gold highlights |
| Ember | `#E0783E` | Focus and the active border |
| Info | `#7899A2` | Links and info |
| Success | `#87996D` | Strings and success |
| Danger | `#C06452` | Errors |

Fonts are Drangleic (traced from the game: the bonfire menu, the bar, notifications and Qt apps), Inter (GTK apps), JetBrainsMono Nerd Font (terminal and code) and Cormorant Garamond (the lock screen clock). Icons are Papirus-Dark with brown folders (Papirus-Dark-Majula, made by `install.sh`). The cursor is the game's menu cursor (Drangleic).

Qt apps like Dolphin use the Kvantum theme Drangleic: the dark leather of the in-game menus, the bonfire menu's orange bar for selections and the game's colours. Notifications (swaync) use the same leather.
