#!/usr/bin/env bash
# Plays a short melody the same way MusicBox plays music.
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
sudo systemctl stop musicbox
trap 'sudo systemctl start musicbox' EXIT
set -a; [ ! -f musicbox.env ] || . ./musicbox.env; set +a
.venv/bin/python tools/test_speaker.py
