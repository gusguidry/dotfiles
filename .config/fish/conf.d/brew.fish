# Completion for the `brew drift` subcommand added by functions/brew.fish.
# Lives here (not completions/brew.fish) so Homebrew's own brew completions
# still load; fish merges this entry with theirs.
complete -c brew -n __fish_use_subcommand -f -a drift -d 'Compare installed packages with the Brewfile'
