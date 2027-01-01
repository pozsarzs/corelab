## Base classes

|Filename           |Base, parent|Class             |Description                                        |
|-------------------|------------|------------------|-------------------------------------------------|
|*core_bus.pas*     |            |`IStandardBus`    |Standard system bus and Intel 400x compatible bus|
|                   |            |`IMCS4Bus`        |Standard system bus and Intel 400x compatible bus|
|                   |            |`IMPIBus`         |Магистраль параллельного интерфейса|
|*core_cpu.pas*     |            |`TCPU`            |Processor abstraction module                     |
|*core_display.pas* |            |`TDisplay`        |Display abstraction module                       |
|*core_gioport.pas* |`TIOPort`   |`TGIOPort`        |Graphical I/O device abstraction module          |
|*core_ioport.pas*  |            |`TIOPort`         |I/O port device abstraction module               |
|*core_mappedio.pas*|`TMemory`   |`TMemMappedIOPort`|Graphical I/O device abstraction module          |
|*core_led.pas*     |            |`TLED`            |LED abstraction module                           |
|*core_memory.pas*  |            |`TMemory`         |RAM/ROM abstraction module                       |
|*core_multiio.pas* |`TIOPort`   |`TMultiIOPort`    |Graphical I/O device abstraction module          |
