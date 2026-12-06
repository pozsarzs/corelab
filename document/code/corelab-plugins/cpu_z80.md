## TZ80CPU from TCPU class in cpu_z80 unit

`TZ80CPU` is the Zilog Z80 processor implementation for the CoreLAB framework.
It derives from `TCPU` and implements the Z80 register set, flag handling,
reset operation, state persistence, instruction stepping, interrupt handling,
interrupt reporting, current-instruction reporting and register access.

### CPU configuration

The constructor configures the inherited `TCPU` properties as follows:

|Item                    |Value                   |
|------------------------|------------------------|
|Module name             |Z80                     |
|Description             |Zilog Z80 microprocessor|
|Architecture            |`arNeumann`             |
|Address width           |16                      |
|Endianness              |enLittle                |
|Maximum memory address  |$FFFF                   |
|Maximum code address    |$FFFF                   |
|Maximum I/O port address|$00FF                   |
|Separate I/O bus        |True                    |
|Default clock frequency |2500000 Hz (2.5 MHz)    |

### TZ80Registers

`TZ80Registers` is a variant record providing access to both 16-bit register
pairs and their individual 8-bit components.

|16-bit register|8-bit representation|
|---------------|--------------------|
|`BC`           |`B`, `C`            |
|`DE`           |`D`, `E`            |
|`HL`           |`H`, `L`            |
|`AF`           |`A`, `F`            |
| BC_           | B_, C_             |
| DE_           | D_, E_             |
| HL_           | H_, L_             |
| AF_           | A_, F_             |
|`PC`           |`PCL`, `PCH`        |
|`SP`           |`SPL`, `SPH`        |
| IX            | IXH, IXL           |
| IY            | IYH, IYL           |

The record also contains the 8-bit interrupt vector register I and refresh
register R. The alternate register set is represented by the suffixed
register pairs and bytes.

### Flag handling

`UpdateFlags` updates the Z80 flag register F using the supplied result,
original value, operand and two mode parameters.

|Flag |Meaning                                                     |
|-----|------------------------------------------------------------|
| S   |Sign, copied from bit 7 of the 8-bit result                 |
| Z   |Zero, set when the 8-bit result is zero                     |
| Y   |Undocumented flag bit 5, copied from bit 5 of the result    |
| H   |Half-carry, calculated from bit 4 of the result and operands|
| X   |Undocumented flag bit 3, copied from bit 3 of the result    |
| P/V |Parity or arithmetic overflow, selected by the P parameter  |
| N   |Add/subtract flag, set when the N parameter is True         |
| C   |Carry, copied from bit 8 of the 16-bit result               |

When P is True, bit P/V is set for even parity. Otherwise, the method
calculates arithmetic overflow, using subtraction rules when N is True
and addition rules otherwise. The N parameter also controls the subtract
flag.

### Opcode prefixes

The prefix constants select the microcode source:

|Constant|Value|Purpose              |
|--------|-----|---------------------|
|`prNone`|0    |Unprefixed opcode    |
|`prCB`  |1    |CB prefix            |
|`prDD`  |2    |DD prefix            |
|`prED`  |3    |ED prefix            |
|`prFD`  |4    |FD prefix            |
|`prDDCB`|5    |DD CB prefix sequence|
|`prFDCB`|6    |FD CB prefix sequence|

### Protected fields and methods

|Name                |Type                  |Description                                                                     |
|--------------------|----------------------|--------------------------------------------------------------------------------|
|`RegPointers`       |`array[0..7] of PByte`|Pointers to the 8-bit register variables used by the instruction implementation.|
|`FBus`              |`IStandardBus`        |Connected external system bus.                                                  |
|`FRegs`             |`TZ80Registers`       |The complete Z80 register set.                                                  |
|`FInterruptMode`    |`Byte`                |Selected maskable interrupt mode.                                               |
|`FInterruptEnabled2`|`Boolean`             |Secondary interrupt-enable state (`IFF2`).                                      |

