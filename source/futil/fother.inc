procedure srchextent;
begin
key:=tp;
for tp:=endptr downto succ(key) do
if ftable[tp].fname=ftable[key].fname then exit;
tp:=pred(tp);
end;
procedure chres(val:byte; i:integer);
begin
found:=false;
if (ord(ftable[I].fname[9]) and $80)>0 then begin
prstrln('Chyba: soubor chr'#160'n'#136'n');
found:=true;
exit;
end;
ftable[I].reserved:=val;
end;
procedure chgattr(val:integer);
var i:integer;
begin
for i:=1 to endptr do if ftable[tp].fname=ftable[i].fname then with ftable[i] do begin
if reserved<>val then begin
chres(val,i);
if found then exit;
if val=229 then freesp:=freesp+rc shr 3 else freesp:=freesp-rc shr 3;
end;
end;
allocsp:=792-freesp;
end;
procedure crlabel;
begin
cnvfcb(dl);
delete(dl,1,1);
if pos('.',dl)>0 then delete(dl,pos('.',dl),1);
end;
procedure chname;
var s:strn;
begin
move(ftable[tp].fname,s[1],11);
s[0]:=#11;
for key:=1 to endptr do
with ftable[key] do
if fname=s then move(name[1],fname,11);
end;
procedure sorttable;
var pom:fcb;
i:integer;
sortstack:array[1..16] of integer;
sptr:byte;
function stackempty:boolean;
begin
stackempty:=(sptr=0);
end;
procedure push(i:integer);
begin
sptr:=succ(sptr);
if sptr>16 then writeln(#7) else sortstack[sptr]:=i;
end;
procedure pop(var i:integer);
begin
i:=sortstack[sptr];
sptr:=pred(sptr);
end;
function partition(left,right:integer):integer;
var val:fcbfn;
indx,jndx:integer;
temp:fcb;
begin
val:=ftable[right].fname;
indx:=pred(left);
jndx:=right;
repeat
repeat
indx:=succ(indx);
until ftable[indx].fname>=val;
repeat
jndx:=pred(jndx);
until ftable[jndx].fname<=val;
move(ftable[indx],temp,32);
move(ftable[jndx],ftable[indx],32);
move(temp,ftable[jndx],32);
until jndx<=indx;
move(ftable[indx],ftable[jndx],32);
move(ftable[right],ftable[indx],32);
move(temp,ftable[right],32);
partition:=indx;
end;
procedure quicksort;
var left,right,indx:integer;
done:boolean;
begin
left:=1;
right:=endptr;
done:=false;
repeat
if left<=right then begin
indx:=partition(left,right);
if(indx-left)>(right-indx)then begin
push(left);
push(pred(indx));
left:=succ(indx);
end else begin
push(succ(indx));
push(right);
right:=pred(indx);
end;
end else if not stackempty then begin
pop(right);
pop(left);
end else done:=true;
until done;
end;
begin
sptr:=0;
move(ftable[tp],pom,32);
quicksort;
changes:=true;
for i:=1 to endptr do with ftable[i] do
if (fname=pom.fname) and (ex=pom.ex) then tp:=i;
prstrln('set'#169#161'd'#136'no.');
end;
procedure display;
var s:strn;
i:byte;
r:integer;
begin
pif:=0;
case field of
1: begin
case ftable[tp].reserved of
0: prstrln('Norm'#160'ln'#161);
1..31: prstrln('v u'#145'ivatelsk'#130' oblasti '+nstr(ftable[tp].reserved));
229: prstrln('vymaz'#160'n');
else prstrln('nezn'#160'm'#152' k'#162'd');
end;
end;
2: begin
move(ftable[tp].fname,s[1],11);
s[0]:=#11;
cnvfcb(s);
pntmod:=2;
prstrln('!%N0 '+s+' !%N2');
pntmod:=0;
end;
3: begin
srchextent;
with ftable[tp] do
prstrln(fsize(ex,s2,rc)+' KB');
tp:=key;
end;
4: with ftable[tp] do begin
found:=false;
if ord(fname[9]) and $80<>0 then begin
prstrln('Pouze ke '#135'ten'#161',');
found:=true;
end;
if ord(fname[10]) and $80<>0 then begin
prstrln('syst'#130'mov'#152',');
found:=true;
end;
if ord(fname[11]) and $80<>0 then begin
prstrln('archivn'#161);
found:=true;
end;
if not found then prstrln(#145#160'dn'#130);
end;
5: begin
move(ftable[tp].fname[9],s[1],3);
s[0]:=#3;
cnvfcb(s);
s:=copy(s,1,3);
if s='TXT' then prstrln('Textov'#152)
else if s='TEL' then prstrln('Telefonn'#161' seznam')
else if s='DOC' then prstrln('dokument')
else if s='ASC' then prstrln('ASCII soubor')
else if s='BAK' then prstrln('Z'#160'lo'#145'n'#161' soubor')
else if s='BAT' then prstrln('D'#160'vkov'#152)
else if (s='COM') or (s='EXE') then prstrln('program')
else if (s='OVR') or (s[1]='0') then prstrln('p'#169'ekryvn'#152' program nebo textov'#152)
else if s='BAS' then prstrln('Program v jazyku BASIC')
else if s='MEL' then prstrln('hudebn'#161)
else if s='DIA' then prstrln('di'#160#169)
else if (s='DAT') or (s='DTA') then prstrln('datov'#152)
else if (s='DEF') or (s='HDR') then prstrln('defini'#135'n'#161)
else if (s='X0.') or (s='X1.') or (s='INX') then prstrln('indexov'#152)
else if (s='WAV') or (s='RAW') or (s='SAM') or (s='VOC') then prstrln('sampl')
else if (s='ARC') or (s='ARK') or (s='ARJ') or (s='ZIP') then prstrln('archivn'#161)
else if s='PAS' then prstrln('zdrojov'#152' program v jazyku PASCAL')
else if s='C.' then prstrln('Zdrojov'#152' program v jazyku C')
else if (s='ASM') or (s='Z80') then prstrln('zdrojov'#152' program v jazyku assembler')
else if s='INC' then prstrln(#135#160'st zdrojov'#130'ho programu v jazyku PASCAL')
else if s='H.' then prstrln(#135#160'st zdrojov'#130'ho programu v jazyku C')
else if s='LIB' then prstrln('knihovna pro zdrojov'#130' programy v jazyku assembler')
else if s='HLP' then prstrln('datov'#152' n'#160'pov'#136'dn'#152)
else if s='MSG' then prstrln('datov'#152' obsahuj'#161'c'#161' hl'#160#168'en'#161)
else if s='TAB' then prstrln('tabulka')
else if s='BAD' then prstrln('vadn'#152' indexov'#152)
else if s='LST' then prstrln('v'#152'pis')
else if s='CFG' then prstrln('konfigura'#135'n'#161)
else if s='MAN' then prstrln('manu'#160'l')
else if s='MAC' then prstrln('makra pro programy v jazyku assembler')
else if (s='SRC') or (s='PRG') then prstrln('zdrojov'#152' text programu')
else if s='LBR' then prstrln('knihovna soubor'#150)
else if s='PRN' then prstrln('soubor pro tisk')
else if s='OLD' then prstrln('p'#150'vodn'#161' upravovan'#152' soubor')
else if s='OBJ' then prstrln('modul pro linkov'#160'n'#161)
else if s='CRC' then prstrln('v'#152'pis kontroln'#161'ch sou'#135't'#150)
else if s='ICO' then prstrln('bitmapov'#130' ikony')
else prstrln('textov'#152' nebo jin'#152);
end;
6: with ftable[tp] do if s1=0 then prstrln('nen'#161'')
else if (s1 and 15)>12 then prstrln('nesmysln'#130)
else begin
s:=nstr((s1 and not 15) shr 4 shl 1);
if s='0' then s:='1';
prstr(s+'O '+months[s1 and 15]);
end;
7: with ftable[tp] do begin
if map[1]=0 then begin
prstrln('Mapa nen'#161);
exit;
end;
for i:=1 to 8 do if map[I]>0 then begin
r:=map[I] shl 1;
prstrln('Stopa '+nstr(r div 5)+', sektor '+nstr((r mod 5) shl 3)+';');
end;
end;
end;
end;
procedure dfield;
begin
case field of
1: prstrln('Um'#161'st'#136'n'#161' souboru');
2: prstrln('Jm'#130'no souboru');
3: prstrln('Velikost souboru');
4: prstrln('atributy souboru');
5: prstrln('typ souboru');
6: prstrln('Datum vytvo'#169'en'#161);
7: prstrln('Rozm'#161'st'#136'n'#161' souboru na disku');
end;
end;
procedure srchfile;
var s:strn;
begin
s:=srchname;
expand(s);
found:=false;
for key:=succ(srchinx) to endptr do with ftable[key] do begin
found:=true;
for error:=1 to 11 do if (fname[error]<>s[error]) and (s[error]<>'?') then found:=false;
if found then begin
srchinx:=key;
tp:=key;
field:=2;
display;
exit;
end;
end;
prstrln('soubor nenalezen');
srchinx:=tp;
end;
procedure fstart;
begin
tp:=1;
field:=2;
srchinx:=1;
display;
end;
procedure fend;
begin
tp:=endptr;
srchinx:=endptr;
field:=2;
display;
end;
