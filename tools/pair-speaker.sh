#!/usr/bin/env bash
# Finds a Bluetooth speaker, pairs it and makes MusicBox use it.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
bt() { sudo bluetoothctl "$@"; }

[ -f musicbox.env ] || { echo "Run ./install.sh first."; exit 1; }
sudo systemctl stop musicbox
trap 'sudo systemctl start musicbox' EXIT
sudo rfkill unblock bluetooth 2>/dev/null || true
bt power on >/dev/null

echo "Put the speaker in pairing mode. IKEA KALLSUP: hold the Bluetooth button until its light pulses white."
echo "If it connects to your phone instead, turn Bluetooth off on the phone."
read -rp "Then press Enter to search. "

echo "Searching for 15 seconds..."
bt --timeout 90 scan on >/dev/null 2>&1 &
sleep 15

mapfile -t found < <(bt devices)
macs=() names=()
add() { macs+=("$1"); names+=("$2"); }
for line in "${found[@]}"; do
  read -r _ mac name <<<"$line"
  if bt info "$mac" | grep -q "Icon: audio"; then add "$mac" "$name"; fi
done
if [ ${#macs[@]} = 0 ]; then
  # Some speakers do not say what they are, so fall back to everything that has a name
  for line in "${found[@]}"; do
    read -r _ mac name <<<"$line"
    if [ -n "$name" ] && [ "$name" != "${mac//:/-}" ]; then add "$mac" "$name"; fi
  done
fi
if [ ${#macs[@]} = 0 ]; then echo "Nothing found. Check that the speaker's light pulses, then run this again."; exit 1; fi

for i in "${!macs[@]}"; do echo "  $((i + 1))) ${names[$i]}  ${macs[$i]}"; done
read -rp "Which one is yours? [1] " pick
pick=${pick:-1}
if ! [[ $pick =~ ^[0-9]+$ ]] || [ "$pick" -lt 1 ] || [ "$pick" -gt ${#macs[@]} ]; then echo "Not in the list."; exit 1; fi
mac=${macs[$((pick - 1))]}

bt --agent NoInputNoOutput --timeout 30 pair "$mac" >/dev/null || true
if ! bt info "$mac" | grep -q "Paired: yes"; then echo "Pairing failed. Put the speaker in pairing mode and run this again."; exit 1; fi
bt trust "$mac" >/dev/null
sed -i "s/^MUSICBOX_SPEAKER=.*/MUSICBOX_SPEAKER=$mac/" musicbox.env
echo "Paired with ${names[$((pick - 1))]}. MusicBox now plays on it."
echo "Test it: ./tools/test-speaker.sh"
