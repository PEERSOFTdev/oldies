; Shows what devkit/reference/ says about program start, BDOS, FILEIO and the
; system jump table.  Run by check_reference.py from Run Disk Program.
; Every line it says is "NAME values"; the files it makes are removed again.

	.include "eureka.inc"

FILEIO	= 0x0008
ERRNO	= 0xCAA5		; Standard model
RAM_READ = 0xCFA3
RAM_WRITE = 0xCFA6
TEST_CELL = 0xD000		; telephone directory, restored afterwards

	.macro	bdos fn, arg
	ld	de,\arg
	ld	c,\fn
	call	BDOS
	.endm

	.macro	say text
	call	print_inline
	.asciz	"\text"
	.endm

	.macro	fio number
	ex	af,af'
	ld	a,\number
	exx
	call	FILEIO
	.endm

	ld	(entry_sp),sp
	ld	sp,stack

	say	"SP "
	ld	hl,(entry_sp)
	call	word
	say	"RET "
	ld	hl,(entry_sp)
	ld	e,(hl)
	inc	hl
	ld	d,(hl)
	ex	de,hl
	call	word
	say	"TOP "
	ld	hl,(BDOS+1)
	call	word
	call	newline

	; command tail and the first default FCB, before anything overwrites them
	say	"TAIL "
	ld	a,(0x80)
	call	hex
	ld	hl,0x81
	ld	a,(0x80)
	ld	b,a
	or	a
	call	nz,chars
	say	" FCB "
	ld	hl,0x5D
	ld	b,11
	call	chars
	call	newline

	ld	c,12
	call	BDOS
	push	hl
	say	"VERSION "
	pop	hl
	call	word
	bdos	32,0x00FF
	push	af
	say	"USER "
	pop	af
	call	hex
	call	newline

	; accented letter through three console calls
	bdos	9,dollar
	ld	hl,by_two
two:	ld	a,(hl)
	or	a
	jr	z,six
	push	hl
	ld	e,a
	ld	c,2
	call	BDOS
	pop	hl
	inc	hl
	jr	two
six:	ld	hl,by_six
sixl:	ld	a,(hl)
	or	a
	jr	z,files
	push	hl
	ld	e,a
	ld	c,6
	call	BDOS
	pop	hl
	inc	hl
	jr	sixl

files:	bdos	45,0x00FF	; errors come back to the program
	bdos	26,buffer
	bdos	15,fcb		; no such file yet
	push	hl
	say	"MISSING "
	pop	hl
	call	word
	; drive 16 does not exist: under mode 0 this would end the program
	bdos	14,0x0010
	push	af
	say	"BADDRIVE "
	pop	af
	call	hex
	call	newline

	call	clear_fcb
	bdos	22,fcb
	push	af
	say	"MAKE "
	pop	af
	call	hex
	ld	hl,record
	ld	de,buffer
	ld	bc,12
	ldir
	bdos	21,fcb
	push	af
	say	"WRITE "
	pop	af
	call	hex
	bdos	16,fcb
	push	af
	say	"CLOSE "
	pop	af
	call	hex
	call	newline

	call	clear_fcb
	ld	hl,0
	ld	(buffer),hl
	bdos	15,fcb
	push	af
	say	"OPEN "
	pop	af
	call	hex
	bdos	20,fcb
	push	af
	say	"READ "
	pop	af
	call	hex
	ld	hl,buffer
	ld	b,12
	call	chars
	bdos	20,fcb
	push	hl
	push	af
	say	" END "
	pop	af
	call	hex
	pop	hl
	call	word
	call	newline

	bdos	35,fcb
	say	"SIZE "
	ld	a,(fcb+33)
	call	hex
	ld	a,(fcb+34)
	call	hex
	bdos	23,renaming
	push	af
	say	"RENAME "
	pop	af
	call	hex
	bdos	19,newname
	push	af
	say	"DELETE "
	pop	af
	call	hex
	bdos	19,newname
	push	af
	say	"AGAIN "
	pop	af
	call	hex
	call	newline

	ld	c,27
	call	BDOS
	ld	b,50
	ld	de,0		; free blocks
free:	ld	a,(hl)
	ld	c,8
bit:	rlca
	jr	c,used
	inc	de
