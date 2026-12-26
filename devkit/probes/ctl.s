; Shows what devkit/reference/ says about speech controls 4 and 5, console
; controls 7, 8, 10 and 11, and the codes of BDOS 1 and 6.  Run by
; check_reference.py, which presses the keys.

	.include "eureka.inc"
	.include "say.inc"

	.macro	control device, function
	ld	b,\device
	call	eu_device
	ld	c,\function
	call	eu_dev_control
	.endm

	ld	sp,stack
	call	eu_init
	ld	a,0xFF
	ld	(0xC62A),a		; cursor keys must not start browsing
	ld	hl,0
	ld	(SV_FK_TABLE),hl
	ld	(SV_FK_ECHO),hl

	; read, set punctuation to 2, read, put back, read
	control	DEV_SPEECH, SP_GET_PARAM
	ld	(saved),hl
	ld	de,0x0006		; punctuation 2 and its enable bit
	control	DEV_SPEECH, SP_SET_PARAM
	control	DEV_SPEECH, SP_GET_PARAM
	ld	(changed),hl
	ld	de,(saved)
	control	DEV_SPEECH, SP_SET_PARAM
	control	DEV_SPEECH, SP_GET_PARAM
	push	hl
	say	"PARAM "
	ld	hl,(saved)
	call	word
	ld	hl,(changed)
	call	word
	pop	hl
	call	word
	call	newline

	; nothing typed yet
	control	DEV_CONSOLE, CON_KEYHIT
	or	a
	call	flag
	say	"IDLE "
	call	kept_hex
	say	"ready"
	call	newline

waiting:
	control	DEV_CONSOLE, CON_KEYHIT
	or	a
	jr	z,waiting
	call	flag
	control	DEV_CONSOLE, CON_GETKEY	; before anything is said
	push	af
	say	"HIT "
	call	kept_hex
	pop	af
	call	keep
	say	"KEY "
	call	kept_hex
	call	newline
	control	DEV_CONSOLE, CON_GETUKEY
	call	keep
	say	"UPPER "
	call	kept_hex
	call	newline
	ld	de,where
	control	DEV_CONSOLE, CON_GETCKEY_WHERE
	call	keep
	say	"AFTER "
	call	kept_hex
	call	newline

	bdos	BDOS_CONIN,0
	call	keep
	say	"ONE "
	call	kept_hex
	call	newline
polling:
	bdos	BDOS_DIRECTIO,0xFF
	or	a
	jr	z,polling
	call	keep
	say	"SIX "
	call	kept_hex
	say	"DONE"
	call	newline
	jp	0

flag:	ld	a,0
	jr	z,keep
	inc	a
keep:	ld	(value),a
	ret
kept_hex:
	ld	a,(value)
	jp	hex

	.include "sayfn.inc"

where:	.asciz	"here in the probe"
saved:	.word	0
changed:
	.word	0
value:	.byte	0
	.space	256
stack:

	.include "eureka-bios.inc"
