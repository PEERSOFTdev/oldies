; FILEIO stubs for PAsm 1.26, the preferred way to call FILEIO.
; PAsm cannot include files: paste this at the END of your program and delete
; the stubs you do not use.  Each one is three lines.  Keep f_enter.
;
; Load the registers as devkit/reference/files.md says, then CALL f_open and
; so on.  Call f_init once, before the others.
;
; The names start with f_ because PAsm ignores letter case: a label fio_open
; would clash with the constant FIO_OPEN of eureka-pasm.asm.
; The entry is in the middle so that JR reaches it from every stub.

f_init: EX AF,AF
	LD A,0
	JR f_enter
f_scan: EX AF,AF
	LD A,1
	JR f_enter
f_exist: EX AF,AF
	LD A,2
	JR f_enter
f_rename: EX AF,AF
	LD A,3
	JR f_enter
f_unlink: EX AF,AF
	LD A,4
	JR f_enter
f_size: EX AF,AF
	LD A,5
	JR f_enter
f_findfirst: EX AF,AF
	LD A,6
	JR f_enter
f_findnext: EX AF,AF
	LD A,7
	JR f_enter
f_name: EX AF,AF
	LD A,8
	JR f_enter
f_seek: EX AF,AF
	LD A,9
	JR f_enter
f_close: EX AF,AF
	LD A,10
	JR f_enter
f_creat: EX AF,AF
	LD A,11
	JR f_enter
f_open: EX AF,AF
	LD A,12
	JR f_enter

f_enter: EXX
	JP 8			; FILEIO returns to whoever called the stub

f_read: EX AF,AF
	LD A,13
	JR f_enter
f_write: EX AF,AF
	LD A,14
	JR f_enter
f_fopen: EX AF,AF
	LD A,15
	JR f_enter
f_fclose: EX AF,AF
	LD A,16
	JR f_enter
f_fflush: EX AF,AF
	LD A,17
	JR f_enter
f_putc: EX AF,AF
	LD A,18
	JR f_enter
f_getc: EX AF,AF
	LD A,19
	JR f_enter
f_fwrite: EX AF,AF
	LD A,20
	JR f_enter
f_fread: EX AF,AF
	LD A,21
	JR f_enter
f_setdrive: EX AF,AF
	LD A,22
	JR f_enter
f_setfcb: EX AF,AF
	LD A,23
	JR f_enter
f_chmod: EX AF,AF
	LD A,24
	JR f_enter
f_checkfn: EX AF,AF
	LD A,27
	JR f_enter
