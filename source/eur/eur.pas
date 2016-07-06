program eur;
const msgcount=87;
type radka=string[65];
strn=string[13];
conftype=(default,yes,no);
staterec=record
strmem,strcpy,promptcpy:radka;
nummem,numcpy:real;
drv:string[2];
len,countercpy:integer;
mode,auto,xpos,ypos,keybtype:byte;
echo,abortbatch:boolean;
confstate:conftype;
end;
var drive,clock:string[2];
com,nazev,bak,naz,radek,mark,prompt:radka;
name:strn;
b,l,batchlevel:byte;
all0:^byte;
exebatch,err,execom,hod,emptyline,inp,opnfil,endoffile,abort:boolean;
total,bval,vel:real;
buf:array[1..100] of radka;
msgbuf:array[1..msgcount] of radka;
bf:array[1..10] of text;
confirm:conftype;
drc:char;
a,pn:text;
ioor,i,counter,error,p,strlen:integer;
procedure mrk(message:radka);
begin
if hod then writeln(message);
mark:=message;
end;
function no_overlay:boolean;
var a:text;
i:byte;
begin
assign(a,'eur.000');
{$i-} reset(a); i:=ioresult; {$i+}
no_overlay:=(i>0);
if i=0 then close(a) else mrk(msgbuf[78]);
end;
procedure setpos(x,y:integer);
begin
inline($F5/
$E5/
$21/$CD/$c6/
$3A/X/
$3D/
$77/
$23/
$3A/Y/
$77/
$E1/
$F1);
end;
procedure upperstr(var s:radka);
var i:byte;
begin
for i:=1 to length(s) do s[i]:=upcase(s[i]);
end;
procedure command;
begin
execom:=true;
mrk(msgbuf[39]);
end;
procedure noname;
begin
mrk(msgbuf[1]);
end;
procedure cti(var s:radka);
var buf:array[1..67] of byte;
begin
buf[1]:=strlen;
if emptyline then bdos(10,addr(buf)) else begin
move(s,buf[2],succ(length(s)));
bdos(26,addr(buf));
bdos(10,0);
end;
move(buf[2],s,succ(buf[2]));
end;
function scan_dir(amfn,exclist:strn):strn;
var st:strn;
begin
amfn:=amfn+#0;
exclist:=exclist+#0;
inline(
$AF/
$08/
$3E/$01/
$21/exclist+1/
$11/amfn+1/
$D9/
$CD/$08/$00/
$FE/$FF/
$11/st/
$28/$05/
$3E/$00/
$12/
$18/$12/
$D5/
$01/$00/$00/
$13/
$7E/
$A7/
$28/$06/
$12/
$03/
$13/
$23/
$18/$F6/
$D1/
$79/
$12);
scan_dir:=st;
end;
procedure filename;
begin
if nazev='FILENAME' then begin
mrk(msgbuf[3]);
cti(nazev);
if (pos('*',nazev)>0) or (pos('?',nazev)>0) then begin
if nazev='?' then nazev:='*.*';
nazev:=scan_dir(nazev,'');
end;
end;
end;
procedure rozdel;
const cmds:array[1..11] of string[7]=
('STRFUNC','PROMPT','COUNTER','GETYN','FOR','SOUND','PUT','IF','SAY','ASC','CLEAR');
var b:boolean;
begin
if radek='' then com:='';
l:=pos(' ',radek);
if l>0 then begin
com:=copy(radek,1,pred(l));
nazev:=copy(radek,succ(l),255);
upperstr(com);
b:=false;
for l:=1 to 11 do if com=cmds[l] then b:=true;
if not b then upperstr(nazev);
end
else begin
if (length(radek)=2) and (radek[2]=':') then begin
if upcase(radek[1]) in ['A'..'Z'] then begin
drive:=radek;
com:='';
bios(8,ord(upcase(radek[1]))-64);
end;
end
else begin
com:=radek;
upperstr(com);
nazev:='';
end;
end;
end;
procedure prikazy;
forward;
function mystr(x:integer):strn;
var s:strn;
begin
str(x,s);
mystr:=s;
end;
procedure getprompt(var txt:radka; pset:boolean);
var inx:byte;
code:boolean;
const codes:string[7]='NDTVH_$';
begin
if pset then begin
if nazev='' then txt:='$N>' else begin
code:=false;
for inx:=1 to length(nazev) do
if nazev[inx]='$' then
if ((length(nazev)=inx) or (pos(upcase(nazev[succ(inx)]),codes)=0)) and not code then begin
mrk(msgbuf[71]);
exit;
end else code:=true
else code:=false;
txt:=nazev;
end;
end else begin
txt:='';
inx:=1;
while inx<=length(prompt) do begin
if prompt[inx]='$' then begin
inx:=succ(inx);
case upcase(prompt[inx]) of
'D': txt:=txt+mystr(port[149])+' '+mystr(port[148])+' '+mystr(port[150]);
'T': begin
clock:=mystr(port[144]);
txt:=txt+mystr(port[145])+':'+mystr(port[146])+':'+mystr(port[147])+','+mystr(port[144]);
end;
'N': txt:=txt+drive;
'V': txt:=txt+copy(msgbuf[21],length(msgbuf[21])-3,4);
'$': txt:=txt+'$';
'_': txt:=txt+#13#10;
'H': txt:=txt+#8;
end;
end else txt:=txt+prompt[inx];
inx:=succ(inx);
end;
end;
end;
{$i proc.inc}
procedure prikazy;
var temp:radka;
begin
if com='SLEEP' then begin
execom:=true;
if nazev<>'' then begin
noname;
exit;
end;
inline($21/$02/$00/
$22/$6C/$C6/
$18/$FE);
end;
if com='CONFIRM' then begin
execom:=true;
if nazev='' then
if confirm=default then mrk(msgbuf[86]+' '+msgbuf[84])
else mrk(msgbuf[86]+' '+msgbuf[85]+' '+msgbuf[87]+' '+msgbuf[40+BYTE(CONFIRM)])
else if nazev='DEFAULT' then confirm:=default
else if nazev='YES' then confirm:=yes
else if nazev='NO' then confirm:=no
else mrk(msgbuf[24]);
end;
if com='EXEBATCH' then exe;
if com='ABORT' then begin
execom:=true;
if nazev='' then begin
mrk(msgbuf[19]);
if abort then mrk(msgbuf[84]) else mrk(msgbuf[85]);
end
else begin
if nazev='0' then abort:=false
else if nazev='1' then abort:=true
else mrk(msgbuf[72]);
end;
end;
if com='LEN' then begin
execom:=true;
if nazev='' then writeln(length(mark))
else begin
val(nazev,i,error);
case i of
1: str(length(mark),mark);
2: total:=length(mark);
3: counter:=length(mark);
end;
end;
end;
if com='STRFUNC' then begin
execom:=true;
if nazev='' then begin
command;
exit;
end;
temp:=nazev;
upperstr(temp);
if copy(temp,1,7)='ADDSTR ' then begin
delete(nazev,1,7);
nazev:='ADDSTR '+nazev;
end else nazev:=temp;
if nazev='INPUT' then cti(mark)
else if nazev='COPY' then begin
emptyline:=false;
cti(mark);
emptyline:=true;
end
else if nazev='EXEC' then begin
radek:=mark;
rozdel;
prikazy;
com:='';
end
else if nazev='DELETE' then mark:=''
else if nazev='BACKUP' then bak:=mark
else if nazev='RETURN' then mark:=mark+bak
else if copy(nazev,1,4)='LEN=' then begin
delete(nazev,1,4);
val(nazev,strlen,error);
if (error>0) or (strlen>65) then mrk(msgbuf[24]);
end
else if nazev='UPCASE' then upperstr(mark)
else if copy(nazev,1,7)='ADDSTR ' then begin
delete(nazev,1,7);
mark:=mark+nazev;
end
else if nazev='RETI' then mark:=bak+mark
else mrk(msgbuf[56]);
end;
if com='PROMPT' then begin
execom:=true;
getprompt(prompt,true);
end;
if com='PAUSE' then begin
execom:=true;
writeln(msgbuf[14]);
bios(2);
end;
if com='COUNTER' then begin
execom:=true;
if nazev='' then begin
command;
exit;
end;
temp:=nazev;
upperstr(temp);
if (copy(temp,1,4)='IFG ') or (copy(temp,1,4)='IFL ') then begin
delete(nazev,1,4);
nazev:=copy(temp,1,4)+nazev;
end else nazev:=temp;
if nazev='INC' then counter:=succ(counter)
else if nazev='DEC' then counter:=pred(counter)
else if nazev='STR' then str(counter,mark)
else if nazev='SPEC' then begin
writeln(msgbuf[62]);
cti(radek);
val(radek,counter,error);
if error>0 then mrk(msgbuf[75]);
end
else if (copy(nazev,1,4)='IFL ') or (copy(nazev,1,4)='IFG ') then begin
err:=(nazev[3]='L');
delete(nazev,1,4);
p:=pos(' ',nazev);
if upcase(nazev[1])='L' then i:=length(mark) else begin
val(copy(nazev,1,pred(p)),i,error);
if error>0 then begin
mrk(msgbuf[75]);
exit;
end;
end;
if ((counter<=i) and err) or ((counter>=i) and not err) then begin
delete(nazev,1,p);
radek:=nazev;
rozdel;
prikazy;
com:='';
end;
end
else begin
val(nazev,counter,error);
if error>0 then mrk(msgbuf[44]);
end;
end;
if com='GETYN' then begin
execom:=true;
repeat
if nazev<>'' then writeln(nazev);
writeln(msgbuf[40]);
b:=bios(2);
until b<>63;
if b in [89,121] then writeln(msgbuf[41])
else writeln(msgbuf[42],#13#10,msgbuf[79]);
mark:=chr(byte(b in [89,121]) or $30);
end;
if com='INTMSG' then begin
execom:=true;
if nazev='' then begin
command;
exit;
end;
val(nazev,i,error);
if (error>0) or (i<1) or (i>msgcount) then mrk(msgbuf[74]) else mrk(msgbuf[i]);
end;
if com='SAVESTATE' then begin
execom:=true;
if not no_overlay then savestate;
end;
if com='REM' then;
if com='LOADSTATE' then begin
execom:=true;
if not no_overlay then loadstate;
end;
if com='POS' then begin
execom:=true;
if not opnfil then mrk(msgbuf[63]) else total:=p;
end;
if com='FORMAT' then begin
execom:=true;
if nazev<>'' then begin
noname;
exit;
end;
if confirm=default then begin
writeln(msgbuf[80],' ',msgbuf[40]);
b:=bios(2);
end
else if confirm=yes then b:=89 else b:=0;
if b in [89,121] then begin
InLine($01/>$00/$CD/$1E/$C1/$01/>$00/$CD/$21/$C1/$11/$00/$4F/$01/$02/$09/$CD/$42/$C1);
mrk(msgbuf[15]);
bios(2);
drive:='A:';
prompt:='$N>';
radek:='';
end else mrk(msgbuf[79]);
end;
if com='DISKFREE' then begin
execom:=true;
all0:=ptr(bdoshl(27));
if nazev<>'' then begin
noname;
exit;
end;
str(free shl 1:3,mark);
writeln(mark,' ',msgbuf[81]);
end;
if com='FOR' then begin
execom:=true;
loop;
end;
if com='BEEP' then begin
execom:=true;
if nazev='' then i:=1 else val(nazev,i,error);
inline($F5/
$3A/i/
$47/
$0E/$02/
$1E/$07/
$C5/
$D5/
$CD/$05/$00/
$D1/
$C1/
$10/$F7/
$F1);
end;
if com='RND' then begin
execom:=true;
if nazev='' then randomize else begin
val(nazev,i,error);
if error>0 then mrk(msgbuf[74]) else total:=random(i);
end;
end;
if com='MODE' then begin
execom:=true;
if nazev='' then begin
command;
exit;
end;
val(nazev,i,error);
case i of
0: mem[$C6D0]:=64;
1: mem[$C6D0]:=0;
else mrk(msgbuf[72]);
end;
end;
if com='SOUND' then begin
execom:=true;
if nazev='' then begin
command;
exit;
end;
mark:='!%'+nazev;
writeln(mark);
end;
if com='TOTAL' then begin
execom:=true;
if nazev<>'' then begin
if nazev='BACKUP' then bval:=total
else if nazev='RETURN' then total:=bval
else mrk(msgbuf[44]);
exit;
end;
str(total:9:9,mark);
i:=pred(pos('.',mark));
str(total:i:12-i,mark);
i:=pos('.',mark);
mark[I]:=',';
i:=length(mark);
while mark[I]='0' do i:=pred(i);
delete(mark,succ(i),length(mark)-i);
if mark[LENGTH(mark)]=',' then delete(mark,length(mark),1);
writeln(mark);
end;
if com='CLEAR' then begin
execom:=true;
temp:=nazev;
upperstr(temp);
if temp='MSG' then begin
mrk(msgbuf[62]);
cti(nazev);
end;
if nazev='' then begin
total:=0;
mark:='';
end
else begin
val(nazev,vel,error);
if error=0 then total:=vel else mark:=nazev;
end;
end;
if com='CHKDSK' then begin
execom:=true;
if nazev<>'' then begin
noname;
exit;
end;
writeln(msgbuf[15]);
bios(2);
load('CHKDSK.EXE','');
end;
if com='OPEN' then begin
execom:=true;
if (nazev='') or (pos(' ',nazev)=0) then begin
command;
exit;
end;
radek:=copy(nazev,1,pred(pos(' ',nazev)));
delete(nazev,1,pos(' ',nazev));
filename;
{$i-}
opnfil:=true;
if radek='INPUT' then begin
open(pn,nazev);
inp:=true;
if err then begin
opnfil:=false;
exit;
end;
mark:=msgbuf[82];
p:=1;
endoffile:=false;
end
else if radek='OUTPUT' then begin
{$i-}
assign(pn,nazev);
rewrite(pn);
err:=(ioresult>0);
{$i+}
if err then begin
mark:=msgbuf[83];
opnfil:=false;
exit;
end;
mark:=msgbuf[82];
inp:=false;
p:=0;
endoffile:=true;
end
else mrk(msgbuf[73]);
{$i+}
end;
if com='GET' then begin
execom:=true;
if (nazev<>'') and (nazev<>'APPEND') then begin
mrk(msgbuf[24]);
exit;
end;
if opnfil and inp then begin
if endoffile then exit;
{$i-} readln(pn,radek); {$i+}
if ioresult>0 then begin
mark:=msgbuf[83];
exit;
end;
if nazev='' then mark:=radek else mark:=mark+radek;
p:=succ(p);
endoffile:=eof(pn);
end else mrk(msgbuf[63]);
end;
if com='PUT' then begin
execom:=true;
if nazev='' then nazev:=#13#10;
val(nazev,i,error);
if opnfil and not inp then begin
{$i-}
if error>0 then writeln(pn,nazev) else begin
case i of
1: writeln(pn,mark);
2: write(pn,total:9:9);
3: writeln(pn,counter);
4: begin
str(port[144],clock);
writeln(pn,'TIME: ',port[145],':',port[146],':',port[147],':',port[144]);
end;
5: writeln(pn,'DATE: ',port[149],' ',port[148],' ',port[150]);
else mrk(msgbuf[74]);
end;
if ioresult>0 then mark:=msgbuf[83];
end;
p:=succ(p);
{$i+}
endoffile:=true;
end else mrk(msgbuf[63]);
end;
if com='CLOSE' then begin
execom:=true;
if nazev<>'' then begin
noname;
exit;
end;
close(pn);
opnfil:=false;
endoffile:=true;
end;
if (com='ADD') or (com='SUB') or (com='MUL') or (com='DIV') or (com='PWR') or
(com='ABS') or (com='INT') or (com='LN') or (com='AND') or (com='OR') or
(com='XOR') or (com='SHL') or (com='SHR') or (com='MOD') or (com='NOT') or
(com='ROOT') then begin
execom:=true;
numcommands;
end;
if com='MEMFREE' then begin
execom:=true;
if nazev<>'' then begin
noname;
exit;
end;
total:=maxavail;
if total<0 then total:=total+65536.0;
end;
if com='HELP' then if not no_overlay then help;
if com='IF' then begin
execom:=true;
podm;
end;
if com='GETKEY' then begin
execom:=true;
if nazev='' then i:=1 else begin
val(nazev,i,error);
if error>0 then begin
mrk(msgbuf[75]);
exit;
end;
end;
mark:='';
error:=0;
repeat
b:=bios(2);
mark:=mark+chr(b);
error:=succ(error);
until (error=i) or (b in [$0d,$C7]);
end;
if com='SAY' then begin
execom:=true;
writeln(nazev);
end;
if com='CALL' then begin
inline($E5/
$ED/$62/
$22/$22/$C6/
$22/$24/$C6/
$E1);
execom:=true;
if nazev='' then mrk(msgbuf[17]);
repeat
if nazev='' then b:=bios(2)
else begin
if nazev='GO' then b:=27
else if nazev='CALC' then b:=$c2
else if nazev='BASIC' then b:=$c5
else if nazev='DIR' then b:=$c7
else if nazev='THERMOMETER' then b:=$d2
else if nazev='VOLTMETER' then b:=$d3
else if nazev='DATABASE' then b:=$d4
else if nazev='EXEC' then b:=$d6
else if nazev='end' then b:=143
else begin
mrk(msgbuf[24]);
exit;
end;
end;
case b of
$c2: inline($C3/$fb4a);
$d2: inline($C3/$fa67);
$d3: inline($C3/$faf3);
$d4: begin
mrk(msgbuf[18]);
bios(2);
load('DATABASE.COM','');
end;
$c5: inline($C3/$d03c);
$c7: inline($C3/$f413);
$d6: inline($C3/$f558);
143: begin
mrk(msgbuf[32]);
inline($D3/$B8);
end;
27: inline($C7);
end;
until b=114;
end;
if com='SEARCH' then begin
execom:=true;
if nazev='' then begin
command;
exit;
end;
filename;
assign(a,nazev);
{$i-} reset(a); {$i+}
if ioresult>0 then io
else mark:=msgbuf[82];
close(a);
end;
if com='ASC' then begin
execom:=true;
if nazev='' then command else if length(nazev)<>1 then mrk(msgbuf[69]) else total:=total+ord(nazev);
end;
if com='CHR' then begin
execom:=true;
if nazev='' then command else begin
val(nazev,i,error);
if error>0 then mrk(msgbuf[75]) else mark:=mark+chr(i);
end;
end;
if com='AUTO' then begin
execom:=true;
val(nazev,i,error);
if (error>0) or (i>1) then mrk(msgbuf[24]) else mem[$C62A]:=I;
end;
if (com='SAYMSG') or (com='SAYASC') then begin
execom:=true;
if nazev='' then writeln(mark)
else begin
error:=0;
if nazev='C' then i:=counter else val(nazev,i,error);
if (i<1) or (i>length(mark)) or (error>0) then mrk(msgbuf[24])
else begin
if com='SAYASC' then total:=total+ord(mark[I]) else writeln(mark[I]);
end;
end;
end;
if com='COPY' then begin
execom:=true;
if nazev<>'' then begin
noname;
exit;
end;
load('COPY.EXE','');
end;
if com='VAL' then begin
execom:=true;
if nazev<>'' then begin
noname;
exit;
end;
b:=pos(',',mark);
if b>0 then mark[b]:='.';
val(mark,total,error);
if error>0 then mrk(msgbuf[61]);
end;
if (com='DEL') or (com='DELETE') or (com='ERA') or (com='ERASE') then begin
if not no_overlay then era;
execom:=true;
end;
if (com='REN') or (com='RENAME') then begin
if pos(' ',nazev)=0 then mrk(msgbuf[33])
else if not no_overlay then
ren(copy(nazev,1,pred(pos(' ',nazev))),copy(nazev,succ(pos(' ',nazev)),length(nazev)-pos(' ',nazev)));
execom:=true;
end;
if com='CLS' then begin
write(#26);
execom:=true;
end;
if (com='XPOS') or (com='YPOS') then begin
execom:=true;
if nazev<>'' then begin
noname;
exit;
end;
if com='XPOS' then total:=mem[$C6CD] else total:=mem[$C6CE];
end;
if com='LOCATE' then begin
execom:=true;
if nazev<>'' then begin
noname;
exit;
end;
if (total<1.0) or (total>80.24) then mrk(msgbuf[70]) else setpos(trunc(total),trunc(frac(total)*100));
end;
if com='TRANSLATE' then begin
if not no_overlay then asc;
execom:=true;
end;
if (com='CREATE') or (com='WRITE') then begin
if not no_overlay then wrt;
execom:=true;
end;
if com='JOIN' then begin
if not no_overlay then join;
execom:=true;
end;
if com='TIME' then begin
str(port[144],clock);
mark:=msgbuf[54]+mystr(port[145])+':'+mystr(port[146])+':'+mystr(port[147])+','+mystr(port[144]);
writeln(mark);
execom:=true;
end;
if com='DATE' then begin
mark:=msgbuf[55]+mystr(port[149])+' '+mystr(port[148])+'  ';
if (port[150]>=84) and (port[150]<=99) then mark:=mark+mystr(port[150]+1900)
else mark:=mark+mystr(port[150]+2000);
execom:=true;
end;
if com='ATTR' then begin
if not no_overlay then ochrana;
execom:=true;
end;
if com='VER' then begin
mrk(msgbuf[21]);
execom:=true;
end;
if com='MSRFUNC' then begin
execom:=true;
if not no_overlay then measure;
end;
if com='SIZEOF' then begin
size;
execom:=true;
end;
if com='KEYB' then begin
if nazev='' then command
else begin
if nazev='COMPUTER' then mem[$C835]:=0
else if nazev='LITERARY' then mem[$C835]:=1
else mrk(msgbuf[34]);
end;
execom:=true;
end;
if (com='LIST') or (com='PRINT') then begin
if not no_overlay then list;
execom:=true;
end;
if com='SORT' then
if not no_overlay then sortfile;
if com='ECHO' then begin
execom:=true;
if nazev='ON' then if hod then writeln(msgbuf[22]) else hod:=true;
if nazev='OFF' then if not hod then writeln(msgbuf[23]) else hod:=false;
if nazev='' then if hod then writeln(msgbuf[84]) else writeln(msgbuf[85]);
if (nazev<>'') and (nazev<>'ON') and (nazev<>'OFF') then writeln(msgbuf[36]);
end;
if (com='EXIT') or (com='QUIT') then execom:=true;
if com='GOTO' then gotolabel;
if not execom and not no_overlay then load(com,nazev);
end;
begin
if no_overlay then halt;
ldbuf;
drive:='A:';
bios(8,0);
mark:='';
hod:=true;
total:=0;
opnfil:=false;
counter:=0;
emptyline:=true;
strlen:=65;
bak:='';
bval:=0;
abort:=false;
batchlevel:=0;
confirm:=default;
crtinit;
clearscr;
prompt:='$N>';
repeat
execom:=false;
com:='';
nazev:='';
getprompt(radek,false);
write(radek);
i:=strlen;
strlen:=65;
cti(radek);
strlen:=i;
writeln;
rozdel;
if length(com)>1 then
if (copy(com,pred(length(com)),2)='/?') and (nazev='') then help;
if com<>'' then prikazy;
until (com='EXIT') or (com='QUIT');
crtexit;
bdos(0);
end.