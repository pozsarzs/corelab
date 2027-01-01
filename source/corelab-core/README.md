## Base classes

The three base classes contain the default module and API version numbers (0.1.0 and 1).

|Filename           |Base, parent|Class             |Description                                        |
|-------------------|------------|------------------|-------------------------------------------------|
|*core_bus.pas*     |            |`IStandardBus`    |Standard system bus                              |
|                   |            |`IMCS4Bus`        |Intel 400x compatible bus                        |
|                   |            |`IMPIBus`         |Soviet MPI bus                                   |
|*core_cpu.pas*     |            |`TCPU`            |Processor abstraction module                     |
|*core_display.pas* |            |`TDisplay`        |Display abstraction module                       |
|*core_gioport.pas* |`TIOPort`   |`TGIOPort`        |Graphical I/O device abstraction module          |
|*core_ioport.pas*  |            |`TIOPort`         |I/O port device abstraction module               |
|*core_mappedio.pas*|`TMemory`   |`TMemMappedIOPort`|Graphical I/O device abstraction module          |
|*core_led.pas*     |            |`TLED`            |LED abstraction module                           |
|*core_memory.pas*  |            |`TMemory`         |RAM/ROM abstraction module                       |
|*core_multiio.pas* |`TIOPort`   |`TMultiIOPort`    |Graphical I/O device abstraction module          |
