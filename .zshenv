#!/usr/bin/env zsh
# ~/.zshenv — must live at $HOME (zsh reads this file no matter what).
# Its only job is to point zsh at an XDG-compliant config directory,
# same idea as fish keeping everything under ~/.config/fish.

export ZDOTDIR="$HOME/.config/zsh"

# XDG Base Directory Specification (needed this early since .zshrc,
# .zprofile etc. all live under $ZDOTDIR and may rely on these)
export XDG_DATA_HOME="$HOME/.local/share"
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_STATE_HOME="$HOME/.local/state"
export XDG_CACHE_HOME="$HOME/.cache"

# Tools that read their location from env vars rather than XDG directly.
# Keep in sync with ~/.config/fish/config.fish.
export GNUPGHOME="$XDG_DATA_HOME/gnupg"
export CARGO_HOME="$XDG_DATA_HOME/cargo"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
export GOPATH="$XDG_DATA_HOME/go"
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"
export DOCKER_HOST="unix://$XDG_CONFIG_HOME/colima/default/docker.sock"
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npm/npmrc"
export PASSWORD_STORE_DIR="$XDG_DATA_HOME/pass"
export HISTFILE="$XDG_STATE_HOME/bash/history"   # bash; zsh sets its own in .zshrc
