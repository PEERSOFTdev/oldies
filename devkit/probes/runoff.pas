program probe;
{ Shows that A4LIB's RunOff (syslib.inc) catches a run-time error with TPA. }
var
  runerror: byte;
  i, j: integer;

procedure RunOff(Ad: integer);
begin
  InLine($3E/$C3/$32/$7B/$20/$2A/Ad/$22/$7C/$20);
end;

procedure GetError;
begin
  InLine($7B/$32/RunError);
end;

procedure caught;
begin
  GetError;
  writeln('caught ', runerror);
  halt;
end;

begin
  RunOff(addr(caught));
  i := 0;
  j := 5 div i;
  writeln('missed');
end.
