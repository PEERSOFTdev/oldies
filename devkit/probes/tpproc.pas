program probe;
{ Shows that UnLink of a4lib_13/a4proc.inc removes a short name after a long
  one.  Run by check_reference.py. }
{$I a4proc.inc}

var
  f: text;
  gone: boolean;

procedure make(name: strn);
begin
  assign(f, name);
  rewrite(f);
  close(f);
end;

begin
  make('LONGNAME.TMP');
  make('A.T');
  gone := UnLink('LONGNAME.TMP');
  gone := UnLink('A.T');
  assign(f, 'A.T');
  {$I-} reset(f); {$I+}
  if ioresult = 0 then writeln('proc stayed') else writeln('proc gone');
  if UnLink('A.T') then writeln('missing true')
  else writeln('missing false');

  { drive and full name, 14 characters, then the ending zero }
  make('ABCDEFGH.TXT');
  if UnLink('A:ABCDEFGH.TXT') then writeln('full name gone')
  else writeln('full name stayed');
end.
