program tpprot;
{ Protects DATA.BIN the Eureka's own way, so that check_reference.py can see
  what a program says when it cannot write.  A read-only file of the host
  would not do: the Eureka does not see it. }
var fcb: array [0..35] of byte;
    s: string[11];
begin
  fillchar(fcb, 36, 0);
  s := 'DATA    BIN';
  move(s[1], fcb[1], 11);
  fcb[9] := fcb[9] + 128;       { BDOS 30: high bit of the type = read only }
  bdos(30, addr(fcb));
  writeln('protected')
end.
