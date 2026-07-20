# Only run if nvm.fish is actually available.
functions -q nvm; or return

# Guard against a missing data directory.
if not set -q nvm_data
    set -Ux nvm_data "$HOME/.local/share/nvm"
end
if not test -d "$nvm_data"
    mkdir -p "$nvm_data"
end

# Automatically use the version in .nvmrc when changing directories.
function __nvm_auto --on-variable PWD
    test -f .nvmrc; or return

    if not nvm use --silent >/dev/null 2>&1
        nvm install >/dev/null 2>&1; and nvm use --silent >/dev/null 2>&1
    end
end

test -f .nvmrc; and __nvm_auto
