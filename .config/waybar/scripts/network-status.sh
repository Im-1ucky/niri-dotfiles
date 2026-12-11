#!/usr/bin/env bash

WIFI_DEVICE=$(nmcli -t -f DEVICE,TYPE,STATE device |
  awk -F: '$2=="wifi" && $3=="connected" {print $1; exit}')

ETH_DEVICE=$(nmcli -t -f DEVICE,TYPE,STATE device |
  awk -F: '$2=="ethernet" && $3=="connected" {print $1; exit}')

has_internet() {
  curl -fsSL --max-time 3 --connect-timeout 2 \
    https://connectivitycheck.gstatic.com/generate_204 -o /dev/null && return 0
  ping -c 1 -W 2 1.1.1.1 >/dev/null 2>&1
}

if [[ -n "$WIFI_DEVICE" ]]; then
  ESSID=$(nmcli -t -f ACTIVE,SSID device wifi |
    awk -F: '$1=="yes" {sub(/^yes:/, ""); print; exit}')
  if has_internet; then
    echo "  $ESSID"
  else
    echo "  $ESSID"
  fi
elif [[ -n "$ETH_DEVICE" ]]; then
  IP=$(nmcli -g IP4.ADDRESS device show "$ETH_DEVICE" |
    head -n1 | cut -d/ -f1)
  if has_internet; then
    echo "󰈁  $IP"
  else
    echo "  $IP"
  fi
else
  echo "󰖪"
fi
