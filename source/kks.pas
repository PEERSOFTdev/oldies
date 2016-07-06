program kks;
const msg:string[38]='p©eklada‡ k¢dov˜ch str nek, verze 1.1'#0;
nofiles:string[11]='‘ dn‚ texty';
scp:byte=1;
tcp:byte=3;
type fcb=record
reserved:byte;
name:array[1..11]of char;
ex,s1,s2,rc:byte;
map:array[1..8]of integer;
dirw:integer;
dirmsb:byte;
end;
strn=string[12];
anystr=string[255];
var help:anystr;
files:array[1..256] of strn;
marks:array[1..256] of boolean;
buf:array[1..$4000] of char;
pom:strn;
p,key,free,count,srchinx,marked,fkval:integer;
col:byte;
error,found,mark:boolean;
mfcb:fcb;
Fk_Table:INTEGER ABSOLUTE $C622;
FK_Help:INTEGER ABSOLUTE $C628;
Where:INTEGER ABSOLUTE $C666;
auto:byte absolute $C62A;
FUNCTION FindFirst(FN:STRN;SrchType:BYTE;VAR MFCB:FCB;VAR FFound:STRN):BOOLEAN;
VAR Code:BYTE;
BEGIN
FN:=FN+#0;
InLine(
$F5/
$C5/
$D5/
$E5/
$3A/SrchType/
$08/
$3E/$06/
$11/FN+1/
$D9/
$CD/$08/$00/
$32/Code/
$D5/
$ED/$5B/FFound/
$D5/
$13/
$01/$0C/$00/
$ED/$B0/
$D1/
$3E/$0C/
$12/
$D1/
$1B/
$EB/
$ED/$5B/MFCB/
$01/$24/$00/
$ED/$B0/
$E1/
$D1/
$C1/
$F1);
IF Pos(#0,FFound)>0 THEN
FFound:=Copy(FFound,1,Pred(Pos(#0,FFound)));
FindFirst:=(Code=0);
END;
FUNCTION FindNext(VAR MFCB:FCB;VAR FFound:STRN):BOOLEAN;
VAR Code:BYTE;
BEGIN
InLine(
$F5/
$C5/
$D5/
$E5/
$08/
$3E/$07/
$D9/
$CD/$08/$00/
$32/Code/
$D5/
$ED/$5B/FFound/
$D5/
$13/
$01/$0C/$00/
$ED/$B0/
$D1/
$3E/$0C/
$12/
$D1/
$1B/
$EB/
$ED/$5B/MFCB/
$01/$24/$00/
$ED/$B0/
$E1/
$D1/
$C1/
$F1
);
IF Pos(#0,FFound)>0 THEN
FFound:=Copy(FFound,1,Pred(Pos(#0,FFound)));
FindNext:=(Code=0);
END;
FUNCTION GetFree:INTEGER;
VAR
P:^BYTE;
I,J,MASK:BYTE;
NFB:INTEGER;
BEGIN
InLine(
$0E/$0D /
$CD/$05/$00);
P:=Ptr(BDOSHL(27));
NFB:=0;
FOR I:=1 TO 50 DO BEGIN
Mask:=$80;
FOR J:=1 TO 8 DO BEGIN
IF(P^ AND MASK)=0 THEN NFB:=Succ(NFB);
Mask:=Mask SHR 1;
END;
P:=Ptr(Succ(Ord(P)));
END;
GetFree:=NFB SHL 1;
END;
procedure prstr(s:anystr);
begin
InLine(
$3A/s/
$B7/
$C8/
$21/s+1/
$4F/
$06/$00/
$E5/
$09/
$36/$00/
$E1/
$01/$02/$0B/
$C3/$42/$C1);
end;
procedure prstrln(s:anystr);
begin
prstr(s+#13#10);
end;
PROCEDURE Con_Ctl_Fn(S:anystr);
BEGIN
S:=S+#0;
InLine(
$21/S+1/
$01/$0F/$0B/
$CD/$42/$C1);
END;
function wrprot:boolean;
var permission:boolean;
begin
InLine(
$01/$01/$09/
$CD/$42/$C1/
$E6/$40/
$28/$02/
$3E/$FF/
$32/permission);
wrprot:=permission;
end;
procedure expand(var fn:strn);
var p,i:byte;
begin
i:=pos('.',fn);
p:=pos('*',fn);
while p>0 do begin
if (i>0) and ((p=1) or (i-p>1)) then delete(fn,succ(p),pred(i-p))
else if ((i>0) and (p>i)) or (i=0) then
delete(fn,succ(p),length(fn)-p);
fn[p]:='?';
i:=pos('.',fn);
p:=pos('*',fn);
end;
if i>0 then begin
for p:=1 to succ(8-i) do insert('?',fn,i);
delete(fn,pos('.',fn),1);
end;
for p:=1 to 11-length(fn) do fn:=fn+'?';
for i:=1 to 11 do fn[i]:=upcase(fn[i]);
end;
procedure cti(var s:strn);
var buf:array[1..14] of byte;
begin
buf[1]:=12;
bdos(10,addr(buf));
move(buf[2],s,succ(buf[2]));
end;
procedure saycancel;
begin
InLine(
$01/$06/$0B/
$CD/$42/$C1);
end;
function searchfile:boolean;
var i:integer;
j:byte;
s:strn;
found:boolean;
begin
found:=false;
for i:=succ(srchinx) to count do begin
s:=files[i];
expand(s);
found:=true;
for j:=1 to 11 do
if (pom[j]<>s[j]) and (pom[j]<>'?') then found:=false;
if found then begin
searchfile:=true;
srchinx:=i;
exit;
end;
end;
prstr('soubor nelze naj¡t');
searchfile:=false;
end;
procedure readdir;
begin
free:=getfree;
count:=0;
error:=not findfirst('*.txt',0,mfcb,pom);
while not error do begin
count:=succ(count);
files[count]:=pom;
error:=not findnext(mfcb,pom);
end;
repeat
found:=false;
for p:=2 to count do
if files[pred(p)]>files[p] then begin
pom:=files[pred(p)];
files[pred(p)]:=files[p];
files[p]:=pom;
found:=true;
end;
until not found;
p:=1;
col:=0;
fillchar(marks,256,0);
if count=0 then prstrln(nofiles) else con_ctl_fn(files[1]);
end;
function menu(choices:anystr; start:byte):byte;
type strptr=^anystr;
var numchoices,inx,strlen,count,bval:byte;
menuitems:array[1..127] of strptr;
begin
fk_table:=fkval;
numchoices:=0;
inx:=1;
count:=0;
strlen:=length(choices);
repeat
if (choices[inx]=';') or (inx=strlen) then begin
if (choices[inx]<>';') and (inx=strlen) then begin
inx:=succ(inx);
count:=succ(count);
end;
choices[pred(inx-count)]:=chr(count);
numchoices:=succ(numchoices);
menuitems[numchoices]:=ptr(addr(choices[pred(inx-count)]));
count:=0;
end
else count:=succ(count);
inx:=succ(inx);
until inx>strlen;
inx:=start;
repeat
prstrln(menuitems[inx]^);
case bios(2) of
129,132: begin
inx:=pred(inx);
if inx=0 then begin
inx:=1;
prstrln('!%t2500/50*1');
end;
end;
130,136: begin
inx:=succ(inx);
if inx>numchoices then begin
inx:=numchoices;
prstrln('!%t2500/50*1');
end;
end;
13: begin
menu:=inx;
fk_table:=0;
exit;
end;
27: begin
menu:=0;
fk_table:=0;
exit;
end;
else prstrln('Pohyb ¨ipkami; volba entrem; ESC zru¨¡ menu;');
end;
until false;
end;
procedure selectcp(source:boolean; var saveto:byte);
var bval:byte;
begin
bval:=saveto;
if source then prstrln('Ze kter‚ho k¢du p©ev dˆt?')
else prstrln('Do kter‚ho k¢du p©ev dˆt?');
saveto:=menu('Windous;Latin 2;Kamenick˜ch;Bez diakritiky',bval);
if saveto=0 then begin
saycancel;
saveto:=bval;
exit;
end;
if saveto=bval then prstrln('nezmˆnˆno') else prstrln('zmˆna provedena');
end;
procedure convertfile(fname:strn);
const cps:array[1..4] of string[45]=
('ÈüéïäÏèìÌÅÍ¾åÄÁÉžŽôöÓùÚýÖÜŠ¼ÝØáíóúòÒÙÔšøàÀ§',
'¬‚Ô„Ò›ŸØ·‘Ö–’Žµ§¦“”à…éì™šæ•íüœ ¡¢£åÕÞâçýêèõ',
'€‚ƒ„…†‡ˆ‰Š‹ŒŽ‘’“”•–—˜™š›œžŸ ¡¢£¤¥¦§¨©ª«­',
'CuedaDTceELIulAAEzZooOuUyOUSOYRtaiounNUOsrrR ');
var f:file;
p:byte;
blocks,j:integer;
function getcode(tp:byte):char;
var c:char;
begin
inline(
$C5/
$E5/
$ED/$4B/tcp/
$0D/
$06/$2E/
$ED/$4C/
$3A/tp/
$81/
$4F/
$21/cps/
$09/
$7E/
$32/c/
$E1/
$C1);
getcode:=c;
end;
begin
while wrprot do begin
prstrln('Disk chr nˆn proti z pisu. Odstra¤ ochranu a stiskni cokoli');
bios(2);
end;
prstrln('P©ev d¡m '+fname);
assign(f,fname);
{$i-} reset(f); {$i+}
if ioresult>0 then begin
prstrln('soubor nelze naj¡t');
exit;
end;
while not eof(f) do begin
{$i-} blockread(f,buf,$80,blocks); {$i+}
if ioresult>0 then begin
close(f);
prstrln('Chyba: nelze ‡¡st ze souboru');
exit;
end;
for j:=1 to blocks shl 7 do begin
p:=pos(buf[j],cps[scp]);
if p>0 then buf[j]:=getcode(p);
end;
seek(f,filepos(f)-blocks);
blockwrite(f,buf,blocks);
end;
close(f);
end;
PROCEDURE Con_Ctl_SpChar (Ch : CHAR);
BEGIN
InLine(
$3A/CH/
$5F/
$01/$0C/$0B/
$CD/$42/$C1);
END; {Con_Ctl_SpChar}
begin
auto:=$ff;
fkval:=fk_table;
prstrln('!%s1kks!%s0 verze 1.1');
prstrln('Copyright (C) 2000 PEERSOFT.');
help:='vyhled v n¡'#0#0+
'ozna‡en¡ souboru'#0+
'volba zdrojov‚ho k¢du'#0+
'volba c¡lov‚ho k¢du'#0+
'nov˜ disk'#0#0+
'p©evod'#0+
'hled n¡ pokra‡uje'#0#0+
'obr cen¡ v˜bˆru'#0#0#0#0#0#0;
fk_table:=0;
where:=succ(addr(msg));
fk_help:=succ(addr(help));
prstrln('vlo‘ disk s p©ev dˆn˜mi texty a stiskni cokoli');
bios(2);
readdir;
repeat
key:=bios(2);
case key of
129: if count=0 then prstrln(nofiles) else begin
col:=0;
if p=1 then p:=count else p:=pred(p);
if marks[p] then prstrln('!%t500/50*5');
con_ctl_fn(files[p]);
end;
130: if count=0 then prstrln(nofiles) else begin
col:=0;
if p=count then p:=1 else p:=succ(p);
if marks[p] then prstrln('!%t500/50*5');
con_ctl_fn(files[p]);
end;
132,136: if count=0 then prstrln(nofiles) else begin
if (key=132) and (col>0) then col:=pred(col);
if (key=136) and (col<=length(files[p])) then col:=succ(col);
if (col=0) or (col>length(files[p])) then prstrln('!%e16')
else con_ctl_spchar(files[p][col]);
end;
141,142: if count=0 then prstrln(nofiles) else begin
col:=0;
if key=141 then p:=1 else p:=count;
if marks[p] then prstrln('!%t500/50*5');
con_ctl_fn(files[p]);
end;
$A1: if count=0 then prstrln(nofiles) else con_ctl_fn(files[p]);
$c0,$d0: if count=0 then prstrln(nofiles) else begin
col:=0;
if key=$c0 then begin
prstrln('co m m hledat');
cti(pom);
if pom='' then saycancel else begin
for key:=1 to length(pom) do pom[key]:=upcase(pom[key]);
expand(pom);
srchinx:=0;
end;
end;
if searchfile then begin
p:=srchinx;
if marks[p] then prstrln('!%t500/50*5');
con_ctl_fn(files[p]);
end;
end;
$C5: begin
prstrln('vlo‘ nov˜ disk a stiskni cokoli');
bios(2);
readdir;
end;
$c2: if count=0 then prstrln(nofiles) else begin
marks[p]:=not marks[p];
if not marks[p] then write('ne');
prstrln('ozna‡eno');
end;
$D2: if count=0 then prstrln(nofiles) else begin
marked:=0;
for key:=1 to count do begin
marks[key]:=not marks[key];
if marks[key] then marked:=succ(marked);
end;
if marked=0 then prstrln('v¨echny soubory jsou neozna‡en‚')
else if marked=count then prstrln('v¨echny soubory jsou ozna‡en‚')
else begin
writeln(marked);
prstrln('ozna‡en˜ch soubor–,');
writeln(count-marked);
prstrln('neozna‡en˜ch soubor–');
end;
end;
$c7: if count=0 then prstrln(nofiles) else begin
col:=0;
mark:=false;
for key:=1 to count do if marks[key] then begin
convertfile(files[key]);
mark:=true;
end;
if not mark then convertfile(files[p]);
prstrln('oukej');
end;
$c3: selectcp(true,scp);
$c4: selectcp(false,tcp);
27: bdos(0);
end;
until false;
end.
