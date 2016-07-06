program DupDisk;
type strn=string[8];
buftype=array[0..maxint] of byte;
var temp:array[1..128] of byte;
buf:buftype;
tbuf:array[0..8191] of byte absolute $D000;
bufinx,tbufinx,track,sector:integer;
code,begintrack,beginsec:byte;
fullbuf:boolean;
FUNCTION WrProt:BOOLEAN;
VAR Protection:BOOLEAN;
BEGIN
InLine(
$01/$01/$09/
$CD/$42/$C1/
$E6/$40/
$28/$02/
$3E/$01/
$32/Protection
);
WrProt:=Protection;
END;
procedure setsec;
begin
InLine(
$ED/$4B/track/
$CD/$1E/$C1/
$ED/$4B/sector/
$CD/$21/$C1);
end;
procedure rsdrive;
begin
InLine(
$0E/$0D/
$CD/$05/$00);
end;
function getkey:char;
begin
getkey:=upcase(chr(bios(2)));
end;
procedure handle(var code:byte);
var ch:char;
begin
case code of
1: writeln('Vadn'#152' disk;');
2: writeln('Chr'#160'n'#136'n'#160' disketa;');
3: writeln('Disk nen'#161' zalo'#145'en;');
4: writeln('baterie je slab ;');
end;
repeat
writeln('P'#169'eru'#168'it, Znovu, Ignoruj');
ch:=getkey;
until (ch in ['P','Z','I']);
case ch of
'P': code:=1;
'Z': code:=2;
'I': code:=3;
end;
end;
function readsec:byte;
var errcode:byte;
begin
InLine(
$CD/setsec/
$CD/$27/$C1/
$32/errcode);
if errcode>0 then handle(errcode);
readsec:=errcode;
end;
function writesec:byte;
var errcode:byte;
begin
InLine(
$CD/setsec/
$0E/$02/
$CD/$2A/$C1/
$32/errcode);
if errcode>0 then handle(errcode);
writesec:=errcode;
end;
procedure inc_sec_count;
begin
sector:=succ(sector);
if sector=40 then begin
track:=succ(track);
sector:=0;
end;
end;
procedure insertdisk(disktype:strn);
var b:boolean;
begin
repeat
writeln('Vlo'#145' ',disktype,' disk');
bios(2);
b:=wrprot;
if (disktype='zdrojov'#152) and not b then
writeln('zdrojov'#152' disk nen'#161' chr'#160'n'#136'n proti z'#160'pisu');
until ((disktype='zdrojov'#152) and b) or (disktype='c'#161'lov'#152);
rsdrive;
end;
Procedure GenError(errortype,code:byte);
begin
InLine(
$ED/$5B/code/
$E1/
$22/$CE/$00/
$3A/errortype/
$FE/$01/
$CC/$7B/$20/
$FE/$02/
$CC/$70/$20/
$FE/$03/
$CC/$59/$20/
$FE/$04/
$CC/$A9/$20);
end;
begin
writeln('DupDisk verze 2.0, program pro kop'#161'rov'#160'n'#161' cel'#152'ch disket');
writeln('COPYRIGHT (C) 1996-97 Petr '#169'eh'#160'k');
InLine($3E/$70/$ED/$39/$38);
writeln('pozor! po zapo'#135'et'#161' kop'#161'rov'#160'n'#161' se sma'#145'ou');
writeln('data ze z'#160'znamn'#161'ku, telefonn'#161'ho seznamu a di'#160#169'e.');
writeln('stiskni mezeru chce'#168'-li opravdu pokra'#135'ovat.');
if bios(2)<>32 then bdos(0);
insertdisk('zdrojov'#152);
track:=0;
sector:=0;
repeat

bios(11, addr(temp));
beginsec:=sector;
begintrack:=track;
bufinx:=0;
tbufinx:=0;
fullbuf:=false;
repeat
repeat
code:=readsec;
until code<>2;
if code=1 then generror(2,$04);
if code=3 then
if not fullbuf then bufinx:=bufinx+128
else tbufinx:=tbufinx+128
else begin
if not fullbuf then begin
move(temp,buf[bufinx],$80);
bufinx:=bufinx+$80;
end
else begin
move(temp,tbuf[TBUFINX],$80);
tbufinx:=tbufinx+$80;
end;
end;
inc_sec_count;
if bufinx=$8000 then fullbuf:=true;
until tbufinx=8192;
bufinx:=0;
fullbuf:=false;
tbufinx:=0;
insertdisk('c'#161'lov'#152);
track:=begintrack;
sector:=beginsec;
bios(11, addr(temp));
repeat
if not fullbuf then begin
move(buf[bufinx],temp,$80);
bufinx:=bufinx+$80;
end
else begin
move(tbuf[TBUFINX],temp,$80);
tbufinx:=tbufinx+$80;
end;
repeat
code:=writesec;
until code<>2;
if code=1 then generror(2,$F0);
inc_sec_count;
if bufinx=$8000 then fullbuf:=true;
until tbufinx=8192;
insertdisk('zdrojov'#152);
until (track=160) and (sector=0);
writeln('Duplik'#160't vyhotoven.');
bdos(0);
end.