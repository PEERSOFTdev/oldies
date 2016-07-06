const
ok=0;
opsys=1;
basic=2;
builtfunc=4;
spprog=8;
spdata=16;
function scanpage(page:byte):byte;
var chksum:byte;
begin
InLine(
$F3/
$ED/$38/$38/
$F5/
$C5/
$E5/
$3A/PAGE/
$ED/$39/$38/
$01/$FF/$0F/
$21/$00/$D0/
$AF/
$86/
$23/
$0B/
$CB/$78/
$28/$F9/
$32/CHKSUM/
$E1/
$C1/
$F1/
$ED/$39/$38/
$FB);
scanpage:=chksum;
end;
function scanrom:byte;
var status,sum,i:byte;
begin
sum:=0;
status:=0;
for i:=$0B to $12 do sum:=sum+scanpage(i);
if sum<>0 then status:=status or opsys;
sum:=0;
for i:=$7D to $7F do sum:=sum+scanpage(i);
if sum<>0 then status:=status or basic;
sum:=0;
for i:=$00 to $0A do sum:=sum+scanpage(i);
if sum<>0 then status:=status or builtfunc;
sum:=0;
for i:=$73 to $7C do sum:=sum+scanpage(i);
if sum<>0 then status:=status or spprog;
sum:=0;
for i:=$13 to $32 do sum:=sum+scanpage(i);
if sum<>0 then status:=status or spdata;
scanrom:=status;
end;
begin
writeln('sebekontrola');
writeln(scanrom);
end.