# Keep ~/.config/homebrew/Brewfile in sync with what's installed.
# After any brew command that changes the installed set succeeds, re-dump the
# Brewfile. It isn't committed automatically: `dot diff` shows what changed.
function brew --wraps brew --description 'brew, plus a Brewfile refresh after installs/removals'
    command brew $argv
    set -l brew_status $status

    if test $brew_status -eq 0
        switch "$argv[1]"
            case install uninstall remove rm reinstall tap untap autoremove bundle
                # `brew bundle dump` itself would recurse into a pointless second dump
                if test "$argv[1]" = bundle; and test "$argv[2]" = dump
                    return $brew_status
                end
                command brew bundle dump --force --file=$HOME/.config/homebrew/Brewfile 2>/dev/null
                and echo "Brewfile updated (dot diff to review)" >&2
        end
    end

    return $brew_status
end
