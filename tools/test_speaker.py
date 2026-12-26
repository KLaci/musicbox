import array
import logging
import math
import sys
import tempfile
import time
import wave
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "app"))
from hardware import make_player  # noqa: E402

RATE = 44100
NOTES = [523, 659, 784, 1047, 784, 659, 523]  # C E G C G E C


def melody(path):
    samples = array.array("h")
    for freq in NOTES:
        n = int(RATE * 0.35)
        for i in range(n):
            value = int(12000 * (1 - i / n) * math.sin(2 * math.pi * freq * i / RATE))
            samples.extend((value, value))
    with wave.open(str(path), "wb") as f:
        f.setnchannels(2)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(samples.tobytes())
    return len(samples) / 2 / RATE


logging.basicConfig(level=logging.INFO, format="%(message)s")
player = make_player(dev=False)
with tempfile.TemporaryDirectory() as tmp:
    song = Path(tmp) / "melody.wav"
    seconds = melody(song)
    deadline = time.monotonic() + 30
    while not player.play(song):
        if time.monotonic() > deadline:
            sys.exit("No sound: the speaker did not connect. Is it switched on?")
        time.sleep(2)
    print("Playing a melody. Do you hear it?")
    time.sleep(seconds)
    player.close()
