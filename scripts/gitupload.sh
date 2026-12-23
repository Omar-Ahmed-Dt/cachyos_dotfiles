#!/bin/bash
# Mirror <src_dir>/<pattern>... into <dest_dir>; anything else in dest_dir is deleted.
# Use "dir/***" to include a whole sub directory.
sync_files() {
    local src="$1" dest="$2"
    shift 2
    local filters=()
    for pattern in "$@"; do
        filters+=(--include="$pattern")
    done

    mkdir -p "$dest"
    rsync -a --delete --delete-excluded "${filters[@]}" --exclude='*' "$src/" "$dest/"
}

gitdir="$HOME/Documents/GitHub/cachyos_dotfiles"
config="$gitdir/config"

mkdir -p $config


pacman -Qeq > "$gitdir/pkgs.txt"

cd "$HOME/.config" || exit

# ~/.config/<Apps>
rsync -a --delete fuzzel rofi zathura htop pcmanfm yay mimeapps.list swaync \
xdg-desktop-portal xdg-desktop-portal-termfilechooser imv sway swayimg \
swaylock gtk-3.0 gtk-4.0 waybar systemd "$config/"

# Bash Scripts
rsync -ah --delete "$HOME/scripts/" "$gitdir/scripts/"

# Media
sync_files "$HOME/.config/ncmpcpp" "$config/ncmpcpp" bindings config

sync_files "$HOME/.config/mpd" "$config/mpd" mpd.conf

sync_files "$HOME/.config/mpv" "$config/mpv" input.conf mpv.conf

# Terminal
rsync -a --delete "$HOME/.config/foot/" "$config/foot/"
sync_files "$HOME/.config/alacritty" "$config/alacritty" alacritty.toml themes/ themes/everforest_custom.toml

# Zsh (theme first: its sync deletes zshrc, which is copied right after)
sync_files "$HOME/.oh-my-zsh/custom/themes" "$gitdir/zsh" fishy.zsh-theme
rsync -a "$HOME/.zshrc" "$gitdir/zsh/zshrc"

# Nvim
rsync -a --delete "$HOME/.config/nvim/" "$config/nvim/"

# Yazi configs (flavor/plugin lists are written after the sync, which deletes them)
sync_files "$HOME/.config/yazi" "$config/yazi" '*.toml' init.lua

mkdir -p "$config/yazi/flavors/"
find "$HOME/.config/yazi/flavors" -maxdepth 1 -type d -name "*.yazi" -printf "%f\n" > "$config/yazi/flavors/flavors.txt"

mkdir -p "$config/yazi/plugins/"
find "$HOME/.config/yazi/plugins" -maxdepth 1 -type d -name "*.yazi" -printf "%f\n" > "$config/yazi/plugins/plugins.txt"

# ~/.local/bin (own scripts only; pip/uv tools are reinstalled)
sync_files "$HOME/.local/bin" "$gitdir/local-bin" alacritty-theme foot-theme mysql-workbench-light \
    wacom-setup.sh wacom-pad-daemon.py

# obsidian
rsync -a --delete --filter='P path.md' "$HOME/Dropbox/obsidian/.obsidian/snippets/" "$gitdir/obsidian/"

# system files (from different dirs, so --delete has nothing to clean here)
mkdir -p "$gitdir/system"
doas rsync -a /etc/sudoers.d/10-installer \
        /etc/doas.conf \
        /etc/default/grub \
        /etc/hosts \
        /etc/resolv.conf \
        /etc/samba/smb.conf \
        /etc/systemd/system/wacom.service \
        /etc/udev/rules.d/77-wacom.rules \
        "$gitdir/system/"

doas chown -R "$USER:$USER" "$gitdir/system"

systemctl list-unit-files --no-legend --state=enabled,masked > "$gitdir/system/systemd-units.txt"

echo "... Backup done ..."
