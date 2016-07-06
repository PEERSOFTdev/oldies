program copy;
var f:file;
buf:array[0..maxint] of byte;
blocks,fpos:integer;
changes:byte;
fn1,fn2:string[12];
diskchange,feof,ok:boolean;
procedure getline(var s);
var temp:string[12] absolute s;
buf:array[1..14] of byte;
begin
buf[1]:=12;
bdos(10,addr(buf));
move(buf[2],temp,succ(buf[2]));
end;
procedure returntosystem;
begin
writeln('Vlo‘ syst‚movou disketu a stiskni cokoli');
bios(2);
assign(f,'eur.com');
{$i-} execute(f); {$i+}
writeln(#7'Chyba: nelze spustit syst‚m');
end;
begin
writeln('Vlo‘ jm‚no kop¡rovan‚ho souboru');
getline(fn1);
if fn1='' then returntosystem;
writeln('Vlo‘ jm‚no nov‚ho souboru. Pr zdn˜ © dek zachov  p–vodn¡ jm‚no.');
getline(fn2);
if fn2='' then fn2:=fn1;
writeln('’ dat v˜mˆnu diskety? y = ano');
diskchange:=(bios(2) in [89,121]);
fpos:=0;
changes:=0;
repeat
if diskchange then begin
writeln('Vlo‘ zdrojov˜ disk');
bios(2);
end;
assign(f,fn1);
{$i-} reset(f); {$i+}
if ioresult>0 then begin
writeln(#7'Chyba: nelze naj¡t zdrojov˜ soubor');
returntosystem;
end;
seek(f,fpos);
{$i-} blockread(f,buf,256,blocks); {$i+}
if ioresult>0 then begin
close(f);
writeln(#7'Chyba: nelze ‡¡st ze souboru');
returntosystem;
end;
fpos:=filepos(f);
feof:=eof(f);
close(f);
if diskchange then begin
writeln('Vlo‘ c¡lov˜ disk');
bios(2);
end;
ok:=true;
repeat
assign(f,fn2);
{$i-} reset(f); {$i+}
if ioresult>0 then
if changes=0 then begin
{$i-} rewrite(f); {$i+}
if ioresult>0 then begin
writeln(#7'Chyba: soubor nelze vytvo©it');
returntosystem;
end;
end else begin
writeln(#7'Pozor: toto nen¡ spr vn  c¡lov  disketa.');
writeln('Vlo‘te spr vnou disketu a stisknˆte cokoli');
bios(2);
ok:=false;
end else seek(f,fpos-blocks);
until ok;
{$i-} blockwrite(f,buf,blocks); {$i+}
if ioresult>0 then begin
close(f);
writeln(#7'Chyba: nelze zapisovat do souboru');
returntosystem;
end;
changes:=succ(changes);
until feof;
close(f);
writeln('Kopie vyhotovena.');
if diskchange then writeln('Po‡et disketov˜ch v˜mˆn: ',changes);
returntosystem;
end.
