#!/usr/bin/env bash
# Usage: github-get.sh ACCEPT URL
#
# GET a GitHub API URL with GH_TOKEN and print the body once it has fully
# arrived. Only network errors, HTTP 408/429/5xx, and 403s that are rate limits
# are retried. Everything else fails at once; 404 exits 44 so that callers can
# tell "does not exist" from "could not ask".
set -euo pipefail

accept="$1"
url="$2"
max_wait=60
read -ra delays <<<"${GITHUB_GET_DELAYS:-5 15 30 60}"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

# Print a header from the final response, ignoring any redirects before it.
header() {
  awk -v name="$1:" '
    /^HTTP\// { value = "" }
    tolower($1) == name { value = $2 }
    END { sub(/\r$/, "", value); print value }
  ' "$work/headers"
}

for ((attempt = 0; ; attempt++)); do
  : >"$work/headers"
  : >"$work/body"
  curl_status=0
  # curl drops the Authorization header when a redirect leaves the API host.
  http_status="$(
    curl --location --silent --show-error \
      --connect-timeout 10 --max-time 120 \
      --header "Accept: $accept" \
      --header "Authorization: Bearer $GH_TOKEN" \
      --header "X-GitHub-Api-Version: 2022-11-28" \
      --dump-header "$work/headers" --output "$work/body" \
      --write-out '%{http_code}' "$url"
  )" || curl_status=$?

  wait_hint=0
  if ((curl_status != 0)); then
    reason="curl exit $curl_status"
    case "$curl_status" in
      # DNS, connect, HTTP/2, partial body, timeout, TLS connect, empty reply,
      # send, receive, HTTP/2 stream.
      5 | 6 | 7 | 16 | 18 | 28 | 35 | 52 | 55 | 56 | 92) ;;
      *)
        echo "GET $url failed: $reason" >&2
        exit 1
        ;;
    esac
  else
    reason="HTTP $http_status"
    retry_after="$(header retry-after)"
    remaining="$(header x-ratelimit-remaining)"
    reset="$(header x-ratelimit-reset)"
    case "$http_status" in
      200)
        cat "$work/body"
        exit 0
        ;;
      404)
        echo "GET $url: $reason" >&2
        exit 44
        ;;
      408 | 429 | 5??) ;;
      403)
        if [[ -z "$retry_after" && "$remaining" != 0 ]] \
          && ! grep -qi 'rate limit' "$work/body"; then
          echo "GET $url failed: $reason, not a rate limit" >&2
          head -c 500 "$work/body" >&2
          exit 1
        fi
        reason="$reason (rate limit)"
        ;;
      *)
        echo "GET $url failed: $reason" >&2
        head -c 500 "$work/body" >&2
        exit 1
        ;;
    esac
    if [[ "$retry_after" =~ ^[0-9]+$ ]]; then
      wait_hint="$retry_after"
    elif [[ "$remaining" == 0 && "$reset" =~ ^[0-9]+$ ]]; then
      wait_hint=$((reset - $(date +%s) + 1))
    fi
  fi

  if ((attempt >= ${#delays[@]})); then
    echo "GET $url failed after $((attempt + 1)) attempts: $reason" >&2
    exit 1
  fi
  if ((wait_hint > max_wait)); then
    echo "GET $url failed: $reason, GitHub asks to wait ${wait_hint}s" >&2
    exit 1
  fi
  delay="${delays[attempt]}"
  if ((wait_hint > delay)); then
    delay="$wait_hint"
  fi
  echo "GET $url: $reason, retrying in ${delay}s" >&2
  sleep "$delay"
done
