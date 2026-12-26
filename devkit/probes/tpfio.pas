program tpfio;
{ Shows what devkit/reference/files.md says about three routines of
  a4lib_13/fiolib.inc.  Run by check_reference.py. }
{$I fiolib.inc}

var short, name: strn;
    f: FFile;
    b: boolean;
    buffer: array [1..128] of byte;
    n: integer;

begin
  fio_init;
  b := Creat('A.T', f);
  b := Close(f);

  { a variable that held a longer name before; its extension is short, so
    that what follows the name is not cut off }
  short := 'XXXXXXXXXXXX';
  short := 'A.T';
  writeln('unlink ', ord(UnLink(short)), ' exists ', ord(FExist('A.T')));

  { the other way round: a long name first leaves its letters in UnLink's
    own copy of the parameter }
  b := Creat('LONGNAME.TMP', f);
  b := Close(f);
  b := Creat('A.T', f);
  b := Close(f);
  writeln('long ', ord(UnLink('LONGNAME.TMP')));
  writeln('after ', ord(UnLink('A.T')), ' exists ', ord(FExist('A.T')));

  name := 'a.txt';
  b := CheckFn(name, '', false, false);
  writeln('checkfn ', ord(b), ' ', name);

  { one record, then read it again from 128 bytes before the end }
  b := Creat('B.TMP', f);
  fillchar(buffer, 128, 65);
  b := Write(f, buffer, 128, n);
  b := Close(f);
  b := Open('B.TMP', O_RdOnly, f);
  writeln('seek ', ord(LSeek(f, REnd, -128.0)));
  b := Read(f, buffer, 128, n);
  writeln('got ', n);
  b := Close(f);
  b := UnLink('B.TMP');
  writeln('done')
end.
