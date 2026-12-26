#!/usr/bin/env bash
# Prints the id of every card held to the reader.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
[ -e /dev/spidev0.0 ] || { echo "SPI is off. Run ./install.sh, then sudo reboot."; exit 1; }
sudo systemctl stop musicbox
trap 'sudo systemctl start musicbox' EXIT
.venv/bin/python tools/test_reader.py
