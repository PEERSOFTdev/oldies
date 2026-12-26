; Says every byte the BIOS console input returns, as "=XX", for the key list
; in devkit/reference/keyboard.md.  Run by check_reference.py, which presses
; the keys.  Ends on "q" from the PC keyboard or from the dots.

	.include "eureka.inc"

	call	eu_init
	ld	a,0xFF
	ld	(0xC62A),a		; cursor keys must not start browsing
	ld	hl,0
	ld	(SV_FK_TABLE),hl	; plain codes
	ld	(SV_FK_ECHO),hl
	ld	(SV_QHELP_PTR),hl
	ld	hl,where
	ld	(SV_WHERE),hl
	ld	hl,ready
	call	eu_say
next:	call	eu_conin
	cp	'q'
	jr	z,done
	cp	'w'
	jr	nz,code
	ld	a,2
	ld	(0xC836),a		; echo whole words from here on
	jr	next
code:	push	af
	ld	c,'='
	call	eu_conout
	pop	af
	push	af
	rrca
	rrca
	rrca
	rrca
	call	nibble
	pop	af
	call	nibble
	ld	c,13
	call	eu_conout
	jr	next
done:	jp	0

nibble:	and	15
	add	a,0x90
	daa
	adc	a,0x40
	daa
	ld	c,a
	jp	eu_conout

ready:	.asciz	"ready\r"
where:	.asciz	"you are in the probe"

	.include "eureka-bios.inc"
