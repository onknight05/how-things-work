#!/usr/bin/env bash
# Export the 19 big-tech source articles as PDF into sources/big-tech-examples/.
# Uses headless Chrome so the live page renders with its own CSS.
# Re-running skips files that already exist; delete one to re-fetch it.

set -uo pipefail

CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
UA='Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUT_PDF="$ROOT/sources/big-tech-examples"

# Hard ceiling per page. Substack keeps analytics/websocket traffic alive, so
# headless Chrome writes the PDF and then never exits on its own. Without this
# watchdog a single hung page stalls the whole run.
MAX_WAIT=60

mkdir -p "$OUT_PDF"

# Render one URL to PDF, killing Chrome once the file stops growing or MAX_WAIT
# elapses. Returns 0 if a non-empty PDF was produced.
render_pdf() {
  local url="$1" dest="$2"
  local profile last=-1 size=0 stable=0 pid i

  profile="$(mktemp -d)"
  "$CHROME" \
    --headless \
    --disable-gpu \
    --no-sandbox \
    --no-first-run \
    --disable-extensions \
    --disable-background-networking \
    --disable-sync \
    --run-all-compositor-stages-before-draw \
    --virtual-time-budget=20000 \
    --user-data-dir="$profile" \
    --user-agent="$UA" \
    --no-pdf-header-footer \
    --print-to-pdf="$dest" \
    "$url" >/dev/null 2>&1 &
  pid=$!

  for (( i = 0; i < MAX_WAIT; i++ )); do
    kill -0 "$pid" 2>/dev/null || break
    if [[ -s "$dest" ]]; then
      size=$(wc -c < "$dest" | tr -d ' ')
      if [[ "$size" == "$last" ]]; then
        # Size held steady across two checks - the PDF is fully flushed.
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
  [[ -s "$dest" ]]
}

ITEMS=(
  "01-whatsapp|https://newsletter.systemdesign.one/p/whatsapp-system-design"
  "02-youtube|https://newsletter.systemdesign.one/p/youtube-system-design"
  "03-instagram|https://newsletter.systemdesign.one/p/instagram-infrastructure"
  "04-stripe-payments|https://newsletter.systemdesign.one/p/design-a-payment-system"
  "05-google-docs|https://newsletter.systemdesign.one/p/how-does-google-docs-work"
  "06-cloudflare-postgres|https://newsletter.systemdesign.one/p/postgresql-scalability"
  "07-meta-serverless|https://newsletter.systemdesign.one/p/serverless-architecture"
  "08-airbnb|https://newsletter.systemdesign.one/p/airbnb-system-design"
  "09-spotify|https://newsletter.systemdesign.one/p/spotify-system-design"
  "10-slack|https://systemdesign.one/slack-architecture/"
  "11-reddit|https://newsletter.systemdesign.one/p/reddit-architecture"
  "12-bluesky|https://newsletter.systemdesign.one/p/how-does-bluesky-work"
  "13-tinder|https://newsletter.systemdesign.one/p/tinder-architecture"
  "14-twitter-timeline|https://newsletter.systemdesign.one/p/system-design-interview-twitter"
  "15-uber-nearby-drivers|https://newsletter.systemdesign.one/p/how-does-uber-find-nearby-drivers"
  "16-aws-lambda|https://newsletter.systemdesign.one/p/how-does-aws-lambda-work"
  "17-zoom|https://newsletter.systemdesign.one/p/zoom-architecture"
  "18-airtags|https://newsletter.systemdesign.one/p/how-do-airtags-work"
  "19-chatgpt-llms|https://newsletter.systemdesign.one/p/llm-concepts"
)

for item in "${ITEMS[@]}"; do
  slug="${item%%|*}"
  url="${item#*|}"

  if [[ ! -s "$OUT_PDF/$slug.pdf" ]]; then
    if render_pdf "$url" "$OUT_PDF/$slug.pdf"; then
      echo "pdf   $slug ($(wc -c < "$OUT_PDF/$slug.pdf" | tr -d ' ') bytes)"
    else
      rm -f "$OUT_PDF/$slug.pdf"
      echo "pdf   $slug FAILED"
    fi
  else
    echo "pdf   $slug (cached)"
  fi
done

echo "Done. PDFs in sources/big-tech-examples"
