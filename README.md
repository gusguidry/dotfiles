# dotfiles

Managed with [chezmoi](https://chezmoi.io).

- **Source repo:** `~/.dotfiles` (set via `sourceDir` in `~/.config/chezmoi/chezmoi.toml`)
- **Target:** `$HOME`

The source directory lives outside `~/.config` on purpose: that directory is
Syncthing-managed here, and a git object store inside a synced folder can
corrupt on concurrent writes.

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

## Note

This repo is public — never commit secrets. Machine-local state is excluded in
`.chezmoiignore`. Secrets belong in `pass` and should be pulled into templates
at apply time, e.g. `{{ (pass "some/secret") }}`.
