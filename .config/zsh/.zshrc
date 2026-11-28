#!/usr/bin/env zsh
# ~/.config/zsh/.zshrc — interactive shell config, the zsh analog of
# ~/.config/fish/config.fish. Only loaded for interactive shells.
#
# One-time setup (Homebrew):
#   brew install zsh-autosuggestions zsh-syntax-highlighting zsh-completions
#
# NOTE on load order (this bit things twice already, don't reorder casually):
#   1. compinit must run before fzf's integration, or fzf's Tab widget
#      permanently falls back to dumb filename completion instead of
#      chaining to the real completion system.
#   2. zsh-syntax-highlighting must be sourced LAST, full stop.
#   3. Don't paste brew-formula "caveats" (e.g. zsh-completions') into this
#      file — compinit is already called once below; a second call breaks
#      the insecure-directories check.

## Vi keybindings (fish_vi_key_bindings equivalent)
bindkey -v
export KEYTIMEOUT=1

## Show dotfiles in globbing and completion without needing a leading dot
## (fish shows hidden files in tab-completion by default; zsh does not
## unless told to).
setopt globdots

setopt AUTO_CD          # typing a bare directory path cd's into it, like fish
setopt NO_LIST_BEEP     # stop beeping on ambiguous Tab-completion; real errors still beep
WORDCHARS=${WORDCHARS//[\/]}   # don't treat / as part of a "word" for ctrl-w / word-jump

## Up/Down cycle only through history lines that start with what you've
## already typed on the buffer -- fish does this by default; zsh's raw
## up/down are plain linear recall.
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey -M viins '^[[A' up-line-or-beginning-search
bindkey -M viins '^[[B' down-line-or-beginning-search
bindkey -M vicmd 'k' up-line-or-beginning-search
bindkey -M vicmd 'j' down-line-or-beginning-search

# Cursor shape per vi mode: block in normal mode, line (bar) in insert
# mode — same intent as the fish_cursor_* settings.
function zle-keymap-select {
  case $KEYMAP in
    vicmd) print -n '\e[2 q' ;;      # block
    viins|main) print -n '\e[6 q' ;; # line
  esac
  zle reset-prompt   # redraw immediately so the prompt's mode badge updates live
}
zle -N zle-keymap-select
function zle-line-init { zle-keymap-select }
zle -N zle-line-init
print -n '\e[6 q'

## Environment variables
export EDITOR=nvim
export MANPAGER="sh -c 'col -bx | bat -l man -p'"
export DOCKER_HOST="unix://$HOME/.colima/default/docker.sock"

## XDG-compliant tool paths
export DOCKER_CONFIG="$XDG_CONFIG_HOME/docker"
export GNUPGHOME="$XDG_DATA_HOME/gnupg"
export GOPATH="$XDG_DATA_HOME/go"
export GEM_HOME="$XDG_DATA_HOME/gem"
export GEM_SPEC_CACHE="$XDG_CACHE_HOME/gem"
export BUNDLE_USER_CONFIG="$XDG_CONFIG_HOME/bundle"
export BUNDLE_USER_CACHE="$XDG_CACHE_HOME/bundle"
export BUNDLE_USER_PLUGIN="$XDG_DATA_HOME/bundle"
export RUSTUP_HOME="$XDG_DATA_HOME/rustup"
export PASSWORD_STORE_DIR="$XDG_DATA_HOME/pass"
export NPM_CONFIG_USERCONFIG="$XDG_CONFIG_HOME/npm/npmrc"

## History — fish keeps unlimited, deduplicated, live-shared history
## across sessions by default. Stock zsh saves none of this unless told
## to (HISTSIZE/SAVEHIST default to 0), so this block reproduces it.
export HISTFILE="$XDG_STATE_HOME/zsh/history"
export HISTSIZE=50000
export SAVEHIST=50000
mkdir -p "$XDG_STATE_HOME/zsh"
setopt EXTENDED_HISTORY        # store timestamps
setopt HIST_IGNORE_DUPS        # skip immediate repeats
setopt HIST_IGNORE_ALL_DUPS    # a repeated command bumps out its older copy
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_IGNORE_SPACE       # commands starting with a space aren't recorded
setopt HIST_VERIFY             # let you review a !-expanded command before it runs
setopt SHARE_HISTORY           # new commands are visible across open terminals immediately

