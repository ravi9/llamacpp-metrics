#!/usr/bin/env bash
# Enumerate llama.cpp releases via GitHub Releases API, filter to >= boundary,
# merge them into data/raw/releases.json.
set -euo pipefail
cd "$(dirname "$0")/.."

REPO="${LLAMA_REPO:-ggml-org/llama.cpp}"
BOUNDARY="2026-03-13"
TOKEN="${GITHUB_TOKEN:-${GH_TOKEN:-}}"
OUT="data/raw/releases.json"
mkdir -p data/raw

# GitHub lists only the newest 10,000 releases with a token and the newest 1,000 without one;
# the page after that returns 422. Releases past the limit keep their stored counts (merge below).
auth=(); max_pages=10
[ -n "$TOKEN" ] && { auth=(-H "Authorization: Bearer $TOKEN"); max_pages=100; }

page=1; all="[]"
while [ "$page" -le "$max_pages" ]; do
  resp=$(curl -fsSL "${auth[@]}" -H "Accept: application/vnd.github+json" \
    "https://api.github.com/repos/$REPO/releases?per_page=100&page=$page")
  count=$(jq 'length' <<<"$resp")
  [ "$count" -eq 0 ] && break
  all=$(jq -s '.[0] + (.[1] | map({tag_name, published_at, assets: [.assets[] | {name, download_count}]}))' \
    <(printf '%s' "$all") <(printf '%s' "$resp"))
  # Stop once a page is entirely below the boundary (releases are newest-first).
  oldest=$(jq -r 'map(.published_at)|min[0:10]' <<<"$resp")
  [ "$oldest" \< "$BOUNDARY" ] && break
  page=$((page+1))
done

# Merge into the stored file: a fetched release replaces its stored copy, and a stored release
# that GitHub no longer lists is kept. A fetch can add or refresh releases, never drop them.
[ -s "$OUT" ] || echo '[]' >"$OUT"
trap 'rm -f "$OUT.tmp"' EXIT
jq -L scripts --arg b "$BOUNDARY" --slurpfile old "$OUT" \
  'include "lib"; merge_releases($old[0]; .) | map(select(.published_at[0:10] >= $b))' <<<"$all" >"$OUT.tmp"
mv "$OUT.tmp" "$OUT"
echo "collect: $(jq 'length' "$OUT") releases >= $BOUNDARY ($(jq 'length' <<<"$all") fetched from GitHub) → $OUT"
