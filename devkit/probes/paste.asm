; Shows that devkit/include/eureka-pasm.asm assembles with PAsm and works.
; check_reference.py appends that block, as a user would paste it.
	CALL eu_init
	LD HL,message
	CALL eu_say
	LD C,'o'		; lower case needs PAsm 1.26
	CALL eu_conout
	LD C,'k'
	CALL eu_conout
	LD C,13
	CALL eu_conout
	JP 0
message: DB 'paste block',0
