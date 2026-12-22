// Learn more about moon.mod configuration:
// https://docs.moonbitlang.com/en/latest/toolchain/moon/module.html
//
// To add a dependency, run this command in your terminal:
//   moon add moonbitlang/x
//
// Or manually declare it in `import`, for example:
// import {
//   "moonbitlang/x@0.4.6",
// }

name = "cstoooo/nescope"

version = "0.1.1"

readme = "README.mbt.md"

repository = "https://github.com/cstoooo/nescope"

license = "Apache-2.0"

keywords = [ "nes", "6502", "emulator", "ppu", "retro" ]

preferred_target = "wasm"

description = "A Nintendo Entertainment System emulator in pure MoonBit: 6502 CPU with 243 of 256 opcodes, PPU with per-pixel rendering, frame-counter APU with a nonlinear mixer, and seven mappers (NROM/UxROM/CNROM/MMC1/MMC3/AxROM/GxROM), verified line by line against the nestest golden trace."

import {
  "moonbitlang/x@0.5.7",
}
