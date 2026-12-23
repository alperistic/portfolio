#!/usr/bin/env bash
# Richtet eine Claude-Cloud-Session ein (npm-Pakete). Lokal passiert nichts.
# Läuft über den SessionStart-Hook in .claude/settings.json. In Claude Projects und in Sessions mit
# mehreren Repos laufen Repo-Hooks nicht: dort einmal von Hand `bash scripts/cloud-setup.sh`.
# Die Ausgabe landet bei Claude im Kontext, deshalb knapp. Fehler werden gemeldet, blockieren aber nichts.
[ "${CLAUDE_CODE_REMOTE:-}" = "true" ] || exit 0
cd "$(dirname "${BASH_SOURCE[0]}")/.." || exit 0

# npm ci nur, wenn sich package.json oder Lockfile seit dem letzten Lauf geändert haben.
npm_setup() (
  cd "$1" || return 1
  marker=node_modules/.cloud-setup.sha256
  sha256sum --check --status "$marker" 2>/dev/null && return 0
  if ! log=$(npm ci --no-audit --no-fund 2>&1); then
    echo "cloud-setup: npm ci in $1 fehlgeschlagen:"; tail -15 <<<"$log"; return 1
  fi
  sha256sum package.json package-lock.json > "$marker"
)

npm_setup . && echo "cloud-setup: npm-Pakete bereit"
exit 0
