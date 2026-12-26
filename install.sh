#!/usr/bin/env bash
# Sets up MusicBox on Raspberry Pi OS (Bookworm or newer). Safe to run again after an update.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"
DIR=$PWD
ME=$(id -un)

if [ "$(id -u)" = 0 ]; then echo "Run this as your normal user, not with sudo."; exit 1; fi
if ! command -v apt-get >/dev/null; then echo "This installer needs Raspberry Pi OS."; exit 1; fi

echo "==> Installing packages (takes a few minutes on a Pi Zero)"
sudo apt-get update -qq
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends \
  python3-venv python3-pip python3-flask python3-pygame python3-spidev python3-rpi-lgpio \
  alsa-utils bluez bluez-alsa-utils libasound2-plugin-bluez rfkill >/dev/null

echo "==> Turning on SPI for the card reader"
if command -v raspi-config >/dev/null; then sudo raspi-config nonint do_spi 0; fi

echo "==> Installing the card reader library"
[ -d .venv ] || python3 -m venv --system-site-packages .venv
# --no-deps: it asks for the old RPi.GPIO, which python3-rpi-lgpio replaces on current systems
.venv/bin/pip install -q --no-deps pi-rc522==2.3.0

echo "==> Setting up the service"
for group in spi gpio audio bluetooth; do
  if getent group "$group" >/dev/null; then sudo usermod -aG "$group" "$ME"; fi
done
[ -f musicbox.env ] || cp musicbox.env.example musicbox.env
# This one plays music from phones to the Pi, which would compete with MusicBox
sudo systemctl disable --now bluealsa-aplay.service >/dev/null 2>&1 || true
sed -e "s|@USER@|$ME|" -e "s|@DIR@|$DIR|g" musicbox.service | sudo tee /etc/systemd/system/musicbox.service >/dev/null
sudo systemctl daemon-reload
sudo systemctl enable -q musicbox
sudo systemctl restart musicbox

echo
echo "Done. Dashboard: http://$(hostname).local:8080"
echo "Next: ./tools/pair-speaker.sh to connect a Bluetooth speaker (a USB speaker needs no setup)."
if [ ! -e /dev/spidev0.0 ]; then echo "SPI was just turned on. Restart the Pi once: sudo reboot"; fi
