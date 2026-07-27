# Rally Bike bring-up

## Preconditions

1. `./scripts/build.sh` produced `dist/Cores/finn2k1.RallyBike/bitstream.rbf_r`
2. `rallybik.rom` built from `mra/Rally Bike - Dash Yarou.mra` + `rallybik.zip` (sprite planes interleaved)
3. `dist/` merged onto Pocket SD card root

## Checklist

1. Core appears under openFPGA as **RallyBike**
2. Selecting **Rally Bike** loads ROM without hanging on dataslot
3. Attract / title screen tiles and sprites visible (vehicles not pixelated)
4. Default orientation upright TATE (Vertical CCW → scaler slot @ **270°**). If upside-down, Interact → Vertical CW
5. Aspect looks correct (video.json uses 4:3 source DAR + rotation)
6. A = accelerate, B = brake, D-pad steers
7. Coin (Select) + Start starts a game
8. OPL2 audio present on Pocket speaker / Dock
9. Interact → Orientation flips CW/CCW/horizontal
10. Interact → Reset recovers a hung run
11. Optional: Scroll Debug + X (slow scroll)
12. Stress: long race with many sprites — no freeze / obvious tile corruption

## Build status (2026-07-27, v0.2.1)

| Resource | Used | Available |
|----------|------|-----------|
| ALMs | ~7.5k (~40%) | 18,480 |
| Block memory | ~1.3 Mb (~40%) | 3.15 Mb |
| M10K | ~167 (~54%) | 308 |

Fitter: rebuild after cache revert. Bitstream: `dist/Cores/finn2k1.RallyBike/bitstream.rbf_r`.

Timing Analyzer still reports ~**−2.0 ns** setup slack on ~70 MHz sys (Slow 1100mV 85C). Not timing-closed; treat as known risk until a dedicated timing pass.

## Hardening notes

- **v0.2.0:** 64-entry M10K prog/tile caches — corrupted tiles/background (BRAM sync latency). Sprites OK (bypass cache). **Reverted in v0.2.1** to pass-through; `segment.vhd` one-word hit cache remains.
- ROM download paced with `WRITE_MEM_CLOCK_DELAY=16` (Pocket has no HPS `ioctl_wait`)
- Sprites SDRAM-backed; MRA interleaves planes for 32-bit reads

## Follow-ups

- Correct small sync-aware M10K cache (optional; pass-through is playable)
- Timing closure / SDRAM PLL phase if glitches appear under stress
- NTSC refresh option if Dock scroll jitters at native ~55 Hz

## ROM map (ioctl)

| Offset | Contents | Storage |
|--------|----------|---------|
| `0x000000` | 68000 program | SDRAM (pass-through + segment hit) |
| `0x080000` | Tiles | SDRAM (pass-through + segment hit) |
| `0x180000` | Sprites | SDRAM |
| `0x200000` | Z80 sound ROM | BRAM |
