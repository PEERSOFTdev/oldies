; radky: says how many lines a text file has.
;
; Use:    RADKY NAME.TXT   from a command processor, or run it and give the
;         name when asked.
; Build:  python3 devkit/tools/a4build.py gas devkit/examples/gas/radky.s
;         --out OUT
;
; A line ends with CR, CR LF or LF.  A last line without an end counts too.
; The text ends at the first Ctrl-Z.  The soft breaks of the editor (18h) and
; of the word processor (8Dh) are not line ends.
;
; It shows FILEIO, a command line, the line editor and the system's own
; "Please wait" and "Command cancelled".  It speaks Czech; the build turns the
; strings into the Eureka's code.

	.include "eureka.inc"

	.equ CR, 13
	.equ LF, 10
	.equ CTRL_Z, 0x1a
	.equ ESCAPE, 0x1b
	.equ TAIL_MAX, 127		; a command line holds no more, so
					; nothing is cut before CHECKFN
	.equ CHUNK, 1024		; bytes read from the disk at once
	.equ DIGITS, 7			; a disk holds under a million lines
	.equ SLOW_SIZE, 0x4000		; from this size on, ask to wait

	call	get_argument		; before anything can overwrite 0080h
	call	eu_init
	ld	de,msg_title
	call	print
	ld	a,(name)
	or	a
	call	z,ask_name

	call	fio_INIT		; also makes disk errors come back to us
	ld	de,name
	xor	a
	call	fio_CHECKFN		; HL = the name in capitals, cut to
					; 8 and 3 characters, without drive
	or	a
	ld	de,msg_bad_name
	jp	nz,fail
	ld	(file_name),hl
	ex	de,hl
	call	fio_EXIST		; asked first: open would speak on its own
	cp	1
	ld	de,msg_not_found
	jp	nz,fail
	ld	de,(file_name)
	ld	a,O_RDONLY
	call	fio_OPEN
	cp	0xff
	ld	de,msg_no_open
	jp	z,fail
	ld	(handle),a

	ld	a,(handle)
	call	fio_SIZE		; HL:DE = bytes
	ld	a,h
	or	l
	jr	nz,1f
	ld	a,d
	cp	SLOW_SIZE / 256
	jr	c,2f
1:	ld	b,DEV_CONSOLE
	call	eu_device
	ld	c,CON_WAIT		; "Please wait" in the ROM's language
	call	eu_dev_control
2:	call	count_lines
	ld	a,(handle)
	call	fio_CLOSE
	call	say_count
	ld	c,0			; the expected end: the system says ahoj
	jp	BDOS

; DE = message: says it and leaves silently, as after any error.
fail:	call	print
	ld	a,1
	jp	0

; DE = string ending with '$'.  Changes what BDOS changes.
print:	ld	c,BDOS_PRINT
	jp	BDOS

; Copies the first word of the command tail into name, empty if there is none.
; Changes A, B, DE, HL.
get_argument:
	ld	hl,0x0080
	ld	a,(hl)			; length of the tail
	ld	b,a
	inc	hl
	ld	de,name
	or	a
	jr	z,4f
1:	ld	a,(hl)			; skip spaces
	cp	' '
	jr	nz,2f
	inc	hl
	djnz	1b
	jr	4f
2:	ld	a,(hl)
	cp	' '
	jr	z,4f
	ld	(de),a
	inc	hl
	inc	de
	djnz	2b
4:	xor	a
	ld	(de),a
	ret

; Asks for the name and puts it into name.  An empty line or Escape cancels:
; the program ends here.  Changes everything.
ask_name:
	ld	de,msg_ask
	call	print
	ld	a,TAIL_MAX
	ld	(line),a
	ld	de,line
	ld	c,BDOS_READLINE
	call	BDOS
	ld	de,msg_newline
	call	print
	ld	a,(line + 1)		; length typed
	or	a
	jr	z,cancel
	ld	c,a
	ld	a,(line + 2)		; Escape makes the line just 1Bh
	cp	ESCAPE
	jr	z,cancel
	ld	b,0
	ld	hl,line + 2
	ld	de,name
	ldir
	xor	a
	ld	(de),a
	ret
cancel:	ld	b,DEV_CONSOLE
	call	eu_device
	ld	c,CON_CANCEL		; "Command cancelled" in the ROM's language
	call	eu_dev_control
	ld	c,0
	jp	BDOS

; Counts the lines of the open file into count.  Leaves the program on a read
; error.  Changes everything.
count_lines:
	ld	hl,count		; .bss is not cleared
	ld	b,DIGITS
1:	ld	(hl),'0'
	inc	hl
	djnz	1b
	xor	a
	ld	(after_cr),a
	ld	(open_line),a
next_chunk:
	ld	a,(handle)
	ld	de,buffer
	ld	bc,CHUNK
	call	fio_READ		; HL = bytes read, 0 at the end
	cp	0xff
	ld	de,msg_read
	jp	z,fail
	ld	a,h
	or	l
	jr	z,end_of_text
	ld	b,h
	ld	c,l
	ld	hl,buffer
next_byte:
	ld	a,(hl)
	cp	CTRL_Z
	jr	z,end_of_text
	cp	CR
	jr	z,got_cr
	cp	LF
	jr	z,got_lf
	ld	a,1
	ld	(open_line),a
	xor	a
	ld	(after_cr),a
	jr	step
got_cr:	call	add_line
	ld	a,1
	ld	(after_cr),a
	jr	step
got_lf:	ld	a,(after_cr)		; the LF of CR LF is already counted
	or	a
	call	z,add_line
	xor	a
	ld	(after_cr),a
step:	inc	hl
	dec	bc
	ld	a,b
	or	c
	jr	nz,next_byte
	jr	next_chunk
end_of_text:
	ld	a,(open_line)
	or	a
	ret	z
	jp	add_line

; Adds one to the decimal digits in count and closes the open line.
; Changes A and DE.
add_line:
	xor	a
	ld	(open_line),a
	ld	de,count + DIGITS - 1
1:	ld	a,(de)
	inc	a
	ld	(de),a
	cp	'9' + 1
	ret	c
	ld	a,'0'
	ld	(de),a
	dec	de
	jr	1b

; Says count without its leading zeros.  Changes everything.
say_count:
	ld	de,msg_count
	call	print
	ld	de,count
	ld	b,DIGITS - 1		; the last digit is always said
1:	ld	a,(de)
	cp	'0'
	jr	nz,2f
	inc	de
	djnz	1b
2:	call	print			; count is followed by CR LF '$'
	ret

	fileio	INIT, EXIST, OPEN, READ, CLOSE, CHECKFN, SIZE

	.include "eureka-bios.inc"

	.data
msg_title:	.ascii	"Počítání řádků.\r\n$"
msg_ask:	.ascii	"Jméno souboru?\r\n$"
msg_newline:	.ascii	"\r\n$"
msg_bad_name:	.ascii	"Chybné jméno souboru.\r\n$"
msg_not_found:	.ascii	"Soubor nenalezen.\r\n$"
msg_no_open:	.ascii	"Soubor nelze otevřít.\r\n$"
msg_read:	.ascii	"Chyba při čtení souboru.\r\n$"
msg_count:	.ascii	"Počet řádků: $"
count:		.space	DIGITS
		.ascii	"\r\n$"

	.bss
name:		.space	TAIL_MAX + 1
line:		.space	TAIL_MAX + 2
file_name:	.space	2
handle:		.space	1
after_cr:	.space	1
open_line:	.space	1
buffer:		.space	CHUNK
