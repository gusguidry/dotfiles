# dotfiles

Plain files at their real paths, tracked in a bare git repo whose work tree
is `$HOME`. No tool to install, no renamed files.

- **Git dir:** `~/.local/share/dotfiles` (nothing extra in `~`)
- **Work tree:** `$HOME`
- **Command:** `dot` (fish function in `.config/fish/functions/dot.fish`), which is
  `git --git-dir=$HOME/.local/share/dotfiles --work-tree=$HOME`

Only files you explicitly `dot add` are tracked, and untracked files are hidden
from `dot status`, so the rest of `$HOME` is ignored by default.

## Everyday use

```sh
brew bundle dump --force --file=~/.config/homebrew/Brewfile   # after installing/removing packages
dot status
dot add ~/.config/foo/config
dot commit -m "..."
dot push
```

## New machine

```sh
git clone --bare git@github.com:gusguidry/dotfiles.git ~/.local/share/dotfiles
alias dot='git --git-dir=$HOME/.local/share/dotfiles --work-tree=$HOME'
dot config status.showUntrackedFiles no
dot sparse-checkout set --no-cone '/*' '!/README.md'   # keep this README out of ~
dot checkout          # move aside anything it refuses to overwrite, then retry
```

Then `brew bundle --file=~/.config/homebrew/Brewfile` to install every
formula and app, and `ya pkg install` to fetch the yazi plugins and flavor pinned in
`.config/yazi/package.toml` (they aren't tracked here).

## Per-machine differences

No templating. Configs branch at runtime (`config.fish` picks whichever
Homebrew prefix exists), and anything machine-specific goes in an untracked
`*.local` file that the tracked config includes.

## What is not tracked

- Anything in `.ssh`. Each machine gets its own key and its own config.
- Machine-local fish state: `fish_variables` (absolute paths baked in) and
  generated `completions/`.

## Tools

| Tool | Replaces |
|------|----------|
| [neovim](https://neovim.io) | vim |
| [fish](https://fishshell.com) | bash/zsh |
| [yazi](https://github.com/sxyazi/yazi) | ranger |
| [eza](https://github.com/eza-community/eza) | ls |
| [bat](https://github.com/sharkdp/bat) | cat |
| [fd](https://github.com/sharkdp/fd) | find |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | grep |
| [bottom](https://github.com/ClementTsang/bottom) | htop/top |
| [gping](https://github.com/orf/gping) | ping |
| [fzf](https://github.com/junegunn/fzf) | — |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | cd |
| [neomutt](https://neomutt.org) | mail |
| [newsboat](https://newsboat.org) | — |
| [ncmpcpp](https://github.com/ncmpcpp/ncmpcpp) | — |
| [nsxiv](https://github.com/nsxiv/nsxiv) | sxiv |
| [librewolf](https://librewolf.net) | firefox |
| [fastfetch](https://github.com/fastfetch-cli/fastfetch) | neofetch |
| [pass](https://www.passwordstore.org) | — |

## Notes

- Follows [XDG Base Directory Specification](https://specifications.freedesktop.org/basedir-spec/latest/) where possible
- Docker via [Colima](https://github.com/abiosoft/colima)

## Note

This repo is public — never commit secrets. Secrets belong in `pass`; read
them at runtime (e.g. `pass show some/secret`) instead of writing them into a
tracked file.
