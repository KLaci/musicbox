import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "app"))
from hardware import Pirc522Reader  # noqa: E402

reader = Pirc522Reader()
version = reader.rdr.dev_read(0x37)
if version in (0x00, 0xFF):
    reader.close()
    sys.exit("The reader does not answer. Check the wires against the table in the README.")
print(f"Reader found (chip version 0x{version:02x}). Hold a card to it, Ctrl+C to stop.")
last = None
try:
    while True:
        uid = reader.read()
        if uid and uid != last:
            print("Card:", uid)
        last = uid
except KeyboardInterrupt:
    print()
finally:
    reader.close()
