<img align="left" style="float: left; margin: 0 10px 0 0;" alt="Icon"
  src="desktop/48x48/apps/corelab-orange.png">

# CoreLAB

**Modular Processor Simulation Framework**

Copyright (C) 2026-2027 Pozsár Zsolt <pozsarzs@gmail.com>  

## I. Introduction and project goals

CoreLAB is an instruction-level simulator for classic microprocessors and
microcontrollers. It provides a scriptable environment for studying processor
architectures and writing low-level programs for them. The project has several
main objectives:

- **Preserving early computing:** CoreLAB pays tribute to the hardware
    designers and engineers who shaped the early days of computing. By keeping
    these processor architectures usable in a software environment, the project
    helps preserve an important part of computing history.
- **Learning machine-code programming:** CoreLAB provides a practical way to
    explore low-level programming on classic architectures, including the Intel
    4000 and 8000 families. Some of these chips are now rare, expensive, or
    obsolete, so simulation can be a convenient alternative to working with the
    original hardware.
- **Academic work:** The simulator and its modular plugin system are also part
    of my university thesis. The work explores dynamic software architectures
    and the use of simulation in education.
- **Instruction execution rather than full-system emulation:** CoreLAB is not
    intended to recreate complete vintage computer systems, run historical
    operating systems, or reproduce cycle-accurate hardware behavior. Its focus
    is on executing processor instructions and making their operation easy to
    observe and understand.
- **Exploring system design and modeling:** CoreLAB is also a practical
    environment for exploring system design and hardware modeling. It shows
    how components such as buses, registers, memory maps, and I/O lines can be
    represented as separate software modules and reconfigured while the
    simulation is running.
- **Combining classic processors with modern tools:** Classic processor
    architectures are integrated into a scriptable environment. Users can build
    hardware configurations, inspect and modify registers, and automate tests
    from the command line.

### Next release and planned new features

_v0.3.0_
The third release is planned to include the following changes:
- [ ] 16-bit standard bus interface,
- [ ] Intel 8086 processor class and plugin (16 bit Von Neumann, little-endian),
- [ ] Intel 8088 processor class and plugin (16 bit Von Neumann, little-endian).

### Release history  

<details>
  <summary><i>v0.2.0 - "..." Release</i></summary>
  From this version onwards, the version numbers of the components diverge:
  the project version number matches that of the CoreLAB application, while
  the version numbers for CLIOPort, CLProcessor, CLMemory, OpDict, and the
  plugins are updated based on their respective development progress.<br>
  Furthermore, an API compatibility check has been introduced, which applies
  to all applications and plugins.<br>
  ...
</details>
<details>
  <summary><i>v0.1.0 - "Opcode Odyssey" Release</i></summary>
  This is the first (non-stable) release of the framework. Minor improvements
  have been made to the GUI to ensure a consistent appearance across different
  OSs, and the packaging files have been refined.<br>
</details>
<details>
  <summary><i>v0.1.0-alpha2 - "Code Polish" Pre-release</i></summary>
  AI-assisted code review and documentation improvements have been completed.
  The `core_bus.pas` unit has also been extended with a 16-bit MPI interface,
  which is not yet in use.<br>
</details>
<details>
  <summary><i>v0.1.0-alpha1 - "Feature Freeze" Pre-release</i></summary>
  It’s done. From this point on, there will only be bug fixes until the v0.1.0
  release.<br>
</details>

### Plugin API version history

<details>
  <summary><i>v2 - Added Soviet MPI support</i></summary>
  <ul>
    <li>Introduced in: v0.2.0.</li>
    <li>Bus types: <code>btStandard</code>, <code>btMCS4</code>, <code>btMPI</code>.</li>
    <li>New bus interface methods:
      <ul>
        <li><code>IMPIBus</code>: <code>ReadByte</code>, <code>WriteByte</code>,
            <code>ReadWord</code>, <code>WriteWord</code>.</li>
      </ul>
    </li>
    <li>New exported function: <code>plugin_getapiversion</code>.</li>
  </ul>
