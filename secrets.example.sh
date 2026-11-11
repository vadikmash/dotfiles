# shellcheck shell=sh
# ~/.secrets/env.sh  (copy of dotfiles/secrets.example.sh; chmod 600; NEVER commit)
# Sourced by ~/.config/shell/env.sh. Keep every export even when empty: yarn 1
# fails hard on ${VAR} in ~/.npmrc when VAR is undefined (empty is fine).

# GitHub Packages npm registry (classic PAT, scope: read:packages only)
export GH_PACKAGES_TOKEN=""
# yarn 2+/4 projects with ${NODE_AUTH_TOKEN} in .yarnrc.yml read this one
export NODE_AUTH_TOKEN="$GH_PACKAGES_TOKEN"

# npmjs.org automation/granular token (optional; leave empty if unused)
export NPM_TOKEN=""

# Optional: GitHub MCP server for Claude Code (fine-grained PAT). Leave empty if the
# github MCP server is not re-registered. Do NOT export GITHUB_TOKEN globally: gh
# prefers GITHUB_TOKEN over its keychain login and would switch identity.
export GITHUB_MCP_PAT=""

# Atlassian API token (only for token-based MCP servers; the official Atlassian
# remote MCP uses OAuth and needs none of these)
export ATLASSIAN_SITE_NAME=""      # e.g. the subdomain of <site>.atlassian.net
export ATLASSIAN_USER_EMAIL=""
export ATLASSIAN_API_TOKEN=""
