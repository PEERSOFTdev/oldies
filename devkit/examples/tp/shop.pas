program shop;
{ A shopping list, to show how a Eureka program behaves.  See
  devkit/conventions.md.

  Up and down read the items, F1 adds, F2 deletes, F3 says how many there are,
  F8 or Enter repeats the item, Escape leaves.  Space with a function key
  says what it does, space with dot 4 says where you are.

  It uses A4LIB, so it is built with the two libraries named:
    a4build.py tp devkit/examples/tp/shop.pas a4lib_13/ldecl.inc
      a4lib_13/conlib.inc --out OUT

  The addresses below, and those in conlib, are of the Standard model. }

{$I ldecl.inc}
{$I conlib.inc}

const
  MaxItems = 50;
  DataFile = 'SHOP.TXT';

  { key codes }
  KeyUp = $81;
  KeyDown = $82;
  KeyF1 = $C0;
  KeyF2 = $C1;
  KeyF3 = $C2;
  KeyF8 = $C7;
  KeyEnter = 13;
  KeyEscape = 27;

  { said by the system: Where-Am-I, and help for F1 to F3 }
  WhereText: string[20] = 'shopping list'#0;
  HelpText: string[60] = 'add an item'#0'delete an item'#0'how many'#0#128;

type
  Item = string[40];

var
  FkTable: integer absolute $C622;
  FkEcho: integer absolute $C624;
  QHelp: integer absolute $C628;
  Where: integer absolute $C666;
  NoBrowse: byte absolute $C62A;

  OldFkTable, OldFkEcho, OldQHelp, OldWhere: integer;
  OldNoBrowse: byte;

  Items: array[1..MaxItems] of Item;
  Count, Current, Key: integer;

procedure TakeKeys;
begin
  OldFkTable := FkTable;
  OldFkEcho := FkEcho;
  OldQHelp := QHelp;
  OldWhere := Where;
  OldNoBrowse := NoBrowse;
  FkTable := 0;                   { function keys give codes }
  FkEcho := 0;
  QHelp := addr(HelpText) + 1;    { + 1 skips the length byte }
  Where := addr(WhereText) + 1;
  NoBrowse := $FF;                { up and down come to us }
end;

procedure GiveKeysBack;
begin
  FkTable := OldFkTable;
  FkEcho := OldFkEcho;
  QHelp := OldQHelp;
  Where := OldWhere;
  NoBrowse := OldNoBrowse;
end;

{ A line from the keyboard.  F8 types Enter again while it is being read. }
procedure ReadText(var s: Item);
begin
  FkTable := OldFkTable;
  GetLine(s, 40, true);           { the system's line editor, from conlib }
  if s = #27 then s := '';        { Escape arrives as a line holding only it }
  FkTable := 0;
  writeln;
end;

procedure SayCurrent;
begin
  if Count = 0 then writeln('The list is empty.')
  else writeln(Items[Current]);
end;

procedure Load;
var
  f: text;
  line: string[41];               { one more than fits, to see it }
  fits: boolean;
begin
  Count := 0;
  fits := true;
  assign(f, DataFile);
  {$I-} reset(f); {$I+}
  if ioresult <> 0 then exit;     { no list yet }
  while (not eof(f)) and (Count < MaxItems) and fits do begin
    Count := succ(Count);
    readln(f, line);
    fits := length(line) <= 40;
    Items[Count] := line;
  end;
  { the next save would drop what did not fit, so do not go on }
  if (not eof(f)) or (not fits) then begin
    if fits then writeln('The list is too long, nothing was changed.')
    else writeln('A line is too long, nothing was changed.');
    close(f);
    halt;                         { an error end: silent }
  end;
  close(f);
end;

{ After every change: the machine can be switched off at any moment. }
procedure Save;
var
  f: text;
  i: integer;
begin
  assign(f, DataFile);
  {$I-}
  rewrite(f);
  for i := 1 to Count do writeln(f, Items[i]);
  close(f);
  {$I+}
  if ioresult <> 0 then writeln('The list could not be saved.');
end;

procedure Add;
var
  s: Item;
begin
  if Count = MaxItems then begin
    writeln('The list is full.');
    exit;
  end;
  writeln('New item?');
  ReadText(s);
  if s = '' then Con_Ctl_Cancel   { "Command cancelled", in the ROM's language }
  else begin
    Count := succ(Count);
    Items[Count] := s;
    Current := Count;
    writeln('Added.');
    Save;
  end;
end;

procedure Remove;
var
  i: integer;
begin
  if Count = 0 then begin
    SayCurrent;
    exit;
  end;
  { the system adds "yes or no?", takes only Y as yes, and after anything
    else says "Command cancelled" }
  if Con_Ctl_GetYN('Delete ' + Items[Current], true) then begin
    for i := Current to Count - 1 do Items[i] := Items[i + 1];
    Count := pred(Count);
    if (Current > Count) and (Count > 0) then Current := Count;
    writeln('Deleted.');
    Save;
  end;
end;

{ A short low tone tells the end of the list apart from a repeated item. }
procedure Move_(Step: integer);
begin
  if (Current + Step < 1) or (Current + Step > Count) then
    writeln('!%t300/100*1')
  else Current := Current + Step;
  SayCurrent;
end;

begin
  Load;
  Current := 1;
  TakeKeys;
  writeln('Shopping list. Items: ', Count);
  repeat
    Key := bios(2);               { read first, speak afterwards }
    case Key of
      KeyUp: Move_(-1);
      KeyDown: Move_(1);
      KeyF1: Add;
      KeyF2: Remove;
      KeyF3: writeln('Items: ', Count);
      KeyF8, KeyEnter: SayCurrent;
    end;
  until Key = KeyEscape;
  GiveKeysBack;
  bdos(0);                        { the expected end: the system says ahoj }
end.