used:	dec	c
	jr	nz,bit
	inc	hl
	djnz	free
	push	de
	say	"FREE "
	pop	hl
	call	word
	bdos	105,date
	push	af
	say	"DATE "
	ld	hl,(date)
	call	word
	ld	a,(date+2)
	call	hex
	ld	a,(date+3)
	call	hex
	pop	af
	call	hex
	call	newline

	; FILEIO
	fio	0		; fio$init, once
	ld	de,fio_name
	fio	11		; creat
	ld	(fd),a
	push	af
	say	"CREAT "
	pop	af
	call	hex
	ld	a,(fd)
	ld	de,hello
	ld	bc,5
	fio	14		; write
	push	hl
	push	af
	say	"PUT "
	pop	af
	call	hex
	pop	hl
	call	word
	ld	a,(fd)
	fio	10		; close
	push	af
	say	"SHUT "
	pop	af
	call	hex
	call	newline

	ld	de,fio_name
	ld	a,1		; read only
	fio	12		; open
	ld	(fd),a
	ld	a,(fd)
	fio	5		; fsize
	push	de
	push	hl
	say	"LENGTH "
	pop	hl
	call	word
	pop	hl
	call	word
	ld	a,(fd)
	ld	de,buffer
	ld	bc,100
	fio	13		; read
	ld	(count),hl
	say	"GOT "
	ld	hl,(count)
	call	word
	ld	hl,buffer
	ld	b,5
	call	chars
	ld	a,(fd)
	ld	hl,0		; offset in HL (high) and DE (low)
	ld	de,1
	ld	c,0
	fio	9		; lseek from the start
	ld	a,(fd)
	ld	de,buffer
	ld	bc,3
	fio	13
	say	" SEEK "
	ld	hl,buffer
	ld	b,3
	call	chars
	ld	a,(fd)
	fio	10
	call	newline

	ld	de,fio_name
	ld	hl,fio_new
	fio	3		; rename
	push	af
	say	"MOVE "
	pop	af
	call	hex
	ld	de,fio_new
	fio	2		; fexist
	push	af
	say	"THERE "
	pop	af
	call	hex
	ld	de,fio_new
	fio	4		; unlink
	push	af
	say	"GONE "
	pop	af
	call	hex
	ld	de,fio_new
	fio	2		; fexist on the missing file: should stay silent
	push	af
	say	"ABSENT "
	pop	af
	call	hex
	ld	de,fio_new
	ld	a,1
	fio	12
	push	af
	say	"NOFILE "
	pop	af
	call	hex
	ld	a,(ERRNO)
	call	hex
	call	newline

	; the system jump table: read and write RAM above C000h
	ld	sp,0xCFA0
	ld	hl,TEST_CELL
	call	RAM_READ
	ld	(saved),a
	ld	hl,TEST_CELL
	ld	a,0x5A
	call	RAM_WRITE
	ld	hl,TEST_CELL
	call	RAM_READ
	ld	(got),a
	ld	hl,TEST_CELL
	ld	a,(saved)
	call	RAM_WRITE
	ld	sp,stack
	say	"BANKED "
	ld	a,(got)
	call	hex
	call	newline

	; the same cell by remapping the top 12K: CBR = BBR, then put CBR back
	in0	a,(PORT_CBR)
	ld	(map),a
	in0	a,(PORT_BBR)
	out0	(PORT_CBR),a
	ld	hl,TEST_CELL
	ld	b,(hl)
	ld	(hl),0x5B
	ld	a,(map)
	out0	(PORT_CBR),a
	ld	a,b
	ld	(saved),a
	ld	sp,0xCFA0
	ld	hl,TEST_CELL
	call	RAM_READ
	ld	(got),a
	ld	hl,TEST_CELL
	ld	a,(saved)
	call	RAM_WRITE
	ld	sp,stack
	say	"REMAP "
	ld	a,(got)
	call	hex
	call	newline
	say	"DONE"
	call	newline
	; end with RET on the stack the program was given
	ld	sp,(entry_sp)
	ret

; FCB with a fresh position: drive and name kept, the rest zeroed
clear_fcb:
	ld	hl,fcb+12
	ld	de,fcb+13
	ld	bc,23
	ld	(hl),0
	ldir
	ret

chars:	ld	a,(hl)		; B characters from HL
	push	hl
	push	bc
	ld	e,a
	ld	c,2
	call	BDOS
	pop	bc
	pop	hl
	inc	hl
	djnz	chars
	ret

out:	push	hl
	push	de
	push	bc
	ld	e,a
	ld	c,2
	call	BDOS
	pop	bc
	pop	de
	pop	hl
	ret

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

newline:
	ld	a,13
	jp	out

word:	ld	a,h
	call	digits
	ld	a,l
	jr	hex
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
	jp	out

dollar:	.ascii	"NINE ne"
	.byte	0x91
	.ascii	"li\r$"
by_two:	.ascii	"TWO ne"
	.byte	0x91
	.asciz	"li\r"
by_six:	.ascii	"SIX ne"
	.byte	0x91
	.asciz	"li\r"
record:	.ascii	"first record"
hello:	.ascii	"hello"
fio_name:
	.asciz	"FIO.TMP"
fio_new:
	.asciz	"FIO2.TMP"
fcb:	.byte	0
	.ascii	"PROBE   TMP"
	.space	24
renaming:
	.byte	0
	.ascii	"PROBE   TMP"
	.space	4
	.byte	0
	.ascii	"PROBE2  TMP"
	.space	4
newname:
	.byte	0
	.ascii	"PROBE2  TMP"
	.space	24
entry_sp:
	.word	0
count:	.word	0
date:	.space	4
fd:	.byte	0
saved:	.byte	0
got:	.byte	0
map:	.byte	0
buffer:	.space	128
	.space	128
stack:
