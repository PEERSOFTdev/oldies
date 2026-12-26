program tpmem;
{ Shows what devkit/reference/ says about port[], remapping the top 12K and
  editing an existing line with BDOS 10.  Each line it says is "name value". }
type line = string[40];
var mapsave, mapbank, seen, back: byte;
    buf: array[0..41] of byte;
    s: line;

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
  hex('port cbr ', port[$38]);
  hex('port bbr ', port[$39]);
  hex('port cbar ', port[$3A]);

  if port[$3A] = $D0 then begin
    inline($ED/$38/$38/$32/mapsave    { IN0 A,(CBR)  LD (mapsave),A }
          /$ED/$38/$39/$32/mapbank    { IN0 A,(BBR)  LD (mapbank),A }
          /$ED/$39/$38);              { OUT0 (CBR),A }
    back := mem[$D000];
    mem[$D000] := $A5;
    seen := mem[$D000];
    mem[$D000] := back;
    writeln('spoken while mapped');
    mapbank := port[$38];
    inline($3A/mapsave/$ED/$39/$38);  { LD A,(mapsave)  OUT0 (CBR),A }
    hex('was ', mapsave);
    hex('mapped ', mapbank);
    hex('seen ', seen);
    hex('restored ', port[$38])
  end;

  { the line to edit: room, length, text }
  buf[0] := 20;
  s := 'abc';
  move(s, buf[1], 4);
  writeln('edit');
  bdos(26, addr(buf));
  bdos(10, 0);
  bdos(26, $80);
  move(buf[1], s, buf[1] + 1);
  hex('length ', length(s));
  writeln('line ', s)
end.
