import logging
import os
import re
import subprocess
import threading
import time
from pathlib import Path

log = logging.getLogger("hardware")

READ_TIMEOUT = 0.3
BLUETOOTH_POLL = 2.0
CONNECT_EVERY = 5  # polls between connection attempts: each one slows down Wi-Fi, which shares the antenna
AUDIO_BUFFER = 4096  # samples: pygame's default of 512 stutters over Bluetooth
MAC_RE = re.compile(r"^([0-9A-F]{2}:){5}[0-9A-F]{2}$")


class UsbSpeaker:
    """Any USB speaker or USB sound card."""

    label = "USB speaker"
    cards = Path("/proc/asound/cards")

    def link(self):
        try:
            text = self.cards.read_text()
        except OSError:
            return None
        match = re.search(r"^\s*(\d+) \[.*?\]: USB-Audio", text, re.M)
        return (f"hw:{match.group(1)},0", 0) if match else None


class BluetoothSpeaker:
    """A paired Bluetooth speaker, played through BlueALSA. A background thread keeps it connected."""

    def __init__(self, mac):
        self.mac = mac.strip().upper()
        if not MAC_RE.match(self.mac):
            raise ValueError(f"Not a Bluetooth address: {mac!r}")
        self.label = f"Bluetooth speaker {self.mac}"
        self.session = 0
        self.connected = False
        threading.Thread(target=self._watch, name="bluetooth", daemon=True).start()

    def link(self):
        # The session number changes on every reconnect, because an open audio device does not survive one
        if not self.connected:
            return None
        return f"bluealsa:DEV={self.mac},PROFILE=a2dp", self.session

    def _run(self, *cmd, timeout):
        try:
            return subprocess.run(cmd, capture_output=True, text=True, timeout=timeout).stdout
        except FileNotFoundError:
            log.error("%s not found, run install.sh", cmd[0])
        except subprocess.TimeoutExpired:
            pass
        return ""

    def _is_connected(self):
        path = "/org/bluez/hci0/dev_" + self.mac.replace(":", "_")
        out = self._run("busctl", "get-property", "org.bluez", path, "org.bluez.Device1", "Connected", timeout=5)
        return out.strip() == "b true"

    def _watch(self):
        polls = 0
        while True:
            connected = self._is_connected()
            if connected and not self.connected:
                self.session += 1
                log.info("%s connected", self.label)
            elif self.connected and not connected:
                log.warning("%s disconnected", self.label)
            self.connected = connected
            if connected:
                polls = 0
            else:
                if polls % CONNECT_EVERY == 0:
                    self._run("bluetoothctl", "connect", self.mac, timeout=20)
                polls += 1
            time.sleep(BLUETOOTH_POLL)


class NullPlayer:
    """Logs instead of playing. Used for local development."""

    def available(self):
        return True

    def play(self, path, start=0.0):
        log.info("[null player] play %s%s", path, f" (resume at {start:.1f}s)" if start else "")
        return True

    def stop(self):
        log.info("[null player] stop")

    def close(self):
        pass


class PygamePlayer:
    """Plays mp3 files on the speaker. The audio device is opened on first use, so a speaker
    that is off or missing at boot does not take the whole process down."""

    def __init__(self, speaker, volume=1.0):
        self.speaker = speaker
        self.volume = volume
        self.opened = None  # the link the mixer was opened on
        self.warned = False

    def available(self):
        """True while the speaker the mixer was opened on is still there."""
        return self.opened is not None and self.speaker.link() == self.opened

    def _open(self):
        link = self.speaker.link()
        if link is not None and link == self.opened:
            return True
        self.close()
        if link is None:
            if not self.warned:
                log.warning("%s is not connected", self.speaker.label)
            self.warned = True
            return False
        self.warned = False
        os.environ["SDL_AUDIODRIVER"] = "alsa"
        os.environ["AUDIODEV"] = link[0]
        import pygame
        try:
            pygame.mixer.init(buffer=AUDIO_BUFFER)
        except Exception as e:
            log.error("Could not open %s: %s", link[0], e)
            return False
        self.pygame = pygame
        self.opened = link
        log.info("Audio ready on %s", link[0])
        return True

    def play(self, path, start=0.0):
        if not self._open():
            return False
        try:
            music = self.pygame.mixer.music
            music.load(str(path))
            music.set_volume(self.volume)
            if start > 0:
                try:
                    music.play(-1, start)
                except Exception as e:
                    log.warning("Could not resume at %.1fs (%s), starting from 0", start, e)
                    music.play(-1)
            else:
                music.play(-1)
            return True
        except Exception as e:
            log.error("Error playing %s: %s", path, e)
            return False

    def stop(self):
        if self.opened:
            self.pygame.mixer.music.stop()

    def close(self):
        if self.opened:
            self.pygame.mixer.quit()
            self.opened = None


class FakeReader:
    """Simulated reader driven by the dashboard: holds a uid until an expiry."""

    def __init__(self):
        self.uid = None
        self.until = 0.0

    def set(self, uid, hold=4.0):
        self.uid = uid
        self.until = time.monotonic() + float(hold)

    def release(self):
        self.uid = None
        self.until = 0.0

    def read(self):
        time.sleep(READ_TIMEOUT)
        if self.uid and time.monotonic() < self.until:
            return self.uid
        return None

    def close(self):
        pass


class Pirc522Reader:
    def __init__(self):
        from pirc522 import RFID
        self.rdr = RFID()

    def read(self):
        self.rdr.wait_for_tag(timeout=READ_TIMEOUT)
        uid = self.rdr.read_id()
        return ",".join(map(str, uid)) if uid else None

    def close(self):
        self.rdr.cleanup()


def is_dev_mode():
    if os.environ.get("MUSICBOX_DEV") == "1":
        return True
    try:
        import pirc522  # noqa: F401
        return False
    except ImportError:
        return True


def make_reader(dev):
    if dev:
        log.info("Using FakeReader (dev mode)")
        return FakeReader()
    log.info("Using Pirc522Reader")
    return Pirc522Reader()


def make_speaker():
    mac = os.environ.get("MUSICBOX_SPEAKER", "").strip()
    return BluetoothSpeaker(mac) if mac else UsbSpeaker()


def make_player(dev):
    if dev:
        log.info("Using NullPlayer (dev mode)")
        return NullPlayer()
    volume = min(1.0, max(0.0, float(os.environ.get("MUSICBOX_VOLUME") or 0.8)))
    speaker = make_speaker()
    log.info("Playing on: %s, volume %d%%", speaker.label, volume * 100)
    return PygamePlayer(speaker, volume)
