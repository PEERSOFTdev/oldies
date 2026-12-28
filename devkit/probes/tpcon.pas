program tpcon;
{ Tries the console controls of conlib.inc that devkit/conventions.md names
  and no example uses.  Run by check_reference.py, which types the answers. }
{$I ldecl.inc}
{$I conlib.inc}
var ch: char;
    i, n: integer;
begin
  writeln('ready');
  Con_Ctl_Wait;
  writeln;
  Con_Ctl_Fn('NOTES.TXT');
  writeln;
  for i := 1 to 3 do
  begin
    writeln('key');
    ch := Con_Ctl_GetUKey;
    writeln('got ', ord(ch))
  end;
  for i := 1 to 2 do
  begin
    n := ReadNumber('pick', 1, 10, 'items');
    writeln;
    writeln('value ', n)
  end;
  for i := 1 to 3 do
  begin
    n := 0;
    if AskNumber('ask', 1, 10, 'items', n) then
    begin
      writeln;
      writeln('took ', n)
    end
    else
    begin
      writeln;
      writeln('left ', n)
    end
  end;
  writeln('done')
end.
