## DemoIO4040 example program

This is a demo I/O handler written for the Intel 4040 processor in CoreLAB. It
initializes the CPU by disabling interrupts (DIN), selecting register bank 0
(SB0), addressing ROM and RAM chip 0 with SRC 0P, and clearing the digit counter
registers R2 and R3. In the main loop, it drives a two-digit multiplexed display
by selecting each digit via the RAM output port (WMP) and outputting the
corresponding 4-bit value via the ROM output port (WRR). After updating both
digits, it increments R2 using ISZ and propagates overflows to R3, continuously
counting from 00 to FF.
