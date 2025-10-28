program DMD_string_test;
{ для теста форматирования строки представляющей число в цифровом табло
  из DMD_string_record.pas}

uses SysUtils, Math,
     DMD_string_record;

function ValByShift(i: word): double;
var m:integer; vs:string;
begin
  vs:='1';
  for m:=1 to i do
    vs:=vs+'0';
  result:= StrToFloat(vs);
end;

var i: integer;
    v:double;
    R:TValueToDMString;

const
    v0=0.000794563;

begin
  R.SetDigits(4);
  R.SetAutoRange(True);
  R.SetRange(1);
  writeln('Digits=', R.Digits);
  if not R.AutoRange then
    writeln('Range=', R.Range)
  else writeln('AutoRange');
  writeln('start');
  v:=v0;
  for i:=1 to 9 do
  begin
    write(R.GetString(v), '<= ');
    if v < 10 then writeln(v:14:9)
      else writeln(v:10:4);
    //writeln(R.GetString(-v));
    v:=ValByShift(i)*v0;
  end;
  writeln;
  v:=v0;
  for i:=1 to 9 do
  begin
    writeln(R.GetString(-v), '<= ', -v:14:9);
    v:=ValByShift(i)*v0;
  end;
  readln;
end.
