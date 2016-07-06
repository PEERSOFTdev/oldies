PROGRAM Eusa;
{$I A4PROC.INC}
BEGIN
Screen(FALSE);
SetSpeed(1280);
Help:=
'z'#160'znamn'#161'k'#0+
'hodiny a kalend'#160#169#0+
'kalkul'#160'tor'#0+
#0#0#0+
'hudebn'#161' editor'#0+
'adres'#160#169' disku'#0#0#0+
'teplom'#136'r'#0+
'voltmetr'#0+
#0+
'diskov'#130' funkce'#0+
#0#0;
KdeJsem:='hlavn'#161' menu'#0;
Return:=TRUE;
FK_Table:=0;
REPEAT
IF Return THEN BEGIN
WriteLn('!%T0/1000*0');
WriteLn('!%T0/60*5');
WriteLn('!%T154/50*5');
WriteLn('!%T230');
Fk_Help:=Succ(Addr(Help));
Where:=Succ(Addr(KdeJsem));
Return:=FALSE;
END;
CASE bios(2)OF
192:Note_Taker;
193:rtc;
194:calc;
198:music;
199:dir;
$D2:thermometer;
$D3:volts;
$D5:diskutils;
143:BEGIN
WriteLn('konec');
Sleep(2);
END;
END;
UNTIL FALSE;
END.199:dir;
$D2