## Homebrew prefix (Apple Silicon = /opt/homebrew, Intel = /usr/local)
## Checked directly rather than via `brew --prefix`, since at this point
## in the file /opt/homebrew/bin isn't necessarily on PATH yet.
if [ -x /opt/homebrew/bin/brew ]; then
  BREW_PREFIX=/opt/homebrew
elif [ -x /usr/local/bin/brew ]; then
  BREW_PREFIX=/usr/local
else
  BREW_PREFIX=""
fi

## PATH (typeset -U dedupes, same job fish_add_path does automatically)
typeset -U path
path=(
  "$HOME/.local/bin"
  /opt/homebrew/bin
  /opt/homebrew/sbin
  "$HOME/.antigravity/antigravity/bin"
  "$HOME/.antigravity-ide/antigravity-ide/bin"
  $path
)
export PATH

## wget: keep hsts file out of $HOME
function wget {
  command wget --hsts-file="$XDG_DATA_HOME/wget-hsts" "$@"
}

## Dotfiles: bare git repo, same as ~/.config/fish/functions/dot.fish.
## Also what Claude Code's `!` commands and Bash tool see (they run zsh).
function dot {
  git --git-dir="$XDG_DATA_HOME/dotfiles" --work-tree="$HOME" "$@"
}

## yazi
function y {
  local tmp cwd
  tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
  yazi "$@" --cwd-file="$tmp"
  if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
    builtin cd -- "$cwd"
  fi
  rm -f -- "$tmp"
}

## Aliases — fish's `abbr` expands in-place as you type; plain zsh aliases
## don't. If you want that same expand-on-space behavior, install the
## zsh-abbr plugin and swap `alias` for `abbr` below. Left as aliases here
## so this works with zero extra plugins.
alias cat=bat
alias find=fd
alias firefox=librewolf
alias grep=rg
alias htop=btm
alias isync=mbsync
alias ls='eza -a'   # -a: show dotfiles by default, like fish's completion did
alias mail=neomutt
alias mutt=neomutt
alias neofetch=fastfetch
alias ping=gping
alias sxiv=nsxiv
alias top=btm
alias vi=nvim
alias vim=nvim
alias music=ncmpcpp
alias circumflex=clx
alias cd=z

## Completions — must come before fzf/zsh-autosuggestions below.
## fish ships tab-completion with colors, grouping, and descriptions out
## of the box. Stock zsh's compinit gives a bare, uncolored list unless
## told otherwise — the zstyle rules below turn on the fish-like menu.
## fish also auto-discovers ~/.config/fish/completions/*.fish; the fish
## completion scripts you had (hugo.fish, nanobot.fish) don't port as-is —
## regenerate each tool's completion for zsh instead, e.g.:
##   hugo completion zsh > "$ZDOTDIR/completions/_hugo"
fpath=("$ZDOTDIR/completions" $fpath)
[ -n "$BREW_PREFIX" ] && fpath=("$BREW_PREFIX/share/zsh-completions" $fpath)
# Homebrew's OWN per-formula completions (including brew's own subcommand
# completion, _brew) live in a separate directory that isn't auto-added
# to fpath unless you run `brew shellenv` or `brew completions link`.
[ -n "$BREW_PREFIX" ] && fpath=("$BREW_PREFIX/completions/zsh" $fpath)
# The classic per-formula completion location most formulae (eza, docker,
# kubectl, etc.) still use. Not on fpath by default because /opt/homebrew
# isn't a compiled-in standard prefix the way /usr is.
[ -n "$BREW_PREFIX" ] && fpath=("$BREW_PREFIX/share/zsh/site-functions" $fpath)

