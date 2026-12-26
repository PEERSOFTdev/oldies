; Shows what devkit/reference/ says about the BIOS table, the model registers,
; speech output and the speech settings.  Run by check_reference.py.
	.include "eureka.inc"

	call	eu_init
	ld	hl,hello
	call	eu_say
	; "VEC aa bb cc dd": the word at 0001h, CBAR, BBR
	ld	hl,vec
	call	print
	ld	a,(WBOOT_VECTOR)
	call	hex
	ld	a,(WBOOT_VECTOR+1)
	call	hex
	in0	a,(PORT_CBAR)
	call	hex
	in0	a,(PORT_BBR)
	call	hex
	call	newline
	; "PARAM hh ll": settings from the speech device
	ld	b,DEV_SPEECH
	call	eu_device
	ld	c,SP_GET_PARAM
	call	eu_dev_control
	ld	(param),hl
	ld	hl,par
	call	print
	ld	a,(param+1)
	call	hex
	ld	a,(param)
	call	hex
	call	newline
	; a string with a letter that has the top bit set (Kamenicky z with caron)
	ld	hl,accented
	call	eu_say
	; one command at a time, so that each shows which byte it changes:
	; "VARS punct numbers C4D6 C4D7 C4D8 C4D9 C4DA C4DB"
	ld	hl,commands
next:	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	inc	hl
	ld	a,d
	or	e
	jr	z,stack
	push	hl
	push	de			; the command
	ex	de,hl
	call	print			; set
	call	read_variables
	pop	hl
	ld	de,defaults-commands_first
	add	hl,de
	call	print			; set back
	call	show_variables
	pop	hl
	jr	next

	; the system jump table, with the stack where the manual wants it
stack:	ld	(old_sp),sp
	ld	sp,0xCFA0
	ld	hl,by_string
	call	0xCFDF			; speak the string at HL
	ld	a,'Q'
	call	0xCFB2			; say one character
	ld	sp,(old_sp)
	call	newline

	; text without a carriage return must stay silent until one comes
	ld	hl,ready
	call	print
	ld	hl,hidden
	call	print
	call	eu_conin
	call	newline
	jp	0

read_variables:
	ld	hl,variables
	ld	de,values
	ld	b,8
copy:	push	bc
	ld	c,(hl)
	inc	hl
	ld	b,(hl)
	inc	hl
	ld	a,(bc)
	ld	(de),a
	inc	de
	pop	bc
	djnz	copy
	ret

show_variables:
	ld	hl,vars
	call	print
	ld	hl,values
	ld	b,8
show:	ld	a,(hl)
	call	hex
	inc	hl
	djnz	show
	jp	newline

print:	ld	a,(hl)
	or	a
	ret	z
	push	hl
	push	bc
	ld	c,a
	call	eu_conout
	pop	bc
	pop	hl
	inc	hl
	jr	print

newline:
	ld	c,13
	jp	eu_conout

hex:	push	hl
	push	bc
	push	af
	rrca
	rrca
	rrca
	rrca
	call	nibble
	pop	af
	call	nibble
	ld	c,' '
	call	eu_conout
	pop	bc
	pop	hl
	ret
nibble:	and	15
	add	a,0x90
	daa
	adc	a,0x40
	daa
	ld	c,a
	jp	eu_conout

hello:	.asciz	"said by console control"
vec:	.asciz	"VEC "
par:	.asciz	"PARAM "
vars:	.asciz	"VARS "
accented:
	.ascii	"ne"
	.byte	0x91
	.asciz	"li konec"
by_string:
	.asciz	"said by jump table"
; Each command and, at the same distance further on, the one that undoes it.
commands_first:
punct:	.asciz	"!%M3\r"
number:	.asciz	"!%N0\r"
count:	.asciz	"!%C1\r"
spell:	.asciz	"!%S1\r"
dashes:	.asciz	"!%D1\r"
group:	.asciz	"!%G1\r"
zero:	.asciz	"!%O1\r"
radio:	.asciz	"!%X1\r"
defaults:
	.asciz	"!%M0\r"
	.asciz	"!%N1\r"
	.asciz	"!%C0\r"
	.asciz	"!%S0\r"
	.asciz	"!%D0\r"
	.asciz	"!%G0\r"
	.asciz	"!%O0\r"
	.asciz	"!%X0\r"
commands:
	.word	punct, number, count, spell, dashes, group, zero, radio, 0
old_sp:	.word	0
ready:	.asciz	"READY\r"
hidden:	.asciz	"hidden words"
variables:
	.word	SV_PNTMOD, SV_NUMMOD
	.word	0xC4D6, 0xC4D7, 0xC4D8, 0xC4D9, 0xC4DA, 0xC4DB
values:	.space	8
param:	.word	0

	.include "eureka-bios.inc"
