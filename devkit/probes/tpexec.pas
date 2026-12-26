program tpexec;
{ Starts T2.COM with parameters, the way source/eur/proc.inc does it. }
var f: file;
    tail: string[126] absolute $80;

begin
  assign(f, 'T2.COM');
  { last of all, because 0080h is also the default disk buffer }
  tail := ' ONE two';
  mem[$81 + length(tail)] := 0;
{$i-} execute(f); {$i+}
  if ioresult <> 0 then writeln('not started')
end.
