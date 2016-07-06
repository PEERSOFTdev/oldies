program okiprint;
type
AnyString=String[80];
str=string[255];
const
Beep:Char=^G;
Working:Boolean=true;
IBM2:Boolean=false;
IOerr:Boolean=false;
SetStr:String[20]='ASCII unslashed 0';
Text:Integer=11;
Bold:Integer=15;
var i:integer;
var
Rset,EnhancedOFF,Emphasizedoff,Utility,DefaultPerf:Str;
SetPerfSkip,SetFormLength,Pica,Elite,Condense,Compress:Str;
DoubleWide,LQ,EnhancedOn,EmphasisOn,EnhancedEmphasisOn:Str;
SixLines,EightLines,VarLine,FineLine,N360,LeftMargin:Str;
RightMargin,SetBothMargins,Proportional,ProportionalDouble:Str;
ProportionalDoubleCondense,DoubleHeight,Italics,IBM1,IBM2A:Str;
USA,LATINAMERICAN,BRITISH,GERMAN,FRENCH,SWEDISH,DANISHI:Str;
NORWEGIAN,DANISHII,ITALIAN,FRENCHCANADIAN,SPANISH:Str;
BIDIRECTIONAL,UNIDIRECTIONAL,FORMLENGTH11,LEFTMARGIN1:Str;
RIGHTMARGIN80,ESC,Mode:Str;
IBMMode:Boolean;
var
Ch:Char;
Done:Boolean;
Width,Height,Epson,IBM:integer;
Col,Row,X,Y:Integer;
String1,String2,Message:str;
fktable:integer absolute $C622;
qhelpptr:integer absolute $C628;
where:integer absolute $C666;
mainhelp,mainmes,fonthelp,fontmes,qualhelp,qualmes,
lnhelp,lnmes,mhelp,mmes,lahelp,lames,chelp,cmes,sphelp,spmes,
pthelp,ptmes:str;
function getkey:char;
begin
getkey:=chr(bios(2));
end;
procedure clscr;
begin
write(#26);
end;
procedure Menu1(var Modem:str;var IBMMode,Quit:boolean);
var
Valid:Boolean;
Begin
Valid:=False;
Write('Unfortunately, you must put your printer');
Write('in the correct emulation mode from the');
Write('front panel of your printer. Sorry. ');
Write('Select Printer Emulation Mode:');
Write('(1) Epson (2) IBM Proprinter');
repeat
CH:=getkey;
Case CH of
#49:Begin
Modem:='Epson';
Valid:=True;
IBMMode:=False;
End;
#50:Begin
Modem:='IBM';
Valid:=True;
IBMMode:=True;
end;
#27:Begin
Valid:=True;
Done:=True;
end;
else
Begin
Write('Selection invalid! Try again.');
end;
end;
until Valid;
end;
procedure PrintSelect;
begin
IBMMode:=False;
Width:=40;
Height:=15;
X:=20;
Y:=5;
ESC:=#27;
Done:=False;
Menu1(Mode,IBMMode,Done);
if Mode='Epson' then
begin
Rset:=ESC+#64;
EnhancedOff:=ESC+#72;
EmphasizedOff:=ESC+#70;
Utility:=ESC+#120#0;
DefaultPerf:=ESC+#79;
SetPerfSkip:=ESC+#78;
SetFormLength:=ESC+#67#0;
Pica:=ESC+#80;
Elite:=ESC+#77;
Condense:=ESC+#103;
Compress:=#15;
DoubleWide:=ESC+#87#1;
LQ:=ESC+#120+#1;
EnhancedOn:=ESC+#71;
EmphasisOn:=ESC+#69;
EnhancedEmphasisOn:=ESC+#33#24;
SixLines:=ESC+#50;
EightLines:=ESC+#48;
VarLine:=ESC+#65;
FineLine:=ESC+#51;
N360:=ESC+#91;
LeftMargin:=ESC+#108;
RightMargin:=ESC+#81;
SetBothMargins:=ESC+#108#1+ESC+#81#80;
Proportional:=ESC+#112#1;
ProportionalDouble:=ESC+#33#34;
ProportionalDoubleCondense:=ESC+#33#38;
DoubleHeight:=ESC+#31#1;
Italics:=ESC+#52;
IBM1:=ESC+#116#1+ESC+#55;
IBM2A:=ESC+#116#1+ESC+#54;
USA:=ESC+#82#0;
LATINAMERICAN:=ESC+#82#12;
BRITISH:=ESC+#82#3;
GERMAN:=ESC+#82#2;
FRENCH:=ESC+#82#1;
SWEDISH:=ESC+#82#5;
DANISHI:=ESC+#82#4;
NORWEGIAN:=ESC+#82#9;
DANISHII:=ESC+#82#10;
ITALIAN:=ESC+#82#6;
FRENCHCANADIAN:=ESC+#82#13;
SPANISH:=ESC+#82#7;
UNIDIRECTIONAL:=ESC+#85#1;
BIDIRECTIONAL:=ESC+#85#0;
FORMLENGTH11:=ESC+#67#0#11;
LEFTMARGIN1:=ESC+#108#1;
RIGHTMARGIN80:=ESC+#81#80;
end
else
begin
Rset:=#24;
EnhancedOff:=ESC+#72;
EmphasizedOff:=ESC+#70;
Utility:=ESC+#73;
DefaultPerf:=ESC+#79;
SetPerfSkip:=ESC+#78;
SetFormLength:=ESC+#67#0;
Pica:=ESC+#73#0;
Elite:=ESC+#73#8;
Condense:=ESC+#73#24;
Compress:=#15;
DoubleWide:=ESC+#87#1;
LQ:=ESC+#73;
EnhancedOn:=ESC+#71;
EmphasisOn:=ESC+#69;
EnhancedEmphasisOn:=ESC+#71+esC+#69;
SixLines:=ESC+#49;
EightLines:=ESC+#48;
VarLine:=ESC+#65;
FineLine:=ESC+#51;
N360:=ESC+#37#56;
LeftMargin:=ESC+#88;
RightMargin:=ESC+#88;
SetBothMargins:=ESC+#88#1#80;
Proportional:=ESC+#80#1;
ProportionalDouble:=ESC+#80#1+ESC+#87#1;
ProportionalDoubleCondense:=#15+ESC+#80#1+ESC+#87#1;
DoubleHeight:=ESC+#91#64#4#0#0#0#0#0;
Italics:=ESC+#37#71;
IBM1:=ESC+#55;
IBM2A:=ESC+#54;
USA:=ESC+#33#64;
LATINAMERICAN:=ESC+#33#65;
BRITISH:=ESC+#33#66;
GERMAN:=ESC+#33#67;
FRENCH:=ESC+#33#68;
SWEDISH:=ESC+#33#69;
DANISHI:=ESC+#33#70;
NORWEGIAN:=ESC+#33#71;
DANISHII:=ESC+#33#72;
ITALIAN:=ESC+#33#73;
FRENCHCANADIAN:=ESC+#33#74;
SPANISH:=ESC+#33#75;
UNIDIRECTIONAL:=ESC+#85#1;
BIDIRECTIONAL:=ESC+#85#0;
FORMLENGTH11:=ESC+#67#0#11;
LEFTMARGIN1:=ESC+#88#1#80;
RIGHTMARGIN80:=ESC+#88#1#80;
end
end;
procedure FirstScreen;
begin
writeln('PRINTER SETUP FOR THE EPSON OR IBM CONFIGURED OKIDATA MICROLINE 390 OR 391');
writeln('Printer must be ready or program will not run');
writeln('PREPARE PRINTER FOR OPERATION');
writeln('PRESS ANY KEY TO CONTINUE');
bios(2);
end;
procedure DoneScreen;
begin
writeln('PRINTER HAS YOUR SELECTION ');
end;
procedure pushhelp(var help,message:str);
begin
fktable:=0;
qhelpptr:=addr(help)+1;
where:=addr(message)+1;
end;
procedure MainMenu;
begin
mainmes:='Printer Setup'#0;
mainhelp:=
'PRINT SIZE AND QUALITY'#0+
'SET LINE SPACING'#0+
'SET MARGINS'#0+
'SELECT FANCY SETS'#0+
'SELECT LANGUAGE SET'#0+
'SPECIAL FUNCTIONS'#0+
'ENGAGE DEFAULT SETTINGS'#0+
'PRINT TEST'#0+
#0#0#0#0#0#0#0#0;
pushhelp(mainhelp,mainmes);
writeln('MAIN MENU');
end;
procedure FontMenu;
begin
fonthelp:=
'PICA - 10 CPI'#0+
'ELITE - 12 CPI'#0+
'CONDENSED - 15 CPI'#0+
'PICA COMPRESSED - 17 CPI'#0+
'ELITE COMPRESSED - 20 CPI'#0+
'DOUBLE WIDE PICA - 5 CPI'#0+
'DOUBLE WIDE ELITE - 6 CPI'#0+
'DOUBLE WIDE CONDENSED - 8.5 CPI'#0+
#0#0#0#0#0#0#0#0;
fontmes:='Font Selection'#0;
pushhelp(fonthelp,fontmes);
end;
procedure QualityMenu;
begin
qualhelp:=
'NORMAL DATA PROCESSING'#0+
'LETTER QUALITY'#0+
'ENHANCED'#0+
'EMPHASIZED'#0+
'ENHANCED AND EMPHASIZED'#0+
#0#0#0#0#0#0#0#0#0#0#0;
qualmes:='Print Quality Menu'#0;
pushhelp(qualhelp,qualmes);
end;
procedure LineSpaceMenu;
begin
lnhelp:=
'6 LINES PER INCH'#0+
'8 LINES PER INCH'#0+
'VARIABLE LINE SPACING (max N is 127)'#0+
'N/180 FINE LINE SPACING (max N is 255)'#0+
'N/360 (max N is 255)'#0+
#0#0#0#0#0#0#0#0#0#0#0;
lnmes:='Line Spacing Menu'#0;
pushhelp(lnhelp,lnmes);
end;
procedure MarginsMenu;
begin
mhelp:=
'SET LEFT MARGIN'#0+
'SET RIGHT MARGIN'#0+
'RESET MARGINS TO COLUMNS 1 - 80 '#0+
#0#0#0#0#0#0#0#0#0#0#0#0#0;
mmes:='Margins Menu'#0;
pushhelp(mhelp,mmes);
end;
procedure LanguageSetMenu;
begin
lahelp:=
'ASCII (slashed 0)'#0+
'LATIN AMERICAN (IBM - ASCII unslashed 0)'#0+
'BRITISH'#0+
'GERMAN'#0+
'FRENCH'#0+
'SWEDISH'#0+
'DANISH 1'#0+
'NORWEGIAN'#0+
'DANISH 2 (IBM - DUTCH)'#0+
'ITALIAN'#0+
'FRENCH CANADIAN'#0+
'SPANISH'#0+
#0#0#0#0;
lames:='Language Set Menu'#0;
pushhelp(lahelp,lames);
end;
procedure CharacterSetMenu;
begin
chelp:=
'PROPORTIONAL - 10 CPI'#0+
'PROPORTIONAL DOUBLE - 5 CPI'#0+
'PROPORTIONAL CONDENSED - 17 CPI'#0+
'DOUBLE HEIGHT'#0+
'ITALICS ON'#0+
'IBM SET 1'#0+
'IBM SET 2'#0+
#0#0#0#0#0#0#0#0#0;
cmes:='Font Selection'#0;
pushhelp(chelp,cmes);
end;
procedure SpecialFunctionMenu;
begin
sphelp:=
'SKIP OVER PERFORATION'#0+
'SET FORM LENGTH'#0+
'PRINTHEAD LEFT TO RIGHT ONLY'#0+
'PRINTHEAD BIDIRECTIONAL'#0+
#0#0#0#0#0#0#0#0#0#0#0#0;
spmes:='Special Functions Menu'#0;
pushhelp(sphelp,spmes);
end;
procedure PrintTestMenu;
begin
pthelp:=
'Run Print Test'#0+
'SET MARGINS BEFORE PRINT TEST'#0+
#0#0#0#0#0#0#0#0#0#0#0#0#0#0;
ptmes:='Print Test Menu'#0;
pushhelp(pthelp,ptmes);
end;
Procedure DefaultScreen;
begin
writeln('PICA FONT DATA PROCESSING MODE');
writeln('6 LINEÃ)PER INCH');
Writeln('66 LINES PER PAGE');
Writeln('11 INCH PAGE LENGTH');
Writeln('RESET MARGINS TO COLUMN 1 - 80 ');
Writeln('PERFORATION SKIP to DEFAULT');
Writeln('BIDIRECTIONAL PRINTING');
writeln('DEFAULTS SELECTED');
writeln('PRESS ANY KEY TO CONTINUE');
end;
function readnumber(prompt:anystring;lb,ub:integer;ps:anystring):integer;
var x,error:integer;
st:anystring;
buf:array[1..5]of byte;
begin
buf[1]:=3;
repeat
write(prompt,' ',lb,' - ',ub,ps,': ');
bdos(10,addr(buf));
move(buf[2],st,succ(buf[2]));
val(st,x,error);
if(x<lb)or(x>ub)then error:=1;
until error=0;
readnumber:=x;
end;
procedure ResetPrintMode;
begin
Write(Lst,Rset);
Write(Lst,EnhancedOff);
Write(Lst,EmphasizedOff);
Write(Lst,Utility);
Write(Lst,Pica);
end;
procedure SkipPerf;
var Lines:Integer;
begin
lines:=readnumber('Range is',0,127,' lines');
if Lines=0 then Write(Lst,DefaultPerf)
else Write(Lst,SetPerfSkip,Chr(Lines));
end;
procedure FormLength;
var Inches:Integer;
begin
inches:=readnumber('Range is',1,22,' inches');
Write(Lst,SetFormLength,Chr(Inches));
DoneScreen;
end;
function CorrectMode(var LQ:str;tipe:str):str;
var
LQ1,S:str;
t,Code:integer;
begin
LQ1:=LQ;
LQ:='';
Write(LQ1);
S:=Copy(Tipe,19,2);
Val(S,T,Code);
T:=ABs(T)+2;
Str(T,S);
Insert(S,LQ1,19);
Delete(LQ1,21,1);
LQ:=LQ1;
end;
procedure SelectFont(IBMMode:boolean);
const Condensed:Boolean=false;
var
Pic,El,Con:Boolean;
begin
Pic:=False;
El:=False;
Con:=False;
FontMenu;
ResetPrintMode;
Condensed:=false;
repeat
Ch:=getkey;
until(Ch IN[#$C0..#$C7]);
case ord(Ch)of
$C0:Begin
Write(Lst,Pica);
Pic:=True;
end;
$C1:Begin
Write(Lst,Elite);
El:=True;
end;
$C2:Begin
Write(Lst,Condense);
Con:=True;
end;
$C3:Begin
Write(Lst,Compress,Pica);
Pic:=True;
end;
$C4:Begin
Write(Lst,Compress,Elite);
El:=True;
end;
$C5:Begin
Write(Lst,Pica,
DoubleWide);
Pic:=True;
end;
$C6:Begin
Write(Lst,Elite,
DoubleWide);
El:=True;
end;
$C7:Begin
Write(Lst,Compress,Pica,
DoubleWide);
Pic:=True;
end;
end;
If not Condensed then begin
QualityMenu;
repeat
CH:=getkey;
until(Ch IN[#$C0..#$C4]);
write(mode);
case ord(Ch)of
192:write(Lst,Utility);
193:Begin
if NOT IBMMode then
Write(Lst,LQ);
if IBMMode then
begin
if Pic then
Write(Lst,LQ,#2);
if El then
Write(Lst,LQ,#10);
if Con then
Write(Lst,LQ,#26);
end;
end;
194:Write(Lst,EnhancedOn);
195:Write(Lst,EmphasisOn);
196:Write(Lst,EnhancedEmphasisOn);
end;
end;
DoneScreen;
end;
procedure SetLineSpacing;
var N:Integer;
begin
LineSpaceMenu;
Done:=false;
repeat
CH:=getkey;
until(Ch IN[#$C0..#$c4,#27]);
case Ch of
#$C0:Write(Lst,SixLines);
#$C1:Write(Lst,EightLines);
#$C2:begin
n:=readnumber('Range is',1,255,' 72ths');
Write(Lst,VarLine,Chr(N));
end;
#$C3:begin
n:=readnumber('Range is',1,255,' 216ths');
Write(Lst,FineLine,Chr(N));
end;
#$C4:begin
n:=readnumber('Range is',1,255,' 360ths');
Write(Lst,N360,Chr(N));
end;
#27:Done:=true;
end;
if not Done then begin
SkipPerf;
DoneScreen;
end;
end;
procedure SetMargins;
var
Left,Right:Integer;
begin
MarginsMenu;
Done:=false;
repeat
CH:=getkey;
until(Ch IN[#$C0..#$C2,#27]);
case Ch of
#$C0:begin
writeln('Minimum between left and right is 10');
Left:=readnumber('ENTER LEFT COLUMN NUMBER',1,255,'');
Write(Lst,LeftMargin,Chr(Left));
end;
#$C1:begin
writeln('Minimum between left and right is 10');
writeln('Left margin set at column ');
Write(Left);
right:=readnumber(' ENTER RIGHT COLUMN NUMBER ',left+10,255,'');
Write(Lst,RightMargin,Chr(Right));
end;
#$C2:begin
write(Lst,SetBothMargins);
writeln('Oukej');
end;
#27:Done:=true;
end;
if not Done then DoneScreen;
end;
procedure SelectCharacterSet;
const Condensed:Boolean=false;
begin
CharacterSetMenu;
ResetPrintMode;
Condensed:=false;
repeat
Ch:=getkey;
until(Ch IN[#$C0,#$C6]);
case Ch of
#$C0:Write(Lst,Proportional);
#$C1:Write(Lst,ProportionalDouble);
#$C2:Write(Lst,ProportionalDoubleCondense);
#$C3:Write(Lst,DoubleHeight);
#$C4:Write(Lst,Italics);
#$C5:Write(Lst,IBM1);
#$C6:Write(Lst,IBM2A);
end;
if not Done then DoneScreen;
end;
procedure SelectLanguageSet;
begin
LanguageSetMenu;
Done:=false;
repeat
CH:=getkey;
until(Ch IN[#$C0..#$C7,#$D0..#$D3,#27]);
case Ch of
#$C0:begin
Write(Lst,USA);
SetStr:='ASCII slashed 0';
end;
#$C1:begin
Write(Lst,LATINAMERICAN);
SetStr:='Latin American';
end;
#$C2:begin
Write(Lst,BRITISH);
SetStr:='British';
end;
#$C3:begin
Write(Lst,GERMAN);
SetStr:='German';
end;
#$C4:begin
Write(Lst,FRENCH);
SetStr:='French';
end;
#$C5:begin
Write(Lst,SWEDISH);
SetStr:='Swedish';
end;
#$C6:begin
Write(Lst,DANISHI);
SetStr:='Danish 1';
end;
#$C7:begin
Write(Lst,NORWEGIAN);
SetStr:='Norwegian';
end;
#$D0:begin
Write(Lst,DANISHII);
SetStr:='Danish 2';
end;
#$D1:begin
Write(Lst,ITALIAN);
SetStr:='Italian';
end;
#$D2:begin
Write(Lst,FRENCHCANADIAN);
SetStr:='French Canadian';
end;
#$D3:begin
Write(Lst,SPANISH);
SetStr:='Spanish';
end;
#27:Done:=true;
end;
if not Done then DoneScreen;
end;
procedure SelectSpecialFunction;
begin
Done:=false;
While not Done do begin
SpecialFunctionMenu;
repeat
CH:=getkey;
until(Ch IN[#$C0..#$C3,#27]);
case Ch of
#$C0:begin
SkipPerf;
DoneScreen;
end;
#$C1:begin
FormLength;
SkipPerf;
DoneScreen;
end;
#$C2:begin
Write(Lst,UNIDIRECTIONAL);
DoneScreen;
end;
#$C3:begin
Write(Lst,BIDIRECTIONAL);
DoneScreen;
end;
#27:Done:=true;
end;
end;
end;
procedure EngageDefaults;
begin
DefaultScreen;
ResetPrintMode;
Write(Lst,PICA);
Write(Lst,SIXLINES);
Write(Lst,FORMLENGTH11);
Write(Lst,DefaultPerf);
Write(Lst,LEFTMARGIN1,
RIGHTMARGIN80);
Write(Lst,BIDIRECTIONAL);
bios(2);
end;
procedure DoPrintTest;
var
Index:Integer;
Counter:Integer;
Code:String[3];
PrintStr:Array[1..255]of String[6];
begin
Done:=false;
while not Done do begin
PrintTestMenu;
repeat
CH:=getkey;
until(Ch IN[#$C0,#$C1,#27]);
case Ch of
#$C0:begin
Index:=0;
Counter:=0;
for I:=1 to 6 do WriteLn(Lst);
if IBM2
then Write(Lst,'IBM set 2, ')
else Write(Lst,'IBM set 1, ');
WriteLn(Lst,'Language set:',SetStr);
WriteLn(Lst,'ÚÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ¿');
WriteLn(Lst,'³Special for this language set³');
WriteLn(Lst,'ÃÄÂÄÂÄÂÄÂÄÂÄÂÄÂÄÂÄÂÄÂÄÂÄÂÄÂÄÂÄ´');
WriteLn(Lst,'³#³&³0³@³O³[³\³]³^³_³`³{³|³}³~³');
WriteLn(Lst,'ÀÄÁÄÁÄÁÄÁÄÁÄÁÄÁÄÁÄÁÄÁÄÁÄÁÄÁÄÁÄÙ');
WriteLn(Lst);
WriteLn(Lst,'TEST LINE TEST LINE;test line test line');
WriteLn(Lst,'TEST LINE TEST LINE;test line test line');
WriteLn(Lst,'233 columns, (the maximum possible)');
Write(Lst,'L--------10--------20--------30--------4');
Write(Lst,'0--------50--------60--------70--------8');
Write(Lst,'0--------90--------100-------110-------1');
Write(Lst,'20-------130-------140-------150-------1');
Write(Lst,'60-------170-------180-------190-------2');
Write(Lst,'00-------210-------220-------230R');
WriteLn(Lst);WriteLn(Lst);
WriteLn(Lst,'Printable characters for ',SetStr);
WriteLn(Lst,'ÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄÄ');
if IBM2 then begin
for I:=3 to 6 do begin
Index:=succ(Index);
Str(I,Code);
PrintStr[Index]:=Code+'     '+Chr(I)+'³';
Write(Lst,Chr(I));
end;
Index:=succ(Index);
PrintStr[Index]:='21'+'    '+#21+'³';
Write(Lst,#21);
end;
for I:=33 to 99 do begin
Index:=succ(Index);
Str(I,Code);
PrintStr[Index]:=Code+'     '+Chr(I)+'³';
Write(Lst,Chr(I));
end;
for I:=100 to 126 do begin
Index:=succ(Index);
Str(I,Code);
PrintStr[Index]:=Code+'   '+Chr(I)+'³';
Write(Lst,Chr(I));
end;
if IBM2 then I:=128 else I:=160;
for I:=I to 254 do begin
Index:=succ(Index);
Str(I,Code);
PrintStr[Index]:=Code+'   '+Chr(I)+'³';
Write(Lst,Chr(I));
end;
WriteLn(Lst);
WriteLn(Lst);
WriteLn(Lst);
for I:=1 to Index do begin
Write(Lst,PrintStr[I]);
Counter:=succ(Counter);
if Counter>=8 then begin
Write(Lst,#10#13);
Counter:=0;
end;
end;
Done:=true;
Write(Lst,#27#60#12);
end;
#$C1:begin
SetMargins;
Done:=false;
end;
#27:Done:=true;
end;
end;
end;
begin
FirstScreen;
PrintSelect;
while working do begin
MainMenu;
repeat
CH:=getkey;
until(Ch IN[#$C0..#$C7,#27]);
case Ch of
#$C0:SelectFont(IBMMode);
#$C1:SetLineSpacing;
#$C2:SetMargins;
#$C3:SelectCharacterSet;
#$C4:SelectLanguageSet;
#$C5:SelectSpecialFunction;
#$C6:EngageDefaults;
#$C7:DoPrintTest;
#27:working:=false;
end;
end;
bdos(0);
end.uageSet;
#$C5:SelectSpecialFunction;
#$C6:EngageDefaults;
#$C7:DoPrintTest;
#27:working:=f