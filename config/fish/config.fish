# Defensive: ensure system paths are present before sourcing cachyos config.
# cachyos's done.fish calls `uname` at startup; a terminal that launches fish
# with a starved PATH (missing /usr/bin) breaks the entire shell session.
for _sys_path in /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin /usr/bin/site_perl /usr/bin/vendor_perl /usr/bin/core_perl
    if not contains $_sys_path $PATH
        set -gx PATH $PATH $_sys_path
    end
end

source /usr/share/cachyos-fish-config/cachyos-config.fish

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

# User-local binaries
fish_add_path -g $HOME/.local/bin

# bun
set -gx BUN_INSTALL "$HOME/.bun"
fish_add_path -g $BUN_INSTALL/bin

fish_add_path -g $HOME/.pilot/bin

# Aliases must be after cachyos-config (which defines its own ls/cat).
if status is-interactive
    if command -q eza
        alias ls 'eza --icons --group-directories-first'
        alias ll 'eza -lh --icons --group-directories-first --git'
        alias la 'eza -la --icons --group-directories-first --git'
        alias lt 'eza -lh --icons --tree --level=2 --group-directories-first'
        alias lT 'eza -lh --icons --tree --level=4 --group-directories-first'
    end
    if command -q bat
        alias cat 'bat --paging=never --style=plain'
        alias batp 'bat --paging=always'
        set -gx BAT_THEME 'gruvbox-dark'
    end
    command -q dust;  and alias du dust
    command -q duf;   and alias df duf
    command -q procs; and alias ps procs
    command -q btop;  and alias top btop
    command -q lazygit; and alias lg lazygit
    command -q nvim;    and alias v nvim
    command -q nvim;    and alias vim nvim
    if command -q tmux
        alias tn 'tmux new-session -s'
        alias ta 'tmux attach -t'
        alias tl 'tmux list-sessions'
        alias tk 'tmux kill-session -t'
    end

    abbr -a gs   git status
    abbr -a gd   git diff
    abbr -a gds  git diff --staged
    abbr -a ga   git add
    abbr -a gap  git add -p
    abbr -a gc   git commit -m
    abbr -a gca  git commit --amend --no-edit
    abbr -a gco  git checkout
    abbr -a gcb  git checkout -b
    abbr -a gp   git push
    abbr -a gpf  git push --force-with-lease
    abbr -a gpl  git pull --rebase
    abbr -a gl   git log --oneline --graph --decorate -20
    abbr -a glo  git log --oneline --graph --decorate --all
    abbr -a gsw  git switch
    abbr -a gst  git stash
    abbr -a gstp git stash pop
    command -q gh; and abbr -a ghd 'gh dash'
end

function fish_greeting
    pokemon-colorscripts -r
end

# Pilot Shell
set -gx PATH "$HOME/.pilot/bin" "$HOME/.bun/bin" $PATH
alias pilot="$HOME/.pilot/bin/pilot"
alias ccp="$HOME/.pilot/bin/pilot"
