# CoreLAB

**Modular Processor Simulation Framework**

CoreLAB is an instruction-level simulator for classic microprocessors and
microcontrollers. It provides a scriptable environment for studying processor
architectures and writing low-level programs for them.

CoreLAB is designed primarily for learning and experimentation, not for running
large programs or emulating complete computer systems. You can execute short
machine-code programs step by step and observe register contents, memory,
data flow, and other events during execution.

Programs must be provided as machine code. You can use an external assembler,
or translate the assembly instructions into machine code yourself.

**Key features:**

* **Modular architecture:** Build custom virtual hardware environments using
  dynamically loadable processor, memory, and peripheral modules.
* **Custom module development:** Create processor or device modules, including
  custom virtual CPUs. Modules can be written in any programming language that
  can produce `.so` or `.dll` files.
* **Scripting and automation:** Control simulations from the command line,
  write test scripts, and automate repeatable tasks using the built-in
  scripting language.
* **Debugging and diagnostics:** Inspect registers and memory, execute
  instructions step by step, set breakpoints, and log system bus activity.

## Supported processors

The following processors are currently supported:

* Intel 4004 — 4-bit Harvard-architecture microprocessor (1971), used with the
  Intel 4001 and 4002 chips. [Opcode reference (PDF)](opcode-pages/cpu_4004.pdf)
* Intel 4040 — 4-bit Harvard-architecture microprocessor (1974).
  [Opcode reference (PDF)](opcode-pages/cpu_4040.pdf)
* Intel 8008 — 8-bit Von Neumann-architecture microprocessor (1972).
  [Opcode reference (PDF)](opcode-pages/cpu_8008.pdf)
* Intel 8080 — 8-bit Von Neumann-architecture microprocessor (1974).
  [Opcode reference (PDF)](opcode-pages/cpu_8080.pdf)
* Intel 8085 — 8-bit Von Neumann-architecture microprocessor (1976).
  [Opcode reference (PDF)](opcode-pages/cpu_8085.pdf)
* Zilog Z80 — 8-bit Von Neumann-architecture microprocessor (1976).
  [Opcode reference (PDF)](opcode-pages/cpu_z80.pdf)

Printable, tabulated opcode reference sheets are provided as PDF files. The
source package also includes the editable ODS source files for all reference
sheets, bundled together in a compressed `.tar.gz` archive.

## Packaging support

The source package includes files and resources to help build and package
CoreLAB for the following operating systems and formats:

| Operating system | Package formats |
|------------------|-----------------|
| FreeBSD          | TXZ, BIN, ZIP |
| Linux            | BIN, ZIP, Slackware TXZ, DEB, RPM |
| Windows          | EXE, MSI, ZIP |

These files provide a starting point for creating platform-specific packages.

![CoreLAB application](corelab.png)

## Documentation and downloads

The full documentation, module descriptions, source code, and additional
project information are available on the
[GitHub project page](https://github.com/pozsarzs/corelab).

Download the latest precompiled binaries and installers from
[GitHub Releases](https://github.com/pozsarzs/corelab/releases).

Copyright (C) 2026 Zsolt Pozsár · License: EUPL-1.2