</details>
<details>
  <summary><i>v1 - Base version</i></summary>
  <ul>
    <li>Introduced in: v0.1.0-alpha1.</li>
    <li>Bus types: <code>btStandard</code>, <code>btMCS4</code>.</li>
    <li>Bus interface methods:
      <ul>
        <li><code>IStandardBus</code>: <code>ReadMemory</code>, <code>WriteMemory</code>,
            <code>ReadPort</code>, <code>WritePort</code>.</li>
        <li><code>IMCS4Bus</code>: <code>SendSRC</code>, <code>ReadRAM</code>,
            <code>WriteRAM</code>, <code>ReadRAMStatus</code>, <code>WriteRAMStatus</code>,
            <code>WriteRAMIOPort</code>, <code>ReadROM</code>, <code>ReadROMIOPort</code>,
            <code>WriteROMIOPort</code>.</li>
      </ul>
    </li>
    <li>Exported functions:
      <ul>
        <li><code>cpu_create</code>, <code>cpu_destroy</code>,
            <code>cpu_loadstate</code>, <code>cpu_savestate</code>.</li>
        <li><code>ioport_create</code>, <code>ioport_destroy</code>,
            <code>ioport_setinthandler</code>, <code>ioport_loadstate</code>,
            <code>ioport_savestate</code>, <code>ioport_createpanel</code>,
            <code>ioport_freepanel</code>, <code>ioport_showpanel</code>,
            <code>ioport_hidepanel</code>, <code>ioport_renamepanel</code>,
            <code>ioport_resizepanel</code>, <code>ioport_movepanel</code>.</li>
        <li><code>memory_create</code>, <code>memory_destroy</code>,
            <code>memory_loadstate</code>, <code>memory_savestate</code>,
            <code>memory_set_target_port</code>.</li>
      </ul>
    </li>
  </ul>
</details>

## II. Features

### General features

|Features                  |Specification / Description                                                          |
|--------------------------|-------------------------------------------------------------------------------------|
|**Project type**          |Functional processor simulator                                                       |
|**Current version**       |v0.2.0                                                                               |
|**Current API version**   |v2                                                                                   |
|**License**               |EUPL v1.2                                                                            |
|**Language**              |en, hu                                                                               |
|**Architecture**          |i586, amd64, armhf                                                                   |
|**Operating system**      |FreeBSD, Linux, Windows                                                              |
|**User interface**        |Graphical User Interface (GUI) with scriptable command-line control                  |
|**Running modes**         |Normal mode or interpreter mode                                                      |
|**Simulation type**       |Instruction-level operation (not cycle-accurate)                                     |
|**Supported architecture**|Neumann and Harvard architectures                                                    |
|**Supported processors**  |4-, 8- and 16-bit microprocessors and simple microcontrollers                        |
|**Simulation environment**|Configurable memory space and virtual I/O ports or devices                           |
|**Modular architecture**  |Dynamically loadable CPUs and peripherals                                            |
|**Script syntax plugins** |For editors using GtkSourceView, MCEdit, Micro, Nano, Notepad++, (Neo)Vim and VS Code|

### Applications and programs

|Name           |Specification / Description                              |
|---------------|---------------------------------------------------------|
|**CoreLAB**    |Simulation framework                                     |
|**CLIOPort**   |Standard-bus-compatible I/O port and device plugin tester|
|**CLMemory**   |Standard-bus-compatible memory plugin tester             |
|**CLProcessor**|Standard-bus-compatible Neumann CPU plugin tester        |
|**OpDict**     |Command line opcode dictionary                           |

### Command line utilities

|Name       |Specification / Description              |
|-----------|-----------------------------------------|
|**bin2hex**|Convert a binary file to Intel HEX format|
|**hex2bin**|Convert an Intel HEX file to binary      |
|**lst2asm**|Convert list file to assembly            |
|**lst2bin**|Convert list file to binary              |

### Integrated modules

|Features              |Specification / Description                            |
|----------------------|-------------------------------------------------------|
|**Breakpoint Manager**|Manage breakpoints                                     |
|**BusLogger**         |Log system bus traffic                                 |
|**HexEditor**         |Hexadecimal program editor with instant disassembler   |
|**HexViewer**         |Memory viewer component                                |
|**IntLogger**         |Log interrupt requests                                 |
|**Module Explorer**   |Manage module instances                                |
|**OpDict**            |Opcode dictionary                                      |
|**RegViewer**         |Inspect registers in real time                         |
|**RunLogger**         |Real-time output of address, machine code, and mnemonic|
|**ScriptConsole**     |Console for script output                              |
|**ScriptEditor**      |Built-in editor for control scripts                    |
|**SysConsole**        |Console for system messages and command-line input     |
|**Topology Viewer**   |System topology viewer                                 |

