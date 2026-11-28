# Dotfiles live in a bare git repo whose work tree is $HOME.
# Use it exactly like git: dot status, dot add ~/.config/foo, dot commit, dot push.
function dot --wraps git --description 'git for the dotfiles bare repo'
    git --git-dir=$HOME/.local/share/dotfiles --work-tree=$HOME $argv
end
