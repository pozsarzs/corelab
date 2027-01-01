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
  custom virtual CPUs.
* **Scripting and automation:** Control simulations from the command line,
  write test scripts, and automate repeatable tasks using the built-in
  scripting language.
* **Debugging and diagnostics:** Inspect registers and memory, execute
  instructions step by step, set breakpoints, and log system bus activity.

## Supported processors

The following processors are currently supported:

* Intel 4004 — 4-bit Harvard-architecture microprocessor (1971). [Opcode reference](opcode-pages/cpu_4004.pdf)
* Intel 4040 — 4-bit Harvard-architecture microprocessor (1974). [Opcode reference](opcode-pages/cpu_4040.pdf)
* Intel 8008 — 8-bit Von Neumann-architecture microprocessor (1972). [Opcode reference](opcode-pages/cpu_8008.pdf)
* Intel 8080 — 8-bit Von Neumann-architecture microprocessor (1974). [Opcode reference](opcode-pages/cpu_8080.pdf)
* Intel 8085 — 8-bit Von Neumann-architecture microprocessor (1976). [Opcode reference](opcode-pages/cpu_8085.pdf)
* К1801ВМ1 — 16-bit Von Neumann-architecture microprocessor (1981). [Opcode reference](opcode-pages/cpu_k1801vm1.pdf)
* К1801ВМ2 — 16-bit Von Neumann-architecture microprocessor (1982). [Opcode reference](opcode-pages/cpu_k1801vm2.pdf)
* MOS Technology 6502 — 8-bit Von Neumann-architecture microprocessor (1975). [Opcode reference](opcode-pages/cpu_6502.pdf)
* Motorola MC6800 — 8-bit Von Neumann-architecture microprocessor (1974). [Opcode reference](opcode-pages/cpu_mc6800.pdf)
* Zilog Z80 — 8-bit Von Neumann-architecture microprocessor (1976). [Opcode reference](opcode-pages/cpu_z80.pdf)

Printable, tabulated opcode reference sheets are provided as PDF files.

![CoreLAB application](demomem4004.png)

*(The image shows a simulation of the first commercial microprocessor, which turns 56 this year (15/11/2026).)*

## Webpages and download

The source code and additional project information are available on the
[CoreLAB homepage](https://pozsarzs.github.io/corelab/) or on the
[Personal homepage](https://www.pozsarzs.hu/60_myprogcom/corelab/) and on the
[GitHub project page](https://github.com/pozsarzs/corelab).

Download the latest releases from
[GitHub Releases](https://github.com/pozsarzs/corelab/releases).

Alternatively, download the latest 64-bit binary and source packages:
[Source package](https://www.pozsarzs.hu/60_myprogcom/package/corelab/corelab-0.2.0.tar.bz2).

For Linux:
[Debian package](https://www.pozsarzs.hu/60_myprogcom/package/corelab/corelab_0.2.0-1_amd64.deb),
[Installer](https://www.pozsarzs.hu/60_myprogcom/package/corelab/corelab-0.2.0-1-x86_64.bin),
[Archive](https://www.pozsarzs.hu/60_myprogcom/package/corelab/corelab-0.2.0-1-x86_64.tar.bz2).

For Windows:
[Installer](https://www.pozsarzs.hu/60_myprogcom/package/corelab/corelab-0.2.0-1-win64.exe),
[MSI package](https://www.pozsarzs.hu/60_myprogcom/package/corelab/corelab-0.2.0-1-win64.msi),
[Archive](https://www.pozsarzs.hu/60_myprogcom/package/corelab/corelab-0.2.0-1-win64.zip).

Copyright (C) 2026-2027 [Pozsár Zsolt](https://www.pozsarzs.hu). License: EUPL-1.2
