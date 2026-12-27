; says key codes, Escape ends. See devkit/toolchains/pasm.md.
; Build:  python3 devkit/tools/a4build.py pasm devkit/examples/pasm/keycode.asm
;         --out OUT
; Standard model only. A key pressed while it speaks may be lost.
; Written compact, as for editing on the Eureka.
EQU BDOS,5
; system variables: what F keys type and say, browsing, Where Am I
EQU FKTAB,$C622
EQU FKECHO,$C624
EQU NOBROW,$C62A
EQU WHERE,$C666
LD HL,(FKTAB)
LD (oldtab),HL
LD HL,(FKECHO)
LD (oldecho),HL
LD HL,(WHERE)
LD (oldwhere),HL
LD A,(NOBROW)
LD (oldnob),A
LD HL,0
LD (FKTAB),HL
LD (FKECHO),HL
LD HL,place
LD (WHERE),HL
LD A,$FF
LD (NOBROW),A
LD HL,(1) ;BIOS key status and input
LD DE,3
ADD HL,DE
LD (const+1),HL
ADD HL,DE
LD (conin+1),HL
LD DE,hello
CALL print
;collect all keys first, speaking loses the waiting ones
loop: CALL conin
LD HL,keys
LD (wr),HL
LD (rd),HL
store: LD HL,(wr)
LD (HL),A
INC HL
LD (wr),HL
LD DE,last
OR A
SBC HL,DE
JR NC,one
LD DE,$7FFF ;give the other keys of a chord time to arrive
wait: DEC DE
LD A,D
OR E
JR NZ,wait
CALL const
OR A
JR Z,one
CALL conin
JR store
one: LD HL,(rd)
LD DE,(wr)
OR A
SBC HL,DE
JR NC,loop
LD HL,(rd)
LD A,(HL)
INC HL
LD (rd),HL
CP 27
JR Z,quit
LD HL,num
LD B,100
CALL digit
LD B,10
CALL digit
ADD A,'0'
LD (HL),A
LD DE,msg
CALL print
LD DE,num
LD B,2
skip: LD A,(DE)
CP '0'
JR NZ,say
INC DE
DJNZ skip
say: CALL print
JR one
quit: LD HL,(oldtab)
LD (FKTAB),HL
LD HL,(oldecho)
LD (FKECHO),HL
LD HL,(oldwhere)
LD (WHERE),HL
LD A,(oldnob)
LD (NOBROW),A
LD C,0
CALL BDOS
digit: LD (HL),'0'-1
next: INC (HL)
SUB B
JR NC,next
ADD A,B
INC HL
RET
print: LD C,9
JP BDOS
const: JP 0
conin: JP 0
wr: DW 0
rd: DW 0
keys: DS 8,0
last: DB 0
hello: DB 'Key codes. Escape ends.',13,10,'$'
place: DB 'Key codes, Escape ends.',0
msg: DB 'code $'
num: DB 0,0,0,13,10,'$'
oldtab: DW 0
oldecho: DW 0
oldwhere: DW 0
oldnob: DB 0