### Plugin modules

|Features                               |Specification / Description                                                |
|---------------------------------------|---------------------------------------------------------------------------|
|**Real port redirection**              |Bridges virtual I/O ports directly to the host's physical ports            |
|**Simple console**                     |Basic text console for monitoring I/O data streams                         |
|**Virtual 7-segment display**          |Single and multiplexed 7-segment displays for numeric/character output     |
|**Virtual CPU**                        |Modular processor plugins supporting multiple architectures                |
|**Virtual hexadecimal display**        |Single and multiplexed hexadecimal displays for virtual port output        |
|**Virtual LED array and matrix**       |Linear LED bars and dot-matrix displays for bit-state and coordinate output|
|**Virtual memory (RAM/ROM)**           |Configurable RAM/ROM blocks with custom size and address mapping           |
|**Virtual memory-mapped I/O adapter**  |Maps a variable number of I/O devices to memory addresses                  |
|**Virtual multi I/O adapter**          |Connects a variable number of I/O devices, selected via the `BA+1` register|
|**Virtual pushbutton array and matrix**|Linear and matrix momentary pushbuttons for binary input                   |
|**Virtual switch array and matrix**    |Linear and matrix toggle switches for persistent binary input              |

### Supported chips

 - **Intel 4004:** 4-bit Harvard-architecture microprocessor (1971).
   - **Intel 4001:** 256-byte mask-programmable ROM with 4-bit I/O port (1971).
   - **Intel 4002:** 80 × 4-bit RAM with 4-bit output port (1971).
 - **Intel 4040:** 4-bit Harvard-architecture microprocessor (1974).
 - **Intel 8008:** 8-bit Von Neumann-architecture microprocessor (1972).
 - **Intel 8080:** 8-bit Von Neumann-architecture microprocessor (1974).
 - **Intel 8085:** 8-bit Von Neumann-architecture microprocessor (1976).
   - **Intel 8255:** Programmable Peripheral Interface (PPI) (1975).
 - **К1801ВМ1:** 16-bit Von Neumann-architecture microprocessor (1981).
 - **К1801ВМ2:** 16-bit Von Neumann-architecture microprocessor (1982).
   - **К1801ВП1-033:** Multifunctional parallel interface controller (c. 1983).
 - **MOS Technology 6502:** 8-bit Von Neumann-architecture microprocessor (1975).
   - **MOS Technology 6520:** Peripheral Interface Adapter (PIA) (1975).
 - **Motorola MC6800:** 8-bit Von Neumann-architecture microprocessor (1974).
   - **Motorola MC6820:** Peripheral Interface Adapter (PIA) (1974).
   - **Motorola MC6821:** Peripheral Interface Adapter (PIA) (1976).
 - **Zilog Z80:** 8-bit Neumann-architecture microprocessor (1976).
   - **Zilog Z80 PIO:** Parallel Input/Output controller (1976).

### Eastern European clones by country of manufacture

|Original              |USSR                  |GDR               |Other Eastern Bloc                                       |
|----------------------|----------------------|------------------|---------------------------------------------------------|
|Intel 8008            |                      |U808, U808D       |                                                         |
|Intel 8080, 8080A     |КР580ВМ80А, КР580ИК80А|                  |MHB8080A (CSSR), MCY7880 (PL), 8080APC (HU), MMN8080 (RO)|
|Intel 8085, 8085A     |КР1821ВМ85А           |                  |                                                         |
|Intel 8255, 8255A     |КР580ВВ55А, К580ИК55  |                  |MHB8255A (CSSR), MCY7855 (PL)                            |
|*(DEC PDP-11 / Q-Bus)*|К1801ВМ1              |                  |                                                         |
|*(DEC PDP-11 / Q-Bus)*|К1801ВМ2              |                  |                                                         |
|*(DEC DRV11 / Q-Bus)* |К1801ВП1-033          |                  |                                                         |
|MOS Technology 6502   |                      |                  |CM630, CM630P (BG)                                       |
|MOS Technology 6520   |                      |                  |*(compatible: CM602, BG)*                                |
|Motorola MC6800       |                      |                  |CM601, CM601P (BG)                                       |
|Motorola MC6820       |                      |                  |*(compatible: CM602, BG)*                                |
|Motorola MC6821       |                      |                  |CM602 (BG)                                               |
|Zilog Z80             |КР1858ВМ1, Т34ВМ1     |U880, UA880, UB880|MMN80CPU (RO)                                            |
|Zilog Z80 PIO         |                      |U855, UA855, UB855|MMN80PIO (RO)                                            |

