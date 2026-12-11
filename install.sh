#!/bin/sh
set -eu

repo_dir=$(CDPATH= cd -P "$(dirname "$0")" && pwd -P)
config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
ghostty_dir="$config_home/ghostty"
platform=$(uname -s)

case "$platform" in
    Darwin)
        code_dir="$HOME/Library/Application Support/Code/User"
        ;;
    Linux)
        code_dir="$config_home/Code/User"
        ;;
    *)
        printf '%s\n' 'This installer supports macOS and Linux.' >&2
        exit 1
        ;;
esac

printf 'Platform: %s\n' "$platform"
printf 'Dotfiles repository: %s\n' "$repo_dir"
printf 'Config home: %s\n' "$config_home"
printf 'Ghostty config: %s\n' "$ghostty_dir/config"
printf 'VS Code settings: %s\n' "$code_dir/settings.json"

if [ "$platform" = Darwin ]; then
    if ! command -v brew >/dev/null 2>&1; then
        printf '%s\n' 'Install Homebrew from https://brew.sh/ and rerun ./install.sh.' >&2
        exit 1
    fi
    printf '\n%s\n' 'Installing JetBrains Mono and Iosevka Nerd Fonts with Homebrew...'
    brew install --cask font-jetbrains-mono-nerd-font font-iosevka-nerd-font
else
    printf '\n%s\n' 'On Linux, install JetBrains Mono and Iosevka Nerd Fonts from https://www.nerdfonts.com/font-downloads.'
fi

link_config() {
    source_file="$repo_dir/$1"
    target_dir="$2"
    target_file="$target_dir/${source_file##*/}"

    if [ ! -f "$source_file" ] || [ ! -r "$source_file" ] || [ -L "$source_file" ]; then
        printf 'Expected a readable config file in the repository at %s\n' "$source_file" >&2
        return 1
    fi

    mkdir -p "$target_dir"
    source_dir=$(CDPATH= cd -P "${source_file%/*}" && pwd -P)
    destination_dir=$(CDPATH= cd -P "$target_dir" && pwd -P)
    if [ "$destination_dir" = "$source_dir" ]; then
        printf 'Already available through the config directory: %s -> %s\n' "$target_file" "$source_file"
        return
    fi

    if [ -L "$target_file" ] && [ "$(readlink "$target_file")" = "$source_file" ]; then
        printf 'Already linked: %s -> %s\n' "$target_file" "$source_file"
        return
    fi
    if [ -d "$target_file" ] && [ ! -L "$target_file" ]; then
        printf 'Expected a config file but found a directory at %s\n' "$target_file" >&2
        return 1
    fi

    if [ -L "$target_file" ]; then
        action='Replaced symlink'
    elif [ -e "$target_file" ]; then
        action='Replaced existing file'
    else
        action='Created symlink'
    fi

    ln -sfn "$source_file" "$target_dir/"
    printf '%s: %s -> %s\n' "$action" "$target_file" "$source_file"
}

printf '\n%s\n' 'Linking configuration files...'
link_config .config/ghostty/config "$ghostty_dir"
link_config .config/Code/User/settings.json "$code_dir"
printf '\n%s\n' 'Installation complete. Restart Ghostty and VS Code to load the settings.'
