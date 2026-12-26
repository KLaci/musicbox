# MusicBox

**A music player for small children, without a screen.** Drop a card in and its song plays. Take the card out and it stops.

![MusicBox: a small orange box with a green speaker, a card standing in the slot on top](docs/images/hero.png)

- **A child can use it alone.** One card is one song or one story. There are no menus.
- **You choose everything on it.** Add music from your phone. No ads, no recommendations, no account, no subscription.
- **It works offline.** The music is stored inside the box. Wi-Fi is only needed when you add songs.
- **It is made of parts you can buy anywhere:** a Raspberry Pi Zero 2 W, a card reader, an IKEA speaker and a power bank, in a case you print yourself.

You do not need to know how to program. If you can copy a command into a terminal and connect 8 wires, you can build this.

**Contents:** [How it works](#how-it-works) | [Parts](#1-get-the-parts) | [Print](#2-print-the-case) | [SD card](#3-prepare-the-sd-card) | [Wiring](#4-connect-the-reader) | [Software](#5-install-the-software) | [Music](#6-add-music) | [Assembly](#7-put-it-together) | [Daily use](#daily-use) | [Settings](#settings) | [Problems](#when-something-does-not-work) | [Safety](#safety)

> **Status, December 2026.** The electronics, the wiring and the dashboard come from the box I built for my own child. Two things here are newer than that. The case has been checked in 3D against every component, but not printed yet, so [measure your parts](#measure-before-you-print) first. The Bluetooth code was rewritten for this repository and has been tested with a simulated speaker. If you build one, please [open an issue](../../issues) and tell me how it went.

## How it works

```mermaid
flowchart LR
  card([Card]) --> reader[RC522 reader] --> pi[Raspberry Pi Zero 2 W<br>stores the music]
  pi -- Bluetooth --> speaker[Speaker]
  phone([Your phone]) -- Wi-Fi --> pi
  bank[Power bank] --> switch[On/off switch] --> pi
```

Every RFID card has its own number. The reader sees the number, and the Pi plays the mp3 file that belongs to it. You connect cards and songs on a small web page that the box itself serves on your home network.

<table>
<tr>
<td><img src="docs/images/exploded-front.png" alt="Exploded view from the front with every part labeled"></td>
<td><img src="docs/images/exploded-back.png" alt="Exploded view from the back with every part labeled"></td>
</tr>
</table>

## 1. Get the parts

| Part | Notes |
| --- | --- |
| Raspberry Pi Zero 2 W | The version **with header pins** saves you from soldering (often sold as "WH"). |
| microSD card | 8 GB or more. |
| RFID-RC522 reader | A very common blue board, 60 x 40 mm. The case needs the **right-angle** (bent) pin header. The header often comes loose in the bag and has to be soldered on. |
| 8 jumper wires | Female to female. |
| RFID cards | 13.56 MHz, "MIFARE Classic 1K", credit card size (85.6 x 54 mm). One per song. |
| IKEA KALLSUP speaker | The case is made for this 7 cm cube. The software works with any Bluetooth or USB speaker. |
| Power bank, 5000 mAh | The case expects 102 x 65 x 18 mm, with the USB-A port and the charging port on the same short end. |
| USB extension cable with an on/off switch | Switch body 62 x 20 x 16 mm, with a rocker. |
| USB-A to micro-USB cable | Short. Goes from the switch cable to the Pi. |
| 3 countersunk screws, M3 x 10 or 12 mm | For the lid. |
| 4 screws, M2.5 x 6 mm | For the Pi. |
| Thin foam tape | Optional, stops rattling. |

You also need a 3D printer (or a friend or a print shop with one), a computer with an SD card slot, and a small screwdriver.

**Try the power bank first.** Some power banks turn themselves off when a device uses very little power, and the Pi Zero uses very little. Run the Pi on yours for an hour before you print a case around it.

## 2. Print the case

The case has three parts, and none of them needs supports. The files are in [`case/stl`](case/stl).

| File | Size | Position on the bed |
| --- | --- | --- |
| [`tub.stl`](case/stl/tub.stl) | 167 x 78 x 96 mm | upright, open side up |
| [`chassis.stl`](case/stl/chassis.stl) | 161 x 73 x 75 mm | upright |
| [`lid.stl`](case/stl/lid.stl) | 167 x 78 x 9 mm | outer face down |
| [`all-parts.stl`](case/stl/all-parts.stl) | 167 x 240 x 96 mm | all three on one 256 mm bed |

They already lie the right way, so do not rotate them. Settings: PLA, 0.2 mm layers, 3 walls, 15% gyroid infill, no supports. All three parts together use less than 270 g of filament.

### Measure before you print

Power banks and switches look alike but differ by a few millimeters. Compare yours with this list. If something is different, open [`case/musicbox-case.scad`](case/musicbox-case.scad) in the free program [OpenSCAD](https://openscad.org), change the number and export the parts again. [`case/README.md`](case/README.md) shows how.

| What to measure | Expected | Setting |
| --- | --- | --- |
| Speaker: width, depth, height with feet | 70 x 70 x 72 mm | `spk` |
| Power bank: length, width, thickness | 102 x 65 x 18 mm | `bank` |
| Power bank: side button, distance from the USB end | 18.6 mm | `bank_btn` |
| Power bank: middle of the USB-A port, from the long edge without the button | 16.5 mm | `bank_usb_a` |
| Power bank: middle of the charging port, from the same edge | 32.5 mm | `bank_in` |
| Switch: length, width, height without the rocker | 62 x 20 x 16 mm | `sw` |
| Opening for the rocker | 34 x 16 mm | `rocker` |
| Charger plug, plastic part | up to 12 mm wide, 35 mm long | |

You can also set `kid_name` to engrave a name on the front.

## 3. Prepare the SD card

1. Install [Raspberry Pi Imager](https://www.raspberrypi.com/software/) on your computer and put the SD card in.
2. Choose **Raspberry Pi Zero 2 W** as the device.
3. Choose **Raspberry Pi OS Lite (64-bit)** as the system. It is under "Raspberry Pi OS (other)".
4. In the customization steps set:
   - Hostname: `musicbox`
   - A username and a password of your own. Write them down.
   - The name and password of your Wi-Fi. The Pi Zero 2 W only sees **2.4 GHz** networks.
   - Turn on **SSH** with password login.
5. Write the card and put it in the Pi.

## 4. Connect the reader

Do this with the power off. Connect 8 wires between the reader and the Pi:

![Wiring diagram: the 8 pins of the reader and where each one goes on the Raspberry Pi header](docs/images/wiring.png)

| Reader | Pi pin | | Reader | Pi pin |
| --- | --- | --- | --- | --- |
| SDA | 24 | | IRQ | 18 |
| SCK | 23 | | GND | 6 |
| MOSI | 19 | | RST | 22 |
| MISO | 21 | | 3.3V | **1** |

These are the numbers of the pins, not "GPIO" numbers. Pin 1 is the one closest to the SD card, in the inner row. Check the 3.3V wire twice: the pins next to it carry 5V, which can damage the reader.

## 5. Install the software

Power the Pi from any USB charger, using the port marked **PWR IN**. The first start takes a few minutes. Then open a terminal on your computer (Terminal on a Mac, PowerShell on Windows) and connect, with the username you chose:

```sh
ssh yourname@musicbox.local
```

Run these commands on the Pi:

```sh
sudo apt update && sudo apt install -y git
git clone https://github.com/KLaci/musicbox.git
cd musicbox
./install.sh
sudo reboot
```

The installer can take a while on this small computer. After the restart connect again with `ssh`, then test the three pieces one by one.

**The reader.** Hold a card to it. Its number should appear. Stop with Ctrl+C.

```sh
cd musicbox
./tools/test-reader.sh
```

**The speaker.** Turn Bluetooth off on your phone, so the speaker does not connect to that instead. Hold the speaker's Bluetooth button until its light pulses white, then run:

```sh
./tools/pair-speaker.sh
```

**The sound.** You should hear a short melody:

```sh
./tools/test-speaker.sh
```

You only do this once. From now on MusicBox starts by itself when it gets power, and connects to the speaker on its own.

Using a USB speaker? Skip the pairing. MusicBox finds it by itself.

## 6. Add music

Open **http://musicbox.local:8080** on your phone or computer, on the same Wi-Fi.

1. Put a new card on the reader. It shows up at the top of the list.

   ![Dashboard with a new card at the top, marked "no file", and an Upload mp3 button](docs/images/dashboard-new-card.png)
2. Give it a name and press **Upload mp3**.
3. That's it. The song starts right away if the card is still on the reader.

<table>
<tr>
<td width="70%"><img src="docs/images/dashboard.png" alt="Dashboard on a computer: what is playing, the list of cards and the recent taps"></td>
<td width="30%"><img src="docs/images/dashboard-phone.png" alt="The same dashboard on a phone"></td>
</tr>
</table>

You can listen to a file in the browser, play it on the box with **Play test**, or replace and remove it. "Recent taps" shows which cards your child really uses.

- Files have to be **mp3** and at most 50 MB, which is roughly 50 minutes of music at normal quality.
- A song repeats until the card is taken out.
- If a card goes back in within 5 seconds, the song continues where it was.

**Ideas for the cards:** nursery rhymes, an audiobook chapter, rain sounds for sleeping, or a story read by grandma and recorded on a phone. Use music you own or may copy.

**Make them recognizable.** Small children cannot read, so give each card a picture: a printed sticker of 85 x 54 mm, or a drawing under clear tape. The slot takes cards up to about 2.5 mm thick.

## 7. Put it together

Only start when everything works on the table.

**1. Fill the chassis.** Slide the reader into the slot behind the card pocket, with its parts facing the back and the pins on the side away from the speaker. Screw the Pi to its plate with the four M2.5 screws, connectors down. Plug the micro-USB cable into the port marked **PWR IN**, the one at the outer end.

<img src="docs/images/step1.png" width="640" alt="The reader slides in behind the card pocket and the Pi is screwed to the back of the chassis">

**2. Place the power bank.** It lies flat in the tub, with its charge lights down, the USB end to the right and the side button at the back. Plug in the USB-A end of the switch cable.

<img src="docs/images/step2.png" width="640" alt="The power bank goes into the bottom of the tub, USB end to the right">

**3. Lower the chassis.** Rest the switch on the three brackets, rocker up. The cable from the power bank passes through the open corner at the front right. Tuck the spare cable into the space below the switch.

<img src="docs/images/step3.png" width="640" alt="The chassis with the reader, the Pi and the switch is lowered onto the power bank">

**4. Drop in the speaker,** with the grille to the front and the buttons on top.

<img src="docs/images/step4.png" width="640" alt="The speaker drops into the left side of the box">

**5. Close the lid.** Hook its two tabs into the left wall, swing it down and fasten the three M3 screws. They cut their own thread, so stop when they are snug.

<img src="docs/images/step5.png" width="640" alt="The lid hooks in on the left and is held by three screws">

Everything you need later can be reached from outside:

![Back of the box with openings for the speaker's USB-C port, the power bank's button and its charging port](docs/images/back.png)

## Daily use

- **On:** press the rocker, then the Bluetooth button of the speaker. Give the Pi a minute to start. You can put a card in right away, it plays as soon as everything is ready.
- **Off:** take the card out and press the rocker.
- **The speaker sleeps** after about 20 minutes without music. Press its Bluetooth button to wake it. MusicBox reconnects by itself.
- **Charging:** there are two batteries. At the back, the speaker charges through the upper window and the power bank through the large opening at the bottom. The small opening next to it is for the power bank's button.

## Settings

Settings are in `musicbox.env`:

```sh
nano ~/musicbox/musicbox.env          # Ctrl+O saves, Ctrl+X closes
sudo systemctl restart musicbox
```

| Setting | Meaning |
| --- | --- |
| `MUSICBOX_VOLUME` | Loudness from 0.0 to 1.0. The KALLSUP has no volume buttons, so **this is the volume control**. Starts at 0.8. |
| `MUSICBOX_SPEAKER` | Bluetooth address of the speaker, filled in by `pair-speaker.sh`. Empty means USB speaker. |
| `MUSICBOX_PORT` | Port of the dashboard, 8080 by default. |

To get a newer version: `cd ~/musicbox && git pull && ./install.sh`. Your cards and music stay.

To back up your cards and music, copy the folders `~/musicbox/data` and `~/musicbox/music`.

## When something does not work

To see what the box is doing right now: `journalctl -u musicbox -f`

| Problem | Try this |
| --- | --- |
| `musicbox.local` does not open | Give the Pi a few minutes. Check that the phone is on the same Wi-Fi and that the network is 2.4 GHz. If it still fails, look up the Pi's address in your router and use that, for example `http://192.168.1.50:8080`. |
| "SPI is off" | Run `./install.sh` again, then `sudo reboot`. |
| "The reader does not answer" | A wire is loose or in the wrong place. Compare all 8 with the table. If you soldered the header yourself, check the joints. |
| A card is not recognized | It has to be a 13.56 MHz card. The other common kind, 125 kHz, looks the same but does not work. |
| The dashboard says "no speaker" | Is the speaker on, with a steady white light? Is it connected to a phone instead? Turn Bluetooth off there. If nothing helps, run `./tools/pair-speaker.sh` again. |
| A USB speaker is very quiet | Its own volume may be low. Run `alsamixer`, press F6, choose the speaker and raise it. |
| The box turns off by itself | The power bank probably thinks nothing is connected. Try another one. |

## Safety

Please read this part. You are building an electric device for a child.

- **It contains two lithium batteries.** Do not use a swollen or damaged power bank, do not cover the box, and do not leave it in the sun. An adult should do the charging.
- **IKEA says the KALLSUP is not a toy,** should be kept away from children, and needs 5 mm of free space around it. This project uses it differently. The case leaves the front and the top of the speaker open and has air slots, but it does not give 5 mm on every side. Whether that is fine for your child is your decision. Check in the first days that nothing gets warm.
- **Keep it closed.** The screws and electronics inside are small parts. Check now and then that the lid is tight.
- **Mind the volume.** Set `MUSICBOX_VOLUME` with the box right next to your own ear.
- **The dashboard has no password.** Anyone on your home Wi-Fi can open it. Do not make it reachable from the internet.

## For developers

You can run the dashboard on a computer without any hardware. The page then shows an extra panel that pretends to be the card reader:

```sh
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
MUSICBOX_DEV=1 .venv/bin/python app/main.py      # http://localhost:8080
```

| Path | What it is |
| --- | --- |
| `app/main.py` | The player: which card is on the reader, what should play |
| `app/hardware.py` | Reader, Bluetooth and USB speaker |
| `app/web.py`, `app/static/` | The dashboard |
| `app/store.py` | Cards and history, stored as JSON files in `data/` |
| `tools/` | Pairing and test scripts |
| `case/` | The 3D model and the files to print |

Ideas that would be nice to have: several songs on one card, a volume slider on the dashboard, a sleep timer, cases for other speakers and power banks. Pull requests are welcome.

## Thanks

- [pi-rc522](https://github.com/kevinvalk/pi-rc522) for talking to the reader, [BlueALSA](https://github.com/arkq/bluez-alsa) for Bluetooth sound, [pygame](https://www.pygame.org) and [Flask](https://flask.palletsprojects.com).
- [Phoniebox](https://github.com/MiczFlor/RPi-Jukebox-RFID) is a bigger project with the same idea. If you want Spotify, playlists or buttons, look there.

MIT license, see [LICENSE](LICENSE). This applies to the code, the 3D model and the pictures. This is a hobby project without any warranty. It is not connected to IKEA or Raspberry Pi.
