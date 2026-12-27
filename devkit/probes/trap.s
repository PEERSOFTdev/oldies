; Shows that an undocumented Z80 instruction ends the program.  "after" must
; never be said.  Run by check_reference.py.

	.include "eureka.inc"
	.include "say.inc"

	say	"before"
	call	newline
	.byte	0xDD, 0x26, 0x01	; ld ixh,1 in Z80 terms
	say	"after"
	call	newline
	jp	0

	.include "sayfn.inc"