## III. Screenshots

### CoreLAB framework application

![CoreLAB framework application](document/screenshots/demoint8080.png)

### CLIOPort plugin tester application

![CLIOPort plugin tester application](document/screenshots/clioport.png)

### CLMemory plugin tester application

![CLMemory plugin tester application](document/screenshots/clmemory.png)

### CLProcessor plugin tester application

![CLProcessor plugin tester application](document/screenshots/clprocessor_1.png)

![CLProcessor plugin tester application](document/screenshots/clprocessor_2.png)

![CLProcessor plugin tester application](document/screenshots/clprocessor_3.png)

![CLProcessor plugin tester application](document/screenshots/clprocessor_4.png)

![CLProcessor plugin tester application](document/screenshots/clprocessor_5.png)

## IV. Used external libraries, programs and others

 - **Convert - Bin/Oct/Dec/Hex number converter**  
   Unit for Turbo Pascal v3.0  
   Public Domain, Copyright (C) 1993 Tom Wellige  
 - **Fugue Icons**  
   (C) 2013 Yusuke Kamiyamane  
   CCA v3.0
 - **InpOut32 v1.0.07 Driver Interface DLL** [^1]  
   Windows Dynamic Link Library (DLL)  
   (C) 2003-2015 Phil Gibbons  
   (C) 2000 <logix4u.net>  
   Open source/freeware  
 - **LHelp v2021-02-12 CHM help viewer**  
   (C) 2005-2014 Andrew Haines, Lazarus contributors  
   GNU GPL v2.0 or later

## V. Packaging support

The source package includes files and resources that help with
building and packaging CoreLAB for different operating systems.

Packaging targets:

|Operating system|Archive|SFX|Package / installer|
|----------------|-------|---|-------------------|
|FreeBSD         |ZIP    |BIN|TXZ                |
|Linux           |ZIP    |BIN|DEB, RPM, TXZ      |
|Windows         |ZIP    |   |EXE, MSI           |

The source package is intended to provide a starting point for creating
platform-specific packages.

## VI. About the program

CoreLAB is an instruction-level simulator for classic microprocessors and
microcontrollers. Rather than emulating a complete computer system, it provides
a scriptable environment for studying processor architectures and writing
low-level programs for them.

CoreLAB is not designed to run large programs. Its main purpose is education:
you can run short programs, execute them step by step, and observe data flow and
internal events as they happen.

Programs can only be written in machine code, where - if nothing else is
available - you are the assembler yourself.

### Project management

CoreLAB uses a simple, directory-based project structure. A project directory
can hold all files related to an experiment, such as environment setup scripts,
program code, and data streams. You can also configure the simulation manually,
so these files are optional. This approach keeps projects separate while
allowing them to use external files.

### Modular architecture

CoreLAB is built around a modular design. Processors, memory modules, and
peripherals are separate components that can be created and connected at
runtime. This lets users build virtual hardware configurations for the system
they want to study.

### Supported processor architectures

CoreLAB supports more than one processor architecture. Additional
microprocessors and microcontrollers can be added as plugins, allowing the same
environment to be used to study different instruction sets and hardware models.

### Virtual memory and I/O environment

The memory map and I/O address space can be configured during a simulation.
Virtual peripherals can be mapped to memory addresses or I/O ports, depending
on how the simulated hardware is designed.

### Debugging features

CoreLAB includes several diagnostic and debugging tools. You can pause
execution at breakpoints, run a program one instruction at a time, inspect
memory and registers, and monitor instruction execution in real time. These
features are useful for teaching, learning, and low-level software development.

### Scripting and automation

CoreLAB is mainly controlled through its built-in command-line interface, but
a graphical menu is also available. It includes a command interpreter and a
scripting language. Scripts can be launched from the operating system's shell;
CoreLAB then sets up the simulation environment and carries out the commands in
the script. This makes it easier to automate repetitive tasks and tests, and to
recreate complex hardware configurations.

### Logging and data export

Runtime events and execution logs can be saved for later analysis. Memory
contents can be exported as binary files or in Intel HEX format, so they can be
used with other development tools or transferred to physical hardware.

#### Used filetypes

