# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

#!/bin/zsh

DEVELOPMENT_PATH=${DEVELOPMENT_PATH:-"$HOME/Development"}
SCRIPT="${(%):-%N}"
THIS_SCRIPTS_PATH=`dirname $SCRIPT`
COMMANDS_PATH="$THIS_SCRIPTS_PATH/commands"
export ZSH_DISABLE_COMPFIX=true

# Add commonly used folders to $PATH
if [[ $PATH != *"$COMMANDS_PATH"* ]]; then
  export PATH="$PATH:$COMMANDS_PATH"
fi

# Ensure in correct brew context
if [[ $(arch) == "arm64" ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  eval "$(/usr/local/bin/brew shellenv)"
fi

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"

# zsh theme
for theme in ~/powerlevel10k /opt/homebrew/share/powerlevel10k; do
  [[ -r "$theme/powerlevel10k.zsh-theme" ]] && source "$theme/powerlevel10k.zsh-theme" && break
done
unset theme

# Plugins
plugins=(
  git
  brew
  docker
  kubectl
  npm
  yarn
  ruby
  rails
  bundler
  python
  pip
  golang
  vscode
  macos
  colored-man-pages
  command-not-found
  copypath
  copyfile
  extract
  web-search
  history
  zsh-autosuggestions
  zsh-syntax-highlighting
  zsh-autocomplete
)

source $ZSH/oh-my-zsh.sh

# NVM loading
export NVM_DIR="$HOME/.nvm"
[ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"  # This loads nvm


# zsh auto completions
if type brew &>/dev/null; then
  FPATH=$(brew --prefix)/share/zsh-completions:$FPATH

  autoload -Uz compinit
  compinit
fi

export PATH="/opt/homebrew/opt/libpq/bin:$PATH"

# Specify default editor. Possible values: vim, nano, ed etc.
export EDITOR=nano
export QUICK_FILE_EDITOR=zed

# File search functions
function f() { find . -iname "*$1*" ${@:2} }
function r() { grep "$1" ${@:2} -R . }

# Create a folder and move into it in one command
function mkcd() { mkdir -p "$@" && cd "$_"; }

# Create file and open in the set quick editor
function touch-open { touch "$@" && $QUICK_FILE_EDITOR "$_"; }

# Search history
function search-history { history | grep "$@" }

# Amend last git commit
function git-amend { git commit -m "$@" --amend }

# Stash, update main, return to branch, merge main, then re-apply stash
function gsmerge {
  local current_branch
  current_branch=$(git rev-parse --abbrev-ref HEAD) || return 1

  if [[ "$current_branch" == "main" || "$current_branch" == "HEAD" ]]; then
    echo "gsmerge: must be on a feature branch (currently on '$current_branch')."
    return 1
  fi

  local stash_before stash_after stashed=0
  stash_before=$(git rev-parse --verify --quiet refs/stash)
  git stash || return 1
  stash_after=$(git rev-parse --verify --quiet refs/stash)
  [[ "$stash_before" != "$stash_after" ]] && stashed=1

  git checkout main && git pull && git checkout "$current_branch" || return 1

  if git merge main; then
    if (( stashed )); then
      git stash apply
    fi
  else
    echo "gsmerge: merge conflicts — resolve them, then run 'git stash apply' to restore your changes."
    return 1
  fi
}

# Kubernetes follow pods logs with matching label tag arg
function ku-follow-logs {
  kubectl logs -l $@ -f
}

function rspec-gmt {
  sudo systemsetup -settimezone Atlantic/Reykjavik
  rspec "$@"
  sudo systemsetup -settimezone Australia/Brisbane
}

function mine {
  open -na "RubyMine.app" --args "$@"
}

# Dir name as tab title
if [ $ITERM_SESSION_ID ]; then
  export PROMPT_COMMAND='echo -ne "\033];${PWD##*/}\007"; ':"$PROMPT_COMMAND";
fi

# Command aliases
alias g='git'
alias c='clear'
alias ku="kubectl"
alias ku-watch-pods="kubectl get pods -w"
alias sandbox="rails c --sandbox"
alias ll="ls -lhA"

# File aliases
alias zsh-env-file="$QUICK_FILE_EDITOR ~/Development/terminal/zsh_env.sh"
alias survival-guide="$QUICK_FILE_EDITOR ~/Documents/survival-guide.md"

# Generic useful
alias tail-puma="tail -f ~/Library/Logs/puma-dev.log"

# Yaml lint ignore line length
alias yamllint-relaxed='yamllint -d "{extends: relaxed, rules: {line-length: disable}}"'

# Ensure load correct node version
autoload -U add-zsh-hook
# load-nvmrc() {
#   local node_version="$(nvm version)"
#   local nvmrc_path="$(nvm_find_nvmrc)"

#   if [ -n "$nvmrc_path" ]; then
#     local nvmrc_node_version=$(nvm version "$(cat "${nvmrc_path}")")

#     if [ "$nvmrc_node_version" = "N/A" ]; then
#       nvm install
#     elif [ "$nvmrc_node_version" != "$node_version" ]; then
#       nvm use
#     fi
#   elif [ "$node_version" != "$(nvm version default)" ]; then
#     echo "Reverting to nvm default version"
#     nvm use default
#   fi
# }
# add-zsh-hook chpwd load-nvmrc
# load-nvmrc

export CLICOLOR=1

bindkey '^ ' autosuggest-accept

setopt autocd

# Workaround for starting blank line when opening new terminal tab
clear

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh
