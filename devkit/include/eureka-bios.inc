; Calls into the BIOS that work on both models, for GNU as.
; Include eureka.inc first, and include this file after your own code (or jump
; over it): it contains instructions and data.
;
; The BIOS jump table sits at different addresses on the two models.  CP/M
; keeps the address of its second entry (warm boot) at 0001h, so the table is
; found from there at run time:
;	call	eu_init			; once, before anything below
;	ld	c,'A'
;	call	eu_conout
; eu_init changes A, BC, DE, HL and the flags.  The entries pass registers
; through to the BIOS and get back whatever it returns; assume it keeps none.

eu_init:
	xor	a
	ld	(eu_advanced),a
	; Advanced model: a program from disk runs with CBAR=F0h and BBR=40h
	in0	a,(PORT_CBAR)
	cp	0xF0
	jr	nz,eu_table
	in0	a,(PORT_BBR)
	cp	0x40
	jr	nz,eu_table
	ld	a,1
	ld	(eu_advanced),a
eu_table:
	ld	hl,(WBOOT_VECTOR)
	ld	de,-3			; back to the first entry
	add	hl,de
	ex	de,hl			; DE = address of entry 0
	ld	hl,eu_bios+1		; operand of the first JP
	ld	b,BIOS_ENTRIES
eu_fill:
	ld	(hl),e
	inc	hl
	ld	(hl),d
	inc	hl
	inc	hl			; skip the next JP opcode
	inc	de
	inc	de
	inc	de
	djnz	eu_fill
	ret

; B = a Standard device number (DEV_...) -> B = the number on this model.
; Changes A and the flags.
eu_device:
	ld	a,(eu_advanced)
	or	a
	ret	z
	ld	a,b
	cp	DEV_SCREEN
	ret	c
	inc	b
	ret

; HL = string ending with 0 -> said at once.  An English ROM also takes a byte
; with the top bit set as the end, so accented letters may cut the string there.
eu_say:
	ld	b,DEV_CONSOLE
	call	eu_device
	ld	c,CON_STR
	jp	eu_dev_control

; HL = question ending with 0 -> the system adds ", Yes or No?" in its own
; language and waits.  NZ: yes (only Y).  Z: any other key.  ? asks again.
; Changes A, BC, DE, HL.
eu_getyn:
	ld	(eu_question),hl
eu_ask:
	ld	hl,(eu_question)
	ld	b,DEV_CONSOLE
	call	eu_device
	ld	c,CON_STR_B	; buffered: said together with the system's words
	call	eu_dev_control
	ld	b,DEV_CONSOLE
	call	eu_device
	ld	c,CON_GETYN
	call	eu_dev_control
	jr	nc,eu_ask
	ret
eu_question:
	.word	0

eu_advanced:
	.byte	0

; One JP per BIOS entry, addresses filled in by eu_init
eu_bios:
	.rept	BIOS_ENTRIES
	jp	0
	.endr

.equ eu_wboot,		eu_bios + 3*BIOS_WBOOT
.equ eu_const,		eu_bios + 3*BIOS_CONST
.equ eu_conin,		eu_bios + 3*BIOS_CONIN
.equ eu_conout,		eu_bios + 3*BIOS_CONOUT
.equ eu_list,		eu_bios + 3*BIOS_LIST
.equ eu_dev_input,	eu_bios + 3*BIOS_DEV_INPUT
.equ eu_dev_output,	eu_bios + 3*BIOS_DEV_OUTPUT
.equ eu_dev_inst,	eu_bios + 3*BIOS_DEV_INST
.equ eu_dev_outst,	eu_bios + 3*BIOS_DEV_OUTST
.equ eu_dev_control,	eu_bios + 3*BIOS_DEV_CONTROL
