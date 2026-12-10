/ +----------------------------------------------------------------------------+
/ | CoreLAB v0.1 - Modular Processor Simulation Framework                      |
/ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                       |
/ | demoio4004.asm                                                             |
/ | Demo I/O handler for 4004 processor (BCD keypad -> R2 -> BCD display)      |
/ +----------------------------------------------------------------------------+

/ Hardware:
/ - 4001 #0 ($00): BCD button matrix (RDR)
/ - 4002 #0 ($00): BCD display       (WMP)

	ORG	$000
START:
	FIM	0P, $00		/ select ROM 0 and RAM 0
	SRC	0P

LOOP:
	RDR			/ read BCD keypad into A
	XCH	R2		/ store value in R2
	LD	R2		/ load value from R2 into A
	WMP			/ write A to BCD display
	JUN	LOOP		/ repeat
