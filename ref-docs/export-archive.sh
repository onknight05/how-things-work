#!/usr/bin/env bash
# Export every post in the newsletter archive as a PDF.
#
#   ./export-archive.sh        # 4 parallel workers (default)
#   ./export-archive.sh 6      # 6 parallel workers
#
# Driven by sources/archive/manifest.tsv. Existing PDFs are skipped, so an
# interrupted run resumes where it stopped. Delete a file to re-fetch it.

set -uo pipefail

CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
UA='Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="$ROOT/sources/archive/manifest.tsv"
OUT="$ROOT/sources/archive/pdf"

JOBS="${1:-4}"
MAX_WAIT=75   # hard ceiling per page; Substack pages never settle on their own

mkdir -p "$OUT"

if [[ ! -s "$MANIFEST" ]]; then
  echo "missing manifest: $MANIFEST" >&2
  exit 1
fi

# Render one URL to PDF. Chrome runs backgrounded and is killed once the output
# file size holds steady across two checks, or MAX_WAIT elapses - it writes the
# PDF correctly but keeps the process alive on analytics/websocket traffic.
render_pdf() {
  local url="$1" dest="$2" tmp profile pid last=-1 size stable=0 i

  tmp="$dest.part"
  rm -f "$tmp"
  profile="$(mktemp -d)"

  "$CHROME" \
    --headless --disable-gpu --no-sandbox --no-first-run \
    --disable-extensions --disable-background-networking --disable-sync \
    --run-all-compositor-stages-before-draw \
    --virtual-time-budget=20000 \
    --user-data-dir="$profile" \
    --user-agent="$UA" \
    --no-pdf-header-footer \
    --print-to-pdf="$tmp" \
    "$url" >/dev/null 2>&1 &
  pid=$!

  for (( i = 0; i < MAX_WAIT; i++ )); do
    kill -0 "$pid" 2>/dev/null || break
    if [[ -s "$tmp" ]]; then
      size=$(wc -c < "$tmp" | tr -d ' ')
      if [[ "$size" == "$last" ]]; then
        (( ++stable >= 2 )) && break
      else
        stable=0
      fi
      last="$size"
    fi
    sleep 1
  done

  kill -9 "$pid" 2>/dev/null
  wait "$pid" 2>/dev/null
  rm -rf "$profile"

  # 10KB floor rejects error pages and truncated writes.
  if [[ -s "$tmp" ]] && (( $(wc -c < "$tmp" | tr -d ' ') > 10240 )); then
    mv "$tmp" "$dest"
    return 0
  fi
  rm -f "$tmp"
  return 1
}

worker() {
  local idx slug url dest
  while IFS=$'\t' read -r idx slug url; do
    [[ "$idx" == \#* || -z "${url:-}" ]] && continue
    dest="$OUT/$idx-$slug.pdf"
    if [[ -s "$dest" ]]; then
      echo "skip $idx $slug"
      continue
    fi
    if render_pdf "$url" "$dest"; then
      echo "ok   $idx $slug ($(( $(wc -c < "$dest" | tr -d ' ') / 1024 ))KB)"
    else
      echo "FAIL $idx $slug"
    fi
  done
}

TOTAL=$(grep -vc '^#' "$MANIFEST")
echo "archive export: $TOTAL entries, $JOBS parallel workers"
echo

# Split the manifest round-robin across workers so each gets an interleaved slice.
grep -v '^#' "$MANIFEST" | awk -v n="$JOBS" '{print (NR % n) "\t" $0}' > "$OUT/.split"
for (( w = 0; w < JOBS; w++ )); do
  awk -F'\t' -v w="$w" '$1 == w {print $2 "\t" $3 "\t" $4}' "$OUT/.split" | worker &
done
wait
rm -f "$OUT/.split"

DONE=$(ls "$OUT"/*.pdf 2>/dev/null | wc -l | tr -d ' ')
echo
echo "Done. $DONE/$TOTAL PDFs in sources/archive/pdf"
(( DONE < TOTAL )) && echo "Re-run to retry the missing ones."
exit 0
