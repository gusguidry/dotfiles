function fish_prompt --description 'Minimal prompt: cwd, git branch, vi-mode badge, status-colored arrow'
    set -l last_status $status

    set -l git_branch ""
    if command git rev-parse --is-inside-work-tree >/dev/null 2>&1
        set -l branch (command git symbolic-ref --short HEAD 2>/dev/null)
        test -z "$branch"; and set branch (command git rev-parse --short HEAD 2>/dev/null)
        test -n "$branch"; and set git_branch " "(set_color brblack)"($branch)"(set_color normal)
    end

    set -l vi_badge ""
    if test "$fish_bind_mode" = default
        set vi_badge (set_color --bold yellow)"N"(set_color normal)" "
    end

    set -l arrow_color green
    test $last_status -ne 0; and set arrow_color red

    echo -n -s (set_color --bold blue) (prompt_pwd) (set_color normal) "$git_branch" " " "$vi_badge" (set_color $arrow_color) "❯" (set_color normal) " "
end
