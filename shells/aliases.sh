is_installed() {
    type "$1" >/dev/null 2>&1
    return $?
}

function php-cs-fixer() {
    if [ -f ./vendor/bin/php-cs-fixer ]; then
        ./vendor/bin/php-cs-fixer $@
    else
        ~/.dotfiles/composer/vendor/bin/php-cs-fixer
    fi
}

function phpunit() {
    if [ -f ./vendor/bin/phpunit ]; then
        ./vendor/bin/php-cs-fixer $@
    else
        ~/.dotfiles/composer/vendor/bin/phpunit
    fi
}

# Aliases.
alias l='ls -alF'

alias dotfiles='cd ~/.dotfiles'

# git
alias gca='git commit --amend'
alias gc='git commit'
alias gcaa='git commit -a --amend'
alias gca='git commit -a'
alias gcav='git commit -av'
alias gcob='git checkout -b'
alias gdc='gd --cached'
alias gdc='git diff --cached'
alias gpu='git push upstream'
alias gpm='git push origin master'
alias gl='git lg'
alias glo='git log'
is_installed current_branch && alias gp='git push origin `current_branch`'
is_installed current_branch && alias gpr='git pull --rebase origin `current_branch`'
alias gpr='git pull --rebase origin'
alias gfd='git fetch upstream && git rebase upstream/@4-Development'
alias gfm='git fetch upstream && git rebase upstream/master'
alias gprm='git pull --rebase origin master'
alias gpull='git pull upstream'
alias gs='git status -s'
alias gpusham='git push && pushd docroot/app-page && git push && popd && pushd docroot/single-page && git push && popd'
#alias gpush='git checkout build && git merge master && git push origin build && git checkout master'

# capistrano
alias cpd='cap production deploy'
alias csd='cap staging deploy'

# zsh
# alias -s php=vim #opens php files in vim
# alias -s rb=vim
# alias -s ts=vim
# alias -s js=vim
# alias -s c=vim
# alias -s cpp=vim
# alias -s java=vim
# alias -s gradle=vim
# $ foo.rb
# vim => foo.rb
if [ -n "${ZSH_VERSION:-}" ]; then
    alias -g gp='| grep -i' #creates a global alias for grep
fi
# $ ps ax gp ruby
# (all ruby process will be displayed)

# php
alias phpunit='./vendor/bin/phpunit'
alias behat='./vendor/bin/behat'
alias phpmd='./vendor/bin/phpmd'
alias t='[[ -f tests/phpunit.xml && ! -f phpunit.xml ]] && phpunit -c tests/phpunit.xml || phpunit'

# ruby
alias carrasco='bundle exec carrasco'
alias cap='bundle exec cap'

alias ag=$(which ag)

# conditional alias
is_installed vim.gnome && alias vim=vim.gnome
is_installed mvim && alias vim='mvim -v'
is_installed mvim && alias gvim='mvim -v'
is_installed gvim && alias vim='gvim -v'
is_installed gvim && alias gvim='gvim -v'
is_installed nvim && alias vim=nvim

#custom individual aliases
alias py=python3
alias gpp='git pull && git push'
alias vh='vagrant halt'
#alias gri='grep --include=\*.$1 -rin $2'
function gft {
    grep -rn --include=\*.$1 $2 $3 $4 $5
}
alias ed='code .'
alias e='code'
alias flushdns='sudo systemd-resolve --flush-caches'
alias po=poweroff
#alias pbcopy='xclip -selection clipboard'
# pp: print the clipboard, e.g. `pp > notes.txt` or `$(pp)`. On WSL, WSLg shares the Windows clipboard with
# Wayland, so wl-paste (wl-clipboard, from install.sh) reads it. Windows line endings are turned into Unix ones.
function pp() {
    if [ -n "${WAYLAND_DISPLAY:-}" ] && command -v wl-paste >/dev/null 2>&1; then
        wl-paste --no-newline
    elif [ -n "${DISPLAY:-}" ] && command -v xclip >/dev/null 2>&1; then
        xclip -selection clipboard -o
    elif command -v powershell.exe >/dev/null 2>&1; then
        powershell.exe -NoProfile -Command Get-Clipboard
    else
        echo "pp: no clipboard tool found (install wl-clipboard)." >&2
        return 1
    fi | sed 's/\r$//'
}
alias pbpaste=pp
# Text to speech (bin/say): rr reads Claude Code's last response, shh stops it.
alias rr='say --last'
alias shh='say --stop'
alias pbcopy='clip'
alias l='ls -lah'
alias ll='ls -lh'
alias co='`pbpaste` && git merge'
#alias vi=vim
#alias v=vim
alias sus='systemctl suspend'
alias rsyncp='rsync -aH --info=progress2'
alias down='xdg-open "$HOME/Downloads" >/dev/null 2>&1 &'
# CachyOS only: other machines using these dotfiles (macOS, other distros)
# either already have their own "open" or shouldn't get xdg-open aliased
# over it.
if [ "$(. /etc/os-release 2>/dev/null && echo "$ID")" = "cachyos" ]; then
  alias open='xdg-open'
