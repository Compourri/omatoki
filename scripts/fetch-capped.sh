#!/usr/bin/env bash
# Fetch a network response with a hard streamed byte cap.
#
# curl's --max-filesize uses Content-Length when the server provides it. The
# head pipe also stops a chunked or otherwise unbounded body after max+1
# bytes, so StdioCollector can never buffer more than the caller allows.
set -euo pipefail

timeout="$1"
max_bytes="$2"
url="$3"

curl -fsS --max-time "$timeout" --max-filesize "$max_bytes" "$url" \
  | head -c "$((max_bytes + 1))"
