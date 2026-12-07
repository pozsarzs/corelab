## DemoMem4004 example program

This Intel 4004 assembly program tests 4002 RAM operations (SRC, WRM, ADM, WR0-
WR3, and RD1) across all four registers of **chip 0**. It fills each 16-nibble
data register with its register index (01-04), marking the beginning with 0A
and the end with 0F. It also populates the corresponding 4-nibble status blocks
with the same index framed by 0B and 0E, making all register boundaries clearly
distinguishable in a linear hex dump.

**RAM content:**  

```
  0000    0A 01 01 01 01 01 01 01 01 01 01 01 01 01 01 0F     Reg 0 data
  0010    0A 02 02 02 02 02 02 02 02 02 02 02 02 02 02 0F     Reg 1 data
  0020    0A 03 03 03 03 03 03 03 03 03 03 03 03 03 03 0F     Reg 2 data
  0030    0A 04 04 04 04 04 04 04 04 04 04 04 04 04 04 0F     Reg 3 data
  0040    0B 01 01 0E 0B 02 02 0E 0B 03 03 0E 0B 04 04 0E     Reg 0..3 status

```