fi
# alias idea=~/bin/idea
alias sail='vendor/bin/sail'
alias ghcs='gh copilot suggest -s'
alias s=sail
alias mdev='git merge origin/develop'
alias bhbc='sail composer install && sail artisan migrate:fresh --seed && ~/bin/ide-helper-generate-all && sail yarn format:fix && sail yarn lint:fix && sail pint && git s'
alias gpush='git push'
alias codev='git checkout develop'
alias sa='sail artisan'
alias sarl='sail artisan route:list'
alias gdm='git diff | more'
alias supd='sail up -d'
alias fco='git fetch && `pbpaste` && git merge'
alias sat='sail artisan debug test'
alias slf='sail yarn lint:fix'
alias pint='sail pint'
alias tinker='sail debug tinker'
alias dockerstopall='docker stop $(docker ps -a -q)'
alias docker-compose='docker compose'
alias dcom='docker compose'
alias dc='docker compose'

# Sets webapp_name, webapp_id and webapp_group for the Azure App Service named in the given variable, e.g.
# DOTFILES_UAT_WEBAPP (set in ~/.env.dotfiles). Needs a current `az login`. Finds the app by name, so the
# resource group doesn't need to be known. Not called in a subshell, so the env file it may load stays
# loaded for the caller.
function _webapp_id() {
    local var=$1
    eval "webapp_name=\${$var}"
    if [ -z "$webapp_name" ] && [ -r "$HOME/.env.dotfiles" ]; then
        . "$HOME/.env.dotfiles"
        eval "webapp_name=\${$var}"
    fi
    if [ -z "$webapp_name" ]; then
        echo "Set $var in ~/.env.dotfiles." >&2
        return 1
    fi
    webapp_id=$(az webapp list --query "[?name=='$webapp_name'].id | [0]" -o tsv) || return
    if [ -z "$webapp_id" ]; then
        echo "$webapp_name not found in the current subscription (try 'az login' or 'az account set')." >&2
        return 1
    fi
    # The id is /subscriptions/<sub>/resourceGroups/<group>/providers/...; some commands need the group.
    webapp_group=${webapp_id#*/resourceGroups/}
    webapp_group=${webapp_group%%/*}
}

# Prints the ~/.env.dotfiles variable naming an environment's App Service, e.g. DOTFILES_UAT_WEBAPP for uat.
function _webapp_var() {
    printf 'DOTFILES_%s_WEBAPP' "$(printf '%s' "$1" | tr '[:lower:]-' '[:upper:]_')"
}

# Prints every environment that has a DOTFILES_<ENV>_WEBAPP line in ~/.env.dotfiles, e.g. uat.
function _webapp_envs() {
    sed -n 's/^\(export \)\{0,1\}DOTFILES_\([A-Z0-9_]*\)_WEBAPP=.*/\2/p' "$HOME/.env.dotfiles" 2>/dev/null |
        tr '[:upper:]_' '[:lower:]-'
}

function _restart_webapp() {
    _webapp_id "$1" || return
    echo "Restarting $webapp_name..."
    az webapp restart --ids "$webapp_id" && echo "Restarted $webapp_name."
}

# Restart the UAT or staging App Service.
function restart-uat() { _restart_webapp DOTFILES_UAT_WEBAPP; }
function restart-staging() { _restart_webapp DOTFILES_STAGING_WEBAPP; }

# Restart the production App Service after a confirmation, since the live site is briefly down.
function restart-prod() {
    local answer
    _webapp_id DOTFILES_PROD_WEBAPP || return
    printf 'Restart PRODUCTION (%s)? [y/N] ' "$webapp_name"
    read -r answer
    case "$answer" in
        [yY] | [yY][eE][sS]) ;;
        *) echo "Not restarted."; return 1 ;;
    esac
    _restart_webapp DOTFILES_PROD_WEBAPP
}

