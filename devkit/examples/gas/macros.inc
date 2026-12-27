; Write one character (a register or a number).  Changes AF, BC, DE and HL.
	.macro	conout char
	ld	e,\char
	ld	c,BDOS_CONOUT
	call	BDOS
	.endm
