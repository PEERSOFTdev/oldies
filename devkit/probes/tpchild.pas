program tpchild;
{ Started by tpexec.pas: says the parameters it was given, then again after it
  has used a file, to show whether they survive. }
type line = string[40];
var f: text;
    s: line;

procedure show(name: line);
var i: integer;
begin
  writeln(name, ' count ', paramcount);
  for i := 1 to paramcount do writeln(name, ' ', paramstr(i))
end;

begin
  show('early');
  assign(f, 'CHILD.TMP');
  rewrite(f);
  writeln(f, 'something else in the disk buffer');
  close(f);
  reset(f);
  readln(f, s);
  close(f);
  erase(f);
  show('late');
  writeln('child done')
end.
