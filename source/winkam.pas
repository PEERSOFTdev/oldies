{
Toto je ten program Winkam, kter˜ mˆl slou‘it k p©evodu soubor– z k¢du Windows
do k¢du Kamenick˜ch. Myslel jsem, ‘e jsem si ho omylem vymazal a teƒ jsem ho tu
na¨el. Ale ne aby v s napadlo pou‘¡vat ho m¡sto !%S1KKS!%S0! Berte to u‘
jenom jako vzpom¡nku.
}
program winkam;
type filestr=string[12];
var infname,outfname:filestr;
buf:array[1..$4000] of byte;
f1,f2:file;
len,i:integer;
const table:string[45]=
'ÈüéïäÏèìÌÅÍ¾åÄÁÉžŽôöÓùÚýÖÜŠ¼ÝØáíóúòÒÙÔšøàÀ§';
procedure getstr(var s:filestr);
var buf:array[1..14] of byte;
begin
buf[1]:=12;
bdos(10,addr(buf));
move(buf[2],s,succ(buf[2]));
end;
begin
writeln('Vlo‘ jm‚no p©ev dˆn‚ho souboru');
getstr(infname);
assign(f1,infname);
{$i-} reset(f1); {$i+}
if ioresult>0 then begin
writeln(#7'Chyba: soubor nelze naj¡t');
halt;
end;
repeat
writeln('Vlo‘ jm‚no v˜stupn¡ho souboru');
getstr(outfname);
if infname=outfname then writeln('Pozor: jm‚na se mus¡ li¨it.');
until infname<>outfname;
assign(f2,outfname);
{$i-} rewrite(f2); {$i+}
if ioresult>0 then begin
close(f1);
writeln(#7' Chyba: soubor nelze vytvo©it');
halt;
end;
while not eof(f1) do begin
fillchar(buf,16384,26);
       blockread(f1,buf,$80,len);
for i:=1 to len shl 7 do
if pos(chr(buf[i]),table)>0 then buf[i]:=pred(pos(chr(buf[i]),table) or $80);
blockwrite(f2,buf,len);
end;
close(f1);
close(f2);
writeln('hotovo');
end.
