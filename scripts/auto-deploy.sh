#!/usr/bin/env bash
# Deploys image updates merged into main. Runs nightly from cron on Dominion.
# Uses its own clone so uncommitted work in ~/infra is never deployed or overwritten.
set -euo pipefail

main() {
    local repo_url="${REPO_URL:-https://github.com/FuzzyMistborn/infra.git}"
    local deploy_dir="${DEPLOY_DIR:-$HOME/infra-deploy}"
    local state_dir="${STATE_DIR:-$HOME/.local/state/infra-auto-deploy}"
    local state="$state_dir/last-sha"
    local head base

    export PATH="$HOME/.local/bin:$PATH"
    # Overrides vault_password_file in ansible.cfg, which needs an interactive Bitwarden unlock
    export ANSIBLE_VAULT_PASSWORD_FILE="${ANSIBLE_VAULT_PASSWORD_FILE:-$HOME/.ansible_vault_pass}"

    if [ ! -r "$ANSIBLE_VAULT_PASSWORD_FILE" ]; then
        echo "Vault password file not readable: $ANSIBLE_VAULT_PASSWORD_FILE" >&2
        return 1
    fi

    mkdir -p "$state_dir"
    exec 9>"$state_dir/lock"
    if ! flock -n 9; then
        echo "Another deploy is already running" >&2
        return 1
    fi

    [ -d "$deploy_dir/.git" ] || git clone "$repo_url" "$deploy_dir"
    cd "$deploy_dir"
    git fetch origin main
    git reset --hard origin/main
    git submodule update --init --recursive
    head=$(git rev-parse HEAD)

    if [ ! -f "$state" ]; then
        echo "$head" > "$state"
        echo "First run: recorded $head as the baseline, nothing deployed"
        return 0
    fi

    base=$(cat "$state")
    # The playbook treats a failed git diff as "no changes", so check the base here
    git cat-file -e "$base^{commit}"

    if [ "$base" = "$head" ]; then
        echo "No new commits since $base"
        return 0
    fi

    ansible-playbook docker-auto.yml \
        -e target_hosts=all -e diff_base="$base" -e auto_approve=true

    # Only reached on success, so a failed night is retried the next one
    echo "$head" > "$state"
}

# One line, so that git reset replacing this file cannot change what runs next
main "$@"; exit