|Extension|Type                       |Application                    |
|:-------:|:--------------------------|:------------------------------|
|*.bin    |General-purpose binary file|CoreLAB, CLProcessor           |
|*.clprj  |CoreLAB project            |CoreLAB                        |
|*.clpst  |CoreLAB plugin status      |CLIOPort, CLMemory, CLProcessor|
|*.clsce  |CoreLAB scriptembly file   |CoreLAB                        |
|*.clsht  |CoreLAB snapshot           |CoreLAB                        |
|*.hex    |Intel HEX file             |CoreLAB, CLProcessor           |
|*.log    |General-purpose log file   |CoreLAB, CLProcessor           |

## VII. Internal registers

The scripting environment does not provide user-defined constants or variables.
Instead, it provides 16 built-in registers for temporary data and access to
system values. R0–R9 are general-purpose registers, RA is the accumulator, and
RB–RF provide system information.

Registers can store strings and double-word values.

|Register|Description                |Access|
|:------:|:--------------------------|:----:|
|R0-9    |General register           |R/W   | 
|RA      |Work register (accumulator)|R/W   | 
|RB      |Working directory          |RO    | 
|RC      |Script instruction counter |RO    | 
|RD      |CPU instruction counter    |RO    | 
|RE      |Random byte                |RO    | 
|RF      |Flags (000000CZ)           |RO    |

|Flag|Name    |Description               |
|:--:|--------|--------------------------|
|C   |Carry   |Carry or unsigned overflow|
|Z   |Zero    |The result is zero.       |

## VIII. Implemented commands

