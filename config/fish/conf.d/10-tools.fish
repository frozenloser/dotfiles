# Initialize zoxide / atuin / direnv hooks for interactive shells.

if status is-interactive
    if command -q zoxide
        # `cd` stays as fish builtin (real tab-completion); `z`/`zi` are smart-jump.
        zoxide init fish | source
    end

    if command -q atuin
        # Default keybinds: Ctrl-r (history), Up arrow stays as fish default.
        atuin init fish --disable-up-arrow | source
    end

    if command -q direnv
        direnv hook fish | source
    end

    # FZF defaults — Gruvbox-tinted preview
    if command -q fzf
        set -gx FZF_DEFAULT_OPTS '
            --height=60%
            --layout=reverse
            --border=rounded
            --info=inline
            --preview-window=right:55%:border-rounded
            --color=bg+:#3c3836,bg:#1d2021,spinner:#fb4934,hl:#fabd2f
            --color=fg:#ebdbb2,header:#83a598,info:#928374,pointer:#fb4934
            --color=marker:#fabd2f,fg+:#ebdbb2,prompt:#fabd2f,hl+:#fb4934
        '
        if command -q fd
            set -gx FZF_DEFAULT_COMMAND 'fd --type f --hidden --follow --exclude .git'
            set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
            set -gx FZF_ALT_C_COMMAND  'fd --type d --hidden --follow --exclude .git'
        end
    end

    # bat-driven man pager
    if command -q bat
        set -gx MANPAGER "sh -c 'col -bx | bat -l man -p --theme=gruvbox-dark'"
        set -gx MANROFFOPT "-c"
    end
end
