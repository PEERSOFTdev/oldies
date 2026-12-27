; Says a greeting and counts to three.  devkit/toolchains/gnu-as.md explains it.
; Build:  python3 devkit/tools/a4build.py gas devkit/examples/gas/main.s
;         devkit/examples/gas/say.s --out OUT
; This file comes first on the command line, so the program starts here.

	.include "eureka.inc"
	.include "macros.inc"

	.equ CZECH, 0		; 1 for a Czech voice

	ld	hl,greeting
	call	say_line	; say.s

	ld	a,'1'
	ld	(digit),a	; .bss is not cleared: set it before use
	ld	b,3
1:	push	bc		; a BDOS call keeps no registers
	ld	a,(digit)
	conout	a
	conout	13		; the CR makes it speak
	ld	hl,digit
	inc	(hl)
	pop	bc
	djnz	1b		; back to the nearest "1:"
	ld	c,0		; BDOS 0: end, and the system says goodbye
	call	BDOS

	.data
greeting:
	.if CZECH
	.asciz	"Ahoj z Eureky."
	.else
	.asciz	"Hello from the Eureka."
	.endif

	.bss
digit:	.space	1
