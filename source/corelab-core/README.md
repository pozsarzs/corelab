## Base classes

|Filename          |Base, parent|Class                |Description                                        |
|------------------|------------|---------------------|-------------------------------------------------|
|*core_bus.pas*    |            |`ISysBus`, `I400xBus`|Standard system bus and Intel 400x compatible bus|
|*core_cpu.pas*    |            |`TCPU`               |Processor abstraction module                     |
|*core_display.pas*|            |`TDisplay`           |Display abstraction module                       |
|*core_gioport.pas*|`TIOPort`   |`TGIOPort`           |Graphical I/O device abstraction module          |
|*core_ioport.pas* |            |`TIOPort`            |I/O port device abstraction module               |
|*core_led.pas*    |            |`TLED`               |LED abstraction module                           |
|*core_memory.pas* |            |`TMemory`            |RAM/ROM abstraction module                       |