|Instruction|Description                                           |Command Scope            |Operation Mode           |
|:---------:|------------------------------------------------------|-------------------------|-------------------------|
|ADD        |Add value to RA in-place.                             |[csScript]               |[omScript]               |
|AND        |Bitwise/logical AND in-place.                         |[csScript]               |[omScript]               |
|ATIO       |Attach I/O port or device module to bus.              |[csCommandLine, csScript]|[omInteractive, omScript]|
|ATME       |Attach memory module to bus.                          |[csCommandLine, csScript]|[omInteractive, omScript]|
|ATPU       |Attach processor module to bus.                       |[csCommandLine, csScript]|[omInteractive, omScript]|
|BIT        |Check the specified bit.                              |[csScript]               |[omScript]               |
|CALL       |Call subroutine.                                      |[csScript]               |[omScript]               |
|CFIO       |Configure I/O port module.                            |[csCommandLine, csScript]|[omInteractive, omScript]|
|CFME       |Configure memory module.                              |[csCommandLine, csScript]|[omInteractive, omScript]|
|CFPU       |Configure processor module.                           |[csCommandLine, csScript]|[omInteractive, omScript]|
|CHWD       |Change the working directory.                         |[csCommandLine, csScript]|[omInteractive, omScript]|
|COMP       |Compare RA with value by subtraction.                 |[csScript]               |[omScript]               |
|CONV       |Convert the number in RA into base 2/8/16.            |[csScript]               |[omScript]               |
|CRIO       |Instantiate an I/O port or device module.             |[csCommandLine, csScript]|[omInteractive, omScript]|
|CRME       |Instantiate a memory module.                          |[csCommandLine, csScript]|[omInteractive, omScript]|
|CRPU       |Instantiate a processor module.                       |[csCommandLine, csScript]|[omInteractive, omScript]|
|DEC        |Decrement RA by 1 in-place.                           |[csScript]               |[omScript]               |
|DIIO       |Disable I/O port or device module.                    |[csCommandLine, csScript]|[omInteractive, omScript]|
|DIME       |Disable memory module.                                |[csCommandLine, csScript]|[omInteractive, omScript]|
|DIPU       |Disable processor module.                             |[csCommandLine, csScript]|[omInteractive, omScript]|
|DSIO       |Destroy I/O port or device module.                    |[csCommandLine, csScript]|[omInteractive, omScript]|
|DSME       |Destroy memory module.                                |[csCommandLine, csScript]|[omInteractive, omScript]|
|DSPU       |Destroy processor module.                             |[csCommandLine, csScript]|[omInteractive, omScript]|
|DTIO       |Detach I/O port or device module from bus.            |[csCommandLine, csScript]|[omInteractive, omScript]|
|DTME       |Detach memory module from bus.                        |[csCommandLine, csScript]|[omInteractive, omScript]|
|DTPU       |Detach processor module from bus.                     |[csCommandLine, csScript]|[omInteractive, omScript]|
|EDME       |Open the Examine/Deposit window.                      |[csCommandLine]          |[omInteractive]          |
|END        |End of main program.                                  |[csScript]               |[omScript]               |
|ENIO       |Enable I/O port or device module.                     |[csCommandLine, csScript]|[omInteractive, omScript]|
|ENME       |Enable memory module.                                 |[csCommandLine, csScript]|[omInteractive, omScript]|
|ENPU       |Enable processor module.                              |[csCommandLine, csScript]|[omInteractive, omScript]|
|EXAP       |Exit the application.                                 |[csCommandLine, csScript]|[omInteractive, omScript]|
|EXIT       |Terminate the script.                                 |[csScript]               |[omScript]               |
|HELP       |Display help overview or detailed usage for a command.|[csCommandLine, csScript]|[omInteractive, omScript]|
|INC        |Increment RA by 1 in-place.                           |[csScript]               |[omScript]               |
|INRG       |Check if RA is between min and max.                   |[csScript]               |[omScript]               |
|JPCA       |Jump to the specified label if RF/C = true.           |[csScript]               |[omScript]               |
|JPNC       |Jump to the specified label if RF/C = false.          |[csScript]               |[omScript]               |
|JPNZ       |Jump to the specified label if RF/Z = false.          |[csScript]               |[omScript]               |
|JPZE       |Jump to the specified label if RF/Z = true.           |[csScript]               |[omScript]               |
|JUMP       |Jump to the specified label.                          |[csScript]               |[omScript]               |
|LDME       |Load memory content from file.                        |[csCommandLine, csScript]|[omInteractive, omScript]|
|LDPR       |Change to interactive mode and load project from file.|[csCommandLine]          |[omInteractive, omScript]|
|LDRG       |Load a value to specified register.                   |[csScript]               |[omScript]               |
|LDSC       |Change to script mode and load script from file.      |[csCommandLine]          |[omScript]               |
|MPME       |Map I/O port instance to memory instance.             |[csCommandLine, csScript]|[omInteractive, omScript]|
|MUL        |Multiply RA by value in-place.                        |[csScript]               |[omScript]               |
|MVIO       |Set position of I/O device panel.                     |[csCommandLine, csScript]|[omInteractive, omScript]|
|NMI        |Trigger a non-maskable interrupt.                     |[csCommandLine]          |[omInteractive]          |
|NOT        |Bitwise/logical NOT in-place.                         |[csScript]               |[omScript]               |
|NWPR       |Change to interactive mode and create new project.    |[csCommandLine]          |[omInteractive, omScript]|
|NWSC       |Change to script mode and create new script.          |[csCommandLine]          |[omScript]               |
|OR         |Bitwise/logical OR in-place.                          |[csScript]               |[omScript]               |
|PRNT       |Write text to console.                                |[csScript]               |[omScript]               |
|RDIO       |Read a value from an I/O port into register RA.       |[csScript]               |[omScript]               |
|RDME       |Read a value from memory into register RA.            |[csScript]               |[omScript]               |
|RNIO       |Rename I/O device panel.                              |[csCommandLine, csScript]|[omInteractive, omScript]|
|RSAP       |Restart application.                                  |[csCommandLine, csScript]|[omInteractive, omScript]|
|RSIO       |Reset I/O port or device module.                      |[csCommandLine, csScript]|[omInteractive, omScript]|
|RSME       |Reset memory module.                                  |[csCommandLine, csScript]|[omInteractive, omScript]|
|RSPU       |Reset processor module.                               |[csCommandLine, csScript]|[omInteractive, omScript]|
|RST        |Reset all modules.                                    |[csCommandLine, csScript]|[omInteractive]          |
|RTRN       |Return from subroutine.                               |[csScript]               |[omScript]               |
|RUN        |Run simulation.                                       |[csCommandLine, csScript]|[omInteractive, omScript]|
|RUSC       |Run script.                                           |[csCommandLine]          |[omScript]               |
|RWIO       |Show read/write window.                               |[csCommandLine]          |[omInteractive]          |
|SESC       |Run script step-by-step.                              |[csCommandLine]          |[omScript]               |
|SHBL       |Show BusLogger window.                                |[csCommandLine, csScript]|[omInteractive, omScript]|
|SHBM       |Show Breakpoint Manager window.                       |[csCommandLine]          |[omInteractive, omScript]|
|SHHV       |Show HexViewer window.                                |[csCommandLine, csScript]|[omInteractive, omScript]|
|SHIL       |Show IntLogger window.                                |[csCommandLine, csScript]|[omInteractive, omScript]|
|SHIO       |Show I/O device panel.                                |[csCommandLine, csScript]|[omInteractive, omScript]|
|SHL        |Shift target bits left by count in-place.             |[csScript]               |[omScript]               |
|SHME       |Show Module Explorer window.                          |[csCommandLine]          |[omInteractive]          |
|SHRL       |Show RunLogger window.                                |[csCommandLine, csScript]|[omInteractive, omScript]|
|SHR        |Shift target bits right by count in-place.            |[csScript]               |[omScript]               |
|SHRV       |Show RegViewer window.                                |[csCommandLine, csScript]|[omInteractive, omScript]|
|SHSC       |Show ScriptConsole window.                            |[csCommandLine, csScript]|[omScript]               |
|SHSE       |Show ScriptEditor window.                             |[csCommandLine, csScript]|[omScript]               |
|STEP       |Run simulation step-by-step.                          |[csCommandLine, csScript]|[omInteractive, omScript]|
|STOP       |Stop simulation.                                      |[csCommandLine, csScript]|[omInteractive, omScript]|
|STSC       |Stop script.                                          |[csCommandLine]          |[omScript]               |
|SUB        |Subtract value from RA in-place.                      |[csScript]               |[omScript]               |
|SVME       |Save memory content to file.                          |[csCommandLine, csScript]|[omInteractive, omScript]|
|SVPR       |Save project to file.                                 |[csCommandLine]          |[omInteractive]          |
|SVSC       |Save script to file.                                  |[csCommandLine]          |[omScript]               |
|SWAP       |Swap the values of two registers.                     |[csScript]               |[omScript]               |
|SZIO       |Set size of I/O device panel.                         |[csCommandLine, csScript]|[omInteractive, omScript]|
|UMME       |Unmap I/O port instance from memory instance.         |[csCommandLine, csScript]|[omInteractive, omScript]|
|WAIT       |Wait for the specified number of milliseconds.        |[csScript]               |[omScript]               |
|WRIO       |Write the value in register RA to an I/O port.        |[csScript]               |[omScript]               |
|WRME       |Write the value in register RA to memory.             |[csScript]               |[omScript]               |
|XOR        |Bitwise/logical XOR in-place.                         |[csScript]               |[omScript]               |

