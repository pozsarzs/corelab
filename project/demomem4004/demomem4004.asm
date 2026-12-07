/ +----------------------------------------------------------------------------+
/ | CoreLAB v0.1 - Modular Processor Simulation Framework                      |
/ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                       |
/ | demomem4004.asm                                                            |
/ | Demo memory handler for 4004 processor                                     |
/ +----------------------------------------------------------------------------+

/ RAM Chip 0 (BaseAddress = 0)

	CLB			/ A = 0, C = 0
	FIM	0P, 0		/ R0 = 0 (RAM register), R1 = 0 (character)
	LDM	12		/ 4 iterations (12 -> 13 -> 14 -> 15 -> 0)
	XCH	3		/ R3 = 12 (outer loop counter)

REGLP,
	/ R2 = R0 + 1 (register identifier: 1–4)
	LD	0		/ A = R0
	IAC			/ A = R0 + 1
	XCH	2		/ R2 = 1–4

	/ 1) Fill 16 data characters with the register identifier (1–4)
	LDM	0
	XCH	1		/ R1 = 0
CHRLP,
	SRC	0P		/ Send RAM address (chip 0, reg R0, char R1)
	LD	2		/ A = R2 (1–4)
	WRM			/ Write to RAM data cell
	ISZ	1, CHRLP	/ R1++, repeat 16 times (0–15)

	/ 2) Start of data block (char 0) = $A
	LDM	0
	XCH	1		/ R1 = 0
	SRC	0P		/ Chip 0, reg R0, char 0
	LDM	10		/ A = $A (start of data block)
	WRM			/ Char 0 = $A

	/ 3) End of data block (char 15) = $F (ADM test: 5 + $A = $F)
	LDM	5		/ A = 5
	CLC			/ C = 0
	ADM			/ A = 5 + RAM[char 0] ($A) = $F
	XCH	4		/ R4 = $F
	LDM	15
	XCH	1		/ R1 = 15
	SRC	0P		/ chip 0, reg R0, char 15
	LD	4		/ A = $F (end of data block)
	WRM			/ char 15 = $F

	/ 4) Status characters (0..3): $B, reg+1, reg+1, $E
	LDM	11		/ A = $B (start of status block)
	WR0			/ status 0 = $B
	LD	2		/ A = 1..4
	WR1			/ status 1 = 1..4
	RD1			/ read back from status 1 -> A
	WR2			/ status 2 = 1..4
	LDM	14		/ A = $E (end of status block)
	WR3			/ status 3 = $E

	/ Next RAM register
	INC	0		/ R0++ (0..3)
	ISZ	3, REGLP	/ R3++, if != 0, next register

HALT,
	JUN	HALT            / infinite loop at the end of execution
