## 2026-12-06

- Add `recipes/login-screen` to set a plain black LightDM greeter (no image, avatar or icons) through the existing lightdm-gtk-greeter config; no new package, because the current greeter already supports it.
- Back up the original greeter config as `.orig` on first install so the change can be undone.
- Fix i3 config bugs: `XF86MonBrighnessDown` typo, `$w3` typo, `$refresh_i3status` defined after use, and an unused `$bg-color` with a stray `=`.
- Switch i3 brightness keys from `xbacklight` to `brightnessctl`, which `recipes/scripts/i3wm.sh` already installs, because `xbacklight` fails on many modern drivers.
- Add i3 locking: `$mod+Escape`, a lock entry in the system mode, and `xss-lock` with a 10-minute idle timeout so the screen locks on suspend and on idle.
- Add i3 behavior options (auto back-and-forth, 2 px borders, smart edge borders, no focus follows mouse). Remove the duplicate `$mod+Shift+c` terminal binding.
- Replace the plain greeter with a custom GTK theme `ascii-black` (black background, white text, 1 px white borders, no rounded corners, JetBrains Mono 20 pt, inverted colors on focus) to get a terminal look; the greeter config has no text color or border options, so a theme is the only way.
- `recipes/login-screen.sh` now also installs the theme to `/usr/share/themes/ascii-black`.
- Switch `$mod+Return` from urxvt to kitty (already installed) to try a modern terminal with color emoji support; add a minimal `misc/.config/kitty/kitty.conf` (JetBrains Mono 14).
- Add an i3 startup layout: `herdr` in a kitty window on workspace 1 and two kitty windows on workspace 4, placed by `assign` on window class (`herdr`, `term-ws4`), because `assign` is stable across startup timing.
- Update `recipes/scripts/i3wm.sh`: add the packages the new i3 config needs (`xss-lock`, `x11-xserver-utils`, `kitty`, `fonts-noto-color-emoji`, `fonts-font-awesome`) and symlink the i3, i3status and kitty configs from the repo, so the live config cannot drift from the repo again. An existing real directory is kept as `.orig`.
- Fix i3status battery: use `battery all` instead of `battery 1`, because this machine has only `BAT0` and the bar showed nothing for the battery.
- Add `eDP1` as a fallback output for workspaces 1 to 3 so they stay visible without the `DP1-1` monitor; raise the volume key step from 1 to 5% because 1 step was too slow.
- Remove `misc/i3_config.sh` (replaced by the symlinks in `recipes/scripts/i3wm.sh`) and rewrite `recipes/scripts/fonts.sh`: the quoted `"~/tmp"` created a literal `~` directory, so use `mktemp -d` and clean up on exit.
- Replace dmenu with rofi as the i3 launcher: `$mod+d` apps, `$mod+Shift+d` commands, `$mod+Tab` windows. A rofi theme (`misc/.config/rofi/ascii.rasi`) matches the black and white style of the login screen; `drun` lists only real applications, unlike `dmenu_run`, which lists every executable in `$PATH`.
- Link `rofi` config in `recipes/scripts/i3wm.sh`.
- Add kitty font size keys `ctrl+plus`, `ctrl+minus` (1 pt step) and `ctrl+0` (reset): the old urxvt `font-size` extension used `ctrl+plus` and `ctrl+minus`, but kitty defaults need `ctrl+shift+equal`, `ctrl+shift+plus` or `ctrl+shift+minus`, and on the Spanish layout shift+plus gives `*` and `=` needs shift+0, so the defaults do not fire.
- Fix rofi colors: the theme was never loaded because `@import` in `config.rasi` did not replace the default theme, so use `@theme "ascii"` with the file in `rofi/themes/`. Also fix the selected-row selector (`element selected.normal`) and make `element-text` inherit its colors; the old `element selected` selector matched nothing.
- Raise rofi font from JetBrains Mono 14 to 18 for readability on the 2560x1440 screen.
- Add `$mod+b` to launch Google Chrome, the default browser, which `assign` already places on workspace 3.
- Save autorandr, flameshot, htop, mc, gtk-3.0 and mimeapps.list under `misc/.config`, next to the i3, kitty and rofi configs, so one repo restores the desktop setup. Tokens and state (Code, google-chrome, gh, herdr, pulse, dconf, brightness) stay out.
- Add `recipes/scripts/config.sh` to symlink every entry of `misc/.config` to `~/.config`, and call it from `i3wm.sh`, so the link logic exists once.
- Add `recipes/gpu.sh` to force the Xorg `modesetting` driver on the Intel HD 620: the legacy `xserver-xorg-video-intel` driver asks for the `i965` Mesa driver, which Mesa 25 no longer ships, so X falls back to software GL (llvmpipe). kitty then renders on the CPU and used 100% of it, which made it feel slower than urxvt.
- Replace the `$mod+Shift+e` letter mode with a rofi power menu (`rofi/powermenu.sh`): a visible list, and a yes/no confirmation before logout, reboot and poweroff, because those ran immediately on one key press. The old mode stays on `$mod+Shift+Escape` as a fallback that does not depend on rofi.
- Add a rofi quick settings menu on `$mod+Shift+s` (`rofi/settings.sh`: wifi via nmcli, bluetooth via bluetoothctl, audio via pavucontrol, display via autorandr profiles); the scripts live in the rofi config directory so `config.sh` links them with it.
- Start `dunst` at login and bind `$mod+Print` to `flameshot gui`; both were installed but unused.
- Fix `recipes/gpu.sh`: a plain `Device` section only became a secondary GPU device, so X still drove the screen with the intel driver (log: `intel(0): SNA initialized`, `DRISWRAST`) and kitty stayed on llvmpipe. Use an `OutputClass` that matches the `i915` kernel driver, as the stock `10-amdgpu.conf` does.
- Add `recipes/system-fixes.sh` to apply the boot-check fixes in one run: make the unreachable NFS share on-demand (`noauto,x-systemd.automount,x-systemd.mount-timeout=10,nofail`) because `auto` delayed every boot by 90 s, redo the GPU config, free disk space (apt cache, journal) because root was 94% full, and install the icon theme dunst warns about. It needs sudo, so it is run by hand.

## 2026-12-25

- Replace the `o` alias (`cmd.exe /c start`) with a function in `zsh/zfunctions.zsh`: it uses `cmd.exe /c start` on WSL and `xdg-open` (detached) on Linux. An alias cannot pick a command by platform, and `cmd.exe` does not exist on native Linux hosts.
