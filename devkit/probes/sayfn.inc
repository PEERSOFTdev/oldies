; Routines of say.inc.  Include after the program's code.

print_inline:
	ex	(sp),hl
pl:	ld	a,(hl)
	inc	hl
	or	a
	jr	z,pe
	call	out
	jr	pl
pe:	ex	(sp),hl
	ret

; HL = string ending with 0
string:	ld	a,(hl)
	inc	hl
	or	a
	ret	z
	call	out
	jr	string

newline:
	ld	a,13
	jp	out

word:	push	hl
	ld	a,h
	call	digits
	pop	hl
	ld	a,l
hex:	call	digits
	ld	a,' '
	jp	out
digits:	push	af
	rrca
	rrca
	rrca
	rrca
	call	nibble
	pop	af
nibble:	and	0x0F
	add	a,0x90
	daa
	adc	a,0x40
	daa
out:	push	af
	push	hl
	push	de
	push	bc
	ld	e,a
	ld	c,2
	call	BDOS
	pop	bc
	pop	de
	pop	hl
	pop	af
	ret
