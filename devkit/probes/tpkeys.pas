program tpkeys;
{ Says the codes read(kbd) returns, to show they are the BIOS ones.  Run by
  check_reference.py, which presses the keys.  Ends on q. }
var ch: char;
    { cursor keys must not start the screen browsing }
    nobrowse: byte absolute $C62A;
    fktable: integer absolute $C622;
    fkecho: integer absolute $C624;
begin
  nobrowse := $FF;
  fktable := 0;
  fkecho := 0;
  writeln('ready');
  repeat
    read(kbd, ch);
    if ch <> 'q' then writeln('=', ord(ch))
  until ch = 'q';
  nobrowse := 0
end.
