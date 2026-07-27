# openFPGA-RallyBike

**Rally Bike / Dash Yarou** (Toaplan TP-012, 1988) for the [Analogue Pocket](https://www.analogue.co/pocket).

An openFPGA port of the MiSTer core by Erin Olafson / atrac17 ([va7deo/rallybike](https://github.com/va7deo/rallybike)).

---

I ported this game because it was my favourite arcade cabinet when I was a kid — the vertical track, the pack of rival bikes, that Toaplan scroll. Getting it running on the Pocket is a small way of keeping that memory playable.

— **finn2k1**

---

## Features

- Single title: **Rally Bike / Dash Yarou**
- Vertical / TATE display (default CCW / 270°)
- Interact menu for orientation, DIPs, and options
- Pocket SDRAM for program, tile, and sprite ROMs
- Pass-through prog/tile caches (fits Cyclone V 5CEBA4; segment hit-cache remains)
- Docker Quartus build path for Apple Silicon

**Status:** v0.2.1 — playable Pocket port. The 0.2.0 M10K cache experiment corrupted tiles; reverted. Timing not fully closed; see [docs/BRINGUP_RALLYBIKE.md](docs/BRINGUP_RALLYBIKE.md).

## Install

1. Copy everything under [`dist/`](dist/) to the root of your Pocket SD card (merge `Cores/`, `Assets/`, `Platforms/`).
2. Build a legal ROM from MAME set `rallybik` using the included MRA:

```bash
mra -z /path/to/roms -O dist/Assets/rallybike/finn2k1.RallyBike -o rallybik.rom \
  "mra/Rally Bike - Dash Yarou.mra"
```

Place `rallybik.rom` in `Assets/rallybike/finn2k1.RallyBike/` on the SD card.

3. On the Pocket: openFPGA → **RallyBike** → **Rally Bike**.

ROM images are **not** included in this repository.

## Controls

| Pocket | Arcade |
|--------|--------|
| D-Pad | Steer |
| A | Accelerator |
| B | Brake |
| X | Slow scroll (with Scroll Debug) |
| Start | 1P Start |
| Select | Coin |
| L1 | Pause |

## Interact

| Setting | Purpose |
|---------|---------|
| Orientation | Vertical CCW (default), CW, Horizontal, optional H304 crop |
| DSW A / DSW B | Arcade dip switches |
| Options | Scroll Debug, OPL2 volume, 68k turbo, NTSC refresh |
| Reset | Soft reset |

## Build (developers)

Requires Docker Desktop (Apple Silicon uses `didiermalenfant/quartus:22.1-apple-silicon`).

```bash
./scripts/build.sh
```

Output: `dist/Cores/finn2k1.RallyBike/bitstream.rbf_r`

Bring-up notes and known risks: [docs/BRINGUP_RALLYBIKE.md](docs/BRINGUP_RALLYBIKE.md).

## Toaplan V1 family

Same arcade hardware generation — on MiSTer these are **separate cores**, not one multi-game bitstream:

| Title | PCB |
|-------|-----|
| Rally Bike / Dash Yarou | TP-012 *(this core)* |
| Truxton / Tatsujin | TP-013B |
| Hellfire | TP-014 |
| Zero Wing | TP-015 |
| Fire Shark | TP-017 |
| Out Zone | TP-018 |
| Vimana | TP-019 |
| Demon's World / Horror Story | — |

## Credits

Huge thanks to everyone whose work this port stands on:

| | |
|--|--|
| **Erin Olafson / atrac17** | Original MiSTer Rally Bike / Toaplan V1 core ([va7deo/rallybike](https://github.com/va7deo/rallybike)) |
| **Jorge Cwik** | fx68k (68000) |
| **Daniel Wallner** (and contributors) | T80 (Z80) |
| **Jose Tejada (jotego)** | jtopl (OPL2) |
| **Josh Bassett (nullobject)** | SDRAM controller / mem segments (modified upstream) |
| **Analogue** | openFPGA / APF framework |
| **obsidian** & community | openFPGA Bagman patterns |
| **SEGASYS1 Pocket port** | TATE scaler / Interact scaffolding reused here |
| **Toaplan / Taito** | Original arcade game |

Pocket port & integration: **finn2k1**.

## License

Integration and modifications in this repository are under **GPL-2.0-or-later**, matching the upstream MiSTer core. Individual components (fx68k, T80, jtopl, APF, etc.) retain their own licenses — see those directories.

This project is not affiliated with Analogue, Toaplan, or Taito.
