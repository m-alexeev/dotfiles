# Ported from ~/.zshrc (Oh My Zsh) and ~/.zprofile.
# Oh My Zsh's git plugin lives in conf.d/git.fish; nvm support in functions/nvm.fish.

# ---------------------------------------------------------------------------
# Environment (every shell, including scripts and `fish -c`)
# ---------------------------------------------------------------------------

# Homebrew (was in ~/.zprofile)
if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv fish | source
end

set -gx EDITOR nvim
set -gx HOMEBREW_EDITOR nvim
set -gx OBJC_DISABLE_INITIALIZE_FORK_SAFETY YES
set -gx LSCOLORS DxfxcxdxCxegedabagacad

# nvm is bash-only, so put the nvm default node on PATH directly.
# `nvm use` still works through functions/nvm.fish.
set -gx NVM_DIR $HOME/.nvm
if test -d $NVM_DIR/versions/node
    set -l want (string replace -r '^v' '' -- (string trim -- (cat $NVM_DIR/alias/default 2>/dev/null)))
    set -l nodes $NVM_DIR/versions/node/v$want $NVM_DIR/versions/node/v$want.*
    set nodes (path filter -d -- $nodes)
    # Alias like "lts/*" or "node": fall back to the newest installed version.
    set -q nodes[1]; or set nodes $NVM_DIR/versions/node/v*
    set -l node (printf '%s\n' $nodes | sort -V | tail -n 1)
    test -n "$node"; and fish_add_path --global --path --move $node/bin
end

set -gx PYENV_ROOT $HOME/.pyenv
fish_add_path --global --path $PYENV_ROOT/bin

set -q KREW_ROOT; or set -l KREW_ROOT $HOME/.krew
fish_add_path --global --path --move $HOME/.cargo/bin $KREW_ROOT/bin $HOME/.local/bin

# ---------------------------------------------------------------------------
# Interactive shells
# ---------------------------------------------------------------------------

if status is-interactive
    set -g fish_greeting

    alias cat bat
    # Python
    alias p python3
    alias py3 python3
    alias p3 python3
    alias python python3

    # Kubernetes (kubectl completions load lazily from completions/kubectl.fish)
    alias k kubectl
    alias mk "microk8s kubectl"
    alias ksc "kubectl config use-context"
    alias kcc "kubectl config current-context"
    alias kgc "kubectl config get-contexts"

    alias gs "git status"
    alias gcl gitlab-ci-local

    # Oh My Zsh directory helpers (fish already ships `ll` and `la`)
    alias l "ls -lah"
    alias lsa "ls -lah"
    alias md "mkdir -p"
    alias rd rmdir
    abbr -a -- - "cd -"
    # `...` -> `cd ../..`, `....` -> `cd ../../..`, and so on
    function __multicd
        echo cd (string repeat -n (math (string length -- $argv[1]) - 1) ../)
    end
    abbr -a dotdot --regex '^\.\.+$' --function __multicd

    # --no-rehash saves ~150ms per shell; `pyenv install` rehashes on its own.
    pyenv init - --no-rehash fish | source
    fzf --fish | source
    starship init fish | source

    # zoxide replaces `cd`; `cdi` (also `zi`) is the interactive picker
    zoxide init fish --cmd cd | source
    alias zi __zoxide_zi
end
