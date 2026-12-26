; Says what the function keys give a program that leaves the system's function
; key tables alone, as started from Run Disk Program.  Every byte is said as
; "=XX".  Run by check_reference.py; ends on q.

	.include "eureka.inc"

	call	eu_init
	; the table itself, up to the 80h that ends it
	ld	c,'t'
	call	eu_conout
	ld	hl,(SV_FK_TABLE)
	ld	b,40
dump:	push	bc
	push	hl
	ld	c,' '
	call	eu_conout
	pop	hl
	ld	a,(hl)
	push	hl
	push	af
	rrca
	rrca
	rrca
	rrca
	call	nibble
	pop	af
	push	af
	call	nibble
	pop	af
	pop	hl
	pop	bc
	inc	hl
	cp	0x80
	jr	z,dumped
	djnz	dump
dumped:	ld	c,13
	call	eu_conout
	ld	hl,ready
	call	eu_say
next:	call	eu_conin
	cp	'q'
	jr	z,done
	push	af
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

	.include "eureka-bios.inc"
