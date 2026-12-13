# Dotfiles with GNU Stow

The NixOS flake in `~/my-flake` supplies the applications and system services.
Home Manager owns GTK, Qt, and cursor settings. Stow owns the application
configs below.

## Fresh setup

Preview the links by running these commands with `--simulate --verbose=2`
first. Resolve any existing-file conflicts before applying them.

```sh
stow --dir="$HOME/.dotfiles" --target="$HOME" \
  alacritty bashrc fish ghostty hyprland mako mpv networkmanager-dmenu \
  nvim starship swaylock tmux uwsm waybar wlogout wofi yazi zsh

stow --dir="$HOME/.dotfiles" --target="$HOME" --no-folding qalc
```

Use `--no-folding` for `qalc` so Qalculate writes exchange-rate caches and
history into real local directories while Stow links the tracked config and
custom definitions.

## Separate setup

- **Keyd:** The active rules live at `/etc/keyd/default.conf`. NixOS enables
  the service, but the rules in `keyd/default.conf` must be deployed
  separately. On a fresh install, check the device IDs against the new
  keyboard, then install the file with
  `sudo install -D -m 0644 "$HOME/.dotfiles/keyd/default.conf" /etc/keyd/default.conf`.
  Restart `keyd.service` if it is already running. Do not stow `keyd` into
  your home directory.
- **Pyprland:** The `hyprland` package supplies `~/.config/hypr/pyprland.toml`.
  The top-level `pypr` package is a legacy copy. The ChatGPT scratchpad
  (`Super+G`) expects the Chrome web app in the `Default` profile. Install
  it in that profile and update `--app-id` in the scratchpad command if
  Chrome assigns a different ID.
- **Rofi and wallpapers:** Restore the Rofi launcher under
  `~/.config/rofi/launchers/type-2/`, including its `shared/` directory,
  and `~/.config/rofi/colors/onedark.rasi`. Restore `wall2.jpeg` and
  `Garuda-TilliDie-cube-105.png` under `~/Documents/998 wallpapers/`, or
  update their paths in `hyprland/.config/hypr/hyprland.lua` and
  `wlogout/.config/wlogout/layout`.
- **Yazi:** The flavor is disabled by default. On a fresh clone, initialize the
  pinned `yazi/.config/yazi/flavors` submodule before enabling the flavor in
  `yazi/.config/yazi/theme.toml`. Leave an existing manual flavor install in
  place.

`bash_profile`, `dot_profile`, `ranger`, and `Xresources` are opt-in.
The legacy `.profile` sets Hyprland-specific session variables globally; leave
it unstowed on a system that also runs GNOME.
