; Shows what devkit/reference/ says about BDOS 17, 18, 30, 33, 34 and 105,
; BIOS sector translation and the "?" answer to yes-or-no.  Run by
; check_reference.py, which answers the question.

	.include "eureka.inc"
	.include "say.inc"

	ld	sp,stack
	call	eu_init
	bdos	BDOS_ERRMODE,0xFF

	; a search before the buffer is set: does 0080h change
	ld	a,0x5A
	ld	(0x81),a
	bdos	BDOS_FIRST,program
	say	"UNSET "
	ld	a,(0x81)
	call	hex
	bdos	BDOS_SETDMA,0x80
	bdos	BDOS_FIRST,program
	say	"SET "
	ld	a,(0x81)
	call	hex
	call	newline

	ld	de,fcb_a
	ld	c,BDOS_MAKE
	call	BDOS
	bdos	BDOS_CLOSE,fcb_a
	bdos	BDOS_MAKE,fcb_b
	bdos	BDOS_CLOSE,fcb_b

	; search with ? in the name
	say	"FIRST "
	bdos	BDOS_FIRST,pattern
	call	entry
	bdos	BDOS_NEXT,0
	call	entry
	bdos	BDOS_NEXT,0
	call	hex
	call	newline

	; read only: the top bit of the first extension letter
	ld	hl,fcb_a+9
	set	7,(hl)
	ld	de,fcb_a
	ld	c,BDOS_SETATTR
	call	BDOS
	call	keep
	say	"SETATTR "
	call	kept_hex
	ld	de,fcb_a
	ld	c,BDOS_DELETE
	call	BDOS
	push	hl
	call	keep
	say	"PROTECTED "
	call	kept_hex
	pop	hl
	ld	a,h
	call	keep
	call	kept_hex
	call	newline
	ld	hl,fcb_a+9
	res	7,(hl)
	bdos	BDOS_SETATTR,fcb_a

	; random records: write number 2, read it back, then one never written
	bdos	BDOS_OPEN,fcb_b
	bdos	BDOS_SETDMA,record
	ld	a,2
	ld	(fcb_b+33),a
	bdos	BDOS_RAND_WRITE,fcb_b
	call	keep
	say	"WRITE "
	call	kept_hex
	ld	hl,record
	ld	(hl),'?'
	bdos	BDOS_SETDMA,other
	bdos	BDOS_RAND_READ,fcb_b
	call	keep
	say	"READ "
	call	kept_hex
	ld	a,(other)
	call	out
	ld	a,' '
	call	out
	ld	a,100
	ld	(fcb_b+33),a
	bdos	BDOS_RAND_READ,fcb_b
	call	keep
	say	"HOLE "
	call	kept_hex
	bdos	BDOS_CLOSE,fcb_b
	bdos	BDOS_SETDMA,0x80
	call	newline

	bdos	BDOS_DELETE,fcb_a
	bdos	BDOS_DELETE,fcb_b

	; date and time
	ld	de,date
	ld	c,BDOS_TIME
	call	BDOS
	call	keep
	say	"DATE "
	ld	hl,(date)
	call	word
	ld	a,(date+2)
	call	hex
	ld	a,(date+3)
	call	hex
	call	kept_hex
	call	newline

	ld	bc,5
	ld	de,0
	call	eu_bios + 3*BIOS_SECTRAN
	push	hl
	say	"SECTRAN "
	pop	hl
	call	word
	ld	bc,2
	ld	de,table
	call	eu_bios + 3*BIOS_SECTRAN
	call	word
	call	newline

	ld	b,DEV_CONSOLE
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
	call	keep
	say	"ANSWER "
	call	kept_hex
	say	"DONE"
	call	newline
	jp	0

; A = the slot of the match: says it and the name in that entry
entry:	push	af
	call	hex
	pop	af
	add	a,a
	add	a,a
	add	a,a
	add	a,a
	add	a,a
	ld	e,a
	ld	d,0
	ld	hl,0x81
	add	hl,de
	ld	b,8
letters:
	ld	a,(hl)
	call	out
	inc	hl
	djnz	letters
	ld	a,' '
	jp	out

keep:	ld	(value),a
	ret
kept_hex:
	ld	a,(value)
	jp	hex

	.include "sayfn.inc"

fcb_a:	.byte	0
	.ascii	"MOREA   TMP"
	.space	24
fcb_b:	.byte	0
	.ascii	"MOREB   TMP"
	.space	24
pattern:
	.byte	0
	.ascii	"MORE?   TMP"
	.space	24
program:
	.byte	0
	.ascii	"T       COM"
	.space	24
table:	.byte	0x11,0x22,0x33,0x44
question:
	.asciz	"go on"
record:	.ascii	"R"
	.space	127
other:	.space	128
date:	.space	4
value:	.byte	0
	.space	256
stack:

	.include "eureka-bios.inc"
