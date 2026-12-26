; Shows that the fileio macro of eureka.inc works.  Run by check_reference.py.
; The file it makes is removed again.

	.include "eureka.inc"
	.include "say.inc"

	ld	sp,stack
	call	fio_INIT
	ld	de,name
	call	fio_CREAT
	ld	(fd),a
	ld	de,name
	ld	bc,5
	call	fio_WRITE		; A is still the file number
	say	"STUBS "
	call	word			; bytes written
	ld	a,(fd)
	call	fio_CLOSE
	ld	de,name
	call	fio_EXIST
	call	hex
	ld	de,name
	call	fio_UNLINK
	ld	de,name
	call	fio_EXIST
	call	hex
	call	newline
	jp	0

	fileio	INIT, CREAT, WRITE, CLOSE, EXIST, UNLINK

	.include "sayfn.inc"
name:	.asciz	"STUB.TMP"
fd:	.byte	0
	.space	256
stack:
