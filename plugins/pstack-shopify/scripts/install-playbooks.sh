#!/usr/bin/env bash
# Copy the Shopify playbooks into a repository's .agents/playbooks/ folder.
# Usage: install-playbooks.sh [theme|app|both|auto] [repo-path]
set -euo pipefail

kind="${1:-auto}"
repo="${2:-.}"
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source_dir="$here/../playbooks"

if [ ! -d "$repo" ]; then
  echo "error: $repo is not a directory" >&2
  exit 2
fi
repo="$(cd "$repo" && pwd)"

is_theme() { [ -f "$repo/config/settings_schema.json" ] || [ -d "$repo/sections" ]; }
is_app() { compgen -G "$repo/shopify.app*.toml" > /dev/null; }

if [ "$kind" = "auto" ]; then
  theme=false; app=false
  is_theme && theme=true
  is_app && app=true
  if $theme && $app; then kind=both
  elif $theme; then kind=theme
  elif $app; then kind=app
  else
    echo "error: $repo looks like neither a Shopify theme (config/settings_schema.json or sections/) nor a Shopify app (shopify.app.toml). Pass theme, app or both explicitly." >&2
    exit 3
  fi
fi

case "$kind" in
  theme) sets=(theme) ;;
  app) sets=(app) ;;
  both) sets=(theme app) ;;
  *) echo "error: unknown kind '$kind' (use theme, app, both or auto)" >&2; exit 2 ;;
esac

target="$repo/.agents/playbooks"
mkdir -p "$target"
for set in "${sets[@]}"; do
  for file in "$source_dir/$set"/*.md; do
    name="$(basename "$file")"
    if [ -f "$target/$name" ] && ! cmp -s "$file" "$target/$name"; then
      echo "updated  .agents/playbooks/$name"
    elif [ -f "$target/$name" ]; then
      echo "current  .agents/playbooks/$name"
    else
      echo "added    .agents/playbooks/$name"
    fi
    cp "$file" "$target/$name"
  done
done
echo "Installed the $kind playbooks into $target"
