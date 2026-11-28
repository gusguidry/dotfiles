# Commands to run in interactive sessions can go here

# PATH
# --global keeps these out of the universal $fish_user_paths, which persists
# absolute paths into fish_variables (machine-local state, deliberately not
# shared between machines). Existence is checked at shell startup, so
# installing a toolchain later just works.
for dir in $HOME/.local/bin \
           $HOME/.local/share/cargo/bin \
           $HOME/.antigravity/antigravity/bin \
           $HOME/.antigravity-ide/antigravity-ide/bin
    test -d $dir; and fish_add_path --global $dir
end

# Homebrew: sets HOMEBREW_* and adds both bin and sbin to PATH.
# First prefix that exists wins: Apple Silicon, Intel Mac, Linux.
for brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew
    if test -x $brew
        $brew shellenv fish | source
        break
    end
end

# VIM-keybindings
if status is-interactive
    set fish_cursor_default block
    set fish_cursor_insert line
    set fish_cursor_visual block
    set fish_cursor_replace_one underscore
end

# yazi
function y
    set tmp (mktemp -t "yazi-cwd.XXXXXX")
    yazi $argv --cwd-file="$tmp"
    if set cwd (command cat -- "$tmp"); and [ -n "$cwd" ]; and [ "$cwd" != "$PWD" ]
        builtin cd -- "$cwd"
    end
    rm -f -- "$tmp"
end

# XDG Base Directory Specification
set -gx XDG_DATA_HOME "$HOME/.local/share"
set -gx XDG_CONFIG_HOME "$HOME/.config"
set -gx XDG_STATE_HOME "$HOME/.local/state"
set -gx XDG_CACHE_HOME "$HOME/.cache"

# Environment variables
set -gx EDITOR nvim
set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
set -gx DOCKER_HOST "unix://$HOME/.config/colima/default/docker.sock"

# XDG-compliant tool paths
set -gx DOCKER_CONFIG "$XDG_CONFIG_HOME/docker"
set -gx GNUPGHOME "$XDG_DATA_HOME/gnupg"
set -gx GOPATH "$XDG_DATA_HOME/go"
set -gx GEM_HOME "$XDG_DATA_HOME/gem"
set -gx GEM_SPEC_CACHE "$XDG_CACHE_HOME/gem"
set -gx BUNDLE_USER_CONFIG "$XDG_CONFIG_HOME/bundle"
set -gx BUNDLE_USER_CACHE "$XDG_CACHE_HOME/bundle"
set -gx BUNDLE_USER_PLUGIN "$XDG_DATA_HOME/bundle"
set -gx RUSTUP_HOME "$XDG_DATA_HOME/rustup"
set -gx CARGO_HOME "$XDG_DATA_HOME/cargo"
set -gx PASSWORD_STORE_DIR "$XDG_DATA_HOME/pass"
set -gx NPM_CONFIG_USERCONFIG "$XDG_CONFIG_HOME/npm/npmrc"
# Default Brewfile for every `brew bundle` command, from any directory
# (an explicit --file= still wins). Kept in sync by functions/brew.fish.
set -gx HOMEBREW_BUNDLE_FILE "$XDG_CONFIG_HOME/homebrew/Brewfile"

# wget: keep hsts file off $HOME
function wget
    command wget --hsts-file="$XDG_DATA_HOME/wget-hsts" $argv
end

# Dotfiles: bare git repo, see functions/dot.fish

# Abbreviations
abbr --add cat bat
abbr --add find fd
abbr --add firefox librewolf
abbr --add grep rg
abbr --add htop btm
abbr --add isync mbsync
abbr --add ls 'eza -a'
abbr --add mail neomutt
abbr --add mutt neomutt
abbr --add neofetch fastfetch
abbr --add ping gping
abbr --add sxiv nsxiv
abbr --add top btm
abbr --add music termusic
abbr --add circumflex clx

set -gx FZF_DEFAULT_COMMAND 'rg --files --hidden --follow --glob "!.git"'
set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
fzf --fish | source

set -gx _ZO_ECHO 1
zoxide init fish | source
alias cd z
