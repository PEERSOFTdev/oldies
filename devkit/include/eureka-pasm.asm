; Eureka A4 constants and portable BIOS calls for PAsm 1.26.
; PAsm cannot include files: paste this block at the END of your program.
; Delete the constants you do not use if you write on the Eureka and want a
; short file.  The same values for GNU as are in eureka.inc; the reference in
; devkit/reference/ says what was checked and where each fact comes from.
;
;	CALL eu_init		; once, before the calls below
;	LD C,'A'
;	CALL eu_conout
; eu_init changes A, BC, DE, HL and the flags.  Assume a BIOS call keeps no
; registers.

EQU BDOS,5
; device numbers of the Standard model; eu_device adjusts them
EQU DEV_MODEM,0
EQU DEV_SERIAL,1
EQU DEV_KB,2
EQU DEV_SCREEN,3
EQU DEV_SPEECH,4
EQU DEV_RTC,5
EQU DEV_THERMOMETER,6
EQU DEV_VOLTMETER,7
EQU DEV_BATTERY,8
EQU DEV_FDC,9
EQU DEV_PHONE,10
EQU DEV_CONSOLE,11
; console control functions
EQU CON_STR,0
EQU CON_STR_B,1
EQU CON_STR_C,2
EQU CON_STR_BC,3
EQU CON_FLUSH,4
EQU CON_GETYN,5
EQU CON_CANCEL,6
EQU CON_GETKEY,7
EQU CON_GETUKEY,8
EQU CON_GETCKEY,9
EQU CON_GETCKEY_WHERE,10
EQU CON_KEYHIT,11
EQU CON_SPCHAR,12
EQU CON_SPEAK,13
EQU CON_WAIT,14
EQU CON_FILENAME,15
EQU CON_SET_NUM_MODE,16
EQU CON_RES_NUM_MODE,17
; speech control functions
EQU SP_CLEAR,0
EQU SP_FLUSH,1
EQU SP_CONV,2
EQU SP_REMAINING,3
EQU SP_GET_PARAM,4
EQU SP_SET_PARAM,5
; key codes
EQU K_SHIFT,$10
EQU K_ALT,$20
EQU K_F1,$C0
EQU K_F2,$C1
EQU K_F3,$C2
EQU K_F4,$C3
EQU K_F5,$C4
EQU K_F6,$C5
EQU K_F7,$C6
EQU K_F8,$C7
EQU K_F9,$C8
EQU K_F10,$C9
EQU K_UP,$81
EQU K_DOWN,$82
EQU K_LEFT,$84
EQU K_RIGHT,$88
EQU K_HOME,$85
EQU K_END,$86
EQU K_PGUP,$89
EQU K_PGDN,$8A
; processor memory registers, read with IN0
EQU PORT_CBR,$38
EQU PORT_BBR,$39
EQU PORT_CBAR,$3A
; system variables, Standard model only
EQU SV_SPABRT,$C620
EQU SV_FK_TABLE,$C622
EQU SV_FK_ECHO,$C624
EQU SV_QHELP_PTR,$C628
EQU SV_WHERE,$C666
EQU SV_BRAILLE,$C835
EQU SV_KECHO,$C836
EQU SV_PNTMOD,$C837
EQU SV_NUMMOD,$C838
EQU SV_CECHO,$C839

eu_init:
	XOR A
	LD (eu_advanced),A
	IN0 A,(PORT_CBAR)	; Advanced: CBAR=F0 and BBR=40
	CP $F0
	JR NZ,eu_table
	IN0 A,(PORT_BBR)
	CP $40
	JR NZ,eu_table
	LD A,1
	LD (eu_advanced),A
eu_table:
	LD HL,(1)		; warm boot, the second entry
	LD DE,-3
	ADD HL,DE
	EX DE,HL		; DE = first entry
	LD HL,eu_bios+1		; operand of the first JP
	LD B,24
eu_fill:
	LD (HL),E
	INC HL
	LD (HL),D
	INC HL
	INC HL
	INC DE
	INC DE
	INC DE
	DJNZ eu_fill
	RET

; B = Standard device number -> B = the number on this model
eu_device:
	LD A,(eu_advanced)
	OR A
	RET Z
	LD A,B
	CP DEV_SCREEN
	RET C
	INC B
	RET

; HL = string ending with 0 -> said at once
eu_say:
	LD B,DEV_CONSOLE
	CALL eu_device
	LD C,CON_STR
	JP eu_dev_control

eu_advanced:
	DB 0

; one JP per BIOS entry, in table order; eu_init fills the addresses
eu_bios:
eu_cboot: JP 0
eu_wboot: JP 0
eu_const: JP 0
eu_conin: JP 0
eu_conout: JP 0
eu_list: JP 0
eu_punch: JP 0
eu_reader: JP 0
eu_home: JP 0
eu_seldsk: JP 0
eu_settrk: JP 0
eu_setsec: JP 0
eu_setdma: JP 0
eu_read: JP 0
eu_write: JP 0
eu_listst: JP 0
eu_sectran: JP 0
eu_dev_init: JP 0
eu_dev_input: JP 0
eu_dev_output: JP 0
eu_dev_inst: JP 0
eu_dev_outst: JP 0
eu_dev_control: JP 0
eu_dev_warm: JP 0
