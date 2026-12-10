## DemoIO4004 example program

This is a demo I/O handler written for the Intel 4004 processor in CoreLAB. It
initializes the system by addressing ROM chip 0 (4001 #0) and RAM chip 0
(4002 #0) at $00 using FIM 0P, $00 and SRC 0P. In the main loop, it reads the
4-bit BCD button matrix via the ROM input port (RDR), stores the value in
register R2 (XCH R2), loads it back into the accumulator (LD R2), and outputs
it to the BCD display via the RAM output port (WMP), repeating continuously.
