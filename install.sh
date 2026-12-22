#!/usr/bin/env bash
# pi-stack installer — sets up the client side of the local AI stack.
#
# Installs into ~/.pi/agent/ (override with PI_AGENT_DIR):
#   - extensions: pi-ollama, subagent   (cloned/updated from their GitHub repos)
#   - skills:     spec-driven-dev (/dev), git-branching, english-comments, js-doc
#   - agents:     builder, explorer, reviewer
#   - config:     pi-ollama.json (template, only if missing) and settings.json
#                 (template, only if pi has no settings yet)
#   - npm packages (best effort, skipped with --no-npm or if pi is not on PATH)
#
# Usage: ./install.sh [--force] [--no-npm] [--help]
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PI_AGENT="${PI_AGENT_DIR:-$HOME/.pi/agent}"

# npm packages recommended for the stack (see stack/config/settings.template.json)
NPM_PACKAGES=(
  "npm:pi-metrics"
  "npm:@narumitw/pi-caffeinate"
  "npm:pi-web-access"
  "npm:@juicesharp/rpiv-todo"
)

FORCE=0
NPM=1

usage() {
  sed -n '2,15p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

while [ $# -gt 0 ]; do
  case "$1" in
    --force)  FORCE=1 ;;
    --no-npm) NPM=0 ;;
    --help|-h) usage; exit 0 ;;
    *) echo "Unknown option: $1 (see --help)" >&2; exit 1 ;;
  esac
  shift
done

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
ok()   { printf '    \033[1;32m+\033[0m %s\n' "$*"; }
skip() { printf '    \033[1;33m-\033[0m %s\n' "$*"; }

# Clone or fast-forward-update one extension repo into ~/.pi/agent/extensions/.
install_extension() {
  local name="$1" url="$2"
  local dest="$PI_AGENT/extensions/$name"
  mkdir -p "$PI_AGENT/extensions"
  if [ -d "$dest/.git" ]; then
    if git -C "$dest" pull --ff-only --quiet 2>/dev/null; then
      ok "extension $name updated (git pull)"
    else
      skip "extension $name already present (pull failed; update it manually)"
    fi
  elif [ -d "$dest" ]; then
    skip "extension $name already present (not a git repo; left untouched)"
  else
    git clone --quiet "$url" "$dest"
    ok "extension $name cloned from $url"
  fi
}

# Copy one directory tree into ~/.pi/agent/skills/, honoring --force.
install_skill() {
  local name="$1"
  local src="$REPO_DIR/stack/skills/$name"
  local dest="$PI_AGENT/skills/$name"
  mkdir -p "$PI_AGENT/skills"
  if [ -e "$dest" ] && [ "$FORCE" -eq 0 ]; then
    skip "skill $name (exists; use --force to overwrite)"
  else
    [ -e "$dest" ] && rm -rf "$dest"
    cp -R "$src" "$dest"
    ok "skill $name installed"
  fi
}

# Copy the agent definitions into ~/.pi/agent/agents/, honoring --force.
install_agents() {
  mkdir -p "$PI_AGENT/agents"
  local agent
  for agent in "$REPO_DIR"/stack/agents/*.md; do
    local name
    name="$(basename "$agent")"
    local dest="$PI_AGENT/agents/$name"
    if [ -e "$dest" ] && [ "$FORCE" -eq 0 ]; then
      skip "agent $name (exists; use --force to overwrite)"
    else
      cp "$agent" "$dest"
      ok "agent $name installed"
    fi
  done
}

# Write config templates, never overwriting existing files (unless --force).
install_config() {
  local ollama_dest="$PI_AGENT/pi-ollama.json"
  if [ -e "$ollama_dest" ] && [ "$FORCE" -eq 0 ]; then
    skip "pi-ollama.json (exists; left untouched)"
  else
    [ -e "$ollama_dest" ] && cp "$ollama_dest" "$ollama_dest.bak"
    cp "$REPO_DIR/stack/config/pi-ollama.json" "$ollama_dest"
    ok "pi-ollama.json written — edit baseUrl to point at your llm server"
  fi

  if [ ! -e "$PI_AGENT/settings.json" ]; then
    cp "$REPO_DIR/stack/config/settings.template.json" "$PI_AGENT/settings.json"
    ok "settings.json created from template"
  else
    skip "settings.json (exists; merge stack/config/settings.template.json manually if needed)"
  fi
}

# Install the recommended npm packages through pi (best effort).
install_npm_packages() {
  if [ "$NPM" -eq 0 ]; then
    skip "npm packages skipped (--no-npm)"
    return
  fi
  if ! command -v pi >/dev/null 2>&1; then
    skip "pi not found on PATH — install the packages later with:"
    local pkg
    for pkg in "${NPM_PACKAGES[@]}"; do printf '        pi install %s\n' "$pkg"; done
    return
  fi
  local pkg
  for pkg in "${NPM_PACKAGES[@]}"; do
    if pi install "$pkg" >/dev/null 2>&1; then
      ok "package $pkg installed"
    else
      skip "package $pkg (install failed; retry with: pi install $pkg)"
    fi
  done
}

log "Installing pi-stack into $PI_AGENT"
install_extension "pi-ollama" "https://github.com/m0rtadelo/pi-ollama.git"
install_extension "subagent"  "https://github.com/m0rtadelo/subagent.git"

for skill in spec-driven-dev git-branching english-comments js-doc; do
  install_skill "$skill"
done

install_agents
install_config
install_npm_packages

log "Done. Next steps:"
cat <<EOF
  1. Edit $PI_AGENT/pi-ollama.json -> set baseUrl to your llm server
     (e.g. http://192.168.1.10:9999)
  2. Start the llm service on the server machine (see docs/install.md)
  3. Open pi: the ollama provider registers automatically; pick a model
     with /model. The /dev skill (spec-driven-dev) is ready to use.
EOF