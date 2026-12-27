; say_line: speak the zero-ended string at HL.  Changes AF, BC, DE and HL.

	.include "eureka.inc"
	.include "macros.inc"

	.global	say_line	; so that main.s can call it

	.text
say_line:
1:	ld	a,(hl)
	or	a
	jr	z,2f		; forward to the next "2:"
	push	hl
	conout	a
	pop	hl
	inc	hl
	jr	1b
2:	conout	13
	ret