## IX. Documentation and help  

CoreLAB includes built-in help and documentation. You can access them in the
following ways:

- **Graphical Help:** Under the Help menu in the graphical interface, you can
  find visual guides regarding the software's operation and supported CPU
  architectures.
- **Command-line assistance:** Type the help command in the terminal to directly
  access usage guides and command references.
- **Manual page:** Additionally, you can view the manual page from *nix shell.  
- **Source code documentation:** Detailed developer assistance and documentation
  in the *document* directory of the source package.
- **Opcode reference sheets:** Printable PDF opcode tables are available for
  the supported processors. The PDF files are included in the *docs/opcode-pages*
  directory of the source package. The original ODS files for all opcode tables
  are also provided together in a compressed TAR.GZ archive.

## X. Use of AI tools

AI tools were used during the development of CoreLAB as part of the learning
process and to explore practical applications of artificial intelligence in
software development.

- **Source code:** Almost entirely written by the human developer. AI tools were
  used to review the code and help identify potential issues.
- **Documentation:** Mostly drafted with the assistance of AI tools, then
  reviewed, corrected, and edited by the human developer.

The project also serves as an opportunity to gain practical experience in using
AI tools responsibly and effectively.

## XI. Contributing  

If you find a bug, please report it. Contributions and pull requests are also
welcome. Use the GitHub issue tracker to report problems, ask questions, or
suggest new features. See [CONTRIBUTING.md](CONTRIBUTING.md) and 
[CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) for details.  

## XII. Links  

 - [Homepage](https://pozsarzs.github.io/corelab)  
 - [GitHub Page](https://github.com/pozsarzs/corelab)  
 - [GitHub Releases](https://github.com/pozsarzs/corelab/releases)
 
[^1]: [InpOut32 GitHub repository](https://github.com/ellysh/InpOut32)
