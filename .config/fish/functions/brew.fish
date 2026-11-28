# Keep the Brewfile ($HOMEBREW_BUNDLE_FILE, set in config.fish) in sync with
# what's installed. After any brew command that changes the installed set
# succeeds, re-dump the Brewfile and print the entries that changed. Nothing is
# committed automatically: `dot diff` / `dot commit` as usual.
#
# Extra subcommand:
#   brew drift    compare what's installed with the Brewfile, both directions
function brew --wraps brew --description 'brew, plus Brewfile sync and `brew drift`'
    set -l brewfile $HOMEBREW_BUNDLE_FILE
    test -n "$brewfile"; or set brewfile $HOME/.config/homebrew/Brewfile

    if test "$argv[1]" = drift
        __brew_drift $brewfile
        return
    end

    set -l syncs false
    switch "$argv[1]"
        case install uninstall remove rm reinstall tap untap autoremove bundle
            # `brew bundle dump` itself would recurse into a pointless second dump
            if not begin; test "$argv[1]" = bundle; and test "$argv[2]" = dump; end
                set syncs true
            end
    end

    set -l before
    if $syncs; and test -f $brewfile
        set before (__brew_entries (command cat $brewfile))
    end

    command brew $argv
    set -l brew_status $status

    if test $brew_status -eq 0; and $syncs
        command brew bundle dump --force --file=$brewfile 2>/dev/null
        or return $brew_status
        set -l after (__brew_entries (command cat $brewfile))

        set -l added
        set -l removed
        for e in $after
            contains -- $e $before; or set -a added $e
        end
        for e in $before
            contains -- $e $after; or set -a removed $e
        end

        if test (count $added) -gt 0; or test (count $removed) -gt 0
            echo "Brewfile updated (dot diff to review):" >&2
            for e in $added
                echo (set_color green)"  + $e"(set_color normal) >&2
            end
            for e in $removed
                echo (set_color red)"  - $e"(set_color normal) >&2
            end
        end
    end

    return $brew_status
end

# Brewfile entries from the given lines: description comments and blanks dropped.
function __brew_entries
    string match -rv '^\s*(#|$)' -- $argv
end

# Installed vs. recorded, without changing anything. Returns 1 if they differ.
function __brew_drift --argument-names brewfile
    if not test -f $brewfile
        echo "brew drift: no Brewfile at $brewfile" >&2
        return 2
    end

    set -l dump (command brew bundle dump --file=- 2>/dev/null)
    or begin
        echo "brew drift: brew bundle dump failed" >&2
        return 2
    end
    set -l installed (__brew_entries $dump)
    set -l recorded (__brew_entries (command cat $brewfile))

    set -l extra
    set -l missing
    for e in $installed
        contains -- $e $recorded; or set -a extra $e
    end
    for e in $recorded
        contains -- $e $installed; or set -a missing $e
    end

    if test (count $extra) -eq 0; and test (count $missing) -eq 0
        echo "No drift: installed packages match the Brewfile."
        return 0
    end

    if test (count $extra) -gt 0
        echo "Installed but not in the Brewfile (record: brew bundle dump --force · remove: brew bundle cleanup):"
        for e in $extra
            echo (set_color green)"  + $e"(set_color normal)
        end
    end
    if test (count $missing) -gt 0
        test (count $extra) -gt 0; and echo
        echo "In the Brewfile but not installed (install: brew bundle install · forget: brew bundle dump --force):"
        for e in $missing
            echo (set_color red)"  - $e"(set_color normal)
        end
    end
    return 1
end
