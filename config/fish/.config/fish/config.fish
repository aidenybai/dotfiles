set -gx GOPATH "$HOME/go"
fish_add_path "$HOME/.cargo/bin" "$GOPATH/bin" "$HOME/.local/bin"
fish_add_path "$HOME/.grok/bin" "$HOME/.opencode/bin"
fish_add_path "$HOME/.codeium/windsurf/bin"

set -gx BUN_INSTALL "$HOME/.bun"
fish_add_path "$BUN_INSTALL/bin"

set -gx PNPM_HOME "$HOME/Library/pnpm"
fish_add_path "$PNPM_HOME"

set -gx GPG_TTY (tty)
set -g fish_greeting ""

function git
    set -x DIFFTASTIC_GIT_COMMAND $argv
    command git $argv
end

alias cat 'bat'
alias ga 'git add -A'
alias gc 'git commit -m'
alias gp 'git push origin HEAD'
alias gb 'git branch -B'

alias claude-demo 'env IS_DEMO=1 DEMO_VERSION=1 CLAUDE_CODE_NO_FLICKER=1 claude --dangerously-skip-permissions'
alias python 'python3'
alias url '/Applications/Google\ Chrome.app/Contents/MacOS/Google\ Chrome --app='

alias .. 'cd ..'
alias ... 'cd ../..'
alias .... 'cd ../../..'
alias ..... 'cd ../../../..'
alias ...... 'cd ../../../../..'

fish_vi_cursor
set -g fish_cursor_default line
set -g fish_cursor_insert line
set -g fish_cursor_replace_one underscore
set -g fish_cursor_visual block

if type -q starship
    set -l starship_cache "$HOME/.cache/starship/init.fish"
    mkdir -p (dirname "$starship_cache")
    if not test -f "$starship_cache"; or test "$HOME/.config/starship.toml" -nt "$starship_cache"
        starship init fish --print-full-init >"$starship_cache"
    end
    source "$starship_cache"
end

source "$HOME/.orbstack/shell/init2.fish" 2>/dev/null || true
