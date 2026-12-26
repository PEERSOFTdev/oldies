; Eureka A4 constants for GNU as (z80-unknown-coff-as).
; Facts restated from the Eureka A4 Technical Manual; the chapter is named at
; each group.  Which of them were checked in the emulator, and on which model,
; is said in devkit/reference/.
; Constants only: including this file produces no code.

; CP/M entry points
.equ WBOOT_VECTOR,	0x0001		; word: address of the BIOS warm boot
.equ BDOS,		0x0005

; BIOS services, as entry numbers of the jump table (chapter 9).  Entry n is
; at base + 3*n; see eureka-bios.inc for why the base must be computed.
; Turbo Pascal's bios() counts from warm boot: its number is one less.
.equ BIOS_CBOOT,	0
.equ BIOS_WBOOT,	1
.equ BIOS_CONST,	2		; A<>0 if a key is waiting
.equ BIOS_CONIN,	3		; wait for a key, A = code
.equ BIOS_CONOUT,	4		; C = character
.equ BIOS_LIST,		5		; C = character to the printer
.equ BIOS_PUNCH,	6
.equ BIOS_READER,	7
.equ BIOS_HOME,		8
.equ BIOS_SELDSK,	9
.equ BIOS_SETTRK,	10
.equ BIOS_SETSEC,	11
.equ BIOS_SETDMA,	12
.equ BIOS_READ,		13
.equ BIOS_WRITE,	14
.equ BIOS_LISTST,	15
.equ BIOS_SECTRAN,	16
.equ BIOS_DEV_INIT,	17		; B = device, for all the DEV_ entries
.equ BIOS_DEV_INPUT,	18
.equ BIOS_DEV_OUTPUT,	19		; C = character
.equ BIOS_DEV_INST,	20
.equ BIOS_DEV_OUTST,	21
.equ BIOS_DEV_CONTROL,	22		; C = control function
.equ BIOS_DEV_WARM,	23
.equ BIOS_ENTRIES,	24

; Device numbers of the STANDARD model (chapter 10).  The Advanced model has a
; printer device at 3, so from DEV_SCREEN up its numbers are one higher;
; eu_device in eureka-bios.inc adds that.
.equ DEV_MODEM,		0
.equ DEV_SERIAL,	1
.equ DEV_KB,		2
.equ DEV_SCREEN,	3
.equ DEV_SPEECH,	4
.equ DEV_RTC,		5
.equ DEV_THERMOMETER,	6
.equ DEV_VOLTMETER,	7
.equ DEV_BATTERY,	8
.equ DEV_FDC,		9
.equ DEV_PHONE,		10
.equ DEV_CONSOLE,	11

; Control functions of the console device (chapter 10)
.equ CON_STR,		0		; say the string at HL, ends with 0
.equ CON_STR_B,		1		; the same, buffered
.equ CON_STR_C,		2		; string at HL, DE characters
.equ CON_STR_BC,	3
.equ CON_FLUSH,		4
.equ CON_GETYN,		5		; asks ", Yes or No?"
.equ CON_CANCEL,	6		; "Command cancelled"
.equ CON_GETKEY,	7
.equ CON_GETUKEY,	8
.equ CON_GETCKEY,	9
.equ CON_GETCKEY_WHERE,	10
.equ CON_KEYHIT,	11
.equ CON_SPCHAR,	12
.equ CON_SPEAK,		13
.equ CON_WAIT,		14		; "Please wait"
.equ CON_FILENAME,	15
.equ CON_SET_NUM_MODE,	16
.equ CON_RES_NUM_MODE,	17

; Control functions of the speech device (chapter 10)
.equ SP_CLEAR,		0
.equ SP_FLUSH,		1
.equ SP_CONV,		2
.equ SP_REMAINING,	3
.equ SP_GET_PARAM,	4		; returns HL
.equ SP_SET_PARAM,	5		; takes DE

; Key codes returned by CONIN (chapter 12, keyboard definitions)
.equ K_SHIFT,		0x10		; added to the codes below
.equ K_ALT,		0x20
.equ K_F1,		0xC0
.equ K_F2,		0xC1
.equ K_F3,		0xC2
.equ K_F4,		0xC3
.equ K_F5,		0xC4
.equ K_F6,		0xC5
.equ K_F7,		0xC6
.equ K_F8,		0xC7
.equ K_F9,		0xC8		; the MODE key
.equ K_F10,		0xC9		; the Where-Am-I key
; cursor keys: 0x80 plus a bit for each key held, up 1, down 2, left 4, right 8
.equ K_UP,		0x81
.equ K_DOWN,		0x82
.equ K_LEFT,		0x84
.equ K_RIGHT,		0x88
.equ K_HOME,		K_UP | K_LEFT
.equ K_END,		K_DOWN | K_LEFT
.equ K_PGUP,		K_UP | K_RIGHT
.equ K_PGDN,		K_DOWN | K_RIGHT

; Memory management registers of the processor, read with IN0
.equ PORT_CBR,		0x38
.equ PORT_BBR,		0x39
.equ PORT_CBAR,		0x3A

; System variables of the STANDARD model only (appendix A).  The Advanced model
; keeps them elsewhere; do not use these without checking the model.
.equ SV_SPABRT,		0xC620		; speech abort
.equ SV_FK_TABLE,	0xC622		; word: strings the function keys type
.equ SV_FK_ECHO,	0xC624		; word: what is said when they do
.equ SV_QHELP_PTR,	0xC628		; word: help for Space + function key
.equ SV_WHERE,		0xC666		; word: Where-Am-I string
.equ SV_BRAILLE,	0xC835		; braille grade
.equ SV_KECHO,		0xC836		; 0 click, 1 characters, 2 words
.equ SV_PNTMOD,		0xC837		; punctuation, 0 none to 3 all
.equ SV_NUMMOD,		0xC838		; numbers: 0 digits, 1 auto, 2 math
.equ SV_CECHO,		0xC839		; nonzero: cursor keys do not click
