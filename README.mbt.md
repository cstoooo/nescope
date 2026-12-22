# nescope

[![CI](https://github.com/cstoooo/nescope/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/cstoooo/nescope/actions/workflows/ci.yml)
[![mooncakes.io](https://img.shields.io/badge/mooncakes.io-cstoooo%2Fnescope-blue)](https://mooncakes.io/details/cstoooo/nescope)

A Nintendo Entertainment System emulator in pure MoonBit.

The console runs: CPU, PPU, cartridge and the bus that joins them. The whole
`nestest` ROM executes from a real cartridge image and every one of its 8991
instruction traces is compared against `nestest.log`, the reference trace that
ships with the ROM.

## Why it is structured this way

A 6502's cost is a property of its addressing mode, not of its operation:
`LDA $1234` takes 4 cycles and `LDA ($12),Y` takes 5, and either grows by one
when the effective address crosses a page. Putting the cycle count next to the
operation is the obvious thing to do and it is wrong — the first version of this
code did exactly that and produced a trace that drifted from the golden log by
the third line.

So the module is split three ways:

```
addressing.mbt   operand decoding; page-crossing penalties are computed here
ops.mbt          what an instruction does to registers and flags
isa.mbt          the opcode table; each arm fixes the addressing mode and the cost
```

An operation is written once no matter how many modes reach it, and the cycle
count is written once per opcode, next to the data-sheet entry it came from.

## Quick start

```sh
moon test
```

Read a real cartridge's header:

```sh
moon run cmd/main -- --inspect internal/fixtures/nestest.nes
```

```
file       internal/fixtures/nestest.nes
mapper     NROM
mirroring  horizontal
program    1 x 16 KiB (4000 bytes)
character  1 x 8 KiB (2000 bytes)
battery    false
reset      C004
```

Boot it and run a frame:

```sh
moon run cmd/main -- --run internal/fixtures/nestest.nes --frames 2 --write-png frame.png
```

```
frames     2
cycles     59563
pc         C038  a=00 x=FC y=0E sp=FF
wrote      frame.png (184638 bytes)
```

`nestest` renders nothing but its backdrop, so that frame is a single flat grey.
The point of the flag is that any ROM's frame becomes a file you can look at,
which is the only way to check rendering without a window system.

The audio the run produced can be written out too:

```sh
moon run cmd/main -- --run game.nes --frames 60 --write-wav audio.wav
```

The file is mono 16-bit PCM at 44100 Hz. One second of emulated time is one
second of audio, because the mixer advances from the same CPU cycles the rest of
the console does rather than from a wall clock.

A cartridge whose header sets the battery bit gets a save file beside it:
`--run zelda.nes` reads `zelda.srm` before booting and writes it back after the
last frame, with the same name and format every other emulator uses. A board
without a battery writes nothing, so a stray `.srm` is never clobbered.

`--trace` still exists for flat binaries: it loads an image at `$C000` and prints
one line per instruction in the layout `nestest.log` uses. The 151 official
opcodes are disassembled; the undocumented ones this emulator executes are shown
as `(undocumented)` rather than filled with one of the several mnemonics in use,
so a column that disagrees with a reference trace is known to be a state
difference and not a formatting one.

## What works today

| Capability | Status |
|---|---|
| All 151 official 6502 opcodes with data-sheet cycle counts | done |
| Unofficial opcodes: LAX, SAX, SLO, RLA, SRE, RRA, DCP, ISC, ANC, ALR, ARR, SBX, multi-byte NOPs | done |
| The twelve KIL/JAM opcodes and `0xAB` (LAX immediate) raise rather than run | deliberate |
| Page-crossing penalties on `abs,X` / `abs,Y` / `(zp),Y` reads | done |
| Branch penalties including the page-crossing extra | done |
| The `JMP ($xxFF)` page-boundary bug | done |
| `BRK` / `RTI` / `JSR` / `RTS` stack behaviour | done |
| `BIT` as a two-bit branch on one memory read | done |
| Golden-log trace comparison against `nestest.log` | all 8991 lines |
| iNES header parsing, including the twelve-bit bank counts | done |
| NROM cartridge, 16 KiB mirroring into both halves of the map | done |
| UxROM (mapper 2): switchable low window, last bank fixed at `$C000` | done |
| CNROM (mapper 3): switchable character bank | done |
| MMC1 (mapper 1): serial shift register, four bank arrangements, run-time mirroring | done |
| MMC3 (mapper 4): two switchable 8 KiB windows, 1 KiB character banking, scanline IRQ | done |
| AxROM (mapper 7): one 32 KiB window and a single-screen nametable bit | done |
| GxROM (mapper 66): one register shared between program and character banks | done |
| PPU registers, read buffer, scroll latch, palette mirrors | done |
| PPU: per-pixel background and sprite rendering | done |
| Sprite priority bit: a behind-flagged sprite yields to an opaque background | done |
| Sprite DMA through `$4014` with the odd-cycle stall | done |
| Controller shift registers in hardware order | done |
| Cartridge work RAM at `$6000-$7FFF` | done |
| Battery saves: `.srm` beside the ROM, loaded before boot and written after | done |
| Four-screen mirroring with its own 4 KiB of nametable RAM | done |
| Sprite-zero hit: opaque sprite pixel over opaque background pixel | done |
| Mappers: MMC5, VRC, MMC2 and the other discrete boards | planned |
| An unimplemented mapper refuses to run and names its board number | done |
| APU frame counter: 4-step and 5-step sequences, frame IRQ | done |
| APU channel status and length counters, as `$4015` reports them | done |
| APU: pulse and triangle oscillators, duty sequences, length-driven silencing | done |
| APU: nonlinear mixer with the hardware's two-stage curve | done |
| APU: sweep units, envelopes, noise and DMC channels | planned |
| Sprite overflow flag, evaluated per scanline like the hardware | done |
| PNG output of a finished frame, written out without a dependency | done |
| Disassembly of all 151 official opcodes, in reference-log format | done |

## How it is tested

Three kinds of test:

- **Synthetic.** Each test builds a few bytes of program in flat RAM and pins one
  instruction: the cycle count, the flags set, the address written, or the
  program counter afterwards. A failure names the instruction.
- **Banking.** `mapper_wbtest.mbt` builds synthetic cartridges whose program
  banks are filled with their own bank number, so a read says which bank
  answered. That is the only way to tell "bank three loaded" from "bank zero
  loaded and happened to contain the right bytes".
- **Differential.** The real `nestest` ROM is executed and every line compared
  with `nestest.log` — program counter, accumulator, X, Y, status, stack pointer
  and cumulative cycle count. The log is decimal in its `CYC:` column and hex
  everywhere else, which cost a debugging round to notice.

The fixtures in `internal/fixtures` are `nestest.nes` and `nestest.log` from
[christopherpow/nes-test-roms](https://github.com/christopherpow/nes-test-roms).
The planned PPU and APU work will use
[Gekkio/mooneye-test-suite](https://github.com/Gekkio/mooneye-test-suite) and
[pinobatch/240p-test-mini](https://github.com/pinobatch/240p-test-mini).

## Source layout

```
nescope.mbt      errors, status flags, buttons, region timings
cpu.mbt          register file, bus trait, fetch/step, stack
addressing.mbt   the addressing modes and their page penalties
ops.mbt          operations: loads, ALU, shifts, compare, branch, jump
isa.mbt          the opcode table
cart.mbt         iNES parsing and the cartridge's memories
mapper.mbt       bank switching: NROM, UxROM, CNROM, MMC1, MMC3, AxROM, GxROM
ppu.mbt          registers, rendering, sprites, palette and mirroring
png.mbt          palette to RGB, and a dependency-free PNG writer
disasm.mbt       the opcode table and its rendering, for trace output
apu.mbt          the frame counter, length counters and status registers
mixer.mbt        channel oscillators, the nonlinear mixer and the WAV writer
bus.mbt          the console: address decoding, DMA, controllers
cmd/main/        the CLI
```

## License

Apache-2.0.