# dotfiles

Managed with [chezmoi](https://chezmoi.io).

- **Source repo:** `~/Developer/dotfiles` (set via `sourceDir` in `~/.config/chezmoi/chezmoi.toml`)
- **Target:** `$HOME`

`~/Developer` is Syncthing-managed, so this repo is listed in
`~/Developer/.stignore`. Syncthing leaves it alone and git/GitHub syncs it
instead: a git object store written by two devices at once can corrupt.
Add the same ignore rule on any other machine.

## Everyday use

```sh
chezmoi add <file>     # start managing a file
chezmoi edit <file>    # edit the source version
chezmoi diff           # preview pending changes
chezmoi apply          # write changes to $HOME
chezmoi cd             # drop into the source repo for git work
```

`cm` is abbreviated to `chezmoi` in fish.

## New machine

```sh
brew install chezmoi
chezmoi init --apply git@github.com:gusguidry/dotfiles.git
```

## Templating

`dot_config/fish/config.fish.tmpl` resolves the Homebrew prefix per platform
(`/opt/homebrew` on Apple Silicon, `/usr/local` on Intel,
`/home/linuxbrew/.linuxbrew` on Linux) and only adds optional PATH entries
when the directories actually exist on the target machine.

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

This repo is public — never commit secrets. Machine-local state is excluded in
`.chezmoiignore`. Secrets belong in `pass` and should be pulled into templates
at apply time, e.g. `{{ (pass "some/secret") }}`.
