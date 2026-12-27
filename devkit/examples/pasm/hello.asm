; Says a greeting and ends.  See devkit/toolchains/pasm.md.
EQU BDOS,5
EQU CONOUT,2
EQU CR,13

	LD HL,message
next:	LD A,(HL)
	OR A
	JR Z,done
	PUSH HL		; a BDOS call keeps no registers
	LD E,A
	LD C,CONOUT
	CALL BDOS
	POP HL
	INC HL
	JR next
done:	LD E,CR		; the CR makes it speak
	LD C,CONOUT
	CALL BDOS
	LD C,0		; BDOS 0: end, and the system says goodbye
	CALL BDOS

message: DB 'Hello from PAsm.',0
