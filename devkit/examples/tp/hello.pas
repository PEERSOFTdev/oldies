program hello;
{ Says a greeting, waits for a key and says goodbye.
  See devkit/toolchains/turbo-pascal.md. }
var
  key: integer;
begin
  writeln('Hello from the Eureka.');
  writeln('Press a key.');
  key := bios(2);        { BIOS CONIN: Turbo counts from warm boot }
  writeln('Key code ', key, '.');
  bdos(0);               { ends with the system's goodbye }
end.
