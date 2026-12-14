#!/usr/bin/env bash
# Checks this plugin against an installed pstack.
# Usage: PSTACK=<path to pstack-claude checkout> bash tests/check.sh
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
pstack="${PSTACK:?set PSTACK to a pstack-claude checkout}"
checker="$pstack/plugins/pstack/skills/poteto-mode/scripts/check-playbooks.mjs"
installer="$root/plugins/pstack-shopify/scripts/install-playbooks.sh"
scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
fail=0

check() {
  local name="$1"; shift
  if "$@"; then echo "pass  $name"; else echo "FAIL  $name"; fail=1; fi
}

# A fixture theme, a fixture app, a repo that is both, and a repo that is neither.
mkdir -p "$scratch/theme/config" "$scratch/theme/sections" "$scratch/app" "$scratch/both/sections" "$scratch/none"
echo '[]' > "$scratch/theme/config/settings_schema.json"
touch "$scratch/app/shopify.app.toml" "$scratch/both/shopify.app.staging.toml"

bash "$installer" auto "$scratch/theme" > /dev/null
bash "$installer" auto "$scratch/app" > /dev/null
bash "$installer" auto "$scratch/both" > /dev/null

count() { ls "$1/.agents/playbooks" | wc -l | tr -d ' '; }
theme_n=$(ls "$root/plugins/pstack-shopify/playbooks/theme" | wc -l | tr -d ' ')
app_n=$(ls "$root/plugins/pstack-shopify/playbooks/app" | wc -l | tr -d ' ')

check "theme repo gets only theme playbooks" test "$(count "$scratch/theme")" = "$theme_n"
check "app repo gets only app playbooks" test "$(count "$scratch/app")" = "$app_n"
check "theme+app repo gets both sets" test "$(count "$scratch/both")" = "$((theme_n + app_n))"
check "installer refuses a non-Shopify repo" bash -c "! bash '$installer' auto '$scratch/none' 2>/dev/null"
check "re-running the installer is idempotent" bash -c "bash '$installer' auto '$scratch/theme' | grep -q '^current'"

# Every anchor must exist in the installed pstack's playbooks. HOME is isolated so
# playbooks in the real ~/.agents/playbooks do not affect the result.
for repo in theme app both; do
  check "pstack check-playbooks: $repo" env HOME="$scratch/home" node "$checker" "$scratch/$repo"
done

# Every skill has frontmatter with a name matching its folder and a description.
for skill in "$root"/plugins/pstack-shopify/skills/*/SKILL.md; do
  dir="$(basename "$(dirname "$skill")")"
  check "skill frontmatter: $dir" bash -c "head -1 '$skill' | grep -qx -- '---' && grep -qx 'name: $dir' '$skill' && grep -q '^description: ' '$skill'"
done

for json in "$root/.claude-plugin/marketplace.json" "$root/plugins/pstack-shopify/.claude-plugin/plugin.json"; do
  check "valid JSON: ${json#"$root"/}" node -e "JSON.parse(require('fs').readFileSync(process.argv[1], 'utf8'))" "$json"
done

exit "$fail"
