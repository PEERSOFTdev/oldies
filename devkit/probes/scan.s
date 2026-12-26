; Shows what devkit/reference/files.md says about FILEIO function 1, the
; spoken directory.  Run by check_reference.py, which presses the keys.  After
; each scan it says "BACK", the result in A and, for FFh, the name at HL.

	.include "eureka.inc"
	.include "say.inc"

	.macro	scan mask, exclude, type
	ld	de,\mask
	ld	hl,\exclude
	ld	a,\type
	fio	FIO_SCAN
	call	report
	.endm

	ld	sp,stack
	fio	FIO_INIT
	ld	de,alpha
	call	make
	ld	de,beta
	call	make
	ld	de,gamma
	call	make

	scan	txt, 0, 0		; Enter on the first
	scan	txt, 0, 0		; the cursor keys, F8
	scan	0, lowercom, 1		; no mask, .COM left out; another key
	scan	none, 0, 0		; nothing matches
	scan	txt, 0, 0		; p twice
	scan	txt, 0, 0		; d and yes, then r and a new name
	scan	doc, 0, 0		; down past the last file
	scan	all, coms, 0		; what is left

	ld	de,beta
	fio	FIO_UNLINK
	ld	de,renamed
	fio	FIO_UNLINK
	say	"DONE"
	call	newline
	jp	0

make:	fio	FIO_CREAT
	fio	FIO_CLOSE
	ret

report:	push	hl
	push	af
	call	newline
	say	"BACK "
	pop	af
	push	af
	call	hex
	pop	af
	pop	hl
	cp	0xFF
	call	z,string
	jp	newline

	.include "sayfn.inc"

alpha:	.asciz	"ALPHA.TXT"
beta:	.asciz	"BETA.TXT"
gamma:	.asciz	"GAMMA.DOC"
renamed:
	.asciz	"OMEGA.TXT"		; the scan's mask keeps .TXT
txt:	.asciz	"*.TXT"
doc:	.asciz	"*.DOC"
all:	.asciz	"*.*"
none:	.asciz	"*.XYZ"
coms:	.asciz	"COM"
lowercom:
	.asciz	"com"
	.space	256
stack:
