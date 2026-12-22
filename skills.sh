#!/usr/bin/env bash
# Install agent skills globally (~/.agents/skills, linked into Claude Code).
# Needs node (brew.sh) and a working GitHub SSH key (ssh-key.sh) for the private
# and DataCamp repos. Safe to re-run; a failing source only warns.

set -uo pipefail

AGENT="claude-code"

if ! command -v npx >/dev/null 2>&1; then
    echo "npx not found; install node first (brew install node)" >&2
    exit 1
fi

add() {
    local source="$1"
    shift
    echo "-> skills add $source $*"
    npx -y skills add "$source" -g -a "$AGENT" -y "$@" \
        || echo "WARNING: failed to install from $source (check SSH access / network)" >&2
}

# Personal + DataCamp-internal skills that live in a private repo (create-pr,
# create-ticket, watch-pr, npm-login, concourse-login, ...).
add git@github.com:Peter-512/agent-skills.git -s '*'

# Skills from the DataCamp skills repo.
add git@github.com:datacamp-engineering/skills.git \
    -s rde-ami-debug -s rde-ami-deploy -s dc-team-lx-update-campus-dependencies

# Third-party: cmux skills.
add manaflow-ai/cmux -s cmux -s cmux-browser -s cmux-markdown -s cmux-settings -s cmux-workspace
add anyoneanderson/agent-skills -s cmux-delegate -s cmux-fork -s cmux-second-opinion

# watch-pr: put the bundled pr-watch worker on PATH and install its launchd agent
# (needs cmux, see Brewfile). Skipped if the private skills repo was not installed.
PR_WATCH="$HOME/.claude/skills/watch-pr/scripts/pr-watch"
if [ -f "$PR_WATCH" ]; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$PR_WATCH" "$HOME/.local/bin/pr-watch"
    "$PR_WATCH" install || echo "WARNING: pr-watch launchd install failed" >&2
fi