|Method                                                                                                     |Flags|Description                                                                        |
|-----------------------------------------------------------------------------------------------------------|-----|-----------------------------------------------------------------------------------|
|`procedure UpdateFlags(Value16: Word; OldValue, ValueToAdd: Byte; N: Boolean = False; P: Boolean = False);`|     |Updates the Z80 flag register, including parity/overflow and add/subtract handling.|
|`procedure DoInterrupt(AEvent: TCPUEvent; AMode: Byte = 0);`                                               |Or   |Handles NMI and maskable interrupt processing for the selected interrupt mode.     |
|`procedure RunOpCode(AOC: Byte; APrefix: Byte = 0);`                                                       |     |Dispatches the opcode to the corresponding included microcode source.              |

### Public methods

|Name                                                        |Flags|Description                                                                                                                                                             |
|------------------------------------------------------------|-----|------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
|`constructor Create;`                                       |Or   |Creates a Zilog Z80 CPU, configures its architecture parameters and register pointers, and performs a reset.                                                            |
|`function CheckInterrupts: Boolean;`                        |Or   |Checks pending NMI and maskable interrupt requests and accepts at most one request per call.                                                                            |
|`procedure Reset;`                                          |Or   |Clears the register set, execution and pending-interrupt state, resets counters, sets `PC` to `0` and `SP` to `$FFFF`, and emits `ceReset`.                             |
|`function ConnectBus(const ABus: IInterface): Boolean;`     |Or   |Connects the supplied interface when it supports `IStandardBus`.                                                                                                        |
|`function LoadState(AStream: TStream): Boolean;`            |Or   |Loads the enabled state, register set, last-instruction record, execution state, interrupt state and counters from a stream.                                            |
|`function SaveState(AStream: TStream): Boolean;`            |Or   |Saves the enabled state, register set, last-instruction record, execution state, interrupt state and counters to a stream.                                              |
|`procedure NMI;`                                            |Or   |Queues a non-maskable interrupt, saves the current maskable-interrupt enable state in `IFF2`, disables maskable interrupts and emits `ceInterrupt`.                     |
|`procedure Step;`                                           |Or   |Fetches and executes an instruction, handles the `DD`/`FD` prefix bytes, accounts for cycles, emits the instruction-boundary event and increments the instruction count.|
|`function GetCurrentInstruction: TLogRec;`                  |Or   |Returns structured information about the most recently executed instruction.                                                                                            |
|`function GetCurrentInterrupt(AMode: Byte = 0): TIntLogRec;`|Or   |Returns the selected interrupt vector, interrupt-enable state and pending status.                                                                                       |
|`function GetRegister(const RegName: PChar): Word;`         |Or   |Returns the value of the named public register.                                                                                                                         |
|`procedure SetRegister(const RegName: PChar; Value: Word);` |Or   |Sets the named public register, masking the value to the register width.                                                                                                |
|`function GetRegisterCount: Byte;`                          |Or   |Returns the number of publicly enumerated registers.                                                                                                                    |
|`function GetRegisterName(AIndex: Byte): PChar;`            |Or   |Returns the public register name for a valid index.                                                                                                                     |
|`function GetRegisterSize(AIndex: Byte): Byte;`             |Or   |Returns the public register size in nibbles for a valid index.                                                                                                          |

### Exported plugin interface

The unit is compiled as the `cpu_z80` dynamic library and exports four plugin
entry points:

|Exported Name  |Function    |Description                                                                                |
|---------------|------------|-------------------------------------------------------------------------------------------|
|`cpu_create`   |`CreateCPU` |Creates and returns a new `TZ80CPU` instance as `TCPU`.                                    |
|`cpu_destroy`  |`DestroyCPU`|Destroys the supplied CPU instance when it is assigned.                                    |
|`cpu_loadstate`|`LoadState` |Loads state through the supplied `TCPU` reference. Returns False when the reference is nil.|
|`cpu_savestate`|`SaveState` |Saves state through the supplied `TCPU` reference. Returns False when the reference is nil.|
