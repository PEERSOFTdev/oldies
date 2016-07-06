program help;
type anystr=string[255];
inxrec=record
cmdname:string[9];
l_start:integer;
end;
var a:text;
line:string[80];
f:file of inxrec;
cmdinx:array[1..1000] of inxrec;
inxmax,i:integer;
procedure return;
begin
writeln('nahr v m syst‚m, ‡ekej');
mem[$C62A]:=0;
close(a);
assign(a,'eur.com');
{$i-} execute(a); {$i+}
if ioresult>0 then begin
writeln(#7'Chyba: n vrat do syst‚mu nelze prov‚st');
halt;
end;
end;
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
$01/$00/$0B/
$CD/$42/$C1);
end;
procedure makeindx;
var line:string[80];
lc:integer;
begin
inxmax:=0;
lc:=0;
while not eof(a) do begin
readln(a,line);
lc:=succ(lc);
if line[1] in ['A'..'Z'] then begin
inxmax:=succ(inxmax);
with cmdinx[inxmax] do begin
cmdname:=line;
l_start:=succ(lc);
end;
end;
end;
end;
procedure menu(var currit:integer);
begin
repeat
prstr(cmdinx[currit].cmdname);
case bios(2) of
129,132:
if currit=1 then currit:=inxmax else currit:=pred(currit);
130,136:
if currit=inxmax then currit:=1 else currit:=succ(currit);
13: exit;
27: return;
end;
until false;
end;
procedure readhelp(cnum:integer);
var textbuf:array[1..100] of string[80];
inx:byte;
i:integer;
begin
{$i-}
reset(a);
for i:=1 to pred(cmdinx[cnum].l_start) do readln(a,line);
inx:=1;
repeat
readln(a,line);
if line[1]=' ' then begin
textbuf[inx]:=copy(line,2,255);
inx:=succ(inx);
end;
until (line[1]<>' ') or eof(a);
for i:=1 to pred(inx) do writeln(textbuf[i]);
writeln('!%w50');
end;
begin
mem[$C62A]:=1;
if paramcount=0 then begin
writeln(#7'Chyba: nespr vn‚ spu¨tˆn¡ programu');
return;
end;
line:=paramstr(1);
if copy(line,1,2)<>'`~' then begin
writeln(#7'Chyba: nespr vn‚ spu¨tˆn¡ programu');
return;
end;
delete(line,1,2);
assign(a,'eur.hlp');
{$i-} reset(a); {$i+}
if ioresult>0 then begin
writeln(#7'Chyba: soubor n povˆdy nenalezen');
return;
end;
assign(f,'eur_hlp.inx');
{$i-} reset(f); {$i+}
if ioresult>0 then begin
writeln('Indexuji n povˆdu, ‡ekej');
makeindx;
{$i-} rewrite(f); {$i+}
if ioresult>0 then begin
writeln(#7'Chyba: index nelze zapsat');
return;
end;
for i:=1 to inxmax do write(f,cmdinx[i]);
close(f);
end else begin
inxmax:=0;
while not eof(f) do begin
inxmax:=succ(inxmax);
read(f,cmdinx[inxmax]);
end;
close(f);
if inxmax=0 then begin
writeln(#7'Chyba: index je po¨kozen');
{$i-} erase(f); {$i+}
end;
end;
if line<>'HELP' then begin
for i:=1 to length(line) do line[i]:=upcase(line[i]);
delete(line,pred(length(line)),2);
i:=1;
while (cmdinx[i].cmdname<>line) and (i<=inxmax) do i:=succ(i);
if i>inxmax then begin
writeln(#7'Chyba: nezn m˜ p©¡kaz');
return;
end;
readhelp(i);
return;
end else begin
i:=1;
repeat
menu(i);
readhelp(i);
until false;
end;
end.