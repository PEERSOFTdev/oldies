program tpfio;
{ Shows that the routines of a4lib_13/fiolib.inc which once failed now work:
  UnLink, CheckFn, FSize and LSeek.  Run by check_reference.py. }
{$I fiolib.inc}

var f, f2: FFile;
    b: boolean;
    buffer: array [1..128] of byte;
    n, i, k: integer;
    size: real;

procedure check(name, ext: strn; wild, setnew: boolean);
var ok: boolean;
begin
  ok := CheckFn(name, ext, wild, setnew);
  if ok then writeln('name ', name) else writeln('refused')
end;

{ says which record a seek lands on: record i is filled with i mod 251 }
procedure at(origin: byte; position: real);
begin
  if not LSeek(f, origin, position) then writeln('seek failed')
  else begin
    b := Read(f, buffer, 1, n);
    if n = 1 then writeln('at ', buffer[1]) else writeln('nothing')
  end
end;

begin
  fio_init;

  { a long name first leaves its letters in UnLink's copy of the next one }
  b := Creat('LONGNAME.TMP', f);
  b := Close(f);
  b := Creat('A.T', f);
  b := Close(f);
  writeln('long ', ord(UnLink('LONGNAME.TMP')));
  writeln('short ', ord(UnLink('A.T')), ' exists ', ord(FExist('A.T')));
  ERRNO := 0;
  b := UnLink('A.T');          { gone already }
  writeln('missing ', ord(b), ' errno ', ERRNO);

  check('a.txt', '', false, false);
  check('a.txt', '.BAS', false, true);
  check('a.txt', 'BAS', false, true);
  check('a.txt', '.C', false, true);
  check('*.txt', '', true, false);
  check('a/b', '', false, false);

  { 320 records, 40960 bytes: more than a signed integer holds }
  b := Creat('B.TMP', f);
  for i := 0 to 319 do begin
    fillchar(buffer, 128, i mod 251);
    b := Write(f, buffer, 128, n)
  end;
  b := Close(f);
  b := Open('B.TMP', O_RdOnly, f);
  if FSize(f, size) then writeln('size ', size:0:0);
  at(RStart, 128.0);
  at(REnd, -128.0);
  at(RCPos, -129.0);
  at(RStart, 40000.0);
  at(REnd, -40000.0);
  writeln('before start ', ord(LSeek(f, RStart, -1.0)));

  { drive and full name: 13 and 14 characters, then the ending zero }
  b := Creat('ABCDEFG.TXT', f2);
  b := Close(f2);
  writeln('thirteen ', ord(FExist('A:ABCDEFG.TXT')),
          ' ', ord(UnLink('A:ABCDEFG.TXT')));
  b := Creat('ABCDEFGH.TXT', f2);
  b := Close(f2);
  writeln('fourteen ', ord(FExist('A:ABCDEFGH.TXT')),
          ' ', ord(UnLink('A:ABCDEFGH.TXT')));

  { a low half of exactly 8000h: the integer -32768 }
  at(RStart, 32768.0);
  at(REnd, -32768.0);
  b := Close(f);
  b := UnLink('B.TMP');

  b := Creat('C.TMP', f);
  for i := 0 to 255 do b := Write(f, buffer, 128, n);
  b := Close(f);
  b := Open('C.TMP', O_RdOnly, f);
  if FSize(f, size) then writeln('full size ', size:0:0);
  b := Close(f);
  b := UnLink('C.TMP');
  writeln('done');

  { the EOF field: k stops a loop that would never end }
  b := Creat('D.TMP', f);
  for i := 1 to 3 do b := Write(f, buffer, 128, n);
  b := Close(f);
  b := Open('D.TMP', O_RdOnly, f);
  k := 0;
  while (not f.EOF) and (k < 9) do begin
    b := Read(f, buffer, 128, n);
    k := k + 1
  end;
  writeln('while ', k);
  b := LSeek(f, RStart, 0.0);
  k := 0;
  repeat
    b := Read(f, buffer, 128, n);
    k := k + 1
  until f.EOF or (k = 9);
  writeln('repeat ', k);
  b := Close(f);
  b := UnLink('D.TMP');

  b := Creat('E.TMP', f);
  b := Close(f);
  b := Open('E.TMP', O_RdOnly, f);
  k := 0;
  while (not f.EOF) and (k < 9) do begin
    b := Read(f, buffer, 128, n);
    k := k + 1
  end;
  writeln('empty ', k);
  b := Close(f);
  b := UnLink('E.TMP')
end.
