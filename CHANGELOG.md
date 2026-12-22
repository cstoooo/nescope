# Changelog

## 0.1.1

Correctness and tooling, no change to the public interface.

- **The CLI exits non-zero when a run fails.** A cartridge whose mapper is not
  implemented used to print `stopped` and exit 0, which is indistinguishable
  from success to a script checking `$?`. Every other error path — unreadable
  file, unparsable header, unknown command, undefined opcode in a trace — exited
  0 as well. All of them now exit 1.
- **A run that stopped early writes no outputs.** It used to write the save
  file, the PNG and the WAV after a failure, so a rejected cartridge produced a
  plausible-looking result.
- **The golden-log parser can no longer shrink the trace quietly.** A line too
  short to hold the columns, or a missing column, is now a failure rather than a
  skip or a zero; both suites assert the log parsed into all 8991 lines.
- **`moon check --deny-warn` passes again.** `size_hint=` is now `capacity=` in
  seventeen places and `Bytes::new(0)` is now `Bytes::make`, following the
  toolchain's renames.
- README's `--trace` paragraph said the mnemonic column was not disassembled
  yet; the 151 official opcodes have been for a while.

## 0.1.0

First release: 6502 CPU with 243 of 256 opcodes, PPU with per-pixel rendering,
frame-counter APU with a nonlinear mixer, seven mappers, `.srm` battery saves,
dependency-free PNG and WAV encoders, and the CLI's `--inspect` / `--run` /
`--trace`.