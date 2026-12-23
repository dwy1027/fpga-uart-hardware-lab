# FPGA UART hardware lab

Verilog RS-232 UART with an Avalon-MM slave interface, a simulation testbench, a Platform Designer (Qsys) Nios II system, and C helpers that program the UART registers.

## English summary

This repository holds academic FPGA coursework: UART RTL, an Avalon wrapper, functional models, a Verilog testbench, a Cyclone II Nios II Qsys system, and Nios II C register helpers. Quartus project files and generated vendor IP are not included. The C helpers need a Nios II BSP and `uart_routines.h`, which is not in this tree. Hardware synthesis and board tests have not been re-run for this archive.

## Contents

| Path | Role |
| --- | --- |
| `ihs/UART_AVALON_PROBLEMES/src/` | UART TX/RX, baud-rate generator, FIFOs, Avalon slave |
| `ihs/UART_AVALON_PROBLEMES/fm/` | Clock, reset, UART peer, and Avalon master models |
| `ihs/UART_AVALON_PROBLEMES/tb/` | Testbench top and test tasks |
| `ihs/niosii_system.qsys` | Nios II system for Cyclone II `EP2C35F672C6`; custom UART mapped at `0x40000` |
| `ihs/additional_routines/uart_routines.c` | Nios II helpers for baud rate, frame width, and RX/TX enable |

The same C helper source is also published in [fpga-nios-avalon-uart](https://github.com/dwy1027/fpga-nios-avalon-uart). That repository has a related Qsys system and `uart_routines.h`. The two GitHub repositories have not been merged.

## Tools

- RTL simulation: a Verilog simulator such as Icarus Verilog or ModelSim
- Hardware build: Intel Quartus / Platform Designer and a Nios II toolchain

Generated HDL, a Quartus project (`.qpf` / `.qsf`), and board pin assignments are not in this repository. Recreate them locally from the RTL and the Qsys system.

## Simulation

From `ihs/UART_AVALON_PROBLEMES`:

```bash
iverilog -g2005 -I src -I fm -I tb -o uart_tb.vvp \
  src/*.v fm/*.v tb/*.v
vvp uart_tb.vvp
```

The checked-in testbench runs `test1` only: the UART functional model transmits bytes that the DUT receives, at 19200, 9600, 4800, and 2400 baud with 8-bit frames. `check_baudrate` and `test2` through `test8` are present in `tb/test_uar_rs232.v` but commented out.

## Hardware and software

1. Add the Verilog files under `ihs/UART_AVALON_PROBLEMES/src/` as a custom Avalon component named `uart_rs232_avalon`.
2. Open `ihs/niosii_system.qsys` in Platform Designer and generate the system.
3. Create or open a Quartus project for Cyclone II `EP2C35F672C6`, add the generated system and UART RTL, assign pins, and compile.
4. Build a Nios II BSP against the generated system and compile `uart_routines.c` with that BSP.

`uart_routines.c` includes `uart_routines.h`, `system.h`, `io.h`, and `alt_types.h`. The header and BSP files are not in this repository, so the C helpers do not compile as checked in.

## Status

- Academic coursework archive. File headers do not establish who wrote each RTL or C file.
- Icarus Verilog 12 compiles the RTL and testbench after removing a duplicate `slave_readdatavalid` declaration in `uar_rs232_slave_interface.v`. Running the enabled `test1` case reported 32 matching received bytes and `Test successful, 0 errors`.
- Quartus synthesis and board bring-up have not been run for this archive.
- Unfinished or missing pieces: Quartus project files, generated IP, `uart_routines.h`, Nios II BSP, and the disabled testbench cases `test2`–`test8`.
