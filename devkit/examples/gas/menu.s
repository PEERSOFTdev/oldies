; A menu read with the cursor keys, the assembly counterpart of
; ../tp/shop.pas.  Up and down choose, F8 or Enter confirms, Escape leaves.
;
; Build:  python3 devkit/tools/a4build.py gas devkit/examples/gas/menu.s \
;         --out OUT
; It works through eureka-bios.inc; the system variables are those of the
; Standard model.

	.include "eureka.inc"

	.equ ITEMS, 3

	call	eu_init
	call	take_keys
	ld	hl,title
	call	eu_say
loop:
	call	eu_conin	; read first, speak afterwards
	cp	K_UP
	jr	z,up
	cp	K_DOWN
	jr	z,down
	cp	K_F8		; what braille users press for Enter
	jr	z,choose
	cp	13
	jr	z,choose
	cp	27
	jr	nz,loop
	call	give_keys_back
	ld	c,0		; the expected end: the system says ahoj
	call	BDOS

up:	ld	a,(current)
	or	a
	jr	z,edge
	dec	a
	jr	moved
down:	ld	a,(current)
	cp	ITEMS - 1
	jr	z,edge
	inc	a
moved:	ld	(current),a
say_current:
	call	item		; HL = its name
	call	eu_say
	jr	loop
edge:	ld	hl,tone
	call	eu_say
	jr	say_current

choose:	ld	a,(SV_CANCEL_FLAG)
	ld	(old_cancel),a
	xor	a		; let a "no" be followed by "Command cancelled"
	ld	(SV_CANCEL_FLAG),a
	ld	hl,order
	call	eu_getyn	; the system's own yes or no
	ld	a,(old_cancel)	; loads leave the answer in Z
	ld	(SV_CANCEL_FLAG),a
	jr	z,say_current
	ld	hl,ordered
	call	eu_say
	jr	say_current

; HL = address of the current item's name
item:	ld	a,(current)
	add	a,a
	ld	e,a
	ld	d,0
	ld	hl,names
	add	hl,de
	ld	a,(hl)
	inc	hl
	ld	h,(hl)
	ld	l,a
	ret

take_keys:
	ld	hl,(SV_FK_TABLE)
	ld	(old_table),hl
	ld	hl,(SV_FK_ECHO)
	ld	(old_echo),hl
	ld	hl,(SV_WHERE)
	ld	(old_where),hl
	ld	a,(SV_NOBROWSE)
	ld	(old_browse),a
	ld	hl,0		; function keys give codes, silently
	ld	(SV_FK_TABLE),hl
	ld	(SV_FK_ECHO),hl
	ld	hl,title	; said for space with dot 4
	ld	(SV_WHERE),hl
	ld	a,0xFF		; up and down come to us
	ld	(SV_NOBROWSE),a
	ret

give_keys_back:
	ld	hl,(old_table)
	ld	(SV_FK_TABLE),hl
	ld	hl,(old_echo)
	ld	(SV_FK_ECHO),hl
	ld	hl,(old_where)
	ld	(SV_WHERE),hl
	ld	a,(old_browse)
	ld	(SV_NOBROWSE),a
	ret

	.include "eureka-bios.inc"	; code: keep it out of the way

	.data
title:	.asciz	"Drinks menu."
order:	.asciz	"Order this drink"
ordered:
	.asciz	"Ordered."
tone:	.asciz	"!%t300/100*1"
names:	.word	tea, coffee, water
tea:	.asciz	"Tea."
coffee:	.asciz	"Coffee."
water:	.asciz	"Water."
current:
	.byte	0
old_table:
	.word	0
old_echo:
	.word	0
old_where:
	.word	0
old_cancel:
	.byte	0
old_browse:
	.byte	0