mkdir -p "$XDG_CACHE_HOME/zsh"
autoload -Uz compinit
# -u skips the "insecure directories" ownership prompt. If you still see
# that prompt, the real fix is fixing the permissions (see compaudit),
# not calling compinit a second time somewhere else in this file.
#
# Speed trick: compinit normally re-stats every function file across all
# of fpath on every single shell startup. Skip that scan (-C) as long as
# the dump is less than a day old; do the full check once daily so new
# completions still get picked up.
_zcompdump="$XDG_CACHE_HOME/zsh/zcompdump"
if [[ -n ${_zcompdump}(#qN.mh+24) ]]; then
  compinit -u -d "$_zcompdump"
else
  compinit -u -C -d "$_zcompdump"
fi
unset _zcompdump

zmodload zsh/complist
export LS_COLORS="${LS_COLORS:-di=34:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43}"
zstyle ':completion:*' menu select                        # arrow-key menu, like fish's pager
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"   # color the menu
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
# ^ case-insensitive, then substring/fuzzy fallback (e.g. "conf" matches
#   "config.yaml" not just names starting with "conf"), like fish's completion.
zstyle ':completion:*:descriptions' format '%F{blue}-- %d --%f'
zstyle ':completion:*' verbose yes
bindkey -M menuselect '^[[Z' reverse-menu-complete

## zsh-autosuggestions: fish's greyed-out "ghost text" as you type.
## Silently no-ops if the plugin isn't installed yet.
if [ -n "$BREW_PREFIX" ] && [ -f "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]; then
  source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
  ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#586e75'
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
fi

## fzf — must be sourced AFTER compinit, or its Tab widget permanently
## falls back to dumb filename completion instead of chaining to the
## real completion system.
export FZF_DEFAULT_COMMAND='rg --files --hidden --follow --glob "!.git"'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
source <(fzf --zsh)
# fzf's own Tab-hijack (fzf-completion, for its "**" fuzzy-trigger) has been
# unreliable here — force Tab back to plain zsh completion so `cmd <TAB>`
# always does the right thing. fzf's Ctrl+T (paste file path) and Ctrl+R
# (fuzzy history search) still work; you just lose the **<Tab> trigger.
bindkey '^I' expand-or-complete

## zoxide
export _ZO_ECHO=1
eval "$(zoxide init zsh)"

## Prompt: cwd (bold blue), git branch (dim gray), a mode badge that only
## appears in vi normal mode (blank the rest of the time -- insert mode is
## the default, so it stays quiet), and an arrow colored by last exit
## status instead of a raw [0]/[1] code.
autoload -Uz vcs_info
setopt PROMPT_SUBST
zstyle ':vcs_info:git:*' formats ' %F{8}(%b)%f'
zstyle ':vcs_info:git:*' actionformats ' %F{8}(%b|%a)%f'
precmd() { vcs_info }

function _vi_mode_badge {
  [[ $KEYMAP = vicmd ]] && print -n '%F{3}%BN%b%f '
}

PROMPT='%F{4}%B%~%b%f${vcs_info_msg_0_} $(_vi_mode_badge)%(?.%F{2}.%F{1})❯%f '

## Greeting (fish_greeting / affirmations.txt equivalent)
function _greeting {
  local affirmations_file="$ZDOTDIR/affirmations.txt"
  if [ -f "$affirmations_file" ]; then
    local total n affirmation
    total=$(wc -l < "$affirmations_file")
    n=$(( (RANDOM % total) + 1 ))
    affirmation=$(sed -n "${n}p" "$affirmations_file")
    print ""
    print -P "  %B%F{cyan}✦ ${affirmation}%f%b"
    print ""
  fi
}
[[ -o interactive ]] && _greeting

## zsh-syntax-highlighting: colors valid/invalid commands as you type.
## Must be sourced LAST — it wraps zle widgets and breaks things like
## autosuggestions/vi-mode cursor switching if loaded earlier.
## Silently no-ops if the plugin isn't installed yet.
if [ -n "$BREW_PREFIX" ] && [ -f "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]; then
  source "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  typeset -A ZSH_HIGHLIGHT_STYLES
  ZSH_HIGHLIGHT_STYLES[command]='fg=cyan'
  ZSH_HIGHLIGHT_STYLES[builtin]='fg=cyan'
  ZSH_HIGHLIGHT_STYLES[function]='fg=cyan'
  ZSH_HIGHLIGHT_STYLES[alias]='fg=cyan'
  ZSH_HIGHLIGHT_STYLES[path]='underline'
  ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=red,bold'
fi
