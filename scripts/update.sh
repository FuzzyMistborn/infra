#!/usr/bin/env bash
# Updates packages on the other hosts. Runs weekly from cron on Dominion.
export PATH="$HOME/.local/bin:$PATH"
export ANSIBLE_VAULT_PASSWORD_FILE="$HOME/.ansible_vault_pass"
cd "$(dirname "$0")/.." || exit 1

# Run both even if the first fails, and report either failure to runitor
status=0
ansible-playbook update.yml || status=1
ansible-playbook update.yml --tags "install" || status=1
exit "$status"
