procedure freebuf;
begin
fillchar(buf,sizeof(buf),0);
end;
procedure full;
begin
execom:=true;
mrk(#7+msgbuf[27]);
end;
procedure diskerr;
begin
execom:=true;
mrk(msgbuf[38]);
end;
procedure wrtfl;
begin
for i:=1 to 100 do begin
{$i-} write(a,buf[I]); {$i+}
ioor:=ioresult;
if ioor=240 then begin
full;
exit;
end;
end;
end;
procedure deletetyp;
begin
if pos('.',nazev)>0 then delete(nazev,pos('.',nazev),succ(length(nazev))-pos('.',nazev));
end;
procedure io;
begin
execom:=true;
mrk(msgbuf[37]);
end;
procedure open(var f:text; name:radka);
begin
assign(f,name);
{$i-} reset(f); {$i+}
if ioresult<>0 then begin
io;
err:=true;
end else err:=false;
end;
procedure clearscr;
begin
write(#26);
setpos(1,1);
end;
procedure exe;
begin
execom:=true;
if nazev='' then begin
command;
exit;
end;
filename;
deletetyp;
name:=nazev+'.bat';
batchlevel:=succ(batchlevel);
if batchlevel>10 then begin
mrk(msgbuf[16]);
exit;
end;
assign(bf[batchlevel],name);
{$i-} reset(bf[batchlevel]); {$i+}
if ioresult>0 then begin
io;
exit;
end;
exebatch:=true;
while not eof(bf[batchlevel]) do begin
readln(bf[batchlevel],radek);
while ((radek[1]=':') or (radek='')) and not eof(bf[batchlevel]) do readln(bf[batchlevel],radek);
rozdel;
prikazy;
if ((port[$8C]=64) and abort) or eof(bf[batchlevel]) then begin
close(bf[batchlevel]);
if opnfil then close(pn);
opnfil:=false;
com:='';
exebatch:=false;
batchlevel:=pred(batchlevel);
exit;
end;
end;
end;
procedure gotolabel;
begin
execom:=true;
if not exebatch then begin
mrk(msgbuf[2]);
exit;
end;
reset(bf[batchlevel]);
insert(':',nazev,1);
upperstr(nazev);
while not eof(bf[batchlevel]) and (nazev<>radek) do begin
readln(bf[batchlevel],radek);
upperstr(radek);
end;
if radek=nazev then exit else begin
mrk(msgbuf[52]);
reset(bf[batchlevel]);
end;
end;
procedure podm;
var s,s1:radka;
neg,etest:boolean;
begin
if nazev='' then begin
command;
exit;
end;
s:=nazev;
upperstr(s);
neg:=(pos('NOT ',s)=1);
if (pos('(',s)=0) or (pos(') ',s)=0) or
(pos('THEN ',s)=0) or (copy(s,length(s),1)=' ') then begin
mrk(msgbuf[33]);
exit;
end;
radek:=copy(nazev,pos('THEN ',s)+5,length(nazev)-(pos('THEN ',s)+4));
s:=copy(nazev,succ(pos('(',nazev)),pred(pos(')',nazev))-pos('(',nazev));
upperstr(s);
if s='MSG' then begin
mrk(msgbuf[62]);
cti(s);
end;
etest:=(s='EOF');
s1:=mark;
upperstr(s1);
if ((s=s1) and not neg and not etest) or
((s<>s1) and neg and not etest) or
((s='EOF') and endoffile and not neg and etest) or
((s='EOF') and not endoffile and neg and etest) then begin
rozdel;
prikazy;
com:='';
end;
end;
procedure size;
var c:file;
s:radka;
begin
if nazev='' then begin
command;
exit;
end;
filename;
assign(c,nazev);
{$i-} reset(c); {$i+}
if ioresult>0 then begin
io;
exit;
end;
total:=filesize(c)*128.0;
close(c);
radek:=msgbuf[59];
str(total:6:0,s);
radek:=radek+' '+s+' B';
mrk(radek);
end;
function free:integer;
var p:^byte;
mask:byte;
i,j,nfb:integer;
begin
p:=all0;
nfb:=0;
for i:=1 to 50 do begin
mask:=$80;
for j:=1 to 8 do begin
if (p^ and mask)=0 then nfb:=succ(nfb);
mask:=mask shr 1;
end;
p:=ptr(succ(ord(p)));
end;
free:=nfb;
end;
overlay procedure measure;
begin
if nazev='' then begin
command;
exit;
end;
case nazev[1] of
'K','C','F': begin
b:=bios(17, 1543);
total:=1/(2.91121E-04 * ln(255 / b - 1) + 3.3557E-03);
if nazev[1]='C' then total:=total-273;
if nazev[1]='F' then total:=(total - 273) * 1.8 + 32;
end;
'V': total:=bios(17, 1799) * 5.13726E-03;
'B': total:=bios(17, 2055);
else begin
mrk(msgbuf[76]);
exit;
end;
end;
end;
overlay procedure era;
var a:text;
b:byte;
begin
if nazev='' then begin
command;
exit;
end;
filename;
open(a,nazev);
if err then exit;
close(a);
if confirm=default then begin
mrk(msgbuf[4]+' '+nazev+', '+msgbuf[40]);
b:=bios(2);
end
else if confirm=yes then b:=89 else b:=0;
if b in [89,121] then begin
if confirm=default then mrk(msgbuf[41]);
{$i-} erase(a); {$i+}
if ioresult>0 then mrk(msgbuf[43]);
end
else begin
if confirm=default then mrk(msgbuf[42]);
mrk(msgbuf[79]);
end;
end;
overlay procedure ren(oldname,newname:radka);
var a:text;
begin
if nazev='' then begin
command;
exit;
end;
if oldname='filename' then begin
mrk(msgbuf[3]);
cti(oldname);
end;
if newname='filename' then begin
mrk(msgbuf[58]);
cti(newname);
end;
open(a,oldname);
if err then exit;
close(a);
assign(a,newname);
{$i-} reset(a); {$i+}
if ioresult<>0 then writeln('')
else begin
if confirm=default then begin
mrk(msgbuf[57]+', '+msgbuf[40]);
b:=bios(2);
end
else if confirm=yes then b:=89 else b:=0;
if b<>121 then exit;
close(a);
erase(a);
end;
assign(a,oldname);
{$i-} rename(a,newname); {$i+}
if ioresult<>0 then mrk(#7+msgbuf[43]);
end;
overlay procedure sortfile;
begin
execom:=true;
assign(a,'sort.exe');
{$i-} reset(a); {$i+}
if ioresult>0 then begin
mrk(msgbuf[26]);
exit;
end;
close(a);
assign(a,'filename.txt');
{$i-} rewrite(a); {$i+}
if ioresult>0 then begin
mrk(msgbuf[35]);
exit;
end;
repeat
mrk(msgbuf[60]);
cti(radek);
until upcase(radek[1]) in ['A','D'];
writeln(a,radek[1]);
writeln(a,nazev);
close(a);
assign(a,'sort.exe');
execute(a);
end;
overlay procedure load(fn:strn; cmdline:radka);
var a:text;
s:string[4];
cmdbuf:array[1..128] of byte absolute $80;
begin
if fn='' then begin
command;
exit;
end;
if pos('.',fn)=0 then fn:=fn+'.COM'
else if pos('.',fn)=length(fn) then fn:=fn+'COM'
else begin
s:=copy(fn,succ(pos('.',fn)),length(fn)-pos('.',fn));
if (s<>'COM') and (s<>'EXE') then begin
mrk(msgbuf[30]);
exit;
end;
end;
cmdline:=' '+cmdline;
move(cmdline,cmdbuf,succ(length(cmdline)));
cmdbuf[length(cmdline)+2]:=0;
assign(a,fn);
{$i-} execute(a); {$i+}
if ioresult>0 then writeln(fn,'?');
end;
overlay procedure wrt;
var i,j:integer;
procedure writebuf;
begin
for j:=1 to i-1 do begin
{$i-} writeln(a,buf[j]); {$i+}
ioor:=ioresult;
if ioor=240 then begin
full;
exit;
end;
end;
end;
procedure cls;
begin
writebuf;
close(a);
end;
var lullaby:integer absolute $cb96;
begin
if nazev='' then begin
command;
exit;
end;
filename;
assign(a,nazev);
{$i-} rewrite(a); {$i+}
while ioresult>0 do begin
mrk(msgbuf[5]);
bios(2);
{$I-} rewrite(a); {$i+}
end;
repeat
mrk(msgbuf[6]);
freebuf;
i:=1;
lullaby:=addr(cls);
repeat
cti(radek);
emptyline:=true;
if radek='.w' then begin
mrk(msgbuf[12]);
repeat
writeln('!%t800/80*1');
writeln('!%w2');
until keypressed;
mrk(msgbuf[8]);
end
else if radek='.b' then begin
i:=pred(i);
radek:=buf[i];
emptyline:=false;
end
else if radek='.r' then writeln(buf[pred(I)])
else if radek<>#27 then begin
buf[i]:=radek;
i:=succ(i);
mrk(msgbuf[46]);
writeln(i);
writeln('!%t1046/80*1');
end;
until (i=100) or (radek=#27);
mrk(msgbuf[9]+', '+msgbuf[20]);
writebuf;
if confirm=default then begin
mrk(msgbuf[10]+', '+msgbuf[40]);
b:=bios(2);
end
else if confirm=yes then b:=89 else b:=0;
until not (b in [89,121]);
close(a);
mark:=msgbuf[82];
end;
overlay procedure join;
var c:text;
i:integer;
hod:boolean;
begin
if nazev='' then begin
command;
exit;
end;
filename;
assign(a,nazev);
{$i-} rewrite(a); {$i+}
if ioresult<>0 then begin
diskerr;
exit;
end;
if confirm=default then begin
mrk(msgbuf[11]+', '+msgbuf[40]);
b:=bios(2);
end
else if confirm=yes then b:=89 else b:=0;
if b in [89,121] then begin
if confirm=default then mrk(msgbuf[41]);
hod:=true;
end
else begin
if confirm=default then mrk(msgbuf[42]);
hod:=false;
end;
repeat
mrk(msgbuf[12]);
cti(naz);
if (naz=#27) or (naz='') then begin
mrk(msgbuf[31]);
close(c);
close(a);
exit;
end;
open(c,naz);
if not err then begin
mrk(msgbuf[13]+', '+msgbuf[20]);
while not eof(c) do begin
freebuf;
i:=1;
repeat
read(c,drc);
buf[i]:=buf[i]+drc;
if length(buf[i])=65 then i:=i+1;
until (i=100) or (eof(c));
wrtfl;
end;
end;
if hod then begin
{$i-} erase(c); {$i+}
if ioresult=0 then mrk(naz+msgbuf[47]);
end;
until false;
end;
overlay procedure asc;
var c:text;
i:integer;
begin
if nazev='' then begin
command;
exit;
end;
filename;
open(c,nazev);
if err then exit;
deletetyp;
naz:=nazev+'.cnv';
assign(a,naz);
rewrite(a);
WHILE EOF(C)=FALSE DO begin
freebuf;
i:=1;
repeat
read(c,drc);
buf[I]:=BUF[I]+CHR(255-(ord(drc)-32));
if length(buf[I])=65 then i:=succ(i);
until (i=100) or (eof(c)=true);
wrtfl;
end;
close(c);
close(a);
mrk(msgbuf[45]);
end;
overlay procedure loadstate;
var f:file of staterec;
srec:staterec;
begin
assign(f,'eur.sav');
{$i-} reset(f); {$i+}
if ioresult>0 then begin
mrk('soubor EUR.SAV nenalezen');
exit;
end;
read(f,srec);
with srec do begin
mark:=strmem;
bak:=strcpy;
total:=nummem;
bval:=numcpy;
counter:=countercpy;
drive:=drv;
prompt:=promptcpy;
hod:=echo;
mem[$C6D0]:=mode;
mem[$C6CD]:=xpos;
mem[$C6CE]:=ypos;
mem[$C835]:=keybtype;
mem[$C62A]:=auto;
strlen:=len;
abort:=abortbatch;
confirm:=confstate;
end;
close(f);
end;
overlay procedure savestate;
var f:file of staterec;
srec:staterec;
begin
assign(f,'eur.sav');
{$i-} rewrite(f); {$i+}
if ioresult>0 then begin
mrk('soubor EUR.SAV nelze vytvo'#169'it');
exit;
end;
with srec do begin
strmem:=mark;
strcpy:=bak;
nummem:=total;
numcpy:=bval;
countercpy:=counter;
drv:=drive;
promptcpy:=prompt;
echo:=hod;
mode:=mem[$C6D0];
xpos:=mem[$C6CD];
ypos:=mem[$C6CE];
keybtype:=mem[$C835];
auto:=mem[$C62A];
len:=strlen;
abortbatch:=abort;
confstate:=confirm;
end;
write(f,srec);
close(f);
end;
overlay procedure ldbuf;
begin
assign(a,'eur.msg');
{$i-} reset(a); {$i+}
if ioresult>0 then begin
writeln('can''t find message file');
halt;
end;
for i:=1 to msgcount do readln(a,msgbuf[I]);
end;
overlay procedure help;
var s:radka;
cmdline:array[1..128] of byte absolute $80;
begin
execom:=true;
if com='HELP' then begin
if nazev<>'' then begin
noname;
exit;
end;
s:=' `~HELP';
end
else begin
b:=length(com);
if (com[pred(B)]='/') and (com[B]='?') then s:=' `~'+com;
end;
move(s,cmdline,succ(length(s)));
cmdline[LENGTH(S)+2]:=0;
assign(a,'eur_hlp.exe');
{$i-} execute(a); {$i+}
if ioresult>0 then mrk(msgbuf[25]);
end;
overlay procedure list;
var a:text;
i,j:integer;
titulek:radka;
hod:boolean;
begin
if nazev='' then begin
command;
exit;
end;
filename;
mrk(msgbuf[14]);
bios(2);
b:=bios(14);
if b=0 then begin
mrk(msgbuf[48]);
exit;
end;
mrk(msgbuf[49]);
cti(titulek);
hod:=(titulek<>'');
open(a,nazev);
if err then exit;
j:=1;
while not eof(a) do begin
repeat
writeln(lst);
if hod then begin
for i:=1 to (65-length(titulek)) shr 1 do write(lst,' ');
i:=1;
writeln(lst,titulek);
end
else writeln(lst);
writeln(lst);
repeat
readln(a,radek);
writeln(lst,radek);
i:=succ(i);
until (i=55) or (eof(a));
if eof(a) then begin
mrk(msgbuf[50]);
exit;
end;
writeln(lst);
writeln(lst);
writeln(lst);
writeln(lst,'                          page  ',j);
writeln(lst,#12);
j:=succ(j);
mrk(msgbuf[14]);
b:=bios(2);
until b=27;
mrk(msgbuf[51]);
exit;
end;
end;
overlay procedure ochrana;
type FCB=record
reserved:byte;
name:array[1..11] of char;
ex,s1,s2,rc:byte;
map:array[1..8] of integer;
cr:byte;
dirw:integer;
dirmsb:byte;
end;
var myfcb:FCB;
i,j:byte;
parm:string[3];
err:boolean;
begin
err:=false;
i:=pos(' ',nazev);
if i<>4 then err:=true;
for i:=1 to 3 do if not (nazev[I] in ['+','-']) then err:=true;
if err then begin
mrk(msgbuf[33]);
exit;
end;
parm:=copy(nazev,1,3);
delete(nazev,1,4);
filename;
with myfcb do Begin
reserved:=0;
for i:=1 to 11 do name[i]:=' ';
if pos('.',nazev)=0 Then j:=length(nazev)
Else j:=pred(pos('.',nazev));
for i:=1 to j do name[I]:=upCase(nazev[I]);
if j<length(nazev) then for i:=1 to length(nazev)-succ(j) do name[8+i]:=upCase(nazev[succ(i+j)]);
for i:=1 to 3 do
if parm[I]='+' then name[8+I]:=chr(ord(name[8+I]) or $80)
else if parm[I]='-' then name[8+I]:=CHr(ord(name[8+I]) and $7F);
end;
i:=bdos(30, addr(myfcb));
if i>0 then diskerr;
end;
procedure loop;
var i,num:integer;
p:byte;
err:boolean;
str:radka;
begin
str:=nazev;
if str='' then begin
command;
exit;
end;
err:=false;
upperstr(str);
if copy(str,1,6)<>'LOOPS=' then err:=true;
delete(nazev,1,6);
delete(str,1,6);
p:=pos(' DO ',str);
if p=0 then err:=true;
val(copy(str,1,pred(p)),num,i);
if i>0 then err:=true;
delete(str,1,p+3);
delete(nazev,1,p+3);
if err then mrk(msgbuf[33]) else for i:=1 to num do begin
radek:=nazev;
rozdel;
prikazy;
end;
com:='';
end;
procedure numcommands;
begin
if nazev='' then
if (com='MUL') or (com='DIV') or (com='PWR') or (com='ROOT') then vel:=2
else vel:=1
else begin
b:=pos(',',nazev);
if b>0 then nazev[b]:='.';
val(nazev,vel,error);
end;
if com='ADD' then total:=total+vel
else if com='SUB' then total:=total-vel
else if com='MUL' then total:=total*vel
else if com='DIV' then if vel<>0 then total:=total/vel else mrk(msgbuf[64])
else if com='PWR' then if vel=0 then total:=1 else total:=exp(ln(total)/(1/vel))
else if com='ROOT' then
if vel<1 then mrk(msgbuf[66]) else total:=exp(ln(total)/vel)
else if com='ABS' then total:=abs(total)
else if com='INT' then total:=int(total)
else if com='LN' then if vel>0 then total:=ln(vel) else mrk(msgbuf[65])
else begin
if ((total>32767) or (vel>32767)) and (com<>'MOD') then mrk(msgbuf[67]) else
if (vel=0) and (com='MOD') then mrk(msgbuf[64]) else begin
if com='AND' then total:=trunc(total) and trunc(vel);
if com='OR' then total:=trunc(total) or trunc(vel);
if com='XOR' then total:=trunc(total) xor trunc(vel);
if com='MOD' then total:=int(total) - (int(int(total) / int(vel)) * int(vel));
if com='NOT' then total:=not trunc(total);
if com='SHR' then total:=trunc(total) shl trunc(vel);
if com='SHR' then total:=trunc(total) shr trunc(vel);
end;
end;
end;
