function nvm --description 'Run bash nvm; `nvm use` also switches node in this fish session'
    set -l nvm_sh $NVM_DIR/nvm.sh
    if not test -s $nvm_sh
        echo "nvm: $nvm_sh not found" >&2
        return 1
    end

    if test "$argv[1]" = use
        # nvm's messages go to stderr so only the bin dir is captured.
        set -l bin (bash -c 'source "$1"; shift; nvm use "$@" >&2 && dirname "$(nvm which current)"' _ $nvm_sh $argv[2..])
        or return

        # Drop any previously selected nvm node, then put the new one first.
        set -l keep
        for dir in $PATH
            string match -q -- "$NVM_DIR/versions/node/*" $dir; or set -a keep $dir
        end
        set -gx PATH $bin $keep
        return 0 # `set` keeps the previous status, so report success explicitly
    else
        bash -c 'source "$1"; shift; nvm "$@"' _ $nvm_sh $argv
    end
end
