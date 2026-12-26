; Shows what devkit/reference/files.md says about the FILEIO functions that
; files.s does not use, and about the open and seek modes.  scan.s covers
; function 1.  Run by check_reference.py.

	.include "eureka.inc"
	.include "say.inc"

	.macro	result name
	call	keep_a
	say	"\name "
	call	said_a
	.endm

	ld	sp,stack

	; init clears the error variable
	ld	a,0x55
	ld	(ERRNO),a
	fio	FIO_INIT
	ld	a,(ERRNO)
	call	keep_a
	say	"INIT "
	call	said_a
	call	newline

	; three files to search
	ld	de,alpha
	call	make
	ld	de,beta
	call	make
	ld	de,gamma
	call	make

	; find first and next
	say	"FIND "
	ld	de,all_txt
	xor	a
	fio	FIO_FINDFIRST
found:	cp	0xFF
	jr	z,found_end
	call	string
	ld	a,' '
	call	out
	fio	FIO_FINDNEXT
	jr	found
found_end:
	ld	a,(ERRNO)
	call	hex
	call	newline

	; name of an open file, and errors from a bad number
	ld	de,alpha
	ld	a,O_RDONLY
	fio	FIO_OPEN
	ld	(fd),a
	say	"NAME "
	ld	a,(fd)
	fio	FIO_NAME
	call	string
	ld	a,(fd)
	fio	FIO_CLOSE
	ld	a,9
	fio	FIO_CLOSE
	result	"BADFD"
	ld	a,(ERRNO)
	call	hex
	call	newline

	; which buffer does "make an FCB" fill: the one in HL or the one in IX
	ld	hl,by_hl
	ld	de,alpha
	ld	ix,by_ix
	fio	FIO_SETFCB
	say	"SETFCB HL "
	ld	a,(by_hl+1)
	call	hex
	say	"IX "
	ld	hl,by_ix+1
	ld	b,11
	call	chars
	call	newline

	ld	a,1
	fio	FIO_SETDRIVE
	bdos	25,0
	call	keep_a
	say	"DRIVE "
	call	said_a
	call	newline

	; write protection is a toggle
	ld	de,beta
	fio	FIO_CHMOD
	result	"LOCK"
	ld	de,beta
	ld	a,O_WRONLY
	fio	FIO_OPEN
	ld	(fd),a
	say	"OPEN "
	ld	a,(fd)
	call	hex
	ld	a,(fd)
	ld	de,text
	ld	bc,4
	fio	FIO_WRITE
	push	af
	call	word
	pop	af
	call	hex
	ld	a,(ERRNO)
	call	hex
	ld	a,(fd)
	fio	FIO_CLOSE
	ld	de,beta
	fio	FIO_CHMOD
	result	"UNLOCK"
	xor	a
	ld	(ERRNO),a
	ld	de,missing
	fio	FIO_CHMOD
	result	"NOLOCK"
	ld	a,(ERRNO)
	call	hex
	call	newline

	; check a file name, optionally forcing the extension
	say	"CHECK "
	ld	de,lower
	xor	a
	call	checkfn
	ld	de,lower
	ld	a,1
	call	checkfn
	call	newline
	say	"WILD "
	ld	de,all_txt
	xor	a
	call	checkfn
	ld	de,all_txt
	ld	a,2
	call	checkfn
	call	newline
	say	"BAD "
	ld	de,slash
	xor	a
	call	checkfn
	ld	de,empty
	xor	a
	call	checkfn
	call	newline
	say	"DIA "
	ld	de,accented
	ld	a,4
	call	checkfn
	call	newline
	say	"QUIET "
	ld	de,accented
	xor	a
	call	checkfn
	call	newline
	say	"DOT "
	ld	de,lower
	ld	a,1
	ld	hl,dotted
	fio	FIO_CHECKFN
	call	string
	call	newline

	; open modes
	say	"EXCL "
	ld	de,alpha
	ld	a,O_WRONLY+O_CREAT+O_EXCL
	call	open_shown
	say	"CREAT "
	ld	de,delta
	ld	a,O_WRONLY+O_CREAT
	call	open_shown
	call	newline
	xor	a
	fio	FIO_CLOSE		; DELTA, left open by open_shown

	; 128 bytes of A, then append 128 bytes of B
	ld	hl,buffer
	ld	a,'A'
	call	fill
	ld	de,data
	fio	FIO_CREAT
	ld	(fd),a
	call	put_record
	ld	hl,buffer
	ld	a,'B'
	call	fill
	ld	de,data
	ld	a,O_WRONLY+O_APPEND
	fio	FIO_OPEN
	ld	(fd),a
	call	put_record

	say	"APPENDED "
	ld	de,data
	ld	a,O_RDONLY
	fio	FIO_OPEN
	ld	(fd),a
	ld	a,(fd)
	fio	FIO_SIZE
	push	de
	call	word
	pop	hl
	call	word
	call	newline

	; seek from the end, then from here
	say	"SEEK "
	ld	a,(fd)
	ld	hl,0xFFFF
	ld	de,0xFF80		; -128
	ld	c,2
	fio	FIO_SEEK
	call	keep_de
	call	read_one
	ld	a,(fd)
	ld	hl,0xFFFF
	ld	de,0xFF7F		; -129, over the byte just read
	ld	c,1
	fio	FIO_SEEK
	call	keep_de
	call	read_one
	ld	a,(fd)
	fio	FIO_CLOSE
	call	newline

	; an empty file that was full
	ld	de,data
	ld	a,O_RDWR+O_TRUNC
	fio	FIO_OPEN
	ld	(fd),a
	ld	a,(fd)
	fio	FIO_SIZE
	push	de
	say	"EMPTIED "
	pop	hl
	call	word
	ld	a,(fd)
	fio	FIO_CLOSE
	call	newline

	; wrong direction, and too many files
	say	"ACCESS "
	ld	de,data
	ld	a,O_WRONLY
	fio	FIO_OPEN
	ld	(fd),a
	ld	a,(fd)
	ld	de,buffer
	ld	bc,1
	fio	FIO_READ
	call	hex
	ld	a,(ERRNO)
	call	hex
	ld	a,(fd)
	fio	FIO_CLOSE
	call	newline

	say	"MANY "
	ld	b,5
