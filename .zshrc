# man zshparam; man zshoptions
export HISTFILE=~/.histfile
export HISTSIZE=50000
export SAVEHIST=50000
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_REDUCE_BLANKS
setopt INC_APPEND_HISTORY

export PATH="$PATH:$HOME/bin"
export PATH="$PATH:$HOME/go/bin"
export CLICOLOR=1
export LSCOLORS=gxfxcxdxbxegedabagacad
export EDITOR="vim"
export XDG_CONFIG_HOME=/Users/<VAR_USERNAME>/.config
export RIPGREP_CONFIG_PATH=~/.rgrc
GPG_TTY=$(tty)
export GPG_TTY
export SOPS_PGP_FP=
export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix'
export DIRENV_LOG_FORMAT=
export KUBECONFIG="$HOME/.kube/config"
export KUBE_EDITOR="vim -R"

# git completion and current branch in right prompt
autoload -Uz vcs_info
zstyle ':vcs_info:git:*' formats '%b'
precmd_vcs_info() { vcs_info }
precmd_functions+=( precmd_vcs_info )
setopt prompt_subst

# prompt
autoload -U colors && colors
#PROMPT="%{$fg[yellow]%}% [%{$reset_color%}% %m%{$fg[yellow]%}% |%{$reset_color%}% %D{%H:%M:%S}%{$fg[yellow]%}% ] %{$reset_color%}% %{$fg[green]%}% $ %{$reset_color%}%"
PROMPT="%{$fg[magenta]%}% [%{$reset_color%}% %1d%{$fg[magenta]%}% |%{$reset_color%}% %D{%H:%M:%S}%{$fg[magenta]%}% ] %{$reset_color%}% %{$fg[cyan]%}% $ %{$reset_color%}%"
RPROMPT=\$vcs_info_msg_0_

# vim mode
bindkey -v

# git
alias g="git "
alias yolo="git commit --no-verify"
alias rebasemain="git checkout main && git pull && git checkout - && git rebase main"
alias pwnbranches="git branch > /tmp/branches && vim /tmp/branches && xargs git branch -D < /tmp/branches"

# git doge
alias amaze="doge"
alias such="git"
alias very="git"
alias many="git"
alias much="git"
alias so="git"
alias the="git"
alias wow="git status"

# shortcuts
alias ag="rg -i"
alias ll="ls -l"
alias watch="watch -n1 " # so `watch {alias command}` works
alias cputemp="watch -n3 --color istats"
alias hl="hledger"
alias reload="source ~/.zshrc"
alias python="python3"
alias pip="pip3"
alias acc="cd ~/src/accounting"
alias k="kubectl "
alias mk="minikube kubectl --"
alias kset="kubectl config set-context --current "
alias pods="watch -n 1 kubectl get pods"
alias gcp="gcloud "
alias tf="terraform "
alias todo="vim ~/TODO"
alias backlog="vim ~/BACKLOG"
alias gdiff="git difftool"
alias yess='yq -C eval-all | less -R'
alias node_workloads='kubectl get pods -A -o json \
  | jq -r '\''.items[]
        | select((([.metadata.ownerReferences[]?.kind] | index("DaemonSet") | not))
            and (.metadata.namespace != "kube-system"))
        | [.spec.nodeName, .metadata.namespace, .metadata.name,
           (.metadata.ownerReferences[0].kind // "none"), .status.phase]
        | @tsv'\'' \
  | sort'
alias node_workloadss="kubectl get pods -A -o custom-columns='NODE:.spec.nodeName,NAMESPACE:.metadata.namespace,POD:.metadata.name,STATUS:.status.phase' \
  --sort-by='.spec.nodeName'"

# Setup FZF
# install with $(brew --prefix)/opt/fzf/install
# ctrl-r: search $HISTFILE
# ctrl-t: search for a file under cwd
# alt-c: search for a directory name under cwd, then cd into it
# ls ~/Downloads/**<TAB>: filename autocomplete
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# setup completion
zstyle ':fzf-tab:*' fzf-command ftb-tmux-popup
# force zsh not to show completion menu, which allows fzf-tab to capture an unambiguous prefix (no tab tab tab)
zstyle ':completion:*' menu no
autoload -Uz compinit && compinit
source ~/src/aloxaf/fzf-tab/fzf-tab.plugin.zsh # This must be after fzf.zsh in order to take over bindkey '^I'


# utilities
function csvcat {
  cat "$@" | column -t -s,
}
# thanks to https://github.com/aws/aws-cli/issues/6979#issuecomment-1355545535
function awsctx() {
  export AWS_PROFILE="$(aws configure list-profiles | fzf)"
  echo "Switched to profile ""$AWS_PROFILE""."
}

# git worktrees
gitctx() {
  local dir
  dir="$(git worktree list | awk '{print $1}' | fzf --prompt='worktree> ')"
  [ -n "$dir" ] || return 0
  cd "$dir" && echo "Switched to $(git branch --show-current)."
}
gitwta() {
  local root wt_path
  root="$(git worktree list --porcelain | awk 'NR==1{sub(/^worktree /,""); print; exit}')" || return 1
  wt_path="$root/.worktree/$1"

  git worktree add "$wt_path" "$1" 2>/dev/null \
    || git worktree add "$wt_path" -b "$1" "${2:-HEAD}" \
    || return 1

  cd "$wt_path" || return 1
  echo "Switched to $(git branch --show-current) ($PWD)."
}
gitwtr() {
  local dir branch
  git worktree list | tail -n +2 |
    fzf --multi --prompt='delete worktree> ' --preview='git -C {1} diff --color=always --merge-base main' \
      --preview-window=up,75% --layout=reverse |
    awk '{print $1}' |
  while read -r dir; do
    branch="$(git -C "$dir" branch --show-current)"
    git worktree remove --force "$dir" || continue
    [ -n "$branch" ] && git branch -D "$branch"
  done
}

# https://github.com/will133/vim-dirdiff
function dirdiff()
{
    # Shell-escape each path:
    DIR1=$(printf '%q' "$1"); shift
    DIR2=$(printf '%q' "$1"); shift
    vim $@ -c "DirDiff $DIR1 $DIR2"
}

# completion
source <(kubectl completion zsh)

eval "$(direnv hook zsh)"
