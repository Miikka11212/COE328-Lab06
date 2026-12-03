# FPGA ALU & Control Unit

A COE328 digital systems lab built in VHDL and Quartus II for the Cyclone II EP2C35F672C6. Two clocked 8-bit input registers feed an ALU, while a nine-state controller and one-hot decoder select operations. Active-low seven-segment displays show the results.

## Project layout

```text
alu_system.qpf / .qsf     Quartus project, device settings, and board pin assignments
rtl/                      Canonical VHDL modules
schematics/               Final system and basic ALU block diagrams
  symbols/                Symbols for editing the diagrams in Quartus
waveforms/                Hand-authored Quartus waveform inputs
tests/                    Self-checking VHDL simulation benches
scripts/test.py           Portable regression runner
docs/lab06-digital-systems.pdf
```

The final top level is `schematics/alu_system.bdf`, previously `fullVER1.bdf`. The Quartus project was renamed from `final` to `alu_system`. Source filenames describe their responsibilities; entity and port names remain compatible with the original schematic symbols.

| Source | Original entity | Purpose |
| --- | --- | --- |
| `rtl/input_register.vhd` | `latch1` | Rising-edge register with asynchronous active-high reset |
| `rtl/control_fsm.vhd` | `fsm` | Original nine-state control sequence |
| `rtl/decoder_4to16.vhd` | `decoder4to16` | Enabled one-hot operation selection |
| `rtl/extended_alu.vhd` | `SECOND_ALU` | Final system's operations and two result nibbles |
| `rtl/seven_segment.vhd` | `ssseg` | Original digit mapping and a combinational sign display |
| `rtl/alu.vhd` | `ALU` | Basic arithmetic/logic operations, used by `basic_alu_demo.bdf` |
| `rtl/decoder_3to8.vhd` | `decoder3to8` | Single valid enabled decoder, replacing the empty/duplicate drafts |
| `rtl/status_display.vhd` | `sseg7` | Original status glyphs and sign display |
| `rtl/digit_match_display.vhd` | `msseg` | Clocked display of a digit-match result |
| `rtl/decoder_2to4.vhd` | `decod` | Reusable enabled 2-to-4 decoder |
| `rtl/nibble_join.vhd` | `comb` | Join four nibbles into a 16-bit bus |
| `rtl/control_split.vhd` | `split` | Split a 4-bit control bus |

## Open in Quartus

Open **`alu_system.qpf`** in Quartus II. The original project used **13.0 SP1** and targets a Cyclone II device. All source and waveform paths are relative to the repository.

From a shell with the matching Quartus tools available:

```text
quartus_sh --flow compile alu_system
```

The original final schematic's wiring and existing connected-port pin assignments are retained. Stale assignments to the absent `Q` output were removed and the `EN` assignment now matches the top-level `en` name. **`alures` had no explicit pin assignment in the original project; assign it for your board before programming.** A Quartus fit, timing closure, and physical board operation have not been verified as part of this cleanup.

## Run the simulation tests

Install Python 3 and [GHDL](https://github.com/ghdl/ghdl/releases), then run:

```text
python scripts/test.py
```

If GHDL is not on your PATH:

```text
python scripts/test.py --ghdl C:/path/to/ghdl/bin/ghdl.exe
```

The runner compiles all 12 VHDL modules into a fresh temporary library using standard IEEE packages, then runs three benches:

- **ALUs:** all 65,536 operand pairs across all eight operations for each ALU, result signs, invalid opcodes, and asynchronous reset.
- **Control:** the original FSM sequence, input-register capture/reset, both enabled decoders, and unknown decoder inputs.
- **Displays:** the original digit glyphs and sign changes while the digit input stays unchanged.

These tests exercise the RTL modules. GHDL does not compile the Quartus block diagrams; full-system schematic compilation requires Quartus.

## Operation map

The operation input is one-hot: operation index `n` uses bit `n`. Results wrap to eight bits. `neg` reflects result bit 7; it is not a signed-overflow or borrow flag.

| Bit | Basic ALU | Extended ALU |
| --- | --- | --- |
| 0 | A + B | B - 9 |
| 1 | A - B | Swap B's nibbles |
| 2 | NOT A | Shift A left by 2 |
| 3 | (NOT A) OR (NOT B) | NAND(A, B) |
| 4 | (NOT A) AND (NOT B) | Unsigned maximum of A and B |
| 5 | A AND B | Reverse B's bits and invert alternating bits |
| 6 | A XOR B | Reserved: zero |
| 7 | A OR B | A's upper nibble + B's lower nibble |

Disabled, non-one-hot, and unimplemented opcodes return zero. The controller repeats `0 → 4 → 3 → 2 → 1 → 8 → 7 → 6 → 5 → 0`. Its legacy `data_in` port remains for schematic compatibility and does not alter the sequence.

## Cleanup and fixes

- Removed generated Quartus databases, simulator libraries/netlists, programming outputs, editor backups, temporary files, and OS metadata. `.gitignore` prevents their return; historical versions remain in Git history.
- Removed duplicate entity definitions, broken/empty decoder drafts, obsolete schematic variants with mismatched or missing components, and their unused symbols/waveforms.
- Replaced nonstandard `std_logic_unsigned` imports with the existing standard `numeric_std` operations.
- Drove the basic ALU's previously unassigned sign output from its registered result.
- Removed inferred sign-display latches and incomplete sensitivity behavior. Active-low signs now show a minus (`1111110`) or a blank (`1111111`) and respond immediately to sign-only changes.
- Replaced the FSM transition chain with an explicit case statement while preserving its sequence and digit outputs, and fully assigned its fallback outputs to avoid inferred latches. The lab's digit glyph mapping and arithmetic behavior are retained.

This is an educational lab project. Refer to the included lab brief, understand the design, and follow your course's academic integrity requirements.
