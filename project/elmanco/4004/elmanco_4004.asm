/ +----------------------------------------------------------------------------+
/ | CoreLAB v0.1 - Modular Processor Simulation Framework                      |
/ | Copyright (C) 2026 Pozsar Zsolt <pozsarzs@gmail.com>                       |
/ | elmanco_4004.asm                                                           |
/ | El Manco - assembly for 4004 processor                                     |
/ +----------------------------------------------------------------------------+

/ Hardware:
/ - 4001 #0 ($00): Buttons0 (RDR) - bit 0: Start, bit 3: Exit
/ - 4001 #1 ($10): Buttons1 (RDR) - bit 0..3: Stop reels 0..3
/ - 4002 #0 ($00): LEDs0    (WMP) - yellow status LEDs
/ - 4002 #1 ($40): LEDs1    (WMP) - green reel LEDs
/ - 4002 #2 ($80): Display  (WMP) - addr 0: BCD data
/ - 4002 #3 ($C0): Display  (WMP) - addr 1: digit select (0..3)

	ORG	$000
START,
	LDM	1		/ DISPLY = 1, 2, 3, 4
	XCH	R4
	LDM	2
	XCH	R5
	LDM	3
	XCH	R6
	LDM	4
	XCH	R7

	LDM	1		/ REELS = 1, 1, 1, 1 (stopped)
	XCH	R8
	LDM	1
	XCH	R9
	LDM	1
	XCH	R10
	LDM	1
	XCH	R11

	LDM	0		/ MACHIN = 0 (wait)
	XCH	R12

	JMS	LEDPRC		/ initialize LEDs

M_LOOP,
	JMS	DSPPRC		/ display handler
	JMS	BTNPRC		/ button handler

	LDM	2		/ MACHIN == 2 (RUN)?
	CLC
	SUB	R12
	JNZ	M_SKIP

	LD	R8		/ reel 0 spinning?
	JNZ	M_R1
	INC	R4
M_R1,
	LD	R9		/ reel 1 spinning?
	JNZ	M_R2
	INC	R5
M_R2,
	LD	R10		/ reel 2 spinning?
	JNZ	M_R3
	INC	R6
M_R3,
	LD	R11		/ reel 3 spinning?
	JNZ	M_SKIP
	INC	R7

M_SKIP,
	LDM	5		/ MACHIN == 5 (EXIT)?
	CLC
	SUB	R12
	JZ	EXIT
	JUN	M_LOOP

EXIT,
	JUN	EXIT            / infinite loop at the end of execution

/ ---- DISPLAY HANDLER SUBROUTINE ----
DSPPRC,
	FIM	0P, $C0		/ select digit 3 (RAM 3)
	SRC	0P
	LDM	3
	WMP
	FIM	0P, $80		/ write digit 3 (RAM 2)
	SRC	0P
	LD	R7
	WMP

	FIM	0P, $C0		/ select digit 2
	SRC	0P
	LDM	2
	WMP
	FIM	0P, $80		/ write digit 2
	SRC	0P
	LD	R6
	WMP

	FIM	0P, $C0		/ select digit 1
	SRC	0P
	LDM	1
	WMP
	FIM	0P, $80		/ write digit 1
	SRC	0P
	LD	R5
	WMP

	FIM	0P, $C0		/ select digit 0
	SRC	0P
	LDM	0
	WMP
	FIM	0P, $80		/ write digit 0
	SRC	0P
	LD	R4
	WMP

	BBL	0

/ ---- LED HANDLER SUBROUTINE ----
LEDPRC,
	LDM	2		/ LEDs0 (status), MACHIN == 2 (RUN)?
	CLC
	SUB	R12
	JNZ	L_WIN
	LDM	6		/ 0110b
	JUN	L_OUT0
L_WIN,
	LDM	3		/ MACHIN == 3 (WIN)?
	CLC
	SUB	R12
	JNZ	L_ZERO
	LDM	15		/ 1111b
	JUN	L_OUT0
L_ZERO,
	LDM	0		/ 0000b
L_OUT0,
	FIM	0P, $00		/ write LEDs0 to RAM 0
	SRC	0P
	WMP

	CLB			/ LEDs1 (reels)
	XCH	R13

	LD	R11		/ reel #3 spinning?
	JNZ	L_R2
	LDM	8
	CLC
	ADD	R13
	XCH	R13
L_R2,
	LD	R10		/ reel #2 spinning?
	JNZ	L_R3
	LDM	4
	CLC
	ADD	R13
	XCH	R13
L_R3,
	LD	R9		/ reel #1 spinning?
	JNZ	L_R4
	LDM	2
	CLC
	ADD	R13
	XCH	R13
L_R4,
	LD	R8		/ reel #0 spinning?
	JNZ	L_OUT1
	LDM	1
	CLC
	ADD	R13
	XCH	R13
L_OUT1,
	FIM	0P, $40		/ write LEDs1 to RAM 1
	SRC	0P
	LD	R13
	WMP

	BBL	0

/ ---- BUTTON HANDLER SUBROUTINE ----
	ORG	$100
BTNPRC,
	FIM	0P, $00		/ read Buttons0 from ROM 0
	SRC	0P
	RDR
	XCH	R2

	FIM	0P, $10		/ read Buttons1 from ROM 1
	SRC	0P
	RDR
	XCH	R3

B_B0,				/ Buttons0 bit 0, start machine
	LD	R2
	RAR
	JNC	B_B3

	LDM	0		/ unlock all reels (0 = spinning)
	XCH	R8
	LDM	0
	XCH	R9
	LDM	0
	XCH	R10
	LDM	0
	XCH	R11

	LDM	2		/ MACHIN = 2 (RUN)
	XCH	R12
	JUN	B_RET

B_B3,				/ Buttons0 bit 3, exit machine
	LD	R2
	RAL
	JNC	B_CHKR
	LDM	5		/ MACHIN = 5 (EXIT)
	XCH	R12
	JUN	B_RET

B_CHKR,
	LDM	2		/ is machine running?
	CLC
	SUB	R12
	JNZ	B_RET

B_R0,				/ Buttons1 bit 0, stop reel #0
	LD	R3
	RAR
	JNC	B_R1
	LDM	1
	XCH	R8
	JUN	B_REEL

B_R1,				/ Buttons1 bit 1, stop reel #1
	LD	R3
	RAR
	RAR
	JNC	B_R2
	LDM	1
	XCH	R9
	JUN	B_REEL

B_R2,				/ Buttons1 bit 2, stop reel #2
	LD	R3
	RAL
	RAL
	JNC	B_R3
	LDM	1
	XCH	R10
	JUN	B_REEL

B_R3,				/ Buttons1 bit 3, stop reel #3
	LD	R3
	RAL
	JNC	B_RET
	LDM	1
	XCH	R11
	JUN	B_REEL

B_REEL,				/ check if all 4 reels are stopped
	CLB
	ADD	R8
	ADD	R9
	ADD	R10
	ADD	R11
	XCH	R13
	LDM	4
	CLC
	SUB	R13
	JNZ	B_RET

	LD	R4		/ compare all digits with digit 0
	CLC
	SUB	R5
	JNZ	B_LOSE
	LD	R4
	CLC
	SUB	R6
	JNZ	B_LOSE
	LD	R4
	CLC
	SUB	R7
	JNZ	B_LOSE

	LDM	3		/ MACHIN = 3 (WIN)
	XCH	R12
	JUN	B_RET

B_LOSE,
	LDM	4		/ MACHIN = 4 (LOSE)
	XCH	R12

B_RET,
	JMS	LEDPRC		/ refresh LEDs
	BBL	0
