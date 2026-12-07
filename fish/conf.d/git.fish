# Port of Oh My Zsh's git plugin (~/.oh-my-zsh/plugins/git/git.plugin.zsh).
# Aliases are abbreviations: they expand to the full git command as you type.
# `gcl` is left out because config.fish maps it to gitlab-ci-local.

# --- Helpers used by the abbreviations ----------------------------------------

function git_current_branch --description 'Current branch name (short SHA when detached)'
    set -l ref (command git symbolic-ref --quiet HEAD 2>/dev/null)
    set -l ret $status
    if test $ret -ne 0
        test $ret -eq 128; and return # not a git repo
        set ref (command git rev-parse --short HEAD 2>/dev/null); or return
    end
    string replace -r '^refs/heads/' '' -- $ref
end

function git_main_branch --description 'Default branch: main, trunk, mainline, default, stable or master'
    command git rev-parse --git-dir &>/dev/null; or return
    for prefix in refs/heads refs/remotes/origin refs/remotes/upstream
        for name in main trunk mainline default stable master
            if command git show-ref -q --verify $prefix/$name
                echo $name
                return 0
            end
        end
    end
    for remote in origin upstream
        set -l ref (command git rev-parse --abbrev-ref $remote/HEAD 2>/dev/null)
        if string match -q -- "$remote/*" $ref
            string replace -- "$remote/" '' $ref
            return 0
        end
    end
    echo master
    return 1
end

function git_develop_branch --description 'Develop branch: dev, devel, develop or development'
    command git rev-parse --git-dir &>/dev/null; or return
    for branch in dev devel develop development
        if command git show-ref -q --verify refs/heads/$branch
            echo $branch
            return 0
        end
    end
    echo develop
    return 1
end

# --- Commands that were functions in the plugin -------------------------------

function ggl --wraps 'git pull' --description 'git pull origin <branch>, default current branch'
    if test (count $argv) -gt 1
        git pull origin $argv
    else
        set -l b $argv[1]
        test -n "$b"; or set b (git_current_branch)
        git pull origin $b
    end
end

function ggp --wraps 'git push' --description 'git push origin <branch>, default current branch'
    if test (count $argv) -gt 1
        git push origin $argv
    else
        set -l b $argv[1]
        test -n "$b"; or set b (git_current_branch)
        git push origin $b
    end
end

function ggpnp --description 'ggl then ggp'
    ggl $argv; and ggp $argv
end

function ggu --wraps 'git pull' --description 'git pull --rebase origin <branch>, default current branch'
    set -l b (git_current_branch)
    test (count $argv) -eq 1; and set b $argv[1]
    git pull --rebase origin $b
end

function ggf --wraps 'git push' --description 'git push --force origin <branch>, default current branch'
    set -l b (git_current_branch)
    test (count $argv) -eq 1; and set b $argv[1]
    git push --force origin $b
end

function ggfl --wraps 'git push' --description 'git push --force-with-lease origin <branch>, default current branch'
    set -l b (git_current_branch)
    test (count $argv) -eq 1; and set b $argv[1]
    git push --force-with-lease origin $b
end

function gdv --wraps 'git diff' --description 'git diff -w piped into view'
    git diff -w $argv | view -
end

function gdnolock --wraps 'git diff' --description 'git diff without lock files'
    git diff $argv ':(exclude)package-lock.json' ':(exclude)*.lock'
end

function glp --description 'git log --pretty=<format>'
    test -n "$argv[1]"; and git log --pretty=$argv[1]
end

function gtl --description 'List tags matching a prefix, newest first'
    git tag --sort=-v:refname -n --list "$argv[1]*"
end

function gbcopy --description 'Copy the current branch name to the clipboard'
    set -l branch (git_current_branch); or return
    test -n "$branch"; or return 1
    printf '%s' $branch | pbcopy
end

function grename --description 'Rename a branch locally and on origin'
    if test (count $argv) -ne 2
        echo "Usage: grename old_branch new_branch"
        return 1
    end
    git branch -m $argv[1] $argv[2]
    if git push origin :$argv[1]
        git push --set-upstream origin $argv[2]
    end
end

function gunwipall --description 'Undo all recent --wip-- commits'
    set -l commit (git log --grep='--wip--' --invert-grep --max-count=1 --format=format:%H)
    if test "$commit" != (git rev-parse HEAD)
        git reset $commit; or return 1
    end
end

function work_in_progress --description 'Print WIP!! when HEAD is a --wip-- commit'
    command git -c log.showSignature=false log -n 1 2>/dev/null | grep -q -- --wip--; and echo 'WIP!!'
end

# --- Abbreviations ------------------------------------------------------------

if status is-interactive
    abbr -a -- g 'git'
    abbr -a -- ga 'git add'
    abbr -a -- gaa 'git add --all'
    abbr -a -- gan 'git add --intent-to-add'
    abbr -a -- ganpa 'git add --intent-to-add . && git add --patch'
    abbr -a -- gapa 'git add --patch'
    abbr -a -- gau 'git add --update'
    abbr -a -- gav 'git add --verbose'
    abbr -a -- gwip 'git add -A; git commit --no-verify --no-gpg-sign --message "--wip-- [skip ci]"'
    abbr -a -- gam 'git am'
    abbr -a -- gama 'git am --abort'
    abbr -a -- gamc 'git am --continue'
    abbr -a -- gamscp 'git am --show-current-patch'
    abbr -a -- gams 'git am --skip'
    abbr -a -- gap 'git apply'
    abbr -a -- gapt 'git apply --3way'
    abbr -a -- gbs 'git bisect'
    abbr -a -- gbsb 'git bisect bad'
    abbr -a -- gbsg 'git bisect good'
    abbr -a -- gbsn 'git bisect new'
    abbr -a -- gbso 'git bisect old'
    abbr -a -- gbsr 'git bisect reset'
    abbr -a -- gbss 'git bisect start'
    abbr -a -- gbl 'git blame -w'
    abbr -a -- gb 'git branch'
    abbr -a -- gba 'git branch --all'
    abbr -a -- gbd 'git branch --delete'
    abbr -a -- gbD 'git branch --delete --force'
    abbr -a -- gbgd "LANG=C git branch --no-color -vv | grep \": gone\\]\" | cut -c 3- | awk '{print \$1}' | xargs git branch -d"
    abbr -a -- gbgD "LANG=C git branch --no-color -vv | grep \": gone\\]\" | cut -c 3- | awk '{print \$1}' | xargs git branch -D"
    abbr -a -- gbm 'git branch --move'
    abbr -a -- gbnm 'git branch --no-merged'
    abbr -a -- gbr 'git branch --remotes'
    abbr -a -- ggsup 'git branch --set-upstream-to=origin/(git_current_branch)'
    abbr -a -- gbg 'LANG=C git branch -vv | grep ": gone\]"'
    abbr -a -- gco 'git checkout'
    abbr -a -- gcor 'git checkout --recurse-submodules'
    abbr -a -- gcb 'git checkout -b'
    abbr -a -- gcB 'git checkout -B'
    abbr -a -- gcd 'git checkout (git_develop_branch)'
    abbr -a -- gcm 'git checkout (git_main_branch)'
    abbr -a -- gcp 'git cherry-pick'
    abbr -a -- gcpa 'git cherry-pick --abort'
    abbr -a -- gcpc 'git cherry-pick --continue'
    abbr -a -- gclean 'git clean --interactive -d'
    abbr -a -- gclf 'git clone --recursive --shallow-submodules --filter=blob:none --also-filter-submodules'
    abbr -a -- gcam 'git commit --all --message'
    abbr -a -- gcas 'git commit --all --signoff'
    abbr -a -- gcasm 'git commit --all --signoff --message'
    abbr -a -- gcs 'git commit --gpg-sign'
    abbr -a -- gcss 'git commit --gpg-sign --signoff'
    abbr -a -- gcssm 'git commit --gpg-sign --signoff --message'
    abbr -a -- gcmsg 'git commit --message'
    abbr -a -- gcsm 'git commit --signoff --message'
    abbr -a -- gc 'git commit --verbose'
    abbr -a -- gca 'git commit --verbose --all'
    abbr -a -- gca! 'git commit --verbose --all --amend'
    abbr -a -- gcan! 'git commit --verbose --all --no-edit --amend'
    abbr -a -- gcans! 'git commit --verbose --all --signoff --no-edit --amend'
    abbr -a -- gcann! 'git commit --verbose --all --date=now --no-edit --amend'
    abbr -a -- gc! 'git commit --verbose --amend'
    abbr -a -- gcn 'git commit --verbose --no-edit'
    abbr -a -- gcn! 'git commit --verbose --no-edit --amend'
    abbr -a -- gcf 'git config --list'
    abbr -a -- gcfu 'git commit --fixup'
    abbr -a -- gdct 'git describe --tags (git rev-list --tags --max-count=1)'
    abbr -a -- gd 'git diff'
    abbr -a -- gdca 'git diff --cached'
    abbr -a -- gdcw 'git diff --cached --word-diff'
    abbr -a -- gds 'git diff --staged'
    abbr -a -- gdw 'git diff --word-diff'
    abbr -a -- gdt 'git diff-tree --no-commit-id --name-only -r'
    abbr -a -- gf 'git fetch'
    abbr -a -- gfa 'git fetch --all --tags --prune --jobs=10'
    abbr -a -- gfo 'git fetch origin'
    abbr -a -- gg 'git gui citool'
    abbr -a -- gga 'git gui citool --amend'
    abbr -a -- ghh 'git help'
    abbr -a -- glgg 'git log --graph'
    abbr -a -- glgga 'git log --graph --decorate --all'
    abbr -a -- glgm 'git log --graph --max-count=10'
    abbr -a -- glods 'git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset" --date=short'
    abbr -a -- glod 'git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ad) %C(bold blue)<%an>%Creset"'
    abbr -a -- glola 'git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset" --all'
    abbr -a -- glols 'git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset" --stat'
    abbr -a -- glol 'git log --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset"'
    abbr -a -- glolm 'git log (git_main_branch) --graph --pretty="%Cred%h%Creset -%C(auto)%d%Creset %s %Cgreen(%ar) %C(bold blue)<%an>%Creset"'
    abbr -a -- glo 'git log --oneline --decorate'
    abbr -a -- glog 'git log --oneline --decorate --graph'
    abbr -a -- gloga 'git log --oneline --decorate --graph --all'
    abbr -a -- glom 'git log --oneline --decorate --color (git_main_branch)..'
    abbr -a -- glg 'git log --stat'
    abbr -a -- glgp 'git log --stat --patch'
    abbr -a -- gignored 'git ls-files -v | grep "^[[:lower:]]"'
    abbr -a -- gfg 'git ls-files | grep'
    abbr -a -- gm 'git merge'
    abbr -a -- gma 'git merge --abort'
    abbr -a -- gmc 'git merge --continue'
    abbr -a -- gms 'git merge --squash'
    abbr -a -- gmff 'git merge --ff-only'
    abbr -a -- gmom 'git merge origin/(git_main_branch)'
    abbr -a -- gmum 'git merge upstream/(git_main_branch)'
    abbr -a -- gmtl 'git mergetool --no-prompt'
    abbr -a -- gmtlvim 'git mergetool --no-prompt --tool=vimdiff'
    abbr -a -- gl 'git pull'
    abbr -a -- gpr 'git pull --rebase'
    abbr -a -- gprv 'git pull --rebase -v'
    abbr -a -- gpra 'git pull --rebase --autostash'
    abbr -a -- gprav 'git pull --rebase --autostash -v'
    abbr -a -- gprom 'git pull --rebase origin (git_main_branch)'
    abbr -a -- gpromi 'git pull --rebase=interactive origin (git_main_branch)'
    abbr -a -- gprum 'git pull --rebase upstream (git_main_branch)'
    abbr -a -- gprumi 'git pull --rebase=interactive upstream (git_main_branch)'
    abbr -a -- ggpull 'git pull origin (git_current_branch)'
    abbr -a -- gluc 'git pull upstream (git_current_branch)'
    abbr -a -- glum 'git pull upstream (git_main_branch)'
    abbr -a -- gp 'git push'
    abbr -a -- gpd 'git push --dry-run'
    abbr -a -- gpf! 'git push --force'
    abbr -a -- gpf 'git push --force-with-lease --force-if-includes'
    abbr -a -- gpsup 'git push --set-upstream origin (git_current_branch)'
    abbr -a -- gpsupf 'git push --set-upstream origin (git_current_branch) --force-with-lease --force-if-includes'
    abbr -a -- gpv 'git push --verbose'
    abbr -a -- gpoat 'git push origin --all && git push origin --tags'
    abbr -a -- gpod 'git push origin --delete'
    abbr -a -- ggpush 'git push origin (git_current_branch)'
    abbr -a -- gpu 'git push upstream'
    abbr -a -- grb 'git rebase'
    abbr -a -- grba 'git rebase --abort'
    abbr -a -- grbc 'git rebase --continue'
    abbr -a -- grbi 'git rebase --interactive'
    abbr -a -- grbo 'git rebase --onto'
    abbr -a -- grbs 'git rebase --skip'
    abbr -a -- grbd 'git rebase (git_develop_branch)'
    abbr -a -- grbm 'git rebase (git_main_branch)'
    abbr -a -- grbom 'git rebase origin/(git_main_branch)'
    abbr -a -- grbum 'git rebase upstream/(git_main_branch)'
    abbr -a -- grbmi 'git rebase (git_main_branch) --interactive'
    abbr -a -- grbmia 'git rebase (git_main_branch) --interactive --autosquash'
    abbr -a -- grf 'git reflog'
    abbr -a -- gr 'git remote'
    abbr -a -- grv 'git remote --verbose'
    abbr -a -- gra 'git remote add'
    abbr -a -- grrm 'git remote remove'
    abbr -a -- grmv 'git remote rename'
    abbr -a -- grset 'git remote set-url'
    abbr -a -- grup 'git remote update'
    abbr -a -- grh 'git reset'
    abbr -a -- gru 'git reset --'
    abbr -a -- grhh 'git reset --hard'
    abbr -a -- grhk 'git reset --keep'
    abbr -a -- grhs 'git reset --soft'
    abbr -a -- gpristine 'git reset --hard && git clean --force -dfx'
    abbr -a -- gwipe 'git reset --hard && git clean --force -df'
    abbr -a -- groh 'git reset origin/(git_current_branch) --hard'
    abbr -a -- grs 'git restore'
    abbr -a -- grss 'git restore --source'
    abbr -a -- grst 'git restore --staged'
    abbr -a -- gunwip 'git rev-list --max-count=1 --format="%s" HEAD | grep -q "\--wip--" && git reset HEAD~1'
    abbr -a -- grev 'git revert'
    abbr -a -- greva 'git revert --abort'
    abbr -a -- grevc 'git revert --continue'
    abbr -a -- grm 'git rm'
    abbr -a -- grmc 'git rm --cached'
    abbr -a -- gcount 'git shortlog --summary --numbered'
    abbr -a -- gsh 'git show'
    abbr -a -- gshs 'git show --stat'
    abbr -a -- gsps 'git show --pretty=short --show-signature'
    abbr -a -- gstall 'git stash --all'
    abbr -a -- gstaa 'git stash apply'
    abbr -a -- gstc 'git stash clear'
    abbr -a -- gstd 'git stash drop'
    abbr -a -- gstl 'git stash list'
    abbr -a -- gstp 'git stash pop'
    abbr -a -- gsta 'git stash push'
    abbr -a -- gsts 'git stash show --patch'
    abbr -a -- gst 'git status'
    abbr -a -- gss 'git status --short'
    abbr -a -- gsb 'git status --short --branch'
    abbr -a -- gsnut 'git status --untracked-files=no'
    abbr -a -- gsi 'git submodule init'
    abbr -a -- gsms 'git submodule status'
    abbr -a -- gsu 'git submodule update'
    abbr -a -- gsuri 'git submodule update --recursive --init'
    abbr -a -- gsd 'git svn dcommit'
    abbr -a -- git-svn-dcommit-push 'git svn dcommit && git push github (git_main_branch):svntrunk'
    abbr -a -- gsr 'git svn rebase'
    abbr -a -- gsw 'git switch'
    abbr -a -- gswc 'git switch --create'
    abbr -a -- gswd 'git switch (git_develop_branch)'
    abbr -a -- gswm 'git switch (git_main_branch)'
    abbr -a -- gta 'git tag --annotate'
    abbr -a -- gts 'git tag --sign'
    abbr -a -- gtv 'git tag | sort -V'
    abbr -a -- gignore 'git update-index --assume-unchanged'
    abbr -a -- gunignore 'git update-index --no-assume-unchanged'
    abbr -a -- gwch 'git log --patch --abbrev-commit --pretty=medium --raw'
    abbr -a -- gwt 'git worktree'
    abbr -a -- gwta 'git worktree add'
    abbr -a -- gwtls 'git worktree list'
    abbr -a -- gwtmv 'git worktree move'
    abbr -a -- gwtrm 'git worktree remove'
    abbr -a -- grt 'cd (git rev-parse --show-toplevel; or echo .)'
    abbr -a -- gdup 'git diff "@{upstream}"'
    abbr -a -- gstu 'git stash push --include-untracked'
    abbr -a -- ggpur ggu
    abbr -a -- gk 'gitk --all --branches &; disown'
    abbr -a -- gke 'gitk --all (git log --walk-reflogs --pretty=%h) &; disown'
end
