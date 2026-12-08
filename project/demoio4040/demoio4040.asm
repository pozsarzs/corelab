/ +----------------------------------------------------------------------------+
/ | CoreLAB v0.1 - Modular Processor Simulation Framework                      |
/ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                       |
/ | demoio4040.asm                                                             |
/ | Demo I/O handler for 4040 processor                                        |
/ +----------------------------------------------------------------------------+

/ RAM Chip 0 (BaseAddress = 0)
/ RAM port (WMP): digit addressing (0 = right, 1 = left)
/ ROM port (WRR): output data (0-F)

	DIN			/ Disable interrupts (4040)
	SB0			/ Register bank 0 (4040)

	FIM	0P, 00H		/ R0=0, R1=0 (ROM and RAM chip 0)
	SRC	0P		/ Select ports
	FIM	1P, 00H		/ R2=0 (right digit), R3=0 (left digit)

MAIN,
	LDM	0		/ Address digit 0 (right)
	WMP
	LD	2		/ Output data for right digit
	WRR

	LDM	1		/ Address digit 1 (left)
	WMP
	LD	3		/ Output data for left digit
	WRR

	ISZ	2, MAIN		/ R2++, if no overflow, loop back
	INC	3		/ On overflow, R3++ (F -> 0 is automatic)
	JUN	MAIN
