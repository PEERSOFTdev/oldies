; Shows that devkit/include/eureka-pasm.asm and fileio-pasm.asm assemble with
; PAsm and work.  check_reference.py appends both, as a user would paste them.
	CALL eu_init
	LD HL,message
	CALL eu_say
	LD C,'o'		; lower case needs PAsm 1.26
	CALL eu_conout
	LD C,'k'
	CALL eu_conout
	LD C,13
	CALL eu_conout
; through the FILEIO stubs: a new file exists (1), a deleted one does not (0)
	CALL f_init
	LD DE,file
	CALL f_creat
	CALL f_close		; A is still the file number
	CALL exists
	LD DE,file
	CALL f_unlink
	CALL exists
	LD C,13
	CALL eu_conout
	JP 0

exists: LD DE,file
	CALL f_exist
	ADD A,'0'
	LD C,A
	JP eu_conout

message: DB 'paste block',0
file: DB 'STUB.TMP',0
