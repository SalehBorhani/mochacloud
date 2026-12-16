#!/usr/bin/env bash
# Release every module under $MODULES_DIR that changed since its last tag.
#
# Tags look like <module>/v<major>.<minor>.<patch>, e.g. vpc/v1.2.0.
# The bump comes from Conventional Commits that touched the module:
#   feat!: ... / BREAKING CHANGE:   -> major
#   feat: ...                        -> minor
#   anything else                    -> patch
#   only docs/chore/ci/test/style    -> no release
#
# DRY_RUN=true prints what would be released without creating anything.
set -euo pipefail

MODULES_DIR="${MODULES_DIR:-platform/core}"
DRY_RUN="${DRY_RUN:-false}"
REPO="${GITHUB_REPOSITORY:-$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null || echo OWNER/REPO)}"

released=0

for dir in "$MODULES_DIR"/*/; do
  dir="${dir%/}"
  module="$(basename "$dir")"

  last_tag="$(git tag --list "${module}/v*" --sort=-v:refname | head -n1)"
  if [[ -n "$last_tag" ]]; then
    range="${last_tag}..HEAD"
    current="${last_tag#"${module}/v"}"
  else
    range="HEAD"
    current="0.0.0"
  fi

  subjects="$(git log --format='%s' "$range" -- "$dir")"
  if [[ -z "$subjects" ]]; then
    echo "[$module] no changes since ${last_tag:-the beginning}"
    continue
  fi

  bump=none
  if grep -qE '^[a-z]+(\([^)]*\))?!:' <<<"$subjects" ||
     git log --format='%B' "$range" -- "$dir" | grep -qE '^BREAKING[ -]CHANGE:'; then
    bump=major
  elif grep -qE '^feat(\([^)]*\))?:' <<<"$subjects"; then
    bump=minor
  elif grep -qvE '^(docs|chore|ci|test|style)(\([^)]*\))?:' <<<"$subjects"; then
    bump=patch
  fi

  if [[ "$bump" == none ]]; then
    echo "[$module] only docs/chore/ci/test/style changes, skipping"
    continue
  fi

  IFS=. read -r major minor patch <<<"$current"
  case "$bump" in
    major) major=$((major + 1)); minor=0; patch=0 ;;
    minor) minor=$((minor + 1)); patch=0 ;;
    patch) patch=$((patch + 1)) ;;
  esac
  tag="${module}/v${major}.${minor}.${patch}"

  notes="$(cat <<NOTES
## Changes

$(git log --format='- %s (%h)' "$range" -- "$dir")

## Usage

\`\`\`hcl
module "${module//-/_}" {
  source = "git::https://github.com/${REPO}.git//${dir}?ref=${tag}"
}
\`\`\`
NOTES
)"

  echo "[$module] $bump: ${last_tag:-none} -> $tag"

  if [[ "$DRY_RUN" == true ]]; then
    printf '%s\n\n' "$notes" | sed 's/^/    /'
  else
    gh release create "$tag" \
      --target "$(git rev-parse HEAD)" \
      --title "$tag" \
      --notes "$notes" \
      --latest=false
  fi
  released=$((released + 1))
done

echo "Released $released module(s)."