many:	push	bc
	ld	de,alpha
	ld	a,O_RDONLY
	call	open_shown
	pop	bc
	djnz	many
	call	newline
	fio	FIO_INIT		; frees them all again

	; the buffered stream
	say	"WSTREAM "
	ld	de,stream
	ld	a,'W'
	fio	FIO_FOPEN
	call	hex
	ld	a,'x'
	fio	FIO_PUTC
	call	hex
	ld	de,text
	ld	bc,4
	fio	FIO_FWRITE
	push	af
	call	word
	pop	af
	call	hex
	fio	FIO_FFLUSH
	call	hex
	fio	FIO_FCLOSE
	call	hex
	fio	FIO_FCLOSE
	call	hex
	call	newline

	say	"RSTREAM "
	ld	a,'?'
	ld	(0x80),a
	ld	de,stream
	ld	a,'r'
	fio	FIO_FOPEN
	call	hex
	fio	FIO_GETC
	push	hl
	call	hex
	pop	hl
	ld	a,l
	call	out
	ld	a,' '
	call	out
	ld	a,(0x80)		; the stream's buffer is here
	call	out
	ld	a,' '
	call	out
	ld	de,buffer
	ld	bc,3
	fio	FIO_FREAD
	call	word
	ld	hl,buffer
	ld	b,3
	call	chars
	ld	a,' '
	call	out
	ld	de,buffer
	ld	bc,200
	fio	FIO_FREAD
	push	af
	call	word
	pop	af
	call	hex		; stays 0 at the end of the file
	fio	FIO_GETC
	call	hex
	fio	FIO_FCLOSE
	call	newline

	say	"MODES A "
	ld	de,stream
	ld	a,'A'
	fio	FIO_FOPEN
	call	hex
	say	"X "
	ld	de,stream
	ld	a,'X'
	fio	FIO_FOPEN
	call	hex
	say	"TWICE "
	ld	de,stream
	ld	a,'R'
	fio	FIO_FOPEN
	call	hex
	ld	de,alpha
	ld	a,'R'
	fio	FIO_FOPEN
	call	hex
	fio	FIO_FCLOSE
	call	newline

	ld	de,alpha
	fio	FIO_UNLINK
	ld	de,beta
	fio	FIO_UNLINK
	ld	de,gamma
	fio	FIO_UNLINK
	ld	de,delta
	fio	FIO_UNLINK
	ld	de,data
	fio	FIO_UNLINK
	ld	de,stream
	fio	FIO_UNLINK
	xor	a
	ld	(ERRNO),a
	ld	de,missing
	fio	FIO_UNLINK
	result	"NODELETE"
	ld	a,(ERRNO)
	call	hex
	call	newline
	say	"DONE"
	call	newline
	jp	0

make:	fio	FIO_CREAT
	fio	FIO_CLOSE
	ret

; DE = name, A = mode: says the result, and the error if refused.  A file that
; opened stays open.
open_shown:
	fio	FIO_OPEN
	cp	0xFF
	jr	z,refused
	call	hex
	ret
refused:
	call	hex
	ld	a,(ERRNO)
	jp	hex

; DE = name, A = flags: says A, and the resulting name if it is legal
checkfn:
	ld	hl,extension
	fio	FIO_CHECKFN
	push	af
	push	hl
	call	hex
	pop	hl
	pop	af
	or	a
	ret	nz
	call	string
	ld	a,' '
	jp	out

put_record:
	ld	a,(fd)
	ld	de,buffer
	ld	bc,128
	fio	FIO_WRITE
	ld	a,(fd)
	fio	FIO_CLOSE
	ret

read_one:
	ld	a,(fd)
	ld	de,buffer
	ld	bc,1
	fio	FIO_READ
	ld	a,(buffer)
	call	out
	ld	a,' '
	jp	out

; the position a seek returned is in HL and DE
keep_de:
	push	de
	call	word
	pop	hl
	jp	word

fill:	ld	b,128
filling:
	ld	(hl),a
	inc	hl
	djnz	filling
	ret

chars:	ld	a,(hl)
	call	out
	inc	hl
	djnz	chars
	ret

; say() may not keep A, so results are stored first
keep_a:	ld	(kept),a
	ret
said_a:	ld	a,(kept)
	jp	hex

	.include "sayfn.inc"

alpha:	.asciz	"ALPHA.TXT"
beta:	.asciz	"BETA.TXT"
gamma:	.asciz	"GAMMA.DOC"
delta:	.asciz	"DELTA.TMP"
data:	.asciz	"DATA.TMP"
stream:	.asciz	"STREAM.TMP"
missing:
	.asciz	"NONE.TMP"
all_txt:
	.asciz	"*.TXT"
lower:	.asciz	"new.txt"
slash:	.asciz	"A/B"
empty:	.byte	0
accented:			; Kamenicky letters in the name
	.byte	0x87, 0x91
	.asciz	".TXT"
extension:
	.asciz	"BAS"
dotted:
	.asciz	".BAS"
text:	.ascii	"yzzy"
fd:	.byte	0
kept:	.byte	0
by_hl:	.space	42
by_ix:	.space	42
buffer:	.space	256
	.space	256
stack:
