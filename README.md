# dotfiles

## Installation

The installer symlinks the Ghostty and VS Code configs on macOS and Linux. On macOS, it uses [Homebrew](https://brew.sh/) to install JetBrains Mono and Iosevka Nerd Fonts. Install Homebrew first if needed. On Linux, install both fonts from [Nerd Fonts](https://www.nerdfonts.com/font-downloads).

```sh
git clone git@github.com:stonear/dotfiles.git
cd dotfiles
chmod +x install.sh
./install.sh
```

The installer overwrites existing config files and replaces symlinks that point elsewhere. Keep the cloned repository in place and restart the apps to load the settings.
