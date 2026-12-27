; Eureka A4 constants for GNU as (z80-unknown-coff-as).
; Facts restated from the Eureka A4 Technical Manual; the chapter is named at
; each group.  Which of them were checked in the emulator, and on which model,
; is said in devkit/reference/.
; Constants and the fileio macro: including this file produces no code.

	.psize	0		; listings without page breaks
	.nolist			; and without this file in them

; CP/M entry points
.equ WBOOT_VECTOR,	0x0001		; word: address of the BIOS warm boot
.equ BDOS,		0x0005

; BDOS functions, passed in C (chapter 8).  Turbo Pascal's bdos() uses the same
; numbers.
.equ BDOS_CONIN,	1
.equ BDOS_CONOUT,	2		; E = character
.equ BDOS_LIST,		5
.equ BDOS_DIRECTIO,	6
.equ BDOS_PRINT,	9		; DE = string ending with '$'
.equ BDOS_READLINE,	10
.equ BDOS_CONST,	11
.equ BDOS_VERSION,	12
.equ BDOS_RESET,	13
.equ BDOS_OPEN,		15		; DE = FCB, also for the file calls below
.equ BDOS_CLOSE,	16
.equ BDOS_FIRST,	17
.equ BDOS_NEXT,		18
.equ BDOS_DELETE,	19
.equ BDOS_READ,		20
.equ BDOS_WRITE,	21
.equ BDOS_MAKE,		22
.equ BDOS_RENAME,	23
.equ BDOS_SETDMA,	26
.equ BDOS_ALLOCVEC,	27
.equ BDOS_SETATTR,	30
.equ BDOS_USER,		32
.equ BDOS_RAND_READ,	33
.equ BDOS_RAND_WRITE,	34
.equ BDOS_FILESIZE,	35
.equ BDOS_ERRMODE,	45		; E = 0FFh: return errors to the program
.equ BDOS_TIME,		105

; FILEIO function numbers (chapter 7); see devkit/reference/files.md for the
; way to call them
.equ FILEIO,		0x0008
.equ FIO_INIT,		0
.equ FIO_SCAN,		1
.equ FIO_EXIST,		2
.equ FIO_RENAME,	3
.equ FIO_UNLINK,	4
.equ FIO_SIZE,		5
.equ FIO_FINDFIRST,	6
.equ FIO_FINDNEXT,	7
.equ FIO_NAME,		8
.equ FIO_SEEK,		9
.equ FIO_CLOSE,		10
.equ FIO_CREAT,		11
.equ FIO_OPEN,		12
.equ FIO_READ,		13
.equ FIO_WRITE,		14
.equ FIO_FOPEN,		15
.equ FIO_FCLOSE,	16
.equ FIO_FFLUSH,	17
.equ FIO_PUTC,		18
.equ FIO_GETC,		19
.equ FIO_FWRITE,	20
.equ FIO_FREAD,		21
.equ FIO_SETDRIVE,	22
.equ FIO_SETFCB,	23
.equ FIO_CHMOD,		24
.equ FIO_CHECKFN,	27

; The preferred way to call FILEIO: name the functions you use, once, where
; execution cannot run into them,
;	fileio	INIT, OPEN, READ, CLOSE
; then load the registers and CALL fio_INIT, fio_OPEN and so on.  Use the
; macro once in a program.  The jr reaches back over 24 functions at most.
	.macro	fileio names:vararg
fio_enter:
	exx
	jp	FILEIO			; returns to whoever called the stub
	.irp	f,\names
fio_\f:
	ex	af,af'
	ld	a,FIO_\f
	jr	fio_enter
	.endr
	.endm
; open modes, added together
.equ O_RDONLY,		0x01
.equ O_WRONLY,		0x02
.equ O_RDWR,		0x03
.equ O_TRUNC,		0x10
.equ O_EXCL,		0x20
.equ O_CREAT,		0x40
.equ O_APPEND,		0x80

; System jump table of the STANDARD model (chapter 11).  Call these only with
; the stack between 0C000h and 0CFFFh.
.equ SJ_RAM_READ,	0xCFA3		; HL = address from 0C000h up -> A
.equ SJ_RAM_WRITE,	0xCFA6		; A to HL
.equ SJ_SPCHAR,		0xCFB2		; say the character in A
.equ SJ_SAY,		0xCFDF		; say the string at HL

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
.equ K_INS,		0x8D		; up, left and right
.equ K_DEL,		0x8E		; down, left and right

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
.equ SV_CANCEL_FLAG,	0xC8E4		; nonzero: a "no" is not followed by
					; "Command cancelled"
.equ SV_ERRNO,		0xCAA5		; last FILEIO error
.equ SV_NOBROWSE,	0xC62A		; nonzero: up and down reach the program

	.list
