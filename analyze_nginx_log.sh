#!/usr/bin/env bash
# analyze_nginx_log.sh
# Usage: ./analyze_nginx_log.sh /path/to/access.log
# If no file is provided, reads from stdin.

set -euo pipefail
IFS=$'\n\t'

usage() {
  cat <<EOF
Usage: $0 [logfile]

Output report:
- Top 5 IP addresses
- Top 5 most requested paths
- Top 5 response status codes
- Top 5 user agents

If logfile parameter is omitted, reads from stdin.
EOF
}

if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  usage
  exit 0
fi

logfile="${1:-}" 
if [[ -n "$logfile" && ! -f "$logfile" ]]; then
  echo "ERROR: File not found: $logfile" >&2
  exit 2
fi

# Read source either from file or stdin
source_cmd() {
  if [[ -n "$logfile" ]]; then
    cat -- "$logfile"
  else
    cat
  fi
}

# Utility function: top 5 sorted by count.
# Input: lines containing items, one per line.
top5() {
  sort | uniq -c | sort -rn | head -n 5
}

# Compute each metric.
mapfile -t top_ips < <(source_cmd | awk '{print $1}' | top5)
mapfile -t top_paths < <(source_cmd | awk 'match($0, /"([^"]*)"/, m) { split(m[1], r, " "); if (r[2]!="") print r[2] }' | top5)
mapfile -t top_status < <(source_cmd | awk 'match($0, /"[^"]*"[[:space:]]+([0-9]{3})/, m) { print m[1] }' | top5)
mapfile -t top_uas < <(source_cmd | awk 'match($0, /"[^"]*"[[:space:]]+"[^"]*"[[:space:]]+"([^"]*)"/, m) { print m[1] }' | top5)

# Print report with requested format.

echo "Top 5 IP addresses with the most requests:"
for line in "${top_ips[@]}"; do
  count=$(awk '{print $1}' <<<"$line")
  key=$(awk '{for (i=2; i<=NF; i++) printf "%s%s", $i, (i<NF?" ":""); print ""}' <<<"$line")
  echo "$key - $count requests"
done

echo "Top 5 most requested paths:"
for line in "${top_paths[@]}"; do
  count=$(awk '{print $1}' <<<"$line")
  path=$(awk '{for (i=2; i<=NF; i++) printf "%s%s", $i, (i<NF?" ":""); print ""}' <<<"$line")
  echo "$path - $count requests"
done

echo "Top 5 response status codes:"
for line in "${top_status[@]}"; do
  count=$(awk '{print $1}' <<<"$line")
  code=$(awk '{print $2}' <<<"$line")
  echo "$code - $count requests"
done

echo "Top 5 user agents:"
for line in "${top_uas[@]}"; do
  count=$(awk '{print $1}' <<<"$line")
  ua=$(awk '{for (i=2; i<=NF; i++) printf "%s%s", $i, (i<NF?" ":""); print ""}' <<<"$line")
  echo "$ua - $count requests"
done