# Stop or start App Services by environment, e.g. `webapp-stop dev uat`, or `webapp-start all` for every
# DOTFILES_<ENV>_WEBAPP in ~/.env.dotfiles. Stopping prod asks first, since it takes the live site down.
function _webapp_power() {
    local action=$1 verb env answer rc=0
    shift
    if [ $# -eq 0 ]; then
        echo "Usage: webapp-$action <environment>... | all, e.g. webapp-$action uat" >&2
        return 2
    fi
    if [ "$*" = all ]; then
        set -- $(_webapp_envs)
        if [ $# -eq 0 ]; then
            echo "No DOTFILES_<ENV>_WEBAPP lines in ~/.env.dotfiles." >&2
            return 1
        fi
    fi
    case "$action" in
        stop) verb=Stopping ;;
        start) verb=Starting ;;
    esac
    if [ "$action" = stop ]; then
        for env in "$@"; do
            [ "$env" = prod ] || continue
            _webapp_id DOTFILES_PROD_WEBAPP || return
            printf 'Stop PRODUCTION (%s)? The live site stays down until webapp-start prod. [y/N] ' "$webapp_name"
            read -r answer
            case "$answer" in
                [yY] | [yY][eE][sS]) ;;
                *) echo "Nothing stopped."; return 1 ;;
            esac
        done
    fi
    for env in "$@"; do
        if ! _webapp_id "$(_webapp_var "$env")"; then
            rc=1
            continue
        fi
        echo "$verb $env ($webapp_name)..."
        az webapp "$action" --ids "$webapp_id" || rc=1
    done
    return $rc
}

function webapp-stop() { _webapp_power stop "$@"; }
function webapp-start() { _webapp_power start "$@"; }

# Stream the UAT App Service's logs until Ctrl-C. Container output only appears while
# App Service logs > Application logging (Filesystem) is on for the app.
function logs-uat() {
    _webapp_id DOTFILES_UAT_WEBAPP || return
    az webapp log tail --ids "$webapp_id"
}

# Open a shell in the UAT App Service's container (Linux apps only; exit to disconnect).
function ssh-uat() {
    _webapp_id DOTFILES_UAT_WEBAPP || return
    az webapp ssh --ids "$webapp_id"
}

# Print an App Service's app settings (its environment variables) as sorted KEY=VALUE lines, e.g.
# `webapp-env uat` or `webapp-env staging`. The app comes from DOTFILES_<ENV>_WEBAPP in ~/.env.dotfiles.
function webapp-env() {
    if [ -z "$1" ]; then
        echo "Usage: webapp-env <environment>, e.g. webapp-env uat" >&2
        return 2
    fi
    _webapp_id "$(_webapp_var "$1")" || return
    az webapp config appsettings list --name "$webapp_name" --resource-group "$webapp_group" --query "sort_by(@, &name)[].[name, value]" -o tsv |
        awk -F '\t' '{ print $1 "=" $2 }'
}

# Compare two App Services' app settings side by side in kdiff3, e.g. `webapp-env-diff uat prod`.
# The settings hold secrets, so they go in a private temp directory that is removed when kdiff3 closes.
function webapp-env-diff() {
    if [ $# -ne 2 ]; then
        echo "Usage: webapp-env-diff <environment> <environment>, e.g. webapp-env-diff uat prod" >&2
        return 2
    fi
    if ! command -v kdiff3 >/dev/null 2>&1; then
        echo "kdiff3 is not installed (sudo apt-get install kdiff3)." >&2
        return 1
    fi
    local dir env
    dir=$(mktemp -d) || return
    for env in "$1" "$2"; do
        webapp-env "$env" > "$dir/$env.env"
        if [ ! -s "$dir/$env.env" ]; then
            echo "No settings found for $env." >&2
            rm -rf "$dir"
            return 1
        fi
    done
    kdiff3 "$dir/$1.env" "$dir/$2.env" --L1 "$1" --L2 "$2"
    rm -rf "$dir"
}
#alias nvim=~/.local/bin/nvim-linux-x86_64.appimage
#alias nvim=~/apps/nvim-linux-x86_64.appimage
#alias vi=~/apps/nvim-linux-x86_64.appimage
#alias v=~/apps/nvim-linux-x86_64.appimage
alias v=nvim
alias avante='nvim -c "lua vim.defer_fn(function()require(\"avante.api\").zen_mode() end, 100)"'
