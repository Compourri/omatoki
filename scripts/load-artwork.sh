#!/usr/bin/env bash
# Copy one player-supplied artwork source into a bounded local cache file.
#
# Modes:
#   https <url>    public HTTPS hostname, resolved and pinned at connect time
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

# Return success only for globally routable IPv4 addresses. IPv6 is not used
# for artwork: the public address is resolved as IPv4 and pinned with --resolve.
is_public_v4() {
  local ip="$1"
  local a b c d
  [[ "$ip" =~ ^([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})\.([0-9]{1,3})$ ]] || return 1
  a=$((10#${BASH_REMATCH[1]}))
  b=$((10#${BASH_REMATCH[2]}))
  c=$((10#${BASH_REMATCH[3]}))
  d=$((10#${BASH_REMATCH[4]}))
  ((a <= 255 && b <= 255 && c <= 255 && d <= 255)) || return 1

  if ((a == 0 || a == 10 || a == 127 || a >= 224)); then return 1; fi
  if ((a == 100 && b >= 64 && b <= 127)); then return 1; fi
  if ((a == 169 && b == 254)); then return 1; fi
  if ((a == 172 && b >= 16 && b <= 31)); then return 1; fi
  if ((a == 192 && b == 0 && c == 0)); then return 1; fi
  if ((a == 192 && b == 0 && c == 2)); then return 1; fi
  if ((a == 192 && b == 168)); then return 1; fi
  if ((a == 198 && (b == 18 || b == 19))); then return 1; fi
  if ((a == 198 && b == 51 && c == 100)); then return 1; fi
  if ((a == 203 && b == 0 && c == 113)); then return 1; fi
  return 0
}

fetch_https() {
  local authority host port resolved address chosen="" line
  if [[ ! "$source" =~ ^https://([^/?#]+)([^[:space:]]*)$ ]]; then return 2; fi
  authority="${BASH_REMATCH[1]}"

  if [[ "$authority" == *@* ]]; then return 2; fi
  if [[ "$authority" == *:* ]]; then
    host="${authority%:*}"
    port="${authority##*:}"
    [[ "$port" =~ ^[0-9]+$ ]] || return 2
    [[ "$port" == "443" ]] || return 2
  else
    host="$authority"
    port=443
  fi

  # Names only: literal IPs and dotted/bracketed edge forms are rejected here
  # as well as in the QML filter, so DNS validation is always meaningful.
  [[ "$host" =~ ^[A-Za-z0-9.-]+$ ]] || return 2
  if [[ "$host" == *..* || "$host" == .* || "$host" == *. ]]; then return 2; fi
  if [[ "$host" =~ ^[0-9.]+$ ]]; then return 2; fi

  resolved="$(getent ahostsv4 "$host" | awk '{print $1}' | sort -u)" || return 2
  [[ -n "$resolved" ]] || return 2
  while IFS= read -r line; do
    address="$(echo "$line" | tr -d '\r')"
    if is_public_v4 "$address"; then
      chosen="$address"
      break
    fi
  done <<< "$resolved"
  [[ -n "$chosen" ]] || return 2

  curl -q --noproxy '*' --proto '=https' --tlsv1.2 \
    -fsS --max-time "$timeout" --max-filesize "$max_bytes" \
    --resolve "$host:$port:$chosen" "$source" \
    | head -c "$((max_bytes + 1))" > "$tmp"
}

fetch_file() {
  local resolved root real_root allowed=0
  resolved="$(realpath -e -- "$source")" || return 2
  [ -f "$resolved" ] || return 2

  for root in "$@"; do
    [ -d "$root" ] || continue
    real_root="$(realpath -e -- "$root")" || continue
    case "$resolved" in
      "$real_root"/*) allowed=1; break ;;
    esac
  done
  [ "$allowed" -eq 1 ] || return 2

  head -c "$((max_bytes + 1))" -- "$resolved" > "$tmp"
}

case "$mode" in
  https) fetch_https ;;
  file) fetch_file "$@" ;;
  *) exit 2 ;;
esac

size="$(wc -c < "$tmp")"
if [ "$size" -eq 0 ] || [ "$size" -gt "$max_bytes" ]; then
  exit 3
fi

mv -f -- "$tmp" "$dest"
