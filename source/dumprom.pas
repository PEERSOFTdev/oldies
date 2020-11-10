program dumproms;
const page_size=4096;
var buf:array[1..page_size] of byte;
f:file;
bank,page:byte;
procedure dma0move(source,dest,bcnt:integer; sb,db:byte);
begin
InLine(
$C5/
$D5/
$E5/
$2A/source/
$22/$0003/$0000/
$ED/$5B/dest/
$ED/$4B/bcnt/
$ED/$29/$20/
$ED/$21/$21/
$ED/$19/$23/
$ED/$11/$24/
$ED/$09/$26/
$ED/$01/$27/
$3A/sb/
$ED/$39/$22/
$3A/db/
$ED/$39/$25/
$3E/$02/
$ED/$39/$31/
$ED/$38/$30/
$E6/$EF/
$F6/$40/
$ED/$39/$30/
$E1/
$D1/
$C1);
end;
begin
assign(f,'a4rom.dmp');
{$i-} rewrite(f); {$i+]
if ioresult>0 then begin
writeln('unable to create dump file');
halt;
end;
for bank:=0 to 3 do
for page:=0 to 15 do begin
writeln('bank ',bank);
dma0move(page*4096, addr(buf), page_size, bank, 5);
{$i-} blockwrite(f,buf,page_size shr 7); {$i+}
if ioresult>0 then begin
writeln('unable to write buffer');
halt;
end;
end;
close(f);
writeln('all ROM pages dumped successfully');
end.
