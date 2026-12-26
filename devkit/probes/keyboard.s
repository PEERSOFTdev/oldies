; Shows what devkit/reference/ says about key codes, function key tables,
; Where-Am-I and the yes-or-no question.  Run by check_reference.py, which
; presses the keys.  Each code read is said as "=XX".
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
	call	show_keys		; until q
	; own strings, in the format of a localised ROM
	ld	hl,fktable
	ld	(SV_FK_TABLE),hl
	ld	hl,qhelp
	ld	(SV_QHELP_PTR),hl
	ld	hl,fkecho
	ld	(SV_FK_ECHO),hl
	ld	hl,again
	call	eu_say
	call	show_keys
	call	ask
	call	ask
	jp	0

show_keys:
	call	eu_conin
	cp	'q'
	ret	z
	call	code
	jr	show_keys

; the control adds only ", Yes or No?", so the question is buffered first
ask:	ld	b,DEV_CONSOLE
	call	eu_device
	ld	c,CON_STR_B
	ld	hl,question
	call	eu_dev_control
	ld	b,DEV_CONSOLE
	call	eu_device
	ld	c,CON_GETYN
	call	eu_dev_control
	push	af
	pop	hl
	ld	a,l
	and	0x41			; zero and carry
	; fall through

; A -> said as "=XX"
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
	jp	eu_conout
nibble:	and	15
	add	a,0x90
	daa
	adc	a,0x40
	daa
	ld	c,a
	jp	eu_conout

ready:	.asciz	"ready"
again:	.asciz	"again"
question:
	.asciz	"go on"
where:	.asciz	"you are in the probe"
fktable:
	.asciz	"ab"			; F1
	.byte	0			; F2
	.asciz	"cd"			; F3
	.byte	0x80			; end
qhelp:	.asciz	"help for key one"
	.byte	0x80
fkecho:	.asciz	"echo of key one"
	.byte	0x80

	.include "eureka-bios.inc"
