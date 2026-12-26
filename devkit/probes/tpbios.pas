program tpbios;
{ Shows that Turbo Pascal numbers BIOS calls from warm boot: bios(0) is
  warm boot, one less than the position in the BIOS table. }
type line = string[40];
var i, key: integer;
    text: line;

procedure console(s: line);
var i: integer;
begin
  for i := 1 to length(s) do bios(3, ord(s[i]));
  bios(3, 13)
end;

procedure hex(name: line; value: integer);
const digits: string[16] = '0123456789ABCDEF';
var text: line;
    n: integer;
begin
  text := name;
  for n := 3 downto 0 do
    text := text + digits[((value shr (4 * n)) and 15) + 1];
  console(text)
end;

begin
  console('ready');
  repeat until bios(1) <> 0;
  key := bios(2);
  console('got ' + chr(key and 255));
  { device output: B is the device, speech is 4 on the Standard model }
  text := 'said by device' + chr(13);
  for i := 1 to length(text) do bios(18, $0400 + ord(text[i]));
  { speech control 4 reads the settings into HL }
  hex('settings hl ', bioshl(21, $0404));
  hex('settings a ', bios(21, $0404));
  { select disk answers with the address of the disk's table, or 0 }
  if bioshl(8, 0) <> 0 then console('drive a has a table');
  if bioshl(8, 15) = 0 then console('drive p has none');
  i := bios(8, 0);
  bios(0);
  console('warm boot did not happen')
end.
