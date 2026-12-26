program tpbdos;
{ Shows what devkit/reference/ says about bdos, bdoshl and files in Turbo
  Pascal.  Each line it says is "name value". }
type line = string[40];
var f: text;
    s: line;
    fcb: array[0..35] of byte;
    i: integer;

procedure hex(name: line; value: integer);
const digits: string[16] = '0123456789ABCDEF';
var text: line;
    n: integer;
begin
  text := name;
  for n := 3 downto 0 do
    text := text + digits[((value shr (4 * n)) and 15) + 1];
  writeln(text)
end;

begin
  { BDOS numbers are the same as in assembly, unlike those of bios }
  hex('version ', bdoshl(12, 0) and 255);
  hex('params ', paramcount);
  bdos(45, 255);
  fillchar(fcb, 36, 0);
  s := 'NOSUCH  TMP';
  move(s[1], fcb[1], 11);
  hex('missing ', bdoshl(15, addr(fcb)));
  bdos(45, 0);
  assign(f, 'TPPROBE.TMP');
  rewrite(f);
  writeln(f, 'kept line');
  close(f);
  reset(f);
  readln(f, s);
  writeln('read ', s);
  close(f);
  erase(f);
{$I-}
  reset(f);
{$I+}
  i := ioresult;
  if i <> 0 then writeln('open failed');
  writeln('done')
end.
