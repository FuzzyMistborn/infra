#!/usr/bin/env bash
# Updates packages on the other hosts. Runs weekly from cron on Dominion.
export PATH="$HOME/.local/bin:$PATH"
export ANSIBLE_VAULT_PASSWORD_FILE="$HOME/.ansible_vault_pass"
cd "$(dirname "$0")/.." || exit 1

# Keep this as the last command so runitor gets its exit status
ansible-playbook update.yml
