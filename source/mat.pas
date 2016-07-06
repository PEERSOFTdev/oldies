program mat;
type radka=string[65];
numstr=string[3];
devtype=(printer,_file,none);
{$i kb.inc}
{$i sys.inc}
a:text;
ch:char;
isfile:boolean;
device:devtype;
radek,nazev,kdejsem:radka;
line:string[255];
buf:array[1..500] of radka;
i,j,k,m:integer;
b,l,ll:byte;
help:string[255];
procedure cti(var s:radka);
var buf:array[1..255] of byte;
i:integer;
begin
buf[1]:=65;
bdos(10, addr(buf));
move(buf[2],s,succ(buf[2]));
end;
function nstr(i:integer):numstr;
var s:numstr;
begin
str(i,s);
nstr:=s;
end;
procedure prstr(s:radka);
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
procedure prstrln(s:radka);
begin
pntmod:=0;
prstr(s+#13#10);
pntmod:=3;
end;
procedure say(c:char);
begin
if c in [#32..#169] then splmod:=1;
if c=' ' then prstrln('!%t600/10*2') else
inline($F5/$C5/$D5/$3A/c/$5F/$01/$0C/$0B/$CD/$42/$C1/$D1/$C1/$F1);
if c in [#32..#169] then splmod:=0;
end;
procedure prn;
begin
prstrln('nab'#161'dka:'+#13+'!%t1000/100*1');
prstrln('tisk = !%s1p!%s0;');
if isfile then prstrln('soubor = !%s1f!%s0;');
b:=bios(2);
if b in [80,112] then begin
prstrln('tisk rna');
device:=printer;
end else if (b in [70,102]) and isfile then begin
prstrln('soubor');
device:=_file;
end else begin
prstrln('p©¡kaz zru¨en');
device:=none;
end;
end;
procedure del;
begin
if ll=1 then begin
prstrln('!%t1000/100*1');
exit;
end else begin
say(buf[I][pred(ll)]);
delete(buf[I],pred(ll),1);
ll:=pred(ll);
end;
end;
begin
for i:=1 to 500 do buf[I]:='';
i:=1;
ll:=1;
isfile:=false;
prstrln('copyright (c) 1995,2003, matematick'#152' program, verze 2.5');
prstrln('Pracovat se souborem, ano nebo ne?');
b:=bios(2);
if b in [89,121] then begin
prstrln('ano');
prstrln('jm'#130'no souboru');
cti(nazev);
assign(a,nazev);
{$i-} reset(a); {$i+}
if ioresult=0 then begin
prstrln('Soubor ji‘ existuje. Chcete jej na‡¡st a pou‘¡vat d le,');
prstrln('ano nebo ne?');
b:=bios(2);
if b in [89,121] then begin
prstrln('ano');
prstrln('na‡¡t m soubor, ‡ekej');
while not eof(a) and (i<=500) do begin
readln(a,line);
if length(line)>65 then prstrln('Pozor: © dek del¨¡ ne‘ 65 znak–');
buf[I]:=copy(line,1,65);
i:=succ(i);
end;
close(a);
end else begin
prstrln('ne');
prstrln('p©¡kaz zru¨en');
end;
end;
{$i-} rewrite(a); {$i+}
if ioresult>0 then prstrln('Chyba: soubor nelze vytvo©it') else isfile:=true;
end else prstrln('ne');
auto_browse:=1;
prstrln('matematick'#152' procesor p'#169'ipraven');
help:='nekone'#135'no'#0+
'alfa'#0+
'beta'#0+
'pr'#150'nik'#0+
'p'#161#0+
'znak zp'#136't'#0+
'vymazat znak pod kurzorem'#0+
'enter'#0+
'omega'#0+
'v'#136't'#168#161' nebo rovno'#0+
'men'#168#161' nebo rovno'#0+
'p'#169'ibli'#145'n'#136' rovno'#0+
'delta'#0+
'sigma'#0+
'na entou'#0+
'druh'#160' odmocnina'#0;
fk_help:=succ(addr(help));
kdejsem:='matematick'#152' program, verze 2.5'#0;
where:=succ(addr(kdejsem));
fk_table:=0;
repeat
pntmod:=3;
b:=bios(2);
ch:=#0;
case b of
k_f1: ch:=#236;
k_f2: ch:=#224;
k_f3: ch:=#225;
k_f4: ch:=#239;
k_f5: ch:=#227;
k_f6: if buf[i]='' then prstrln('!%t500:1000:1500:2000/100*1') else del;
k_f7: if (buf[I]='') or (ll>length(buf[I])) then prstrln('!%t500:1000:1500:2000/100*1') else begin
say(buf[i][LL]);
delete(buf[I],LL,1);
end;
k_f8: if i=500 then prstrln('!%t500:1000:1500:2000/100*1') else begin
insert(copy(buf[I],LL,succ(length(buf[I])-LL)),buf[succ(i)],1);
delete(buf[I],LL,succ(length(buf[I])-LL));
i:=succ(i);
ll:=length(buf[I]);
if ll=0 then ll:=1;
prstrln('!%t1000/50*1');
end;
k_sf1: ch:=#234;
k_sf2: ch:=#242;
k_sf3: ch:=#243;
k_sf4: ch:=#247;
k_sf5: ch:=#235;
k_sf6: ch:=#229;
k_sf7: ch:=#252;
k_sf8: ch:=#253;
k_r: begin
if ll<=length(buf[I]) then ll:=succ(ll);
if (ll=succ(length(buf[I]))) or (ll=66) then prstrln('!%t1000/100*1')
else say(buf[I][ll]);
end;
k_sr: begin
prstrln('pi¨ text');
cti(radek);
prstrln('oukej');
if length(radek)+length(buf[I])>65 then begin
insert(copy(radek,1,65-ll),buf[I],LL);
insert(copy(radek,ll,length(radek)+length(buf[I])-65),buf[succ(I)],1);
i:=succ(i);
end
else insert(radek,buf[I],ll);
end;
k_l: begin
ll:=pred(ll);
if ll=0 then begin
ll:=1;
prstrln('!%t1000/100*1');
end;
if buf[i]<>'' then say(buf[I][LL]);
end;
k_sl: begin
buf[I]:='';
ll:=1;
end;
k_u: begin
i:=pred(i);
ll:=1;
if i<1 then begin
i:=1;
prstrln('!%t1000/100*1');
end;
if buf[I]<>'' then prstr(buf[I]) else prstrln('pr'#160'zdn'#152' '#169#160'dek');
end;
k_d: begin
i:=succ(i);
ll:=1;
if i>500 then begin
i:=500;
prstrln('!%t1000/100*1');
end;
if buf[I]<>'' then prstr(buf[I]) else prstrln('pr'#160'zdn'#152' '#169#160'dek');
end;
k_ins: begin
i:=1;
prstrln('!%t523/50*1');
prstrln('!%t659/50*1');
prstrln('!%t784/50*1');
if buf[1]<>'' then prstrln(buf[I]);
end;
k_del: begin
i:=500;
while (buf[I]='') and (i>1) do i:=pred(i);
prstrln('!%t784/50*1');
prstrln('!%t659/50*1');
prstrln('!%t523/50*1');
if buf[I]<>'' then prstrln(buf[I]);
end;
k_ur: begin
prn;
if device=printer then writeln(lst,buf[I])
else if device=_file then writeln(a,buf[i]);
prstrln('oukej');
end;
k_dl: prstrln('sloupec '+nstr(ll)+' '#169#160'dek '+nstr(i));
k_ul: begin
prstrln('smazat pam'#136#159', ano nebo ne?');
b:=bios(2);
if b in [89,121] then begin
prstrln('ano');
for i:=1 to 500 do buf[I]:='';
i:=1;
ll:=1;
end
else prstrln('ne');
end;
k_au: prstrln('o '#169#160'dek v'#152#168'e');
k_dr: begin
prn;
if device<>none then begin
j:=i;
for i:=1 to j do
if device=printer then writeln(lst,buf[I]) else writeln(a,buf[I]);
prstrln('oukej');
end;
end;
k_ar: prstrln('o znak vp'#169'ed');
k_ad: prstrln('o '#169#160'dek n'#161#145'e');
180: prstrln('smaz'#160'n'#161' '#169#160'dku pod kurzorem');
184: prstrln('z'#160'pis textu s '#135'esk'#152'mi p'#161'smeny');
k_adr: prstrln('tisk pam'#136'ti od za'#135#160'tku po kurzor');
k_aur: prstrln('tisk '#169#160'dku pod kurzorem');
k_aul: prstrln('smazat v'#168'echny '#169#160'dky pam'#136'ti');
k_adl: prstrln('ozn'#160'men'#161' pozice');
k_aulr: prstrln('na za'#135#160'tek');
k_adlr: prstrln('na konec');
k_lr: for j:=1 to i do prstrln(buf[I]);
172: prstrln(#135'ten'#161' textu od za'#135#160'tku po kurzor');
k_al: prstrln('o znak zp'#136't');
27: begin
close(a);
bdos(0);
end;
32..126: ch:=chr(b);
end;
if ch<>#0 then begin
if (kecho<>1) or (ord(ch)>=224) then say(ch);
if length(buf[I])=65 then begin
prstrln('!%t400:500:600:800/100*1');
i:=succ(i);
insert(ch,buf[I],1);
ll:=2;
end
else insert(ch,buf[I],LL);
ll:=succ(ll);
end;
until false;
end.