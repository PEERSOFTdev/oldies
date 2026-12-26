; Output helpers for the probes.  Every probe line is "NAME values", spoken at
; the CR, and check_reference.py compares what was said.

FILEIO	= 0x0008
ERRNO	= 0xCAA5		; Standard model

	.macro	bdos fn, arg
	ld	de,\arg
	ld	c,\fn
	call	BDOS
	.endm

	.macro	say text
	call	print_inline
	.asciz	"\text"
	.endm

; FILEIO takes its arguments in the main registers and the number in A after
; the exchange.
	.macro	fio number
	ex	af,af'
	ld	a,\number
	exx
	call	FILEIO
	.endm
