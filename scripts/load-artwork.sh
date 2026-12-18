#!/usr/bin/env bash
# Copy one player-supplied artwork source into a bounded local cache file.
#
# Modes:
#   https <url>    public HTTPS only, streamed byte cap
#   file  <path>   absolute path inside one of the allowed roots
#
# Usage: load-artwork.sh <mode> <source> <dest> <max-bytes> <timeout> [root...]
set -euo pipefail

mode="$1"
source="$2"
dest="$3"
max_bytes="$4"
timeout="$5"
shift 5

mkdir -p -- "$(dirname -- "$dest")"
tmp="$(mktemp "${dest}.XXXXXX")"
trap 'rm -f -- "$tmp"' EXIT

case "$mode" in
  https)
    curl -fsS --max-time "$timeout" --max-filesize "$max_bytes" "$source" \
      | head -c "$((max_bytes + 1))" > "$tmp"
    ;;
  file)
    resolved="$(realpath -e -- "$source")" || exit 2
    [ -f "$resolved" ] || exit 2

    allowed=0
    for root in "$@"; do
      [ -d "$root" ] || continue
      real_root="$(realpath -e -- "$root")" || continue
      case "$resolved" in
        "$real_root"/*) allowed=1; break ;;
      esac
    done
    [ "$allowed" -eq 1 ] || exit 2

    head -c "$((max_bytes + 1))" -- "$resolved" > "$tmp"
    ;;
  *)
    exit 2
    ;;
esac

size="$(wc -c < "$tmp")"
if [ "$size" -eq 0 ] || [ "$size" -gt "$max_bytes" ]; then
  exit 3
fi

mv -f -- "$tmp" "$dest"
