#!/usr/bin/env bash

# network_traffic.sh [-t POLLING_INTERVAL] [NETWORK_INTERFACE...]

exit_err() {
  printf '{"text": "⚠ Network", "tooltip": "%s", "class": "error"}\n' "$1"
  exit 0
}

interval=1
while getopts ":t:" option; do
  case "$option" in
    t) interval=$OPTARG ;;
    *) exit_err "Expected -t with a positive polling interval" ;;
  esac
done
shift "$((OPTIND - 1))"

rate_max=${rate_max:-1000000}
[[ $interval =~ ^[1-9][0-9]*$ ]] || exit_err "Polling interval must be a positive integer"
[[ $rate_max =~ ^[1-9][0-9]*$ ]] || exit_err "rate_max must be a positive integer"

declare -A selected=() previous_rx=() previous_tx=()
for iface in "$@"; do
  [[ -h "/sys/class/net/$iface" ]] || exit_err "Unknown network interface"
  selected["$iface"]=1
done

# Adapted from https://blog.dhampir.no/content/sleeping-without-a-subprocess-in-bash-and-how-to-sleep-forever
snore() {
  [[ -n "${_snore_fd:-}" ]] || { exec {_snore_fd}<> <(:); } 2>/dev/null
  read -r -t "$1" -u "$_snore_fd" || :
}

human_readable() {
  local hrunits=(B K M G T P)
  local ndigits=${#1}
  local idxunit=$(((2 + ndigits) / 3 - 1))
  local lentrim=$((ndigits - (idxunit * 3)))
  printf '%s%s' "${1::$lentrim}" "${hrunits[$idxunit]}"
}

sample_traffic() {
  local iface counters rx tx last_rx last_tx
  local -a fields
  local -A current_rx=() current_tx=()
  total_rx=0
  total_tx=0

  # /proc/net/dev has two headers, then the interface and two eight-column
  # blocks. The first column of each block is the byte count.
  read -r
  read -r
  while IFS=: read -r iface counters; do
    iface=${iface//[[:space:]]/}
    if ((${#selected[@]})); then
      [[ ${selected[$iface]+set} ]] || continue
    else
      [[ $iface != lo ]] || continue
    fi

    read -ra fields <<<"$counters"
    rx=${fields[0]}
    tx=${fields[8]}
    last_rx=${previous_rx[$iface]:-$rx}
    last_tx=${previous_tx[$iface]:-$tx}
    if ((rx >= last_rx)); then
      ((total_rx += (rx - last_rx) / interval))
    fi
    if ((tx >= last_tx)); then
      ((total_tx += (tx - last_tx) / interval))
    fi
    current_rx["$iface"]=$rx
    current_tx["$iface"]=$tx
  done

  previous_rx=()
  previous_tx=()
  for iface in "${!current_rx[@]}"; do
    previous_rx["$iface"]=${current_rx[$iface]}
    previous_tx["$iface"]=${current_tx[$iface]}
  done
}

# This streams samples; do not set an "interval" on the Waybar module.
sample_traffic </proc/net/dev
while snore "$interval"; do
  sample_traffic </proc/net/dev
  printf '{"text": "%4s↓ %4s↑ ", "tooltip": "", "percentage": %d}\n' \
    "$(human_readable "$total_rx")" \
    "$(human_readable "$total_tx")" \
    "$(((total_rx + total_tx) / rate_max))"
done
