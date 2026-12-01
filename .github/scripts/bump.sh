#!/bin/bash
# Bump every formula and cask of a tap whose upstream release is newer.
# Usage: bump.sh <user/tap>
# Writes one commit per bumped item in the current repository; never pushes.
set -euo pipefail

tap=${1:?usage: bump.sh <user/tap>}
[[ $tap =~ ^[a-z0-9_-]+/[a-z0-9_-]+$ ]] || { echo "invalid tap name: $tap" >&2; exit 2; }

report=$(mktemp)
trap 'rm -f "$report"' EXIT

# brew livecheck exits non-zero when any check fails; a partial report must not
# be mistaken for "nothing to bump".
brew livecheck --tap "$tap" --json --quiet >"$report"
jq -e 'type == "array" and length > 0' "$report" >/dev/null || {
  echo "livecheck returned no results for $tap" >&2
  exit 1
}
if jq -e 'any(.[]; has("error") or (.version.latest // "") == "")' "$report" >/dev/null; then
  echo "livecheck failed for at least one item:" >&2
  cat "$report" >&2
  exit 1
fi

bumped=0
while IFS=$'\t' read -r kind name latest; do
  [[ $latest =~ ^[0-9]+(\.[0-9]+)+(,[0-9]+)?$ ]] || {
    echo "refusing unexpected version for $name: $latest" >&2
    exit 1
  }
  echo "Bumping $kind $name to $latest"
  if [[ $kind == cask ]]; then
    brew bump-cask-pr --write-only --no-audit --no-browse --version="$latest" "$tap/$name"
  else
    brew bump-formula-pr --write-only --no-audit --no-browse --version="$latest" "$tap/$name"
  fi
  git add -A -- Casks Formula
  git commit --quiet -m "$name $latest"
  bumped=$((bumped + 1))
done < <(jq -r '.[] | select(.version.outdated == true)
  | [(if has("cask") then "cask" else "formula" end), (.cask // .formula), .version.latest] | @tsv' "$report")

echo "Bumped $bumped item(s)."
